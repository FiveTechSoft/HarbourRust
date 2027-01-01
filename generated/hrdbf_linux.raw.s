	.file	"hrdbf_embedded_linux.c"
	.text
	.p2align 4
	.type	dset, @function
dset:
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	cmpq	%rdi, %rax
	jb	.L2
	jmp	.L3
	.p2align 5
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
	cmpq	%rdi, %rax
	jb	.L8
	jmp	.L9
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L11:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.L9
.L8:
	cmpb	$0, (%rax)
	jne	.L11
	jmp	.L18
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L13:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.L18:
	cmpq	%rdi, %rax
	jnb	.L9
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.L13
.L9:
	movb	$0, (%rax)
	ret
	.size	dcat, .-dcat
	.p2align 4
	.type	hrv_to_double, @function
hrv_to_double:
	movl	%edi, %r8d
	pushq	%rbx
	andl	$255, %r8d
	je	.L31
	cmpl	$9, %r8d
	je	.L31
	cmpl	$12, %r8d
	je	.L42
	movl	$1, %r9d
	cmpl	$5, %r8d
	je	.L43
	movl	%r9d, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L31:
	pxor	%xmm0, %xmm0
	xorl	%ebx, %ebx
	cvtsi2sdq	%rsi, %xmm0
.L22:
	xorl	%r9d, %r9d
	movsd	%xmm0, (%rdx)
	movl	%r9d, %eax
	movl	%ebx, (%rcx)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L43:
	movq	%rsi, %rax
	testq	%rdi, %rdi
	js	.L44
	shrq	$8, %rdi
	movl	$2, %ebx
	testl	%edi, %edi
	cmovne	%edi, %ebx
.L28:
	movq	%rax, %xmm0
	jmp	.L22
	.p2align 4,,10
	.p2align 3
.L42:
	movl	%edi, %eax
	pxor	%xmm0, %xmm0
	andl	$65280, %edi
	cvtsi2sdq	%rsi, %xmm0
	movzbl	%ah, %ebx
	je	.L22
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %bl
	je	.L25
	divsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	%ebx, %eax
	je	.L22
	.p2align 4
	.p2align 4
	.p2align 3
.L25:
	addl	$2, %eax
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	%ebx, %eax
	jne	.L25
	jmp	.L22
	.p2align 4,,10
	.p2align 3
.L44:
	movq	(%rsi), %rax
	movzwl	8(%rsi), %ebx
	jmp	.L28
	.size	hrv_to_double, .-hrv_to_double
	.p2align 4
	.type	bn_shl, @function
bn_shl:
	pushq	%r13
	movl	%esi, %r10d
	pushq	%r12
	shrl	$5, %r10d
	pushq	%rbp
	pushq	%rbx
	movl	288(%rdi), %ebp
	leal	0(%rbp,%r10), %edx
	cmpl	$71, %edx
	ja	.L45
	movl	%esi, %r11d
	movq	%rdi, %rax
	movl	%esi, %r9d
	andl	$31, %r11d
	jne	.L48
.L55:
	cmpl	$31, %r9d
	jbe	.L45
	movl	288(%rax), %edx
	leal	-1(%rdx), %ecx
	leal	(%r10,%rdx), %r8d
	testl	%edx, %edx
	je	.L54
.L60:
	movl	%ecx, %edx
	addl	%r10d, %ecx
	leaq	(%rax,%rdx,4), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L58:
	movl	(%rdx), %edi
	movl	%ecx, %esi
	subl	$1, %ecx
	movl	%edi, (%rax,%rsi,4)
	movq	%rdx, %rsi
	subq	$4, %rdx
	cmpq	%rax, %rsi
	jne	.L58
.L54:
	leal	-1(%r10), %edx
	movl	$0, (%rax)
	movl	%edx, %ecx
	movl	$1, %edx
	andl	$1, %ecx
	cmpl	%r10d, %edx
	jnb	.L78
	testl	%ecx, %ecx
	je	.L59
	movl	$2, %edx
	movl	$0, 4(%rax)
	cmpl	%r10d, %edx
	jnb	.L78
	.p2align 5
	.p2align 4
	.p2align 3
.L59:
	movl	$0, (%rax,%rdx,4)
	movl	$0, 4(%rax,%rdx,4)
	addq	$2, %rdx
	cmpl	%r10d, %edx
	jb	.L59
.L78:
	movl	%r8d, 288(%rax)
.L45:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L48:
	testl	%ebp, %ebp
	je	.L51
	movl	$32, %ebx
	movl	%ebp, %r13d
	movq	%rdi, %rdx
	xorl	%r8d, %r8d
	subl	%r11d, %ebx
	leaq	(%rdi,%r13,4), %r12
	.p2align 5
	.p2align 4
	.p2align 3
.L52:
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
	jne	.L52
	testl	%edi, %edi
	je	.L55
	addl	$1, %ebp
	movl	%ebp, 288(%rax)
	movl	%edi, (%rax,%r13,4)
	cmpl	$31, %r9d
	jbe	.L45
	movl	288(%rax), %r8d
	leal	-1(%r8), %ecx
	addl	%r10d, %r8d
	jmp	.L60
	.p2align 4,,10
	.p2align 3
.L51:
	cmpl	$31, %esi
	jbe	.L45
	movl	%r10d, %r8d
	jmp	.L54
	.size	bn_shl, .-bn_shl
	.p2align 4
	.type	fset, @function
fset:
	leaq	34057(%rdi), %rax
	addq	$34216, %rdi
	cmpq	%rdi, %rax
	jb	.L81
	jmp	.L82
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L83:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rdi, %rax
	jnb	.L82
.L81:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.L83
.L82:
	movb	$0, (%rax)
	ret
	.size	fset, .-fset
	.p2align 4
	.type	fcat, @function
fcat:
	leaq	34057(%rdi), %rax
	addq	$34216, %rdi
	cmpq	%rdi, %rax
	jb	.L86
	jmp	.L87
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L89:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.L87
.L86:
	cmpb	$0, (%rax)
	jne	.L89
	jmp	.L96
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L91:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.L96:
	cmpq	%rdi, %rax
	jnb	.L87
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.L91
.L87:
	movb	$0, (%rax)
	ret
	.size	fcat, .-fcat
	.p2align 4
	.type	hrdbf_file_stamp, @function
hrdbf_file_stamp:
	pushq	%rbx
	xorl	%edx, %edx
	movq	%rdi, %r8
	movl	%esi, %ebx
	movl	$228, %eax
	movq	%rdx, %rdi
	subq	$16, %rsp
	movq	%rsp, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L101
	movabsq	$1749024623285053783, %rax
	movq	(%rsp), %rcx
	movabsq	$3234497591006606311, %r11
	imulq	%rcx
	sarq	$63, %rcx
	movabsq	$4137408090565272301, %rax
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
	movabsq	$-1896998432287073591, %rax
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
	movabsq	$7429236654343298871, %rax
	shrq	$6, %rdx
	subq	%rdx, %rcx
	subq	%rsi, %rcx
	mulq	%rcx
	movq	%rcx, %rax
	movq	%rcx, %rsi
	shrq	$2, %rsi
	subq	%rdx, %rax
	shrq	%rax
	leaq	(%rdx,%rax), %r9
	leaq	(%rdi,%rdi,4), %rax
	leaq	(%rax,%rax,4), %rdi
	shrq	$8, %r9
	movabsq	$2070078458244228039, %rax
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
	movabsq	$3858142551364089227, %rax
	leaq	2(%rcx,%rcx,4), %r9
	mulq	%r9
	movq	%rdx, %rsi
	shrq	$5, %rsi
	addq	$1, %rcx
	leaq	(%rsi,%rsi,8), %rax
	movq	%rax, %rdx
	salq	$4, %rdx
	leaq	2(%rax,%rdx), %rdx
	movabsq	$-3689348814741910323, %rax
	mulq	%rdx
	shrq	$2, %rdx
	subq	%rdx, %rcx
	cmpq	$1529, %r9
	jbe	.L103
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %rdi
.L100:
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
.L103:
	addq	$3, %rsi
	jmp	.L100
	.p2align 4,,10
	.p2align 3
.L101:
	addq	$16, %rsp
	movl	$7, %eax
	popq	%rbx
	ret
	.size	hrdbf_file_stamp, .-hrdbf_file_stamp
	.p2align 4
	.type	hrdbf_file_replace_image, @function
hrdbf_file_replace_image:
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L127
	movl	34028(%rdi), %ecx
	movq	%rdi, %r8
	testl	%ecx, %ecx
	je	.L127
	cmpl	$1, 34020(%rdi)
	jne	.L127
	cmpb	$0, 34040(%rdi)
	je	.L127
	pushq	%r13
	movl	$1, %eax
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdx, %rbx
	movzwl	32(%rdi), %edx
	movq	%rdx, %r10
	cmpq	%rbx, %rdx
	jnb	.L104
	movq	%rsi, %r9
	movq	%rbx, %rbp
	movl	$2, %r13d
.L106:
	movl	$18, %r12d
	cmpq	%rbp, %r10
	jnb	.L112
	.p2align 4
	.p2align 3
.L110:
	movq	%rbp, %rdx
	movq	34032(%r8), %rdi
	leaq	(%r9,%r10), %rsi
	movq	%r12, %rax
	subq	%r10, %rdx
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L107
	testq	%rax, %rax
	jle	.L109
	cmpq	%rax, %rdx
	jb	.L109
	addq	%rax, %r10
.L107:
	cmpq	%rbp, %r10
	jb	.L110
	movzwl	32(%r8), %edx
.L112:
	movq	%rdx, %rbp
	xorl	%r10d, %r10d
	cmpl	$1, %r13d
	jne	.L130
	movl	$77, %r9d
	xorl	%edx, %edx
	.p2align 4
	.p2align 3
.L113:
	movq	34032(%r8), %rdi
	movq	%r9, %rax
	movq	%rbx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L113
	testq	%rax, %rax
	js	.L109
	xorl	%eax, %eax
.L104:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L127:
	ret
	.p2align 4,,10
	.p2align 3
.L109:
	popq	%rbx
	movl	$7, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L130:
	movl	$1, %r13d
	jmp	.L106
	.size	hrdbf_file_replace_image, .-hrdbf_file_replace_image
	.p2align 4
	.type	fpt_plan, @function
fpt_plan:
	cmpq	$511, %rsi
	jbe	.L138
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
	je	.L138
	testq	%rsi, %rsi
	je	.L138
	pushq	%rbp
	movq	%rdx, %r10
	xorl	%edx, %edx
	movl	%r11d, %ecx
	pushq	%rbx
	movl	$1073741824, %ebx
	movq	%rbx, %rax
	divq	%rsi
	cmpq	%rcx, %rax
	jb	.L134
	imulq	%rsi, %rcx
	movq	%rcx, (%r9)
	movq	%rcx, %rbp
	cmpq	%rdi, %rcx
	jb	.L134
	movl	$4, %ecx
	cmpq	$1073741816, %r10
	ja	.L131
	leaq	7(%rsi,%r10), %rax
	xorl	%edx, %edx
	divq	%rsi
	xorl	%edx, %edx
	movq	%rax, %rdi
	movq	%rbx, %rax
	subq	%rbp, %rax
	divq	%rsi
	cmpq	%rdi, %rax
	jb	.L131
	imulq	%rdi, %rsi
	movq	24(%rsp), %rax
	addl	%edi, %r11d
	xorl	%ecx, %ecx
	addq	%rbp, %rsi
	movq	%rsi, (%rax)
	movl	%r11d, (%r8)
	jmp	.L131
	.p2align 4,,10
	.p2align 3
.L138:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L134:
	movl	$1, %ecx
.L131:
	movl	%ecx, %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	fpt_plan, .-fpt_plan
	.p2align 4
	.type	fpt_fill, @function
fpt_fill:
	movq	%rdi, %r9
	bswap	%r8d
	movl	%r8d, (%rdi)
	leaq	(%rdi,%rsi), %r8
	movl	$16777216, (%rdi,%rsi)
	movq	%r8, %rax
	movl	%edx, %edi
	leaq	-4(%r9,%rsi), %rsi
.L142:
	movb	%dil, 7(%rax)
	subq	$1, %rax
	shrl	$8, %edi
	cmpq	%rax, %rsi
	jne	.L142
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.L141
	.p2align 5
	.p2align 4
	.p2align 3
.L143:
	movzbl	(%rcx,%rax), %esi
	movb	%sil, 8(%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L143
.L141:
	ret
	.size	fpt_fill, .-fpt_fill
	.p2align 4
	.type	hrntx_index_move, @function
hrntx_index_move:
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
	je	.L150
	addq	$64, %rdi
	movl	$64, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L151:
	movzbl	(%rax,%rcx), %esi
	movb	%sil, (%rdx,%rcx)
	addq	$1, %rcx
	cmpq	%rdi, %rcx
	jne	.L151
.L150:
	movq	144(%rax), %xmm0
	movq	136(%rax), %rcx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rcx, 136(%rdx)
	movd	%xmm2, %ecx
	movq	%xmm0, 144(%rdx)
	testl	%ecx, %ecx
	je	.L149
	leaq	(%rcx,%rcx,2), %rcx
	addq	$152, %rdx
	leaq	(%rax,%rcx,2), %rsi
	.p2align 6
	.p2align 4
	.p2align 3
.L153:
	movzwl	152(%rax), %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%cx, -6(%rdx)
	movzwl	148(%rax), %ecx
	movw	%cx, -4(%rdx)
	movzbl	150(%rax), %ecx
	movb	%cl, -2(%rdx)
	cmpq	%rsi, %rax
	jne	.L153
.L149:
	ret
	.size	hrntx_index_move, .-hrntx_index_move
	.p2align 4
	.type	nxputslot, @function
nxputslot:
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
	je	.L162
	testq	%rdi, %rdi
	je	.L167
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L165:
	movzbl	(%rdi,%rax), %ecx
	movb	%cl, 8(%rdx,%rax)
	addq	$1, %rax
	cmpl	%esi, %eax
	jb	.L165
	ret
	.p2align 4,,10
	.p2align 3
.L167:
	leal	-1(%rsi), %eax
	movb	$0, 8(%rdx)
	andl	$1, %eax
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%esi, %eax
	jnb	.L176
	testl	%ecx, %ecx
	jne	.L177
	.p2align 5
	.p2align 4
	.p2align 3
.L164:
	movb	$0, 8(%rdx,%rax)
	movb	$0, 9(%rdx,%rax)
	addq	$2, %rax
	cmpl	%esi, %eax
	jb	.L164
.L162:
	ret
	.p2align 4,,10
	.p2align 3
.L177:
	movl	$2, %eax
	movb	$0, 9(%rdx)
	cmpl	%esi, %eax
	jb	.L164
	ret
.L176:
	ret
	.size	nxputslot, .-nxputslot
	.p2align 4
	.type	nxlayout, @function
nxlayout:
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
	ja	.L179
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
	je	.L216
	movl	12(%rsp), %r14d
	addl	%eax, %eax
	addq	%rdi, %r14
	leaq	2(%r14), %rdx
	leaq	4(%r14,%rbp,2), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.L183:
	movb	%al, (%rdx)
	addq	$2, %rdx
	movb	%ah, -1(%rdx)
	addl	%r9d, %eax
	cmpq	%rdx, %r10
	jne	.L183
	cmpq	%r11, %rbp
	jnb	.L184
.L182:
	leaq	1(%rbp), %r9
	movq	%r8, %rax
	addq	$1, %r11
	imulq	%r9, %rax
	cmpq	%r11, %rax
	jnb	.L186
	.p2align 4
	.p2align 4
	.p2align 3
.L185:
	movq	%rax, %r9
	imulq	%r8, %rax
	cmpq	%r11, %rax
	jb	.L185
	leaq	-1(%r9), %rbp
.L186:
	addq	%r11, %rbp
	xorl	%edx, %edx
	movq	%rbp, %rax
	divq	%r9
	movq	%rax, %rbp
	cmpq	$1, %rax
	jbe	.L179
	cmpq	%rax, %r8
	jb	.L179
	subq	%rax, %r11
	testq	%r14, %r14
	je	.L190
	leal	-1(%rax), %eax
	movw	%ax, (%r14)
.L190:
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
.L196:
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
	call	nxlayout
	movl	%eax, %r8d
	testl	%eax, %eax
	je	.L179
	addq	%r13, %r12
	leaq	1(%r15), %rax
	testq	%r14, %r14
	je	.L192
	cmpq	%rbp, %rax
	jnb	.L198
	movq	%r12, %rdx
	salq	$4, %rdx
	addq	%rbx, %rdx
	movq	8(%rdx), %rcx
	movl	(%rdx), %r9d
.L193:
	movq	%rax, 24(%rsp)
	movl	56(%rsp), %eax
	movq	%r15, %rsi
	movq	%r14, %rdi
	pushq	%rax
	pushq	%rcx
	movq	88(%rsp), %rcx
	movq	32(%rsp), %rdx
	call	nxputslot
	popq	%rax
	popq	%rdx
	movq	24(%rsp), %rax
.L192:
	cmpq	%rbp, %rax
	jnb	.L178
	addq	$1, %r12
	movq	%rax, %r15
	jmp	.L196
	.p2align 4,,10
	.p2align 3
.L179:
	movl	$0, 12(%rsp)
.L178:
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
.L198:
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	jmp	.L193
	.p2align 4,,10
	.p2align 3
.L216:
	xorl	%r14d, %r14d
	cmpq	%r11, %rbp
	jb	.L182
	jmp	.L178
	.p2align 4,,10
	.p2align 3
.L184:
	movw	%r11w, (%r14)
	xorl	%ebp, %ebp
	testq	%r11, %r11
	je	.L189
	movq	16(%rsp), %r12
	movq	%rcx, %r15
	.p2align 4
	.p2align 3
.L188:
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
	call	nxputslot
	popq	%rcx
	popq	%rsi
	cmpq	%rbp, %r11
	jne	.L188
	movq	%r15, %rcx
.L189:
	pushq	%r13
	xorl	%r8d, %r8d
	movq	%r14, %rdi
	xorl	%r9d, %r9d
	pushq	$0
	movq	32(%rsp), %rdx
	movq	%r11, %rsi
	call	nxputslot
	popq	%rdi
	popq	%r8
	jmp	.L178
	.size	nxlayout, .-nxlayout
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
	jne	.L223
	movl	%r10d, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.L225
.L223:
	movl	$1, %eax
.L217:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L225:
	movl	%esi, %edi
	movl	%r9d, %esi
	addl	%ecx, %r9d
	movl	$1, %eax
	addl	%r14d, %r9d
	leal	0(,%r10,8), %edx
	cmpl	%edx, %r9d
	jne	.L217
	movl	$1, %edx
	salq	%cl, %rdx
	subl	$1, %edx
	cmpl	%r11d, %edx
	jne	.L217
	movl	%eax, %edx
	movl	%esi, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebx
	jne	.L217
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%edi, %ebx
	setb	%dl
	orb	%dl, %al
	jne	.L223
	cmpl	%edi, %r12d
	jb	.L223
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%r10d
	cmpl	%r13d, %eax
	setb	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.L217
	.size	cxleaf_header, .-cxleaf_header
	.p2align 4
	.type	cxkey, @function
cxkey:
	pushq	%rbp
	movq	%rsi, %r10
	movl	%ecx, %r11d
	pushq	%rbx
	movl	%edx, %ebx
	movl	16(%rsi), %edx
	testl	%edx, %edx
	je	.L227
	movl	%ebx, %ecx
	xorl	%esi, %esi
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %ebp
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L228:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%rdi,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %rsi
	cmpl	%ebp, %eax
	jne	.L228
	movl	20(%r10), %eax
	movq	24(%rsp), %rcx
	movq	%rsi, %rdx
	andl	%esi, %eax
	movl	%eax, (%rcx)
	movl	4(%r10), %ecx
	shrq	%cl, %rdx
	andl	24(%r10), %edx
	testl	%ebx, %ebx
	jne	.L229
	testl	%edx, %edx
	je	.L229
.L231:
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L229:
	addl	8(%r10), %ecx
	shrq	%cl, %rsi
	andl	28(%r10), %esi
	leal	(%rdx,%rsi), %eax
	cmpl	%eax, %r11d
	jb	.L231
.L238:
	movl	%r11d, %ebp
	subl	%eax, %ebp
	movq	(%r9), %rax
	movl	%ebp, %ebx
	cmpq	%rbx, %rax
	jb	.L231
	movzwl	(%r10), %ecx
	movl	16(%r10), %r10d
	subq	%rbx, %rax
	imulq	%r10, %rcx
	addq	$24, %rcx
	cmpq	%rcx, %rax
	jb	.L231
	movq	%rax, (%r9)
	testl	%ebp, %ebp
	je	.L232
	movzbl	(%rdi,%rax), %ecx
	movl	%edx, %eax
	movb	%cl, (%r8,%rax)
	cmpl	$1, %ebp
	je	.L232
	movl	$1, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L234:
	leaq	(%rdi,%rax), %rcx
	addq	(%r9), %rcx
	movzbl	(%rcx), %r10d
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%r10b, (%r8,%rcx)
	cmpq	%rax, %rbx
	jne	.L234
.L232:
	movl	%r11d, %eax
	subl	%esi, %eax
	cmpl	%r11d, %eax
	jnb	.L237
	movl	%eax, %edx
	leal	-1(%rsi), %ecx
	leaq	(%r8,%rdx), %rax
	leaq	1(%r8,%rdx), %rdx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.L236
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.L237
	.p2align 4
	.p2align 4
	.p2align 3
.L236:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L236
.L237:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L227:
	movq	24(%rsp), %rax
	xorl	%esi, %esi
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.L238
	.size	cxkey, .-cxkey
	.p2align 4
	.type	cxjulian, @function
cxjulian:
	movl	%edi, %esi
	xorl	%eax, %eax
	testl	%edi, %edi
	je	.L260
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
	movabsq	$3074457345618258603, %rax
	subq	%r8, %rcx
	imulq	%rcx
	movl	$3518437209, %eax
	sarq	$63, %rcx
	imulq	%r10, %rax
	sarq	%rdx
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
	movabsq	$737869762948382065, %rax
	mulq	%rdx
	movabsq	$2951479051793528259, %rax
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
	movabsq	$7378697629483820647, %rax
	imulq	%rsi
	sarq	$63, %rsi
	sarq	%rdx
	subq	%rsi, %rdx
	leal	(%rcx,%rdx), %eax
.L260:
	ret
	.size	cxjulian, .-cxjulian
	.p2align 4
	.type	cxheader, @function
cxheader:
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
	jne	.L264
	cmpb	$1, 15(%rax)
	jne	.L264
	movl	%esi, %r9d
	xorl	$1, %r9d
	cmpw	502(%rax), %r9w
	jb	.L264
	movzwl	16(%rax), %edx
	testl	%ecx, %ecx
	jne	.L293
	cmpw	$1024, %dx
	jne	.L264
	cmpw	$512, 18(%rax)
	jne	.L264
.L292:
	orl	%ecx, %r9d
	movl	$20, %edx
	andl	$1, %r9d
.L272:
	cmpb	$0, (%rax,%rdx)
	je	.L269
.L294:
	cmpq	$23, %rdx
	ja	.L282
	testb	%r9b, %r9b
	jne	.L282
	addq	$1, %rdx
	cmpb	$0, (%rax,%rdx)
	jne	.L294
.L269:
	addq	$1, %rdx
	cmpq	$502, %rdx
	jne	.L272
	xorl	$1, %ecx
	testl	%esi, %ecx
	je	.L273
	cmpb	$82, 20(%rax)
	movl	$2, %r8d
	jne	.L264
	cmpb	$67, 21(%rax)
	jne	.L264
	cmpb	$72, 22(%rax)
	jne	.L264
	cmpb	$66, 23(%rax)
	jne	.L264
.L273:
	andl	$8, %edi
	jne	.L274
	cmpw	$1, 506(%rax)
	movl	$2, %r8d
	jne	.L264
.L274:
	movzwl	504(%rax), %esi
	movl	$2, %r8d
	cmpw	%si, 510(%rax)
	jne	.L264
	xorl	%r8d, %r8d
	cmpw	$0, 508(%rax)
	setne	%r8b
	addl	%r8d, %r8d
.L264:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L293:
	testw	%dx, %dx
	jne	.L264
	cmpw	$0, 18(%rax)
	je	.L292
	jmp	.L264
	.p2align 4,,10
	.p2align 3
.L282:
	movl	$2, %r8d
	movl	%r8d, %eax
	ret
	.size	cxheader, .-cxheader
	.p2align 4
	.type	hrcdx_seed_first, @function
hrcdx_seed_first:
	pushq	%rbp
	movq	%rsi, %r10
	movq	%rdx, %rsi
	pushq	%rbx
	movl	24(%rsp), %ebp
	movl	$1024, (%rdi)
	movl	$31457290, 12(%rdi)
	testl	%ebp, %ebp
	jne	.L296
	movq	.LC4(%rip), %rax
	movq	%rax, 16(%rdi)
.L296:
	movq	.LC7(%rip), %rax
	movq	%rdi, %rdx
	movzwl	.LC6(%rip), %ebx
	movl	$65537, 504(%rdi)
	subq	%rsi, %rdx
	movb	$6, 1049(%rdi)
	movq	%rax, 1024(%rdi)
	movl	$485, %eax
	leaq	1536(%rdx), %r11
	subl	%esi, %eax
	movw	%bx, 510(%rdi)
	movb	%al, 1036(%rdi)
	movabsq	$1157160121948700417, %rax
	movq	%rax, 1037(%rdi)
	movl	$10, %eax
	movl	$-1, 1032(%rdi)
	subl	%esi, %eax
	movl	$197636, 1045(%rdi)
	sall	$4, %eax
	movb	%al, 1050(%rdi)
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L301
	.p2align 5
	.p2align 4
	.p2align 3
.L300:
	movzbl	(%r10,%rax), %edx
	movb	%dl, (%r11,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L300
.L301:
	movl	$352, %eax
	movw	%r9w, 1548(%rdi)
	movl	$2560, 1536(%rdi)
	movw	%ax, 1550(%rdi)
	testl	%ebp, %ebp
	jne	.L299
	movl	$33555456, 1552(%rdi)
.L299:
	leal	1(%r8), %eax
	movw	%bx, 2042(%rdi)
	movw	%ax, 2040(%rdi)
	movw	%ax, 2046(%rdi)
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.L295
	.p2align 5
	.p2align 4
	.p2align 3
.L302:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, 2048(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.L302
.L295:
	popq	%rbx
	popq	%rbp
	ret
	.size	hrcdx_seed_first, .-hrcdx_seed_first
	.p2align 4
	.type	hrntx_reverse_view, @function
hrntx_reverse_view:
	pushq	%r12
	movq	%rdi, %r11
	pushq	%rbp
	pushq	%rbx
	movl	24(%rdi), %ebx
	movl	%ebx, %ecx
	shrl	%ecx
	je	.L344
	movq	16(%rdi), %r9
	movl	%ecx, %ecx
	leal	-1(%rbx), %edx
	movq	%r9, %rax
	leaq	(%r9,%rcx,8), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.L313:
	movl	%edx, %ecx
	movq	(%rax), %rdi
	addq	$8, %rax
	subl	$1, %edx
	leaq	(%r9,%rcx,8), %rcx
	movq	(%rcx), %r8
	movq	%r8, -8(%rax)
	movq	%rdi, (%rcx)
	cmpq	%r10, %rax
	jne	.L313
	testl	%esi, %esi
	jne	.L312
.L326:
	xorl	%edx, %edx
	leal	1(%rdx), %r10d
	cmpl	%ebx, %r10d
	jnb	.L312
	.p2align 4
	.p2align 3
.L346:
	movq	16(%r11), %rdi
	movzwl	28(%r11), %ecx
	movl	%edx, %eax
	movq	(%r11), %r8
	movl	4(%rdi,%rax,8), %esi
	leaq	(%rdi,%rax,8), %rbp
	testq	%rcx, %rcx
	je	.L319
	leaq	(%r8,%rsi), %r12
	movl	12(%rbp), %r9d
	addq	%rcx, %r8
	addq	%rsi, %r8
.L317:
	movq	%r12, %rax
	jmp	.L322
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L320:
	addq	$1, %rax
	cmpq	%rax, %r8
	je	.L345
.L322:
	movq	%rax, %rcx
	subq	%rsi, %rcx
	movzbl	(%rcx,%r9), %ecx
	cmpb	%cl, (%rax)
	je	.L320
	movl	%r10d, %r9d
	subl	%edx, %r9d
	shrl	%r9d
	je	.L325
.L318:
	addl	%edx, %r9d
	movl	%edx, %eax
	leal	-1(%r10,%rdx), %ebp
	.p2align 6
	.p2align 4
	.p2align 3
.L324:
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
	jne	.L324
.L325:
	cmpl	%ebx, %r10d
	jnb	.L312
	movl	%r10d, %edx
	leal	1(%rdx), %r10d
	cmpl	%ebx, %r10d
	jb	.L346
.L312:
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
.L319:
	addl	$1, %r10d
	cmpl	%ebx, %r10d
	jb	.L319
.L316:
	movl	%r10d, %r9d
	subl	%edx, %r9d
	shrl	%r9d
	jne	.L318
	jmp	.L312
	.p2align 4,,10
	.p2align 3
.L345:
	addl	$1, %r10d
	addq	$8, %rbp
	cmpl	%ebx, %r10d
	jnb	.L316
	movl	12(%rbp), %r9d
	jmp	.L317
.L344:
	testl	%esi, %esi
	jne	.L312
	testl	%ebx, %ebx
	je	.L312
	jmp	.L326
	.size	hrntx_reverse_view, .-hrntx_reverse_view
	.p2align 4
	.type	hrntx_file_flush, @function
hrntx_file_flush:
	movl	1912(%rdi), %eax
	testl	%eax, %eax
	je	.L368
	cmpq	$0, 1880(%rdi)
	movq	%rdi, %r9
	je	.L368
	cmpq	$0, 1896(%rdi)
	je	.L368
	pushq	%rbx
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524290, %edx
	.p2align 4
	.p2align 3
.L349:
	movq	%rbx, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L349
	testq	%rax, %rax
	js	.L351
	movq	1896(%r9), %rdx
	xorl	%r10d, %r10d
	xorl	%esi, %esi
	movq	%r8, %rdi
	movl	$77, %eax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L352
	movq	1896(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.L354
	.p2align 4
	.p2align 3
.L353:
	movq	1880(%r9), %rsi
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
	je	.L356
	testq	%rax, %rax
	jle	.L372
	addq	%rax, %r10
.L356:
	movq	1896(%r9), %rdx
	cmpq	%rdx, %r10
	jb	.L353
.L354:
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
	js	.L351
	movl	$0, 1912(%r9)
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L368:
	xorl	%eax, %eax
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
.L351:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L352:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L351
	.size	hrntx_file_flush, .-hrntx_file_flush
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC12:
	.string	"DBFNTX"
.LC13:
	.string	"DBFCDX"
	.text
	.p2align 4
	.type	hrdbf_driver_mode, @function
hrdbf_driver_mode:
	movl	$2, %ecx
	testq	%rsi, %rsi
	je	.L373
	testq	%rdi, %rdi
	je	.L378
	cmpq	$6, %rsi
	jne	.L378
	movl	$1, %ecx
	movl	$1, %esi
	xorl	%edx, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.L376:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	xorl	%r8d, %r8d
	cmpb	%al, .LC12(%rdx)
	sete	%r8b
	andl	%r8d, %esi
	cmpb	%al, .LC13(%rdx)
	sete	%al
	addq	$1, %rdx
	movzbl	%al, %eax
	andl	%eax, %ecx
	cmpq	$6, %rdx
	jne	.L376
	testl	%esi, %esi
	jne	.L379
	testl	%ecx, %ecx
	je	.L378
.L373:
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L379:
	xorl	%ecx, %ecx
	movl	%ecx, %eax
	ret
.L378:
	movl	$-1, %ecx
	jmp	.L373
	.size	hrdbf_driver_mode, .-hrdbf_driver_mode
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
	.p2align 4
	.p2align 3
.L383:
	movq	%r9, %rax
	movq	%rbx, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L383
	xorl	%edx, %edx
	testq	%rax, %rax
	js	.L382
	xorl	%r9d, %r9d
	testq	%r10, %r10
	je	.L385
	movl	$1, %r12d
	.p2align 4
	.p2align 3
.L387:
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
	je	.L386
	testq	%rax, %rax
	jle	.L385
	addq	%rax, %r9
.L386:
	cmpq	%r10, %r9
	jb	.L387
.L385:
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
	jne	.L392
	movl	$1, %edx
	testq	%rax, %rax
	jns	.L382
.L392:
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cqto
.L382:
	popq	%rbx
	movl	%edx, %eax
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_app_create_new, .-hrdbf_app_create_new
	.p2align 4
	.type	hrdbf_app_find_bag, @function
hrdbf_app_find_bag:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %r8
	movl	hrdbf_wa_tab+119220(%r8), %r9d
	testl	%r9d, %r9d
	je	.L411
	addq	$hrdbf_wa_tab+123576, %r8
	xorl	%eax, %eax
	.p2align 4
	.p2align 3
.L410:
	movzbl	(%r8), %ecx
	xorl	%edx, %edx
	testb	%cl, %cl
	jne	.L405
	jmp	.L416
	.p2align 4,,10
	.p2align 3
.L417:
	cmpb	%cl, %sil
	jne	.L408
	addq	$1, %rdx
	movzbl	(%r8,%rdx), %ecx
	testb	%cl, %cl
	je	.L407
.L405:
	movzbl	(%rdi,%rdx), %esi
	testb	%sil, %sil
	jne	.L417
.L408:
	addl	$1, %eax
	addq	$4096, %r8
	cmpl	%r9d, %eax
	jne	.L410
.L411:
	movl	$-1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L407:
	addq	%rdi, %rdx
.L406:
	cmpb	$0, (%rdx)
	jne	.L408
	ret
.L416:
	movq	%rdi, %rdx
	jmp	.L406
	.size	hrdbf_app_find_bag, .-hrdbf_app_find_bag
	.p2align 4
	.type	hrdbf_app_clear_view, @function
hrdbf_app_clear_view:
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
.L422:
	movl	$0, 156640(%rdi)
	movl	156672(%rdi), %esi
	movl	$0, 156672(%rdi)
	movb	$0, 156672(%rcx,%r8)
	testl	%esi, %esi
	je	.L419
	leaq	-32(%rcx), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L421:
	movl	156672(%rax), %edx
	cmpl	%edx, %esi
	jnb	.L420
	subl	$1, %edx
	movl	%edx, 156672(%rax)
.L420:
	addq	$4, %rax
	cmpq	%rcx, %rax
	jne	.L421
.L419:
	addq	$160912, %rcx
	addq	$160912, %rdi
	cmpq	$hrdbf_wa_tab+1287328, %rcx
	jne	.L422
	ret
	.size	hrdbf_app_clear_view, .-hrdbf_app_clear_view
	.p2align 4
	.type	hrdbf_app_order_sync, @function
hrdbf_app_order_sync:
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
	jnb	.L429
	movq	34240(%rdi), %rcx
	movl	(%rcx,%rsi,8), %ecx
.L430:
	imulq	$160912, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rdx, %rsi
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L429:
	movl	16(%rcx), %ecx
	addq	$1, %rcx
	jmp	.L430
	.size	hrdbf_app_order_sync, .-hrdbf_app_order_sync
	.p2align 4
	.type	hrdbf_app_scope_match, @function
hrdbf_app_scope_match:
	pushq	%rbx
	movq	%rdi, %r8
	movl	16(%rsi), %edi
	movq	%rsi, %rax
	testl	%edi, %edi
	je	.L432
	movl	24(%r8), %esi
	xorl	%ecx, %ecx
	cmpq	%rsi, %rdx
	jnb	.L431
	movq	16(%r8), %r11
	movl	20(%rax), %r9d
	movq	(%r8), %rbx
	movl	4(%r11,%rdx,8), %esi
	testq	%r9, %r9
	je	.L436
	xorl	%ecx, %ecx
	leaq	(%rbx,%rsi), %r10
	jmp	.L438
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L459:
	addq	$1, %rcx
	cmpq	%r9, %rcx
	je	.L436
.L438:
	movzbl	(%r10,%rcx), %edi
	movzbl	28(%rax,%rcx), %esi
	cmpb	%dil, %sil
	je	.L459
	movl	204(%r8), %ecx
	cmpb	%sil, %dil
	jb	.L439
	testl	%ecx, %ecx
	je	.L436
	xorl	%ecx, %ecx
.L431:
	movl	%ecx, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L432:
	movl	560(%rsi), %esi
	movl	$1, %ecx
	testl	%esi, %esi
	je	.L431
	movl	24(%r8), %esi
	xorl	%ecx, %ecx
	cmpq	%rsi, %rdx
	jnb	.L431
	movq	(%r8), %rbx
	movq	16(%r8), %r11
.L435:
	movl	564(%rax), %ecx
	movl	4(%r11,%rdx,8), %esi
	testq	%rcx, %rcx
	je	.L448
	xorl	%edx, %edx
	addq	%rbx, %rsi
	jmp	.L442
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L440:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	je	.L448
.L442:
	movzbl	572(%rax,%rdx), %ebx
	cmpb	%bl, (%rsi,%rdx)
	je	.L440
	movl	204(%r8), %eax
	jnb	.L441
	xorl	%ecx, %ecx
	testl	%eax, %eax
	sete	%cl
	jmp	.L431
	.p2align 4,,10
	.p2align 3
.L439:
	testl	%ecx, %ecx
	je	.L431
	.p2align 4
	.p2align 3
.L436:
	movl	560(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L435
.L448:
	movl	$1, %ecx
	popq	%rbx
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L441:
	xorl	%ecx, %ecx
	testl	%eax, %eax
	setne	%cl
	jmp	.L431
	.size	hrdbf_app_scope_match, .-hrdbf_app_scope_match
	.p2align 4
	.type	hrdbf_app_pad_ll, @function
hrdbf_app_pad_ll:
	pushq	%rbp
	movq	%rdx, %r8
	movl	%esi, %ebp
	movq	%rdi, %rsi
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$40, %rsp
	testq	%rdi, %rdi
	js	.L482
	je	.L483
.L462:
	xorl	%ecx, %ecx
	leaq	-1(%rsp), %r11
	movabsq	$-3689348814741910323, %r10
	.p2align 6
	.p2align 4
	.p2align 3
.L465:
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
	ja	.L465
	testq	%rbx, %rbx
	jns	.L471
	movb	$45, (%r8)
	addq	$2, %r9
	movl	$1, %eax
.L466:
	cmpq	%rbp, %r9
	jnb	.L463
	subq	%r9, %rbp
.L464:
	leaq	(%r8,%rax), %rdx
	leaq	0(%rbp,%rdx), %rsi
	testb	$1, %bpl
	je	.L468
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rsi, %rdx
	je	.L480
	.p2align 4
	.p2align 4
	.p2align 3
.L468:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rsi, %rdx
	jne	.L468
.L480:
	addq	%rbp, %rax
.L463:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rdx
	addq	%rax, %r8
	.p2align 5
	.p2align 4
	.p2align 3
.L469:
	movzbl	(%rdx), %esi
	addq	$1, %r8
	movb	%sil, -1(%r8)
	movq	%rdx, %rsi
	subq	$1, %rdx
	cmpq	%rsi, %rdi
	jne	.L469
	addq	$40, %rsp
	addq	%rcx, %rax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L483:
	movb	$48, (%rsp)
	cmpl	$1, %ebp
	jbe	.L470
	subq	$1, %rbp
	movl	$1, %ecx
	xorl	%eax, %eax
	jmp	.L464
	.p2align 4,,10
	.p2align 3
.L471:
	movq	%rcx, %r9
	xorl	%eax, %eax
	jmp	.L466
	.p2align 4,,10
	.p2align 3
.L482:
	negq	%rsi
	jmp	.L462
	.p2align 4,,10
	.p2align 3
.L470:
	xorl	%eax, %eax
	movl	$1, %ecx
	jmp	.L463
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_relation_shape, @function
hrdbf_app_relation_shape:
	movzwl	36(%rdi), %ecx
	movq	%rdi, %rax
	xorl	%edi, %edi
	cmpl	%esi, %ecx
	jb	.L484
	movl	119236(%rdx), %ecx
	subl	$1, %esi
	testl	%ecx, %ecx
	je	.L486
	movl	119216(%rdx), %r8d
	movq	%r8, %rcx
	salq	$4, %rcx
	subq	%r8, %rcx
	salq	$7, %rcx
	addq	%rdx, %rcx
	cmpq	$0, 34224(%rcx)
	je	.L486
	movzwl	34254(%rcx), %r8d
	cmpw	36(%rdx), %r8w
	jnb	.L484
	salq	$4, %rsi
	addq	%rsi, %rax
	movzbl	75(%rax), %esi
	cmpb	$67, %sil
	je	.L499
	cmpb	$78, %sil
	jne	.L484
	cmpb	$16, 76(%rax)
	ja	.L484
	salq	$4, %r8
	addq	%r8, %rdx
	cmpb	$78, 75(%rdx)
	jne	.L484
	movzbl	77(%rax), %eax
	cmpb	%al, 77(%rdx)
	jne	.L484
	movl	34352(%rcx), %eax
	cmpl	$2, %eax
	sete	%dil
	cmpl	$7, %eax
	sete	%al
	orl	%eax, %edi
	movzbl	%dil, %edi
.L484:
	movl	%edi, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L486:
	salq	$4, %rsi
	xorl	%edi, %edi
	addq	%rax, %rsi
	cmpb	$78, 75(%rsi)
	jne	.L484
	cmpb	$0, 77(%rsi)
	jne	.L484
	xorl	%edi, %edi
	cmpb	$16, 76(%rsi)
	setbe	%dil
	jmp	.L484
	.p2align 4,,10
	.p2align 3
.L499:
	salq	$4, %r8
	cmpb	$67, 75(%r8,%rdx)
	jne	.L484
	movzbl	76(%rax), %eax
	cmpw	%ax, 34252(%rcx)
	jne	.L484
	movl	34352(%rcx), %eax
	xorl	%edi, %edi
	testl	%eax, %eax
	sete	%dil
	jmp	.L484
	.size	hrdbf_app_relation_shape, .-hrdbf_app_relation_shape
	.p2align 4
	.type	hrdbf_app_relation_reaches, @function
hrdbf_app_relation_reaches:
	movl	$1, %eax
	cmpl	%esi, %edi
	je	.L508
	pushq	%r13
	xorl	%eax, %eax
	pushq	%r12
	movl	%edx, %r12d
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	btl	%edi, %edx
	jc	.L500
	btsl	%edi, %r12d
	movl	%edi, %edi
	movl	%esi, %r13d
	xorl	%ebx, %ebx
	imulq	$160912, %rdi, %rbp
	jmp	.L503
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L502:
	addq	$1, %rbx
	cmpq	$8, %rbx
	je	.L511
.L503:
	movl	hrdbf_wa_tab+156640(%rbp,%rbx,4), %eax
	testl	%eax, %eax
	je	.L502
	movl	%r12d, %edx
	movl	%r13d, %esi
	movl	%ebx, %edi
	call	hrdbf_app_relation_reaches
	testl	%eax, %eax
	je	.L502
.L500:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L511:
	addq	$8, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L508:
	ret
	.size	hrdbf_app_relation_reaches, .-hrdbf_app_relation_reaches
	.p2align 4
	.type	hrdbf_app_fieldmeta, @function
hrdbf_app_fieldmeta:
	movl	hrdbf_wa_cur(%rip), %ecx
	cmpl	$1, %esi
	movl	$0, %eax
	movl	$hrdbf_metadata_empty.0, %edx
	cmova	%rax, %rdx
	imulq	$160912, %rcx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L524
	testq	%rdi, %rdi
	je	.L524
	movzwl	hrdbf_wa_tab+36(%rax), %r8d
	xorl	%eax, %eax
	cmpq	%rdi, %r8
	jb	.L514
	subq	$1, %rdi
	cmpl	$2, %esi
	je	.L515
	ja	.L516
	testl	%esi, %esi
	je	.L530
	imulq	$10057, %rcx, %rcx
	movl	$1, %eax
	addq	%rdi, %rcx
	salq	$4, %rcx
	leaq	hrdbf_wa_tab+75(%rcx), %rdx
	jmp	.L514
	.p2align 4,,10
	.p2align 3
.L524:
	xorl	%eax, %eax
.L514:
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L516:
	cmpl	$3, %esi
	jne	.L514
	imulq	$10057, %rcx, %rcx
	leaq	4(%rdi,%rcx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+13(%rdx), %edx
	jmp	.L514
	.p2align 4,,10
	.p2align 3
.L515:
	imulq	$10057, %rcx, %rcx
	leaq	4(%rdi,%rcx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
	jmp	.L514
	.p2align 4,,10
	.p2align 3
.L530:
	imulq	$10057, %rcx, %rcx
	leaq	4(%rdi,%rcx), %rdx
	addq	%rcx, %rdi
	salq	$4, %rdx
	salq	$4, %rdi
	addq	$hrdbf_wa_tab, %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L521:
	cmpb	$0, hrdbf_wa_tab+64(%rdi,%rax)
	je	.L514
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L521
	jmp	.L514
	.size	hrdbf_app_fieldmeta, .-hrdbf_app_fieldmeta
	.p2align 4
	.type	hrdbf_transfer_memo_profile, @function
hrdbf_transfer_memo_profile:
	xorl	%esi, %esi
	cmpb	$0, 40(%rdi)
	je	.L601
	movq	%rdi, %rax
	movq	32960(%rdi), %rdi
	testq	%rdi, %rdi
	je	.L601
	movq	48(%rax), %rdx
	testq	%rdx, %rdx
	je	.L601
	cmpq	32976(%rax), %rdx
	je	.L607
.L601:
	movl	%esi, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L607:
	movq	32984(%rax), %rcx
	cmpq	$511, %rcx
	jbe	.L601
	cmpb	$0, 14(%rdi)
	jne	.L601
	cmpb	$0, 15(%rdi)
	jne	.L601
	cmpb	$1, 28(%rdi)
	ja	.L601
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movzbl	(%rdi), %r8d
	cmpb	$-125, %r8b
	je	.L608
	cmpb	$-11, %r8b
	jne	.L531
	movl	(%rdx), %esi
	bswap	%esi
	movl	%esi, %r10d
	movzwl	6(%rdx), %esi
	rolw	$8, %si
	movzwl	%si, %r14d
	testq	%r14, %r14
	sete	%sil
.L534:
	testq	%r10, %r10
	je	.L575
	testb	%sil, %sil
	jne	.L575
	movq	%r10, %rsi
	imulq	%r14, %rsi
	cmpq	%rcx, %rsi
	jb	.L575
	cmpq	$1073741824, %rsi
	ja	.L575
	movzwl	36(%rax), %ebp
	testl	%ebp, %ebp
	je	.L575
	cmpb	$-125, %r8b
	movl	$10, %ebx
	movl	$4, %r9d
	movzwl	%bp, %r11d
	cmovne	%r9d, %ebx
	movl	$261, %r13d
	salq	$4, %r11
	xorl	%esi, %esi
	xorl	%r12d, %r12d
	jmp	.L537
	.p2align 4,,10
	.p2align 3
.L535:
	cmpb	$67, %r9b
	je	.L536
	cmpb	$78, %r9b
	je	.L536
	subl	$68, %r9d
	cmpb	$8, %r9b
	ja	.L575
	btq	%r9, %r13
	jnc	.L575
.L536:
	addq	$16, %rsi
	cmpq	%r11, %rsi
	je	.L609
.L537:
	cmpb	$0, 50(%rdi,%rsi,2)
	jne	.L575
	movzbl	75(%rax,%rsi), %r9d
	cmpb	$77, %r9b
	jne	.L535
	movzbl	76(%rax,%rsi), %r9d
	cmpl	%ebx, %r9d
	jne	.L575
	movl	$1, %r12d
	jmp	.L536
.L615:
	movl	$9, %edi
	leaq	1(%r10,%rsi), %r15
	movb	%dl, 23(%rsp)
	leaq	(%r10,%rsi), %rcx
	subl	%esi, %edi
	addq	%rdi, %r15
	xorl	%edi, %edi
	jmp	.L546
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L611:
	leaq	(%rdi,%rdi,4), %rsi
	addq	$1, %rcx
	leaq	-48(%rdx,%rsi,2), %rdi
	cmpq	%rcx, %r15
	je	.L610
.L546:
	movzbl	(%rcx), %edx
	leal	-48(%rdx), %esi
	cmpb	$9, %sil
	jbe	.L611
	.p2align 4
	.p2align 3
.L575:
	xorl	%esi, %esi
.L531:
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
.L608:
	movl	(%rdx), %r10d
	movl	$512, %r14d
	jmp	.L534
.L609:
	xorl	%esi, %esi
	testl	%r12d, %r12d
	je	.L531
	leal	-1(%rbp), %esi
	leaq	75(%rax), %rbx
	salq	$4, %rsi
	leaq	91(%rax,%rsi), %r15
	movl	%r8d, %esi
	movq	%r10, %r8
	jmp	.L554
.L538:
	addq	$16, %rbx
	cmpq	%r15, %rbx
	je	.L612
.L554:
	cmpb	$77, (%rbx)
	jne	.L538
	movl	16(%rax), %r12d
	testl	%r12d, %r12d
	je	.L538
	movzwl	32(%rax), %r10d
	movzwl	3(%rbx), %edi
	xorl	%ebp, %ebp
	movq	%r15, %r11
	movzwl	34(%rax), %r13d
	movzbl	1(%rbx), %r9d
	addq	%rdi, %r10
	addq	(%rax), %r10
.L553:
	cmpb	$4, %r9b
	jne	.L613
.L539:
	movl	(%r10), %edi
	testq	%rdi, %rdi
	je	.L614
.L543:
	cmpq	%r8, %rdi
	jnb	.L575
	imulq	%r14, %rdi
	cmpq	%rcx, %rdi
	jnb	.L575
	cmpq	$511, %rdi
	jbe	.L575
	cmpb	$-125, %sil
	je	.L549
.L550:
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%r12d, %ebp
	jne	.L553
.L604:
	movq	%r11, %r15
	jmp	.L538
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L552:
	addq	$1, %rdi
	cmpq	%rcx, %rdi
	jnb	.L551
.L549:
	cmpb	$26, (%rdx,%rdi)
	jne	.L552
.L551:
	cmpq	%rdi, %rcx
	jne	.L550
	xorl	%esi, %esi
	jmp	.L531
	.p2align 4,,10
	.p2align 3
.L613:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	movl	%esi, %edx
.L540:
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L541:
	cmpb	$32, (%r10,%rsi)
	jne	.L615
	addq	$1, %rsi
	cmpq	$10, %rsi
	jne	.L541
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%ebp, %r12d
	jne	.L540
.L605:
	movl	%edx, %esi
	movq	8(%rsp), %rcx
	movq	(%rsp), %rdx
	movq	%r11, %r15
	jmp	.L538
	.p2align 4,,10
	.p2align 3
.L610:
	movzbl	23(%rsp), %edx
	testq	%rdi, %rdi
	je	.L616
	movl	%edx, %esi
	movq	8(%rsp), %rcx
	movq	(%rsp), %rdx
	jmp	.L543
.L614:
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%r12d, %ebp
	jne	.L539
	jmp	.L604
.L616:
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%r12d, %ebp
	jne	.L540
	jmp	.L605
.L612:
	movl	$1, %esi
	jmp	.L531
	.size	hrdbf_transfer_memo_profile, .-hrdbf_transfer_memo_profile
	.p2align 4
	.type	hrdbf_transfer_plain_profile, @function
hrdbf_transfer_plain_profile:
	xorl	%edx, %edx
	cmpb	$0, 40(%rdi)
	je	.L617
	movq	32960(%rdi), %rax
	testq	%rax, %rax
	je	.L617
	cmpb	$3, (%rax)
	je	.L632
.L617:
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L632:
	cmpb	$0, 14(%rax)
	jne	.L617
	cmpb	$0, 15(%rax)
	jne	.L617
	movzbl	28(%rax), %ecx
	notl	%esi
	testl	%ecx, %esi
	jne	.L617
	cmpq	$0, 48(%rdi)
	jne	.L617
	movzwl	36(%rdi), %esi
	testw	%si, %si
	je	.L627
	salq	$4, %rsi
	xorl	%edx, %edx
	movq	$-2572, %r8
	jmp	.L619
	.p2align 4,,10
	.p2align 3
.L633:
	btq	%rcx, %r8
	jc	.L630
	cmpb	$0, 50(%rax,%rdx,2)
	jne	.L630
	addq	$16, %rdx
	cmpq	%rdx, %rsi
	je	.L627
.L619:
	movzbl	75(%rdi,%rdx), %ecx
	subl	$67, %ecx
	cmpb	$11, %cl
	jbe	.L633
.L630:
	xorl	%edx, %edx
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L627:
	movl	$1, %edx
	jmp	.L617
	.size	hrdbf_transfer_plain_profile, .-hrdbf_transfer_plain_profile
	.p2align 4
	.type	hrdbf_transfer_project, @function
hrdbf_transfer_project:
	movl	$0, 512(%rdx)
	testq	%rdi, %rdi
	je	.L679
	movq	8(%rdi), %rcx
	testq	%rcx, %rcx
	je	.L679
	movq	(%rdi), %r11
	testq	%r11, %r11
	je	.L681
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
	jbe	.L638
	jmp	.L642
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L641:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L640
.L638:
	cmpb	$44, (%r11,%rax)
	jne	.L641
	cmpq	%rax, %rsi
	je	.L642
.L640:
	movq	%rax, %r14
	subq	%rsi, %r14
	cmpq	$11, %r14
	ja	.L642
	movl	512(%rbp), %edx
	cmpl	$255, %edx
	ja	.L642
	movzwl	36(%r12), %ebx
	testl	%ebx, %ebx
	je	.L642
	leaq	(%r11,%rsi), %r13
	leaq	64(%r12), %r9
	xorl	%r10d, %r10d
	movq	%rcx, %rsi
	.p2align 4
	.p2align 3
.L652:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L643:
	cmpb	$0, (%r9,%rcx)
	je	.L644
	addq	$1, %rcx
	cmpq	$11, %rcx
	jne	.L643
.L644:
	cmpq	%rcx, %r14
	je	.L684
.L646:
	addl	$1, %r10d
	addq	$16, %r9
	cmpl	%ebx, %r10d
	jne	.L652
.L642:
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
.L684:
	movq	%rsi, (%rsp)
	xorl	%r8d, %r8d
	movq	%r14, 8(%rsp)
	jmp	.L650
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L686:
	addq	$1, %r8
	cmpq	%r8, %rcx
	je	.L685
.L650:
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
	je	.L686
	movq	(%rsp), %rsi
	movq	8(%rsp), %r14
	cmpq	%r8, %rcx
	jne	.L646
	movq	%rsi, %rcx
	jmp	.L651
	.p2align 4,,10
	.p2align 3
.L685:
	movq	(%rsp), %rcx
.L651:
	cmpl	%r10d, %ebx
	je	.L642
	xorl	%ebx, %ebx
	testl	%edx, %edx
	je	.L653
	movl	%edx, %ebx
	leal	1(%r10), %r8d
	movq	%rbp, %rsi
	leaq	0(%rbp,%rbx,2), %r9
	jmp	.L654
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L687:
	addq	$2, %rsi
	cmpq	%rsi, %r9
	je	.L653
.L654:
	movzwl	(%rsi), %edi
	cmpl	%r8d, %edi
	jne	.L687
	jmp	.L642
.L653:
	addl	$1, %edx
	addl	$1, %r10d
	movl	%edx, 512(%rbp)
	movw	%r10w, 0(%rbp,%rbx,2)
	cmpq	%rax, %rcx
	je	.L637
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L642
	cmpq	%rcx, %rax
	jnb	.L637
	movq	%rax, %rsi
	jmp	.L638
.L637:
	addq	$16, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L681:
	xorl	%eax, %eax
	ret
.L679:
	movl	$1, %eax
	ret
	.size	hrdbf_transfer_project, .-hrdbf_transfer_project
	.p2align 4
	.type	hrdbf_transfer_options_ok, @function
hrdbf_transfer_options_ok:
	movl	$1, %eax
	testq	%rdi, %rdi
	je	.L688
	xorl	%eax, %eax
	cmpq	$1, 48(%rdi)
	jbe	.L698
.L688:
	ret
	.p2align 4,,10
	.p2align 3
.L698:
	movq	32(%rdi), %rdx
	cmpq	$3, %rdx
	ja	.L688
	movq	40(%rdi), %rcx
	testq	%rcx, %rcx
	js	.L688
	cmpq	$2, %rdx
	je	.L699
	testq	%rcx, %rcx
	sete	%al
	cmpq	$1, %rdx
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L699:
	testq	%rcx, %rcx
	je	.L688
	xorl	%eax, %eax
	cmpq	$0, 24(%rdi)
	sete	%al
	ret
	.size	hrdbf_transfer_options_ok, .-hrdbf_transfer_options_ok
	.section	.rodata.str1.1
.LC14:
	.string	".csv"
.LC15:
	.string	".txt"
.LC16:
	.string	".sdf"
	.text
	.p2align 4
	.type	hrdbf_text_path, @function
hrdbf_text_path:
	leaq	-1(%rsi), %rax
	movl	%edx, %r10d
	movq	%rcx, %r9
	xorl	%edx, %edx
	movq	%rsi, %rcx
	cmpq	$4094, %rax
	jbe	.L701
	jmp	.L703
	.p2align 4,,10
	.p2align 3
.L732:
	cmpb	$46, %al
	leaq	1(%rdx), %rax
	cmove	%rdx, %rcx
	cmpq	%rax, %rsi
	je	.L731
.L723:
	movq	%rax, %rdx
.L701:
	movzbl	(%rdi,%rdx), %eax
	testb	%al, %al
	je	.L703
	movb	%al, (%r9,%rdx)
	cmpb	$47, %al
	je	.L722
	cmpb	$92, %al
	jne	.L732
.L722:
	leaq	1(%rdx), %rax
	movq	%rsi, %rcx
	cmpq	%rax, %rsi
	jne	.L723
.L731:
	movzbl	-1(%rdi,%rax), %esi
	cmpb	$47, %sil
	je	.L703
	cmpb	$92, %sil
	je	.L703
	cmpq	%rax, %rcx
	je	.L733
	movq	%rax, %rdx
	subq	%rcx, %rdx
	cmpq	$4, %rdx
	jne	.L703
	movzbl	1(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	testl	%r8d, %r8d
	jne	.L734
	cmpb	$25, %sil
	ja	.L713
	cmpb	$99, %dl
	je	.L720
.L710:
	subl	$32, %edx
.L718:
	cmpb	$84, %dl
	jne	.L703
	movzbl	2(%rdi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %edx
	cmpb	$88, %dl
	jne	.L703
	movzbl	3(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	cmpb	$84, %dl
	jne	.L703
.L730:
	movq	%rax, %rdx
	jmp	.L707
.L734:
	cmpb	$25, %sil
	ja	.L709
	cmpb	$115, %dl
	jne	.L710
.L719:
	movzbl	2(%rdi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %edx
	cmpb	$68, %dl
	jne	.L703
	movzbl	3(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	cmpb	$70, %dl
	je	.L730
.L703:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L733:
	movl	$.LC15, %ecx
	testl	%r10d, %r10d
	je	.L735
.L706:
	addq	$5, %rdx
	cmpq	$4095, %rdx
	ja	.L703
	movl	(%rcx), %ecx
	movl	%ecx, (%r9,%rax)
.L707:
	movb	$0, (%r9,%rdx)
	movl	$1, %eax
	ret
.L735:
	testl	%r8d, %r8d
	movl	$.LC14, %ecx
	movl	$.LC16, %esi
	cmovne	%rsi, %rcx
	jmp	.L706
.L713:
	cmpb	$67, %dl
	jne	.L718
.L720:
	movzbl	2(%rdi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %edx
	cmpb	$83, %dl
	jne	.L703
	movzbl	3(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	cmpb	$86, %dl
	jne	.L703
	jmp	.L730
	.p2align 4,,10
	.p2align 3
.L709:
	cmpb	$83, %dl
	jne	.L718
	jmp	.L719
	.size	hrdbf_text_path, .-hrdbf_text_path
	.p2align 4
	.type	hrdbf_file_write_memo_locked.part.0, @function
hrdbf_file_write_memo_locked.part.0:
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
	je	.L739
	movq	32984(%rbx), %rax
	cmpq	$7, %rax
	jbe	.L739
	movq	%rdx, %rbp
	movq	(%rbx), %rdx
	movq	%rsi, %r12
	movq	%rcx, %r13
	cmpb	$-11, (%rdx)
	je	.L826
	movl	(%rdi), %esi
	leal	-1(%rsi), %edx
	movl	%esi, 8(%rsp)
	cmpl	$2097151, %edx
	ja	.L739
	salq	$9, %rsi
	movq	%rsi, 16(%rsp)
	cmpq	%rax, %rsi
	jb	.L739
	movl	$4, %eax
	cmpq	$1073741822, %rsi
	ja	.L736
	movl	$1073741822, %edx
	subq	%rsi, %rdx
	cmpq	%rbp, %rdx
	jb	.L736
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L742
	testq	%r15, %r15
	je	.L742
	movq	32984(%rbx), %rdx
	testq	%rdx, %rdx
	je	.L753
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L754:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r15,%rax)
	movq	32984(%rbx), %rdx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L754
.L753:
	movq	16(%rsp), %r10
	leaq	(%r15,%rdx), %rax
	leaq	(%r15,%r10), %rsi
	cmpq	%r10, %rdx
	jnb	.L759
	movq	%rsi, %rdx
	subq	%rax, %rdx
	andl	$1, %edx
	je	.L758
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	je	.L759
	.p2align 4
	.p2align 4
	.p2align 3
.L758:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rax, %rsi
	jne	.L758
.L759:
	leaq	0(%rbp,%r10), %rcx
	movq	%rsi, %rax
	subq	%rsi, %r12
	addq	%r15, %rcx
	testq	%rbp, %rbp
	je	.L757
	.p2align 5
	.p2align 4
	.p2align 3
.L761:
	movzbl	(%r12,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rax, %rcx
	jne	.L761
.L757:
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
.L760:
	movq	34048(%rbx), %rdi
	movq	%r8, %rax
	movq	%r14, %rdx
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L760
	testq	%rax, %rax
	jle	.L775
	cmpq	%rax, %r14
	jb	.L775
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %r14
	jne	.L760
	movq	%r15, %rsi
	movl	$4, %edx
	movl	$18, %r8d
	.p2align 4
	.p2align 3
.L769:
	movq	34048(%rbx), %rdi
	movq	%r14, %r10
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L769
	testq	%rax, %rax
	jle	.L775
	cmpq	%rax, %rdx
	jb	.L775
	addq	%rax, %rsi
	addq	%rax, %r14
	subq	%rax, %rdx
	jne	.L769
	movq	34048(%rbx), %rdi
	movq	24(%rsp), %rsi
	movl	$77, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L827
	movl	$11, %r8d
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	24(%rsp), %rsi
	testq	%rax, %rax
	js	.L828
	movq	%r15, 32976(%rbx)
	movl	8(%rsp), %eax
	movq	%rsi, 32984(%rbx)
	movq	%r15, 48(%rbx)
	movq	%rsi, 56(%rbx)
.L751:
	movl	%eax, 0(%r13)
	xorl	%eax, %eax
	jmp	.L736
	.p2align 4,,10
	.p2align 3
.L739:
	movl	$1, %eax
.L736:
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
.L826:
	leaq	24(%rsp), %rdx
	leaq	8(%rsp), %rcx
	movq	%rax, %rsi
	pushq	%rdx
	movq	%rbp, %rdx
	leaq	24(%rsp), %r9
	leaq	20(%rsp), %r8
	call	fpt_plan
	popq	%rcx
	testl	%eax, %eax
	jne	.L736
	movl	$9, %r14d
	movq	24(%rsp), %rsi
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
	movq	%rax, %r14
	cmpq	$-4095, %rax
	jnb	.L742
	testq	%rax, %rax
	je	.L742
	xorl	%eax, %eax
	cmpq	$0, 32984(%rbx)
	je	.L746
	.p2align 5
	.p2align 4
	.p2align 3
.L743:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	32984(%rbx), %rax
	jb	.L743
.L746:
	movq	16(%rsp), %r10
	movl	12(%rsp), %r8d
	movq	%rbp, %rdx
	movq	%r12, %rcx
	movq	%r14, %rdi
	movq	%r10, %rsi
	call	fpt_fill
	movq	24(%rsp), %rdx
	leaq	(%r14,%r10), %rsi
	movl	$18, %r8d
	subq	%r10, %rdx
	je	.L745
	.p2align 4
	.p2align 3
.L744:
	movq	34048(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L744
	testq	%rax, %rax
	jle	.L825
	cmpq	%rax, %rdx
	jb	.L825
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L744
.L745:
	movq	%r14, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4
	.p2align 3
.L747:
	movq	34048(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L747
	testq	%rax, %rax
	jle	.L825
	cmpq	%rax, %rdx
	jb	.L825
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L747
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	24(%rsp), %rsi
	testq	%rax, %rax
	js	.L749
	movq	%r14, 32976(%rbx)
	movl	8(%rsp), %eax
	movq	%rsi, 32984(%rbx)
	movq	%r14, 48(%rbx)
	movq	%rsi, 56(%rbx)
	jmp	.L751
	.p2align 4,,10
	.p2align 3
.L742:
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
.L775:
	movl	$11, %eax
	movq	24(%rsp), %rsi
	movq	%r15, %rdi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L752:
	movl	$7, %eax
	jmp	.L736
	.p2align 4,,10
	.p2align 3
.L825:
	movq	24(%rsp), %rsi
.L749:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L752
.L827:
	movq	24(%rsp), %rsi
	movl	$11, %eax
	movq	%r15, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L752
.L828:
	movq	%r8, %rax
	movq	%r15, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L752
	.size	hrdbf_file_write_memo_locked.part.0, .-hrdbf_file_write_memo_locked.part.0
	.p2align 4
	.type	hrntx_ts_key.part.0, @function
hrntx_ts_key.part.0:
	movl	%edi, %edi
	pushq	%r15
	movl	%esi, %r9d
	movabsq	$4137408090565272301, %rax
	subq	$1721120, %rdi
	pushq	%r14
	movabsq	$3234497591006606311, %r10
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
	movabsq	$-1896998432287073591, %rax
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
	movabsq	$7429236654343298871, %rax
	shrq	$6, %rdx
	subq	%rdx, %rsi
	subq	%rdi, %rsi
	mulq	%rsi
	movq	%rsi, %rax
	shrq	$2, %rsi
	subq	%rdx, %rax
	shrq	%rax
	leaq	(%rdx,%rax), %rdi
	movq	%r8, %rdx
	shrq	$15, %rdx
	shrq	$8, %rdi
	leaq	(%rdx,%rdx,4), %rax
	leaq	(%rax,%rax,4), %r8
	movabsq	$2070078458244228039, %rax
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
	movabsq	$3858142551364089227, %rax
	leaq	2(%rcx,%rcx,4), %rsi
	mulq	%rsi
	movq	%rdx, %rdi
	shrq	$5, %rdi
	addq	$1, %rcx
	leaq	(%rdi,%rdi,8), %rax
	movq	%rax, %rdx
	salq	$4, %rdx
	leaq	2(%rax,%rdx), %rdx
	movabsq	$-3689348814741910323, %rax
	mulq	%rdx
	shrq	$2, %rdx
	subq	%rdx, %rcx
	cmpq	$1529, %rsi
	ja	.L830
	addq	$3, %rdi
.L831:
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
	movabsq	$2951479051793528259, %r9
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
	movabsq	$2361183241434822607, %rax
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
	movabsq	$-3689348814741910323, %r9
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
.L830:
	subq	$9, %rdi
	cmpq	$3, %rdi
	adcq	$0, %r8
	jmp	.L831
	.size	hrntx_ts_key.part.0, .-hrntx_ts_key.part.0
	.p2align 4
	.type	hrdbf_file_append_ex.part.0, @function
hrdbf_file_append_ex.part.0:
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
	ja	.L833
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	movl	$8, %r9d
	cmpq	$4094, %rax
	jbe	.L833
	testq	%r13, %r13
	je	.L833
	cmpq	$0, 32968(%rbx)
	je	.L835
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L836:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.L836
.L835:
	cmpw	$0, 34(%rbx)
	leaq	0(%r13,%rbp), %r8
	je	.L837
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L838:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %edx
	addq	$1, %rax
	cmpl	%edx, %eax
	jb	.L838
.L837:
	movq	(%rbx), %rax
	cmpb	$-11, (%rax)
	je	.L878
.L839:
	movzwl	34(%rbx), %eax
	movq	%r13, %rdi
	movq	%r8, 8(%rsp)
	movb	$26, (%r8,%rax)
	movl	16(%rbx), %eax
	leal	1(%rax), %esi
	call	hrdbf_file_stamp
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.L843
	testl	%r14d, %r14d
	movq	8(%rsp), %r8
	je	.L879
.L844:
	leaq	1(%r13), %rsi
	movl	$7, %edx
	movl	$1, %r10d
	movl	$18, %r14d
	.p2align 4
	.p2align 3
.L847:
	movq	34032(%rbx), %rdi
	movq	%r14, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L847
	testq	%rax, %rax
	jle	.L843
	cmpq	%rax, %rdx
	jb	.L843
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L847
	leaq	28(%r13), %rsi
	movl	$1, %edx
	movl	$28, %r10d
	movl	$18, %r14d
	.p2align 4
	.p2align 3
.L850:
	movq	34032(%rbx), %rdi
	movq	%r14, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L850
	testq	%rax, %rax
	jle	.L843
	cmpq	%rax, %rdx
	jb	.L843
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L850
	movl	$18, %r14d
	movq	%r8, %rsi
	movq	%r12, %rdx
	movq	%rbp, %r10
	.p2align 4
	.p2align 3
.L849:
	movq	34032(%rbx), %rdi
	movq	%r14, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L849
	testq	%rax, %rax
	jle	.L843
	cmpq	%rax, %rdx
	jb	.L843
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L849
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L843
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
.L833:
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
.L843:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r9d
	jmp	.L833
	.p2align 4,,10
	.p2align 3
.L879:
	movb	$0, 28(%r13)
	jmp	.L844
	.p2align 4,,10
	.p2align 3
.L878:
	cmpw	$0, 36(%rbx)
	je	.L839
	leaq	75(%rbx), %rax
	xorl	%edx, %edx
	jmp	.L842
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L840:
	movzwl	36(%rbx), %ecx
	addl	$1, %edx
	addq	$16, %rax
	cmpl	%ecx, %edx
	jnb	.L839
.L842:
	cmpb	$77, (%rax)
	jne	.L840
	cmpb	$4, 1(%rax)
	jne	.L840
	xorl	%ecx, %ecx
.L841:
	movzwl	3(%rax), %esi
	addl	%ecx, %esi
	addl	$1, %ecx
	movl	%esi, %esi
	movb	$0, (%r8,%rsi)
	cmpl	$4, %ecx
	jne	.L841
	jmp	.L840
	.size	hrdbf_file_append_ex.part.0, .-hrdbf_file_append_ex.part.0
	.p2align 4
	.type	hrdbf_refresh_bytes.constprop.0, @function
hrdbf_refresh_bytes.constprop.0:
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
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	%r9, %rax
	jl	.L883
	movq	%rax, %rbx
	cmpq	$1073741824, %rax
	jg	.L883
	movq	%r8, %rax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L883
	movq	%rdi, %rbp
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	%r14, %rdi
	movq	$-1, %r8
	movl	$9, %eax
	movq	%rbx, %rsi
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L883
	movq	%r12, %r9
	testq	%r12, %r12
	je	.L883
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.L888:
	movq	%rbx, %rdx
	leaq	(%r12,%r8), %rsi
	xorl	%eax, %eax
	movq	%rbp, %rdi
	subq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L885
	testq	%rax, %rax
	jle	.L897
	addq	%rax, %r8
.L885:
	cmpq	%rbx, %r8
	jb	.L888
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
.L897:
	movl	$11, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L883:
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
	je	.L904
	movl	56(%rcx), %eax
	testl	%eax, %eax
	je	.L904
	xorl	%eax, %eax
	leaq	(%rdi,%rdx), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L901:
	movq	48(%rcx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 513(%rsi,%rax)
	movl	56(%rcx), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L901
	addl	$1, %eax
	movl	%eax, %edx
	movzbl	%ah, %eax
	movb	%dl, 506(%rdi)
	movb	%al, 507(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L904:
	xorl	%eax, %eax
	movl	$1, %edx
	movb	%dl, 506(%rdi)
	movb	%al, 507(%rdi)
	ret
	.size	hrcdx_options.isra.0, .-hrcdx_options.isra.0
	.p2align 4
	.type	put_number.isra.0, @function
put_number.isra.0:
	movzwl	%cx, %ecx
	andl	$-9, %esi
	leaq	(%rdi,%rcx), %rax
	movl	$3, %ecx
	cmpb	$70, %sil
	jne	.L906
	movzbl	%dl, %ecx
	cmpl	%r9d, %ecx
	jb	.L938
	subl	%r9d, %ecx
	je	.L912
	movl	%ecx, %edi
	movq	%rax, %rdx
	leaq	(%rdi,%rax), %rsi
	andl	$1, %edi
	je	.L913
	leaq	1(%rax), %rdx
	movb	$32, (%rax)
	cmpq	%rsi, %rdx
	je	.L912
	.p2align 4
	.p2align 4
	.p2align 3
.L913:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rsi, %rdx
	jne	.L913
.L912:
	testl	%r9d, %r9d
	je	.L911
	movl	%r9d, %r9d
	subl	%r8d, %ecx
	leaq	(%r8,%r9), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L914:
	movzbl	(%r8), %edi
	leal	(%rcx,%r8), %esi
	addq	$1, %r8
	movb	%dil, (%rax,%rsi)
	cmpq	%rdx, %r8
	jne	.L914
.L911:
	xorl	%ecx, %ecx
.L906:
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L938:
	movzbl	%dl, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.L911
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.L910
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.L911
	.p2align 5
	.p2align 4
	.p2align 3
.L910:
	movb	$42, (%rax)
	addq	$2, %rax
	movb	$42, -1(%rax)
	cmpq	%rdx, %rax
	je	.L911
	movb	$42, (%rax)
	addq	$2, %rax
	movb	$42, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L910
	jmp	.L911
	.size	put_number.isra.0, .-put_number.isra.0
	.p2align 4
	.type	cxsort_sift, @function
cxsort_sift:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdx, %rbp
	shrq	%rbp
	pushq	%rbx
	cmpq	%rbp, %rsi
	jnb	.L939
	movq	%rdi, %r10
	movq	%rdx, %rbx
	movq	%rsi, %rdi
	movl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L948:
	leaq	(%rdi,%rdi), %rax
	leaq	1(%rax), %r9
	leaq	2(%rax), %r13
	movq	%r9, %r8
	salq	$4, %r8
	addq	%r10, %r8
	movl	(%r8), %r11d
	movq	8(%r8), %rdx
	cmpq	%rbx, %r13
	jnb	.L941
	leaq	1(%rdi), %r12
	xorl	%eax, %eax
	salq	$5, %r12
	addq	%r10, %r12
	movl	(%r12), %r14d
	movq	8(%r12), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L943:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rdx,%rax)
	jne	.L958
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L943
	cmpl	%r14d, %r11d
.L958:
	jnb	.L941
	movq	%rsi, %rdx
	movl	%r14d, %r11d
	movq	%r12, %r8
	movq	%r13, %r9
.L941:
	salq	$4, %rdi
	xorl	%eax, %eax
	addq	%r10, %rdi
	movl	(%rdi), %r12d
	movq	8(%rdi), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L947:
	movzbl	(%rdx,%rax), %r14d
	cmpb	%r14b, (%rsi,%rax)
	jne	.L957
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L947
	cmpl	%r11d, %r12d
.L957:
	jnb	.L939
	movdqu	(%r8), %xmm0
	movups	%xmm0, (%rdi)
	movl	%r12d, (%r8)
	movq	%rsi, 8(%r8)
	cmpq	%rbp, %r9
	jnb	.L939
	movq	%r9, %rdi
	jmp	.L948
	.p2align 4,,10
	.p2align 3
.L939:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.size	cxsort_sift, .-cxsort_sift
	.p2align 4
	.type	nxsort_sift, @function
nxsort_sift:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	shrq	%r13
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	cmpq	%r13, %rsi
	jnb	.L959
	movq	%rdi, %rbx
	movq	%rsi, %r11
	movq	%rdx, %r12
	movl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L960:
	leaq	(%r11,%r11), %rdi
	leaq	1(%rdi), %r10
	addq	$2, %rdi
	movq	%r10, %rsi
	salq	$4, %rsi
	addq	%rbx, %rsi
	cmpq	%r12, %rdi
	jnb	.L961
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
	je	.L962
	.p2align 5
	.p2align 4
	.p2align 3
.L965:
	movzbl	(%rdx,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.L997
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L965
	movl	12(%rsp), %eax
	cmpl	%ebp, %eax
	jb	.L977
	movq	%r9, %rdx
	movl	%eax, %ebp
	.p2align 4
	.p2align 3
.L964:
	movq	%r11, %rdi
	xorl	%eax, %eax
	salq	$4, %rdi
	addq	%rbx, %rdi
	movq	8(%rdi), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.L972:
	movzbl	(%rdx,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.L998
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L972
	cmpl	%ebp, (%rdi)
.L995:
	jnb	.L959
.L980:
	movl	(%rdi), %edx
	movq	8(%rdi), %rax
	movq	%r10, %r11
	movdqu	(%rsi), %xmm0
	movups	%xmm0, (%rdi)
	movl	%edx, (%rsi)
	movq	%rax, 8(%rsi)
	cmpq	%r13, %r10
	jb	.L960
.L959:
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
.L962:
	movzbl	(%rdx,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.L999
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L962
	movl	12(%rsp), %eax
	cmpl	%ebp, %eax
	jb	.L979
	movq	%r9, %rdx
	movl	%eax, %ebp
	.p2align 4
	.p2align 3
.L967:
	movq	%r11, %rdi
	xorl	%eax, %eax
	salq	$4, %rdi
	addq	%rbx, %rdi
	movq	8(%rdi), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.L974:
	movzbl	(%rdx,%rax), %r11d
	cmpb	%r11b, (%r9,%rax)
	jne	.L995
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L974
	cmpl	%ebp, (%rdi)
	jmp	.L995
	.p2align 4,,10
	.p2align 3
.L961:
	movl	(%rsi), %ebp
	movq	8(%rsi), %rdx
	testl	%r8d, %r8d
	jne	.L964
	jmp	.L967
	.p2align 4,,10
	.p2align 3
.L998:
	jnb	.L980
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
.L997:
	jnb	.L977
	movl	12(%rsp), %ebp
	movq	%r9, %rdx
	jmp	.L964
	.p2align 4,,10
	.p2align 3
.L999:
	jb	.L979
	movl	12(%rsp), %ebp
	movq	%r9, %rdx
	jmp	.L967
	.p2align 4,,10
	.p2align 3
.L977:
	movq	%r14, %rsi
	movq	%rdi, %r10
	jmp	.L964
	.p2align 4,,10
	.p2align 3
.L979:
	movq	%r14, %rsi
	movq	%rdi, %r10
	jmp	.L967
	.size	nxsort_sift, .-nxsort_sift
	.p2align 4
	.type	bn_shr_round, @function
bn_shr_round:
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
	jnb	.L1043
	leal	-1(%rsi), %r10d
	movl	%r10d, %eax
	shrl	$5, %eax
	movl	(%rdx,%rax,4), %r11d
	xorl	%eax, %eax
.L1007:
	cmpl	%eax, %r10d
	je	.L1044
.L1011:
	cmpl	%edi, %eax
	jb	.L1008
	addl	$1, %eax
	cmpl	%eax, %r10d
	jne	.L1011
.L1044:
	xorl	%esi, %esi
	cmpl	$31, %r8d
	jbe	.L1013
.L1012:
	movl	%r8d, %ebp
	shrl	$5, %ebp
	cmpl	%ebx, %ebp
	jnb	.L1018
	leal	-1(%rbx), %ecx
	movq	%rdx, %rax
	movl	%ebp, %edi
	subl	%ebp, %ecx
	leaq	4(%rdx,%rcx,4), %r9
	.p2align 4
	.p2align 4
	.p2align 3
.L1017:
	movl	(%rax,%rdi,4), %ecx
	addq	$4, %rax
	movl	%ecx, -4(%rax)
	cmpq	%r9, %rax
	jne	.L1017
.L1018:
	movl	%ebx, %eax
	subl	%ebp, %eax
	movl	%eax, 288(%rdx)
	cmpl	%ebx, %eax
	jnb	.L1016
	movl	%eax, %ecx
	leal	-1(%rbp), %edi
	leaq	(%rdx,%rcx,4), %rax
	addq	%rdi, %rcx
	leaq	4(%rdx,%rcx,4), %rcx
	movq	%rcx, %rdi
	subq	%rax, %rdi
	andl	$4, %edi
	je	.L1019
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rcx, %rax
	je	.L1016
	.p2align 5
	.p2align 4
	.p2align 3
.L1019:
	movl	$0, (%rax)
	addq	$8, %rax
	movl	$0, -4(%rax)
	cmpq	%rcx, %rax
	jne	.L1019
.L1016:
	andl	$31, %r8d
	jne	.L1045
.L1023:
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
.L1008:
	movl	%eax, %esi
	shrl	$5, %esi
	movl	(%rdx,%rsi,4), %ecx
	xorl	%esi, %esi
	btl	%eax, %ecx
	setc	%sil
	addl	$1, %eax
	testl	%esi, %esi
	je	.L1007
	cmpl	$31, %r8d
	ja	.L1012
	jmp	.L1013
.L1045:
	movl	288(%rdx), %ebx
	.p2align 4
	.p2align 3
.L1013:
	leal	-1(%rbx), %r13d
	cmpl	$1, %ebx
	jbe	.L1020
	movl	$32, %ebp
	leal	-2(%rbx), %ecx
	movl	(%rdx), %r9d
	movq	%rdx, %rax
	subl	%r8d, %ebp
	leaq	4(%rdx,%rcx,4), %r12
	.p2align 6
	.p2align 4
	.p2align 3
.L1021:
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
	jne	.L1021
	movl	%r13d, %edi
	movl	%r8d, %ecx
	movl	(%rdx,%rdi,4), %eax
	shrl	%cl, %eax
	movl	%eax, (%rdx,%rdi,4)
	testl	%eax, %eax
	jne	.L1023
	movl	%r13d, 288(%rdx)
	jmp	.L1023
	.p2align 4,,10
	.p2align 3
.L1043:
	xorl	%r9d, %r9d
	testl	%edi, %edi
	je	.L1002
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	.p2align 6
	.p2align 4
	.p2align 3
.L1004:
	movl	%eax, %esi
	shrl	$5, %esi
	movl	(%rdx,%rsi,4), %ecx
	xorl	%esi, %esi
	btl	%eax, %ecx
	setc	%sil
	testl	%esi, %esi
	je	.L1003
	movl	%esi, %r9d
	movl	%eax, %r10d
.L1003:
	addl	$1, %eax
	cmpl	%eax, %edi
	jne	.L1004
	testl	%r9d, %r9d
	je	.L1002
	xorl	%esi, %esi
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L1005:
	movl	%eax, %ecx
	shrl	$5, %ecx
	movl	(%rdx,%rcx,4), %ecx
	btl	%eax, %ecx
	setc	%cl
	addl	$1, %eax
	movzbl	%cl, %ecx
	addl	%ecx, %esi
	cmpl	%eax, %edi
	jne	.L1005
	subl	$1, %r8d
	cmpl	%r8d, %r10d
	jb	.L1002
	cmpl	%r10d, %r8d
	movl	$3, %r9d
	sete	%cl
	xorl	%eax, %eax
	cmpl	$1, %esi
	sete	%al
	andl	%ecx, %eax
	subl	%eax, %r9d
.L1002:
	popq	%rbx
	movl	%r9d, %eax
	popq	%rbp
	movl	$0, (%rdx)
	movl	$1, 288(%rdx)
	popq	%r12
	popq	%r13
	ret
.L1020:
	movl	%r8d, %ecx
	shrl	%cl, (%rdx,%r13,4)
	jmp	.L1023
	.size	bn_shr_round, .-bn_shr_round
	.p2align 4
	.type	hrdbf_sort_field, @function
hrdbf_sort_field:
	movq	%rdi, %r11
	movq	(%rcx), %rdi
	movq	%rsi, %r10
	cmpq	%rdx, %rdi
	jb	.L1047
	jmp	.L1071
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1049:
	addq	$1, %rdi
	movq	%rdi, (%rcx)
	cmpq	%rdi, %rdx
	je	.L1071
.L1047:
	movzbl	(%r10,%rdi), %eax
	cmpb	$32, %al
	je	.L1049
	cmpb	$9, %al
	je	.L1049
	movq	(%rcx), %rax
	cmpq	%rdx, %rax
	jnb	.L1051
	.p2align 4
	.p2align 3
.L1050:
	movzbl	(%r10,%rax), %esi
	leal	-97(%rsi), %r8d
	cmpb	$25, %r8b
	jbe	.L1052
	cmpb	$64, %sil
	ja	.L1053
	subl	$48, %esi
	cmpb	$9, %sil
	jbe	.L1052
.L1051:
	cmpq	%rdi, %rax
	je	.L1071
	.p2align 4
	.p2align 3
.L1077:
	subq	%rdi, %rax
	movq	%rax, %r9
	cmpq	$10, %rax
	ja	.L1071
	pushq	%rbp
	movzwl	36(%r11), %ebp
	pushq	%rbx
	testw	%bp, %bp
	je	.L1048
	movq	%r11, %r8
	xorl	%ebx, %ebx
	addq	%rdi, %r10
	.p2align 4
	.p2align 3
.L1054:
	xorl	%ecx, %ecx
	jmp	.L1058
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L1076:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L1059
.L1058:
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
	je	.L1076
	cmpq	%rcx, %r9
	je	.L1059
.L1060:
	addq	$1, %rbx
	addq	$16, %r8
	cmpq	%rbx, %rbp
	jne	.L1054
.L1048:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1053:
	cmpb	$90, %sil
	jbe	.L1052
	cmpb	$95, %sil
	jne	.L1051
	.p2align 4
	.p2align 3
.L1052:
	addq	$1, %rax
	movq	%rax, (%rcx)
	cmpq	%rdx, %rax
	jne	.L1050
	cmpq	%rdi, %rax
	jne	.L1077
.L1071:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1059:
	movq	%rbx, %rax
	salq	$4, %rax
	addq	%r11, %rax
	cmpb	$0, 64(%rcx,%rax)
	jne	.L1060
	leal	1(%rbx), %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	hrdbf_sort_field, .-hrdbf_sort_field
	.p2align 4
	.type	fdec, @function
fdec:
	movq	%rdi, %r8
	subq	$56, %rsp
	xorl	%edi, %edi
	movabsq	$-3689348814741910323, %r9
	.p2align 6
	.p2align 4
	.p2align 3
.L1079:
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
	jbe	.L1090
	cmpl	$20, %edi
	jne	.L1079
.L1090:
	leaq	34216(%r8), %rsi
	leaq	34057(%r8), %r9
	.p2align 4
	.p2align 3
.L1088:
	movb	%al, 14(%rsp)
	leal	-1(%rdi), %r8d
	movq	%r9, %rax
	movb	$0, 15(%rsp)
	cmpq	%rsi, %r9
	jb	.L1081
	jmp	.L1082
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1084:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L1082
.L1081:
	cmpb	$0, (%rax)
	jne	.L1084
	cmpq	%rsi, %rax
	jnb	.L1082
	leaq	14(%rsp), %rdx
	jmp	.L1083
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1086:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rsi, %rax
	jnb	.L1082
.L1083:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1086
.L1082:
	movb	$0, (%rax)
	testl	%r8d, %r8d
	je	.L1078
	leal	-2(%rdi), %eax
	movl	%r8d, %edi
	movzbl	16(%rsp,%rax), %eax
	jmp	.L1088
.L1078:
	addq	$56, %rsp
	ret
	.size	fdec, .-fdec
	.p2align 4
	.type	nxkchar, @function
nxkchar:
	movq	16(%rdi), %rax
	movq	8(%rdi), %rcx
	cmpq	%rcx, %rax
	jnb	.L1103
	movq	(%rdi), %r8
	jmp	.L1102
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1104:
	addq	$1, %rax
	movq	%rax, 16(%rdi)
	cmpq	%rax, %rcx
	je	.L1103
.L1102:
	movzbl	(%r8,%rax), %edx
	cmpb	$32, %dl
	je	.L1104
	cmpb	$9, %dl
	je	.L1104
	cmpq	%rcx, %rax
	jnb	.L1103
	cmpl	%esi, %edx
	je	.L1105
.L1103:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1105:
	addq	$1, %rax
	movq	%rax, 16(%rdi)
	movl	$1, %eax
	ret
	.size	nxkchar, .-nxkchar
	.p2align 4
	.type	nxknum, @function
nxknum:
	movq	16(%rdi), %rdx
	movq	8(%rdi), %r10
	cmpq	%r10, %rdx
	jnb	.L1116
	movq	(%rdi), %rcx
	jmp	.L1108
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1109:
	addq	$1, %rdx
	movq	%rdx, 16(%rdi)
	cmpq	%r10, %rdx
	je	.L1116
.L1108:
	movzbl	(%rcx,%rdx), %eax
	cmpb	$32, %al
	je	.L1109
	cmpb	$9, %al
	je	.L1109
	movq	16(%rdi), %rax
	jmp	.L1107
	.p2align 4,,10
	.p2align 3
.L1116:
	movq	%rdx, %rax
.L1107:
	xorl	%r8d, %r8d
	jmp	.L1110
	.p2align 4,,10
	.p2align 3
.L1113:
	addq	$1, %rax
	leal	(%r8,%r8,4), %r8d
	movq	%rax, 16(%rdi)
	movzbl	(%r9), %ecx
	leal	-48(%rcx,%r8,2), %r8d
	cmpl	$255, %r8d
	ja	.L1114
.L1110:
	cmpq	%r10, %rax
	jnb	.L1112
	movq	(%rdi), %r9
	addq	%rax, %r9
	movzbl	(%r9), %ecx
	subl	$48, %ecx
	cmpb	$9, %cl
	jbe	.L1113
.L1112:
	cmpq	%rax, %rdx
	je	.L1114
	testl	%r8d, %r8d
	je	.L1114
	movl	%r8d, (%rsi)
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1114:
	xorl	%eax, %eax
	ret
	.size	nxknum, .-nxknum
	.p2align 4
	.type	hrntx_file_close, @function
hrntx_file_close:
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
	je	.L1119
	movq	1896(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r9d
	testq	%rax, %rax
	js	.L1120
	movq	$0, 1880(%r8)
	movq	$0, 1896(%r8)
.L1119:
	xorl	%r9d, %r9d
.L1120:
	movq	1888(%r8), %rdi
	testq	%rdi, %rdi
	je	.L1118
	movq	1904(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1124
	movq	$0, 1888(%r8)
	movq	$0, 1904(%r8)
.L1118:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1124:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrntx_file_close, .-hrntx_file_close
	.p2align 4
	.type	cxtok, @function
cxtok:
	movq	16(%rdi), %rdx
	movq	8(%rdi), %r10
	cmpq	%r10, %rdx
	jnb	.L1132
	movq	(%rdi), %r11
	jmp	.L1133
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1135:
	addq	$1, %rdx
	movq	%rdx, 16(%rdi)
	cmpq	%r10, %rdx
	je	.L1134
.L1133:
	movzbl	(%r11,%rdx), %eax
	cmpb	$32, %al
	je	.L1135
	cmpb	$9, %al
	je	.L1135
	movzbl	(%rsi), %r8d
	testb	%r8b, %r8b
	je	.L1153
	movq	%rdx, %rcx
	xorl	%r9d, %r9d
	cmpq	%r10, %rdx
	jnb	.L1147
	pushq	%rbp
	pushq	%rbx
	jmp	.L1148
	.p2align 4,,10
	.p2align 3
.L1139:
	addq	$1, %r9
	addq	$1, %rcx
	movzbl	(%rsi,%r9), %r8d
	testb	%r8b, %r8b
	je	.L1154
	cmpq	%r10, %rcx
	jnb	.L1142
.L1148:
	movzbl	(%r11,%rcx), %eax
	leal	-97(%rax), %ebp
	leal	-32(%rax), %ebx
	cmpb	$26, %bpl
	cmovb	%ebx, %eax
	cmpb	%al, %r8b
	je	.L1139
.L1142:
	xorl	%eax, %eax
	jmp	.L1131
	.p2align 4,,10
	.p2align 3
.L1134:
	cmpb	$0, (%rsi)
	je	.L1150
.L1147:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1154:
	leaq	(%r9,%rdx), %r10
	movl	$1, %eax
	movq	%r10, 16(%rdi)
.L1131:
	popq	%rbx
	popq	%rbp
	ret
.L1132:
	cmpb	$0, (%rsi)
	jne	.L1147
.L1153:
	movq	%rdx, %r10
.L1150:
	movq	%r10, 16(%rdi)
	movl	$1, %eax
	ret
	.size	cxtok, .-cxtok
	.section	.rodata.str1.1
.LC20:
	.string	"cdx"
.LC21:
	.string	"ntx"
	.text
	.p2align 4
	.type	hrdbf_app_has_unopened_sibling, @function
hrdbf_app_has_unopened_sibling:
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
	ja	.L1168
	salq	$12, %rcx
	xorl	%eax, %eax
	leaq	16(%rsp), %r14
	testq	%rbp, %rbp
	je	.L1160
	.p2align 5
	.p2align 4
	.p2align 3
.L1159:
	movzbl	hrdbf_app_data_stem(%rcx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.L1159
.L1160:
	movb	$46, 16(%rsp,%rbp)
	movl	$257, %r13d
	addq	%r14, %rbp
	movq	$-100, %r12
	movb	$0, 16(%rsp,%rdi)
	movl	$0, 12(%rsp)
.L1158:
	movl	12(%rsp), %eax
	movl	$.LC21, %r15d
	testl	%eax, %eax
	movl	$.LC20, %eax
	cmovne	%rax, %r15
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1167:
	xorl	%eax, %eax
.L1163:
	btl	%eax, %ebx
	movzbl	(%r15,%rax), %ecx
	jnc	.L1161
	leal	-97(%rcx), %r8d
	leal	-32(%rcx), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %ecx
.L1161:
	movb	%cl, 1(%rbp,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	jne	.L1163
	movq	%r14, %rdi
	call	hrdbf_app_find_bag
	movl	$524288, %edx
	testl	%eax, %eax
	js	.L1180
.L1164:
	addl	$1, %ebx
	cmpl	$8, %ebx
	jne	.L1167
	movl	12(%rsp), %eax
	movl	$1, 12(%rsp)
	addl	$1, %eax
	cmpl	$2, %eax
	jne	.L1158
	xorl	%eax, %eax
.L1155:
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
.L1180:
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L1165:
	movq	%r13, %rax
	movq	%r12, %rdi
	movq	%r14, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L1165
	cmpq	$-2, %rax
	je	.L1164
	cmpq	$-20, %rax
	je	.L1164
	testq	%rax, %rax
	js	.L1168
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L1168:
	movl	$1, %eax
	jmp	.L1155
	.size	hrdbf_app_has_unopened_sibling, .-hrdbf_app_has_unopened_sibling
	.section	.rodata.str1.1
.LC22:
	.string	" (errno "
.LC23:
	.string	")"
	.text
	.p2align 4
	.type	ferr, @function
ferr:
	leaq	34057(%rdi), %r10
	leaq	34216(%rdi), %r11
	subq	$8, %rsp
	cmpq	%r11, %r10
	jnb	.L1208
	movq	%r10, %rax
	jmp	.L1182
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1185:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%r11, %rax
	jnb	.L1184
.L1182:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.L1185
.L1184:
	movb	$0, (%rax)
	movq	%r10, %rax
	jmp	.L1186
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1189:
	addq	$1, %rax
	cmpq	%r11, %rax
	jnb	.L1187
.L1186:
	cmpb	$0, (%rax)
	jne	.L1189
	cmpq	%r11, %rax
	jnb	.L1187
	movl	$.LC22, %ecx
	jmp	.L1188
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1191:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r11, %rax
	jnb	.L1187
.L1188:
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.L1191
.L1187:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call	fdec
	jmp	.L1192
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1195:
	addq	$1, %r10
	cmpq	%r11, %r10
	jnb	.L1193
.L1192:
	cmpb	$0, (%r10)
	jne	.L1195
	cmpq	%r11, %r10
	jnb	.L1193
	movl	$.LC23, %eax
	jmp	.L1194
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1197:
	movb	%dl, (%r10)
	addq	$1, %r10
	addq	$1, %rax
	cmpq	%r11, %r10
	jnb	.L1193
.L1194:
	movzbl	(%rax), %edx
	testb	%dl, %dl
	jne	.L1197
.L1193:
	movb	$0, (%r10)
	addq	$8, %rsp
	ret
.L1208:
	movq	%rdx, %rsi
	movb	$0, 34057(%rdi)
	negq	%rsi
	cmovs	%rdx, %rsi
	call	fdec
	jmp	.L1193
	.size	ferr, .-ferr
	.section	.rodata.str1.1
.LC24:
	.string	"memo file path too long"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC25:
	.string	"memo table: the auxiliary file next to the table cannot be opened"
	.section	.rodata.str1.1
.LC26:
	.string	"OS seek failed on the .dbt"
	.section	.rodata.str1.8
	.align 8
.LC27:
	.string	"the .dbt exceeds the 1 GiB limit"
	.align 8
.LC28:
	.string	"out of memory snapshotting the .dbt"
	.section	.rodata.str1.1
.LC29:
	.string	"OS read failed on the .dbt"
	.text
	.p2align 4
	.type	load_memo, @function
load_memo:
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
	jne	.L1210
	jmp	.L1253
	.p2align 4,,10
	.p2align 3
.L1256:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.L1254
.L1214:
	cmpq	$4091, %rcx
	je	.L1255
	movq	%rcx, %rdx
.L1210:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.L1256
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.L1214
.L1254:
	cmpq	$-1, %rdi
	je	.L1257
	leaq	1(%rdi), %r8
	leaq	2(%rdi), %r10
	leaq	3(%rdi), %r9
	leaq	4(%rdi), %rdx
.L1211:
	movq	32960(%rbx), %rcx
	movb	$46, (%rsp,%rdi)
	movl	$98, %eax
	movl	$112, %edi
	movb	$100, (%rsp,%r8)
	cmpb	$-11, (%rcx)
	cmove	%edi, %eax
	movq	$-100, %rdi
	movb	%al, (%rsp,%r10)
	cmpb	$-11, (%rcx)
	sete	%al
	xorl	%r10d, %r10d
	cmpl	$1, %ebp
	leal	100(%rax,%rax), %eax
	movb	%al, (%rsp,%r8)
	movl	$257, %r8d
	movb	$116, (%rsp,%r9)
	movb	$0, (%rsp,%rdx)
	sbbq	%rdx, %rdx
	andq	$-2, %rdx
	addq	$524290, %rdx
	.p2align 4
	.p2align 3
.L1218:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L1218
	testq	%rax, %rax
	js	.L1258
	movl	$8, %r8d
	xorl	%r14d, %r14d
	movq	%r12, %rdi
	movl	$2, %edx
	movq	%r8, %rax
	movq	%r14, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r13
	testq	%rax, %rax
	js	.L1222
	movq	%r8, %rax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1222
	testq	%r13, %r13
	je	.L1259
	cmpq	$1073741824, %r13
	jg	.L1260
	movq	%r13, 32984(%rbx)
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
	jnb	.L1261
	movq	%rax, 32976(%rbx)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L1228
	movq	32984(%rbx), %rdx
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jne	.L1229
	jmp	.L1230
	.p2align 4,,10
	.p2align 3
.L1263:
	movq	32976(%rbx), %rsi
.L1229:
	addq	%r8, %rsi
	subq	%r8, %rdx
	xorl	%eax, %eax
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1231
	testq	%rax, %rax
	jle	.L1262
	addq	%rax, %r8
.L1231:
	movq	32984(%rbx), %rdx
	cmpq	%rdx, %r8
	jb	.L1263
.L1230:
	testl	%ebp, %ebp
	jne	.L1233
	cmpl	$2, 34020(%rbx)
	je	.L1233
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L1224:
	xorl	%eax, %eax
.L1209:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L1259:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L1224
	.p2align 4,,10
	.p2align 3
.L1257:
	leaq	2(%rdx), %r8
	leaq	3(%rdx), %r10
	movq	%rcx, %rdi
	leaq	4(%rdx), %r9
	addq	$5, %rdx
	jmp	.L1211
	.p2align 4,,10
	.p2align 3
.L1261:
	movq	$0, 32976(%rbx)
.L1228:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	$0, 32984(%rbx)
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC28, %esi
	movq	%rbx, %rdi
	call	fset
	movl	$8, %eax
	jmp	.L1209
	.p2align 4,,10
	.p2align 3
.L1222:
	movq	%r13, %rdx
	movq	%rbx, %rdi
	movl	$.LC26, %esi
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
.L1220:
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L1255:
	movl	$.LC24, %esi
	movq	%rbx, %rdi
	call	fset
.L1212:
	addq	$4096, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L1262:
	movq	%rax, %rdx
	movq	%rbx, %rdi
	movl	$.LC29, %esi
	call	ferr
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L1220
.L1233:
	movq	%r12, 34048(%rbx)
	movb	$1, 34056(%rbx)
	jmp	.L1224
.L1258:
	movq	%rax, %rdx
	movl	$.LC25, %esi
	movq	%rbx, %rdi
	call	ferr
	jmp	.L1220
.L1253:
	movl	$4, %edx
	movl	$3, %r9d
	movl	$2, %r10d
	xorl	%edi, %edi
	movl	$1, %r8d
	jmp	.L1211
.L1260:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC27, %esi
	movq	%rbx, %rdi
	call	fset
	jmp	.L1212
	.size	load_memo, .-load_memo
	.p2align 4
	.type	ddec, @function
ddec:
	movq	%rdi, %r8
	subq	$56, %rsp
	xorl	%edi, %edi
	movabsq	$-3689348814741910323, %r9
	.p2align 6
	.p2align 4
	.p2align 3
.L1265:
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
	jbe	.L1276
	cmpl	$20, %edi
	jne	.L1265
.L1276:
	leaq	32959(%r8), %rsi
	leaq	32800(%r8), %r9
	.p2align 4
	.p2align 3
.L1274:
	movb	%al, 14(%rsp)
	leal	-1(%rdi), %r8d
	movq	%r9, %rax
	movb	$0, 15(%rsp)
	cmpq	%rsi, %r9
	jb	.L1267
	jmp	.L1268
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1270:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L1268
.L1267:
	cmpb	$0, (%rax)
	jne	.L1270
	cmpq	%rsi, %rax
	jnb	.L1268
	leaq	14(%rsp), %rdx
	jmp	.L1269
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1272:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rsi, %rax
	jnb	.L1268
.L1269:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1272
.L1268:
	movb	$0, (%rax)
	testl	%r8d, %r8d
	je	.L1264
	leal	-2(%rdi), %eax
	movl	%r8d, %edi
	movzbl	16(%rsp,%rax), %eax
	jmp	.L1274
.L1264:
	addq	$56, %rsp
	ret
	.size	ddec, .-ddec
	.p2align 4
	.type	dname, @function
dname:
	xorl	%r9d, %r9d
	movl	$63, %r10d
	leaq	32959(%rdi), %r8
	movl	%r9d, %eax
	movzbl	(%rsi,%rax), %eax
	testb	%al, %al
	je	.L1305
	subq	$16, %rsp
	.p2align 4
	.p2align 3
.L1294:
	leal	-32(%rax), %edx
	movb	$0, 15(%rsp)
	cmpb	$95, %dl
	cmovnb	%r10d, %eax
	movb	%al, 14(%rsp)
	leaq	32800(%rdi), %rax
	cmpq	%r8, %rax
	jb	.L1288
	jmp	.L1289
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1291:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.L1289
.L1288:
	cmpb	$0, (%rax)
	jne	.L1291
	cmpq	%r8, %rax
	jnb	.L1289
	leaq	14(%rsp), %rdx
	jmp	.L1290
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1293:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jnb	.L1289
.L1290:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1293
.L1289:
	addl	$1, %r9d
	movb	$0, (%rax)
	cmpl	$11, %r9d
	je	.L1285
	movl	%r9d, %eax
	movzbl	(%rsi,%rax), %eax
	testb	%al, %al
	jne	.L1294
.L1285:
	addq	$16, %rsp
	ret
.L1305:
	ret
	.size	dname, .-dname
	.p2align 4
	.type	hrdbf_app_view_count, @function
hrdbf_app_view_count:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rdx
	movl	hrdbf_wa_tab+119236(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L1307
	movl	hrdbf_wa_tab+119216(%rdx), %esi
	movq	%rsi, %rcx
	salq	$4, %rcx
	subq	%rsi, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rdx
	cmpq	$0, 34224(%rdx)
	je	.L1307
	movl	34248(%rdx), %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1307:
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+16(%rax), %eax
	ret
	.size	hrdbf_app_view_count, .-hrdbf_app_view_count
	.p2align 4
	.type	hrdbf_app_view_rec, @function
hrdbf_app_view_rec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %edx
	testl	%edx, %edx
	je	.L1310
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.L1310
	movq	34240(%rax), %rax
	movl	(%rax,%rdi,8), %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1310:
	leaq	1(%rdi), %rax
	ret
	.size	hrdbf_app_view_rec, .-hrdbf_app_view_rec
	.p2align 4
	.type	hrdbf_app_view_place, @function
hrdbf_app_view_place:
	movl	hrdbf_wa_cur(%rip), %r9d
	movl	%esi, %r10d
	movq	%rdi, %rax
	imulq	$160912, %r9, %rdx
	movl	hrdbf_wa_tab+119236(%rdx), %ecx
	leaq	hrdbf_wa_tab(%rdx), %rsi
	testl	%ecx, %ecx
	je	.L1313
	movl	119216(%rsi), %edi
	movq	%rdi, %rcx
	salq	$4, %rcx
	subq	%rdi, %rcx
	salq	$7, %rcx
	cmpq	$0, hrdbf_wa_tab+34224(%rdx,%rcx)
	je	.L1313
	imulq	$160912, %r9, %r9
	movq	%rax, 119224(%rsi)
	call	hrdbf_app_order_sync
	movb	%r10b, hrdbf_wa_tab+38(%r9)
	ret
	.p2align 4,,10
	.p2align 3
.L1313:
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
	.section	.rodata.str1.1
.LC30:
	.string	"0123456789ABCDEF"
	.text
	.p2align 4
	.type	dhex, @function
dhex:
	movl	%esi, %eax
	subq	$16, %rsp
	leaq	32959(%rdi), %rcx
	shrl	$4, %eax
	movb	$0, 15(%rsp)
	movzbl	.LC30(%rax), %eax
	movb	%al, 14(%rsp)
	leaq	32800(%rdi), %rax
	cmpq	%rcx, %rax
	jnb	.L1343
	movq	%rax, %rdx
	jmp	.L1320
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1324:
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jnb	.L1322
.L1320:
	cmpb	$0, (%rdx)
	jne	.L1324
	cmpq	%rcx, %rdx
	jnb	.L1322
	leaq	14(%rsp), %rdi
	jmp	.L1323
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1326:
	movb	%r8b, (%rdx)
	addq	$1, %rdx
	addq	$1, %rdi
	cmpq	%rcx, %rdx
	jnb	.L1322
.L1323:
	movzbl	(%rdi), %r8d
	testb	%r8b, %r8b
	jne	.L1326
.L1322:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.LC30(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.L1327
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1330:
	addq	$1, %rax
	cmpq	%rcx, %rax
	jnb	.L1328
.L1327:
	cmpb	$0, (%rax)
	jne	.L1330
	cmpq	%rcx, %rax
	jnb	.L1328
	leaq	14(%rsp), %rdx
	jmp	.L1329
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1332:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.L1328
.L1329:
	movzbl	(%rdx), %esi
	testb	%sil, %sil
	jne	.L1332
.L1328:
	movb	$0, (%rax)
	addq	$16, %rsp
	ret
.L1343:
	movb	$0, 32800(%rdi)
	jmp	.L1328
	.size	dhex, .-dhex
	.p2align 4
	.type	hrdbf_app_view_active, @function
hrdbf_app_view_active:
	movl	hrdbf_wa_cur(%rip), %ecx
	movl	$1, %edx
	imulq	$160912, %rcx, %rax
	cmpq	$0, hrdbf_wa_tab+156800(%rax)
	jne	.L1344
	movl	hrdbf_wa_tab+156476(%rax), %edi
	testl	%edi, %edi
	je	.L1362
.L1344:
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1362:
	movl	hrdbf_app_set_del(%rip), %edx
	movl	hrdbf_wa_tab+119236(%rax), %r9d
	movl	hrdbf_wa_tab+119216(%rax), %esi
	testl	%edx, %edx
	jne	.L1363
	movq	%rsi, %r8
	salq	$4, %r8
	subq	%rsi, %r8
	salq	$7, %r8
	leaq	hrdbf_wa_tab(%rax,%r8), %rax
	movl	36140(%rax), %r8d
	testl	%r8d, %r8d
	je	.L1348
	movl	36100(%rax), %edi
.L1348:
	testl	%r9d, %r9d
	je	.L1344
.L1347:
	movq	%rsi, %r8
	imulq	$160912, %rcx, %rcx
	xorl	%edx, %edx
	salq	$4, %r8
	movq	%r8, %rax
	subq	%rsi, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rcx)
	je	.L1344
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
	jne	.L1344
	movl	50144(%rax), %eax
	xorl	%edx, %edx
	testl	%eax, %eax
	setne	%dl
	jmp	.L1344
	.p2align 4,,10
	.p2align 3
.L1363:
	xorl	%edx, %edx
	testl	%r9d, %r9d
	je	.L1344
	movq	%rsi, %rdx
	salq	$4, %rdx
	subq	%rsi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	$1, %edx
	cmpq	$0, 34224(%rax)
	jne	.L1344
	movl	36140(%rax), %edx
	testl	%edx, %edx
	je	.L1344
	movl	36100(%rax), %edi
	jmp	.L1347
	.size	hrdbf_app_view_active, .-hrdbf_app_view_active
	.p2align 4
	.globl	hrdbf_close
	.type	hrdbf_close, @function
hrdbf_close:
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
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rbp
	pushq	%rbx
	movzbl	12(%rsi), %eax
	testl	%eax, %eax
	je	.L1388
	movq	%rsi, %rbp
	movq	%rdi, %rcx
	xorl	%edx, %edx
	jmp	.L1367
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1368:
	addl	$1, %edx
	addq	$1, %rcx
	cmpl	%edx, %eax
	je	.L1388
.L1367:
	cmpb	$32, (%rcx)
	je	.L1368
	jmp	.L1370
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1387:
	movl	%ecx, %eax
.L1370:
	cmpl	%eax, %edx
	jnb	.L1369
	leal	-1(%rax), %esi
	cmpb	$32, (%rdi,%rsi)
	movq	%rsi, %rcx
	je	.L1387
.L1371:
	movabsq	$9223372036854775807, %r11
	movl	%edx, %ecx
	xorl	%r13d, %r13d
	movzbl	(%rdi,%rcx), %ecx
	leal	-43(%rcx), %esi
	andl	$253, %esi
	je	.L1411
.L1372:
	cmpl	%eax, %edx
	jnb	.L1393
	movl	%edx, %ecx
	subl	$1, %eax
	xorl	%r8d, %r8d
	xorl	%r10d, %r10d
	leaq	1(%rdi,%rcx), %r9
	subl	%edx, %eax
	leaq	(%rdi,%rcx), %rsi
	xorl	%edx, %edx
	movabsq	$-3689348814741910323, %rbx
	addq	%rax, %r9
	xorl	%edi, %edi
	jmp	.L1378
	.p2align 4,,10
	.p2align 3
.L1413:
	testl	%r8d, %r8d
	jne	.L1377
	addq	$1, %rsi
	movl	$1, %r8d
	cmpq	%r9, %rsi
	je	.L1412
.L1378:
	movzbl	(%rsi), %eax
	movq	%rax, %rcx
	cmpb	$46, %al
	je	.L1413
.L1377:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L1393
.L1414:
	movl	%eax, %r14d
	movq	%r11, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%rbx
	shrq	$3, %rdx
	cmpq	%rdi, %rdx
	jb	.L1398
	leaq	(%rdi,%rdi,4), %rax
	leaq	-48(%rcx,%rax,2), %rdi
	testl	%r8d, %r8d
	je	.L1395
	addq	$1, %rsi
	addl	$1, %r10d
	cmpq	%r9, %rsi
	je	.L1376
	movzbl	(%rsi), %ecx
	movzbl	%cl, %eax
	subl	$48, %eax
	cmpl	$9, %eax
	jbe	.L1414
.L1393:
	movl	$5, %eax
.L1365:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L1395:
	addq	$1, %rsi
	movl	$1, %edx
	cmpq	%r9, %rsi
	jne	.L1378
.L1412:
	movl	$5, %eax
	testl	%edx, %edx
	je	.L1365
.L1376:
	movzbl	13(%rbp), %ecx
	movl	$5, %eax
	cmpl	%r10d, %ecx
	jb	.L1365
	movabsq	$922337203685477580, %rsi
	leal	1(%r10), %eax
	cmpl	%ecx, %r10d
	jb	.L1380
	jmp	.L1415
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1417:
	leaq	(%rdi,%rdi,4), %rdi
	leal	1(%rax), %edx
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	je	.L1416
	movl	%edx, %eax
.L1380:
	cmpq	%rdi, %rsi
	jnb	.L1417
.L1398:
	popq	%rbx
	movl	$4, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L1369:
	cmpl	%edx, %eax
	jne	.L1371
	.p2align 4
	.p2align 3
.L1388:
	xorl	%edi, %edi
.L1366:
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
.L1411:
	addl	$1, %edx
	cmpb	$45, %cl
	jne	.L1372
	movl	$1, %r13d
	addq	$1, %r11
	jmp	.L1372
	.p2align 4,,10
	.p2align 3
.L1416:
	testl	%r13d, %r13d
	je	.L1366
.L1384:
	negq	%rdi
	jmp	.L1366
.L1415:
	testl	%r13d, %r13d
	je	.L1366
	movabsq	$-9223372036854775808, %rax
	cmpq	%rax, %rdi
	je	.L1366
	jmp	.L1384
	.size	hrdbf_number, .-hrdbf_number
	.p2align 4
	.type	nxnum_record, @function
nxnum_record:
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	movq	%rsi, %rdi
	pushq	%rbx
	movq	%rbp, %rsi
	movq	%rdx, %rbx
	subq	$16, %rsp
	leaq	8(%rsp), %rdx
	call	hrdbf_number
	testl	%eax, %eax
	je	.L1419
.L1421:
	addq	$16, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1419:
	movzbl	12(%rbp), %ecx
	leal	-1(%rcx), %r10d
	cmpl	$15, %r10d
	ja	.L1421
	movzbl	13(%rbp), %r8d
	testl	%r8d, %r8d
	jne	.L1444
.L1422:
	movq	8(%rsp), %rbp
	movl	%ecx, %r11d
	leaq	(%rbx,%r10), %rdi
	movabsq	$-3689348814741910323, %r9
	movq	%rbp, %r12
	negq	%r12
	cmovs	%rbp, %r12
	subl	%r8d, %r11d
	jmp	.L1426
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L1423:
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
	je	.L1425
.L1426:
	testl	%r8d, %r8d
	je	.L1423
.L1424:
	cmpl	%r11d, %ecx
	jne	.L1423
	movb	$46, (%rdi)
	subq	$1, %rdi
	subl	$1, %ecx
	jne	.L1424
	.p2align 4
	.p2align 3
.L1425:
	testq	%r12, %r12
	jne	.L1421
	testq	%rbp, %rbp
	js	.L1427
.L1430:
	addq	$16, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1444:
	leal	2(%r8), %eax
	cmpl	%eax, %ecx
	jnb	.L1422
	jmp	.L1421
	.p2align 4,,10
	.p2align 3
.L1427:
	leaq	1(%rbx,%r10), %rcx
	movl	$92, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L1429:
	movzbl	(%rbx), %eax
	cmpb	$46, %al
	je	.L1428
	movl	%esi, %edx
	subl	%eax, %edx
	movb	%dl, (%rbx)
.L1428:
	addq	$1, %rbx
	cmpq	%rbx, %rcx
	jne	.L1429
	jmp	.L1430
	.size	nxnum_record, .-nxnum_record
	.p2align 4
	.globl	hrdbf_top
	.type	hrdbf_top, @function
hrdbf_top:
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L1445
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%dl
	movzbl	%dl, %eax
	movb	%dl, %ah
	movw	%ax, 38(%rdi)
	xorl	%eax, %eax
.L1445:
	ret
	.size	hrdbf_top, .-hrdbf_top
	.p2align 4
	.globl	hrdbf_skip
	.type	hrdbf_skip, @function
hrdbf_skip:
	cmpb	$0, 40(%rdi)
	movq	%rdi, %rax
	movl	$6, %edx
	je	.L1448
	testq	%rsi, %rsi
	je	.L1450
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rcx
	jle	.L1451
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
.L1456:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.L1465
	movb	%dl, 39(%rax)
.L1450:
	xorl	%edx, %edx
.L1448:
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1451:
	movq	%rsi, %rdx
	negq	%rdx
	cmpq	%rcx, %rdx
	jb	.L1454
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.L1450
	.p2align 4,,10
	.p2align 3
.L1465:
	cmpq	24(%rax), %rdi
	setb	%dl
	movb	%dl, 39(%rax)
	jmp	.L1450
	.p2align 4,,10
	.p2align 3
.L1454:
	addq	%rcx, %rsi
	movq	%rsi, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.L1456
	.size	hrdbf_skip, .-hrdbf_skip
	.p2align 4
	.globl	hrdbf_get
	.type	hrdbf_get, @function
hrdbf_get:
	movl	$85, %eax
	movb	$0, 56(%rdx)
	movb	$0, 2(%rdx)
	movw	%ax, (%rdx)
	movq	$0, 8(%rdx)
	movq	$0, 16(%rdx)
	movl	$0, 40(%rdx)
	movq	$0, 64(%rdx)
	movb	$0, 24(%rdx)
	movq	$0x000000000, 32(%rdx)
	movq	$0, 48(%rdx)
	cmpb	$0, 40(%rdi)
	je	.L1505
	testl	%esi, %esi
	je	.L1557
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.L1557
	leal	-1(%rsi), %edx
	pushq	%rbx
	leaq	4(%rdx), %rsi
	salq	$4, %rdx
	salq	$4, %rsi
	addq	%rdi, %rdx
	movzwl	11(%rdi,%rsi), %ebx
	movw	%bx, (%rcx)
	movzbl	77(%rdx), %r10d
	movb	%r10b, 2(%rcx)
	movq	24(%rdi), %rdi
	movl	16(%rax), %r8d
	cmpq	%rdi, %r8
	jb	.L1469
	movzwl	34(%rax), %r8d
	subq	$1, %rdi
	movzwl	78(%rdx), %edx
	movq	(%rax), %r9
	imulq	%r8, %rdi
	movzwl	32(%rax), %r8d
	addq	%r8, %rdx
	addq	%rdx, %rdi
	addq	%r9, %rdi
	cmpb	$67, %bl
	je	.L1561
	movl	%ebx, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L1562
	movzbl	%bh, %esi
	cmpb	$77, %bl
	je	.L1563
	cmpb	$68, %bl
	je	.L1564
	cmpb	$73, %bl
	je	.L1565
	cmpb	$66, %bl
	je	.L1566
	subl	$61, %ebx
	cmpb	$23, %bl
	jbe	.L1567
.L1502:
	movzbl	(%rdi), %eax
	leal	-84(%rax), %edx
	cmpb	$37, %dl
	ja	.L1503
	movabsq	$141733920801, %rsi
	btq	%rdx, %rsi
	jnc	.L1504
	movb	$1, 56(%rcx)
	.p2align 4
	.p2align 3
.L1469:
	xorl	%esi, %esi
.L1466:
	movl	%esi, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L1557:
	xorl	%esi, %esi
	movl	%esi, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1505:
	movl	$6, %esi
	movl	%esi, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1561:
	movq	%rdi, 8(%rcx)
	jmp	.L1469
	.p2align 4,,10
	.p2align 3
.L1567:
	movq	$-8388618, %rax
	btq	%rbx, %rax
	jc	.L1502
	movl	(%rdi), %eax
	movl	4(%rdi), %edx
	salq	$32, %rax
	orq	%rdx, %rax
	movq	%rax, 48(%rcx)
	jmp	.L1469
	.p2align 4,,10
	.p2align 3
.L1565:
	cmpb	$4, %sil
	je	.L1568
	movq	(%rdi), %rax
	testb	%r10b, %r10b
	movl	$20, %edx
	movq	%rax, 16(%rcx)
	leal	21(%r10), %eax
	cmove	%edx, %eax
	movb	%al, 1(%rcx)
	jmp	.L1469
	.p2align 4,,10
	.p2align 3
.L1562:
	leaq	16(%rcx), %rdx
	addq	%rax, %rsi
	popq	%rbx
	jmp	hrdbf_number
	.p2align 4,,10
	.p2align 3
.L1566:
	movsd	(%rdi), %xmm2
	movzbl	%r10b, %edx
	movapd	%xmm2, %xmm0
	testb	%r10b, %r10b
	je	.L1494
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %dl
	je	.L1495
	mulsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	%edx, %eax
	je	.L1494
	.p2align 4
	.p2align 4
	.p2align 3
.L1495:
	mulsd	%xmm1, %xmm0
	addl	$2, %eax
	mulsd	%xmm1, %xmm0
	cmpl	%edx, %eax
	jne	.L1495
.L1494:
	comisd	.LC33(%rip), %xmm0
	movb	$20, 1(%rcx)
	ja	.L1496
	movsd	.LC34(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1496
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1569
	addsd	.LC35(%rip), %xmm0
.L1501:
	cvttsd2siq	%xmm0, %rax
	movq	%rax, 16(%rcx)
	jmp	.L1469
	.p2align 4,,10
	.p2align 3
.L1496:
	movb	$1, 24(%rcx)
	movsd	%xmm2, 32(%rcx)
	jmp	.L1469
	.p2align 4,,10
	.p2align 3
.L1563:
	xorl	%edx, %edx
	cmpb	$4, %sil
	je	.L1570
	.p2align 4
	.p2align 4
	.p2align 3
.L1474:
	cmpb	$32, (%rdi,%rdx)
	jne	.L1571
	addq	$1, %rdx
	cmpq	$10, %rdx
	jne	.L1474
	jmp	.L1469
	.p2align 4,,10
	.p2align 3
.L1564:
	leaq	8(%rdi), %rdx
	movq	%rdi, %rax
	.p2align 4
	.p2align 4
	.p2align 3
.L1486:
	cmpb	$32, (%rax)
	jne	.L1518
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1486
	jmp	.L1469
.L1571:
	leaq	1(%rdi,%rdx), %r10
	leaq	(%rdi,%rdx), %rsi
	movl	$9, %edi
	subl	%edx, %edi
	addq	%rdi, %r10
	xorl	%edi, %edi
	jmp	.L1476
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L1572:
	subl	$48, %edx
	leaq	(%rdi,%rdi,4), %rdi
	addq	$1, %rsi
	movslq	%edx, %rdx
	leaq	(%rdx,%rdi,2), %rdi
	cmpq	%rsi, %r10
	je	.L1475
.L1476:
	movzbl	(%rsi), %edx
	leal	-48(%rdx), %r8d
	cmpb	$9, %r8b
	jbe	.L1572
.L1526:
	movl	$5, %esi
	jmp	.L1466
.L1570:
	movl	(%rdi), %edi
.L1475:
	testq	%rdi, %rdi
	je	.L1469
	cmpb	$-11, (%r9)
	movq	56(%rax), %r8
	je	.L1573
	movq	%r8, %rdx
	shrq	$9, %rdx
	cmpq	%rdi, %rdx
	jb	.L1469
	salq	$9, %rdi
	cmpq	%r8, %rdi
	jnb	.L1469
	movq	48(%rax), %rdx
	movq	%rdi, %rax
	jmp	.L1481
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1483:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.L1482
.L1481:
	cmpb	$26, (%rdx,%rax)
	jne	.L1483
.L1482:
	addq	%rdi, %rdx
	subq	%rdi, %rax
	movq	%rdx, 8(%rcx)
	movq	%rax, 64(%rcx)
	jmp	.L1469
.L1568:
	movslq	(%rdi), %rax
	testb	%r10b, %r10b
	movl	$10, %edx
	movq	%rax, 16(%rcx)
	leal	11(%r10), %eax
	cmove	%edx, %eax
	movb	%al, 1(%rcx)
	jmp	.L1469
.L1504:
	andl	$-41, %eax
	cmpb	$70, %al
	je	.L1469
	jmp	.L1526
.L1503:
	movl	%eax, %edx
	andl	$-41, %edx
	cmpb	$70, %dl
	je	.L1469
	cmpb	$63, %al
	je	.L1469
	cmpb	$32, %al
	je	.L1469
	jmp	.L1526
	.p2align 4,,10
	.p2align 3
.L1518:
	xorl	%r8d, %r8d
	.p2align 5
	.p2align 4
	.p2align 3
.L1485:
	movzbl	(%rdi), %eax
	leal	-48(%rax), %esi
	cmpb	$9, %sil
	ja	.L1526
	leal	(%r8,%r8,4), %esi
	addq	$1, %rdi
	leal	-48(%rax,%rsi,2), %r8d
	cmpq	%rdx, %rdi
	jne	.L1485
	movl	%r8d, %edi
	movl	%r8d, %r9d
	imulq	$1374389535, %rdi, %rdx
	shrq	$37, %rdx
	movl	%edx, %eax
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %esi
	movl	%edx, %eax
	imull	$100, %edx, %edx
	subl	%esi, %eax
	movl	$5, %esi
	subl	%edx, %r9d
	leal	-1(%rax), %edx
	cmpl	$11, %edx
	ja	.L1466
	cmpl	$9999, %r8d
	jbe	.L1466
	testl	%r9d, %r9d
	je	.L1466
	movzbl	days.2(%rdx), %r10d
	cmpl	$2, %eax
	je	.L1574
.L1487:
	movl	$5, %esi
	cmpl	%r9d, %r10d
	jb	.L1466
	movl	%r8d, 40(%rcx)
	jmp	.L1469
.L1569:
	subsd	.LC35(%rip), %xmm0
	jmp	.L1501
.L1573:
	movl	$1, %esi
	cmpq	$511, %r8
	jbe	.L1466
	movq	48(%rax), %r10
	movl	$5, %esi
	movzwl	6(%r10), %r9d
	rolw	$8, %r9w
	movzwl	%r9w, %r9d
	testq	%r9, %r9
	je	.L1466
	movq	%r8, %rax
	xorl	%edx, %edx
	divq	%r9
	cmpq	%rdi, %rax
	jb	.L1466
	imulq	%rdi, %r9
	cmpq	$511, %r9
	jbe	.L1526
	cmpq	%r9, %r8
	jb	.L1526
	subq	%r9, %r8
	cmpq	$7, %r8
	jbe	.L1466
	leaq	(%r10,%r9), %rax
	cmpb	$0, (%rax)
	jne	.L1516
	cmpb	$0, 1(%rax)
	jne	.L1516
	cmpb	$0, 2(%rax)
	jne	.L1516
	cmpb	$1, 3(%rax)
	jne	.L1516
	movl	4(%rax), %edx
	subq	$8, %r8
	bswap	%edx
	movl	%edx, %edx
	cmpq	%rdx, %r8
	jb	.L1526
	addq	$8, %rax
	movq	%rdx, 64(%rcx)
	movq	%rax, 8(%rcx)
	jmp	.L1469
	.p2align 4,,10
	.p2align 3
.L1574:
	movl	$3518437209, %eax
	imulq	%rax, %rdi
	movq	%rdi, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.L1487
	movl	$100, %edi
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%edi
	testl	%edx, %edx
	jne	.L1488
	movl	$400, %edi
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%edi
	testl	%edx, %edx
	jne	.L1487
.L1488:
	addl	$1, %r10d
	jmp	.L1487
.L1516:
	movl	$3, %esi
	jmp	.L1466
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.type	hrdbf_sort_compare, @function
hrdbf_sort_compare:
	testl	%r8d, %r8d
	je	.L1616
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
	jmp	.L1595
	.p2align 4,,10
	.p2align 3
.L1619:
	movq	112(%rsp), %rax
	cmpq	%rax, 32(%rsp)
	jl	.L1602
	jg	.L1601
.L1584:
	movq	(%rsp), %rax
	addq	$4, %r13
	cmpq	%rax, %r13
	je	.L1615
.L1595:
	movzwl	0(%r13), %r12d
	leaq	16(%rsp), %rdx
	movq	%r15, %rdi
	movq	%xmm3, 24(%r15)
	movl	%r12d, %esi
	call	hrdbf_get
	movzbl	17(%rsp), %ebx
	testl	%eax, %eax
	jne	.L1617
	movl	%r14d, %eax
	leaq	96(%rsp), %rdx
	movl	%r12d, %esi
	movq	%r15, %rdi
	movq	%rax, 24(%r15)
	call	hrdbf_get
	movq	%rbp, 24(%r15)
	testl	%eax, %eax
	jne	.L1611
	movzbl	16(%rsp), %eax
	cmpb	$67, %al
	je	.L1618
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L1619
	cmpb	$68, %al
	je	.L1620
	cmpb	$76, %al
	jne	.L1611
	movzbl	72(%rsp), %eax
	movzbl	152(%rsp), %edx
	cmpb	%dl, %al
	jb	.L1602
	cmpb	%al, %dl
	jnb	.L1584
.L1601:
	movl	$1, %eax
	jmp	.L1591
	.p2align 4,,10
	.p2align 3
.L1618:
	movzbl	%bl, %r10d
	testb	%bl, %bl
	je	.L1584
	movq	24(%rsp), %r11
	movq	104(%rsp), %r9
	xorl	%esi, %esi
	movzbl	3(%r13), %ebx
	jmp	.L1592
	.p2align 4,,10
	.p2align 3
.L1585:
	cmpl	%ecx, %edi
	jne	.L1588
	addq	$1, %rsi
	cmpl	%r10d, %esi
	jnb	.L1584
.L1592:
	movzbl	(%r11,%rsi), %edi
	movzbl	(%r9,%rsi), %ecx
	movl	%edi, %edx
	movl	%ecx, %eax
	testb	%bl, %bl
	je	.L1585
	jmp	.L1589
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L1621:
	addq	$1, %rsi
	cmpl	%r10d, %esi
	jnb	.L1584
	movzbl	(%r11,%rsi), %edi
	movzbl	(%r9,%rsi), %ecx
	movl	%edi, %edx
	movl	%ecx, %eax
.L1589:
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
	je	.L1621
.L1588:
	cmpl	%ecx, %edi
	sbbl	%eax, %eax
	orl	$1, %eax
.L1591:
	cmpb	$0, 2(%r13)
	je	.L1575
	negl	%eax
.L1575:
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
.L1620:
	movl	56(%rsp), %eax
	movl	136(%rsp), %edx
	cmpl	%edx, %eax
	jb	.L1602
	cmpl	%eax, %edx
	jnb	.L1584
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1611:
	movq	8(%rsp), %r15
.L1579:
	movl	$0, (%r15)
.L1615:
	xorl	%eax, %eax
	jmp	.L1575
	.p2align 4,,10
	.p2align 3
.L1617:
	movq	%r15, %rbx
	movq	8(%rsp), %r15
	movq	%rbp, 24(%rbx)
	jmp	.L1579
	.p2align 4,,10
	.p2align 3
.L1602:
	movl	$-1, %eax
	jmp	.L1591
.L1616:
	xorl	%eax, %eax
	ret
	.size	hrdbf_sort_compare, .-hrdbf_sort_compare
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L1622
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rax, %rcx
	jb	.L1624
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.L1624:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.L1622:
	ret
	.size	hrdbf_deleted, .-hrdbf_deleted
	.section	.rodata.str1.8
	.align 8
.LC36:
	.string	"' numeric content overflows int64"
	.align 8
.LC37:
	.string	"' content is not valid for its type"
	.align 8
.LC38:
	.string	"file has fewer than the 33 header bytes"
	.section	.rodata.str1.1
.LC39:
	.string	"version byte 0x"
	.section	.rodata.str1.8
	.align 8
.LC40:
	.string	" is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)"
	.section	.rodata.str1.1
.LC41:
	.string	"invalid FPT header"
.LC42:
	.string	"implausible header length "
.LC43:
	.string	" or record length "
.LC44:
	.string	" for file size "
.LC45:
	.string	"field descriptor "
	.section	.rodata.str1.8
	.align 8
.LC46:
	.string	" truncated before end of header"
	.align 8
.LC47:
	.string	"more than 2046 field descriptors"
	.section	.rodata.str1.1
.LC48:
	.string	" has an empty name"
.LC49:
	.string	"duplicate field name '"
.LC50:
	.string	"'"
.LC51:
	.string	"field '"
.LC52:
	.string	"' has zero width"
.LC53:
	.string	"C field '"
.LC54:
	.string	"' declares decimals"
.LC55:
	.string	"N field '"
.LC56:
	.string	"' width "
.LC57:
	.string	" / decimals "
.LC58:
	.string	" outside supported range"
.LC59:
	.string	"F field '"
.LC60:
	.string	"L field '"
	.section	.rodata.str1.8
	.align 8
.LC61:
	.string	"' width must be 1 with no decimals"
	.section	.rodata.str1.1
.LC62:
	.string	"D field '"
	.section	.rodata.str1.8
	.align 8
.LC63:
	.string	"' width must be 8 with no decimals"
	.section	.rodata.str1.1
.LC64:
	.string	"M field '"
	.section	.rodata.str1.8
	.align 8
.LC65:
	.string	"' width must be 4 or 10 with no decimals"
	.section	.rodata.str1.1
.LC66:
	.string	"I field '"
	.section	.rodata.str1.8
	.align 8
.LC67:
	.string	"' width must be 4 or 8 with no more than 17 decimals (binary integer)"
	.section	.rodata.str1.1
.LC68:
	.string	"B field '"
	.section	.rodata.str1.8
	.align 8
.LC69:
	.string	"' width must be 8 with no more than 17 decimals (IEEE double)"
	.section	.rodata.str1.1
.LC70:
	.string	"timestamp field '"
	.section	.rodata.str1.8
	.align 8
.LC71:
	.string	"' width must be 8 (Julian day plus milliseconds)"
	.align 8
.LC72:
	.string	"modification stamp must have width 8, decimals 0 and flag 4"
	.section	.rodata.str1.1
.LC73:
	.string	"' has unsupported type '"
	.section	.rodata.str1.8
	.align 8
.LC74:
	.string	"' (only C/N/D/L/F/I/B/@/T/=, no memo)"
	.align 8
.LC75:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.LC76:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata.str1.1
.LC77:
	.string	"table declares no fields"
	.section	.rodata.str1.8
	.align 8
.LC78:
	.string	"field widths plus delete flag sum to "
	.section	.rodata.str1.1
.LC79:
	.string	" but header record length is "
	.section	.rodata.str1.8
	.align 8
.LC80:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata.str1.1
.LC81:
	.string	"header record count "
.LC82:
	.string	" exceeds the "
.LC83:
	.string	" records physically present"
	.section	.rodata.str1.8
	.align 8
.LC84:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata.str1.1
.LC85:
	.string	"record "
.LC86:
	.string	" has delete flag 0x"
.LC87:
	.string	" (expected space or '*')"
.LC88:
	.string	" field '"
	.section	.rodata.str1.8
	.align 8
.LC89:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata.str1.1
.LC90:
	.string	" inside a deleted record"
	.text
	.p2align 4
	.globl	hrdbf_open_memo
	.type	hrdbf_open_memo, @function
hrdbf_open_memo:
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
	jbe	.L1746
	movzbl	(%rsi), %eax
	movq	%rsi, %rbp
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.L1630
	cmpb	$-125, %al
	setne	%cl
	cmpb	$-11, %al
	setne	%dl
	testb	%dl, %cl
	jne	.L1693
	testq	%r13, %r13
	je	.L1693
	cmpb	$-11, %al
	jne	.L1630
	cmpq	$511, %r8
	jbe	.L1634
	cmpb	$0, 6(%r13)
	jne	.L1630
	cmpb	$0, 7(%r13)
	je	.L1634
	.p2align 4
	.p2align 3
.L1630:
	movq	%r13, hrdbf_open_tmp+48(%rip)
	movq	%r8, hrdbf_open_tmp+56(%rip)
	movzwl	8(%rbp), %r14d
	movw	%r14w, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rbp), %edx
	movw	%dx, hrdbf_open_tmp+34(%rip)
	movl	4(%rbp), %edi
	movl	%edi, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %r14w
	jbe	.L1635
	movzwl	%r14w, %r9d
	cmpq	%r9, %r12
	jb	.L1635
	testl	%edx, %edx
	je	.L1635
	movq	%r9, %rax
	movl	$1, %ecx
	movl	%edi, 40(%rsp)
	leaq	32(%rbp), %r10
	andl	$65504, %eax
	movw	%r14w, 32(%rsp)
	movq	%rax, 16(%rsp)
	movl	$32, %eax
	movw	%dx, 38(%rsp)
	movq	%rax, %rdi
	movl	%edx, 48(%rsp)
	movl	%ecx, %edx
.L1672:
	cmpb	$13, (%r10)
	je	.L1747
	movq	16(%rsp), %rax
	cmpq	%rax, %rdi
	je	.L1748
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.L1749
	leal	1(%rax), %r14d
	movq	%rax, %rcx
	movq	%rax, 24(%rsp)
	movzwl	%ax, %r15d
	movw	%r14w, hrdbf_open_tmp+36(%rip)
	salq	$4, %rcx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L1644:
	movzbl	(%r10,%rax), %esi
	movb	%sil, hrdbf_open_tmp+64(%rcx,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1644
	movq	%r15, %rax
	salq	$4, %rax
	cmpb	$0, hrdbf_open_tmp+64(%rax)
	je	.L1750
	xorl	%r11d, %r11d
	movzwl	%r14w, %r14d
	xorl	%esi, %esi
	addl	$1, %r11d
	cmpl	%r14d, %r11d
	jnb	.L1751
	.p2align 4
	.p2align 3
.L1691:
	movl	%edx, 8(%rsp)
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L1649:
	movzbl	hrdbf_open_tmp+64(%rax,%rcx), %edx
	cmpb	%dl, hrdbf_open_tmp+64(%rax,%rsi)
	jne	.L1752
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1649
	movq	%rbx, %rdi
	movl	$.LC49, %esi
	call	dset
	movq	24(%rsp), %rax
	movq	%rbx, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call	dname
	movl	$.LC50, %esi
	call	dcat
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1635:
	movl	$.LC42, %esi
	movq	%rbx, %rdi
	call	dset
	movzwl	hrdbf_open_tmp+32(%rip), %esi
	movq	%rbx, %rdi
	call	ddec
	movl	$.LC43, %esi
	movq	%rbx, %rdi
	call	dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbx, %rdi
	call	ddec
	movl	$.LC44, %esi
	movq	%rbx, %rdi
	call	dcat
	movq	%r12, %rsi
	movq	%rbx, %rdi
	call	ddec
.L1629:
	movl	$1, %eax
.L1627:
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
.L1752:
	addl	$1, %r11d
	movl	8(%rsp), %edx
	addq	$16, %rsi
	cmpl	%r14d, %r11d
	jb	.L1691
.L1751:
	movq	%r15, %rax
	movzbl	11(%r10), %esi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %r11
	movb	%sil, 11(%r11)
	movzbl	16(%r10), %eax
	movb	%al, 12(%r11)
	movzbl	17(%r10), %r14d
	movw	%dx, 14(%r11)
	movb	%r14b, 13(%r11)
	testb	%al, %al
	je	.L1753
	cmpb	$67, %sil
	je	.L1754
	cmpb	$78, %sil
	je	.L1755
	cmpb	$70, %sil
	je	.L1756
	cmpb	$76, %sil
	je	.L1757
	cmpb	$68, %sil
	je	.L1758
	cmpb	$77, %sil
	je	.L1759
	cmpb	$73, %sil
	je	.L1760
	cmpb	$66, %sil
	je	.L1761
	cmpb	$64, %sil
	je	.L1699
	cmpb	$84, %sil
	je	.L1699
	cmpb	$61, %sil
	jne	.L1661
	salq	$4, %r15
	cmpw	$8, hrdbf_open_tmp+76(%r15)
	jne	.L1669
	cmpb	$4, 18(%r10)
	je	.L1652
.L1669:
	movl	$.LC72, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1746:
	movl	$.LC38, %esi
	call	dset
	jmp	.L1629
.L1693:
	movl	$.LC39, %esi
	movq	%rbx, %rdi
	call	dset
	movzbl	0(%rbp), %esi
	movq	%rbx, %rdi
	call	dhex
	movl	$.LC40, %esi
	movq	%rbx, %rdi
	call	dcat
	movl	$2, %eax
	jmp	.L1627
.L1634:
	movl	$.LC41, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1629
.L1754:
	testb	%r14b, %r14b
	jne	.L1762
.L1652:
	addl	%eax, %edx
	cmpl	$65535, %edx
	ja	.L1763
	addq	$32, %rdi
	addq	$32, %r10
	cmpq	%r9, %rdi
	jb	.L1672
	movl	$.LC76, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1629
.L1756:
	cmpb	$17, %r14b
	ja	.L1695
	cmpb	%al, %r14b
	jb	.L1652
.L1695:
	movl	$.LC59, %esi
.L1745:
	movq	%rbx, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC56, %esi
	call	dcat
	movq	%r15, %rax
	movq	%rbx, %rdi
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+76(%rax), %esi
	leaq	hrdbf_open_tmp+64(%rax), %r10
	call	ddec
	movl	$.LC57, %esi
	movq	%rbx, %rdi
	call	dcat
	movzbl	13(%r10), %esi
	movq	%rbx, %rdi
	call	ddec
	movl	$.LC58, %esi
	movq	%rbx, %rdi
	call	dcat
.L1643:
	movl	$4, %eax
	jmp	.L1627
.L1755:
	cmpb	$17, %r14b
	ja	.L1694
	cmpb	%al, %r14b
	jb	.L1652
.L1694:
	movl	$.LC55, %esi
	jmp	.L1745
	.p2align 4,,10
	.p2align 3
.L1757:
	cmpw	$1, 12(%r11)
	je	.L1652
	movq	%rbx, %rdi
	movl	$.LC60, %esi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC61, %esi
	call	dcat
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1758:
	cmpw	$8, 12(%r11)
	je	.L1652
	movq	%rbx, %rdi
	movl	$.LC62, %esi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC63, %esi
	call	dcat
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1748:
	movq	%rbx, %rdi
	movl	$.LC45, %esi
	call	dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbx, %rdi
	leaq	1(%rax), %rsi
	call	ddec
	movl	$.LC46, %esi
	movq	%rbx, %rdi
	call	dcat
	jmp	.L1629
.L1749:
	movl	$.LC47, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1643
.L1750:
	movq	%rbx, %rdi
	movl	$.LC45, %esi
	call	dset
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movq	%rbx, %rdi
	call	ddec
	movl	$.LC48, %esi
	movq	%rbx, %rdi
	call	dcat
	jmp	.L1629
.L1747:
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movl	%edx, %ecx
	movq	%rdi, %rsi
	movzwl	32(%rsp), %r14d
	movzwl	38(%rsp), %r15d
	movl	40(%rsp), %edi
	movw	%ax, 16(%rsp)
	movl	48(%rsp), %edx
	testw	%ax, %ax
	je	.L1764
	movq	%rsi, %rax
	addq	$1, %rax
	cmpl	%ecx, %edx
	je	.L1674
	jmp	.L1765
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1675:
	addq	$1, %rax
	cmpb	$0, -1(%rbp,%rax)
	jne	.L1766
.L1674:
	cmpq	%r9, %rax
	jb	.L1675
	movq	%r12, %rax
	movl	%ecx, %r10d
	xorl	%edx, %edx
	movl	%edi, %esi
	subq	%r9, %rax
	divq	%r10
	cmpq	%rsi, %rax
	jb	.L1767
	movq	%rsi, %rax
	imulq	%r10, %rax
	addq	%r9, %rax
	cmpq	%rax, %r12
	je	.L1677
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.L1678
	cmpb	$26, 0(%rbp,%rax)
	je	.L1677
.L1678:
	movl	$.LC84, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1759:
	testq	%r13, %r13
	je	.L1661
	cmpb	$4, %al
	setne	%r11b
	cmpb	$10, %al
	setne	%sil
	testb	%sil, %r11b
	jne	.L1696
	testb	%r14b, %r14b
	je	.L1652
.L1696:
	movq	%rbx, %rdi
	movl	$.LC64, %esi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC65, %esi
	call	dcat
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1760:
	leal	-4(%rax), %esi
	andl	$251, %esi
	jne	.L1697
	cmpb	$17, %r14b
	jbe	.L1652
.L1697:
	movq	%rbx, %rdi
	movl	$.LC66, %esi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC67, %esi
	call	dcat
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1699:
	cmpb	$8, %al
	je	.L1652
	movq	%rbx, %rdi
	movl	$.LC70, %esi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC71, %esi
	call	dcat
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1761:
	cmpb	$8, %al
	jne	.L1698
	cmpb	$17, %r14b
	jbe	.L1652
.L1698:
	movq	%rbx, %rdi
	movl	$.LC68, %esi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC69, %esi
	call	dcat
	jmp	.L1629
	.p2align 4,,10
	.p2align 3
.L1753:
	movq	%rbx, %rdi
	movl	$.LC51, %esi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC52, %esi
	call	dcat
	jmp	.L1629
.L1763:
	movl	$.LC75, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1643
.L1762:
	movl	$.LC53, %esi
	movq	%rbx, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call	dname
	movl	$.LC54, %esi
	call	dcat
.L1653:
	movl	$3, %eax
	jmp	.L1627
.L1765:
	movq	%rbx, %rdi
	movl	$.LC78, %esi
	call	dset
	movl	%ecx, %esi
	movq	%rbx, %rdi
	call	ddec
	movq	%rbx, %rdi
	movl	$.LC79, %esi
	call	dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbx, %rdi
	call	ddec
	jmp	.L1629
.L1764:
	movl	$.LC77, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1629
.L1766:
	movl	$.LC80, %esi
	movq	%rbx, %rdi
	call	dset
	jmp	.L1629
.L1767:
	movq	%rbx, %rdi
	movl	$.LC81, %esi
	call	dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbx, %rdi
	call	ddec
	movq	%rbx, %rdi
	movl	$.LC82, %esi
	call	dcat
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%r12, %rax
	movq	%rbx, %rdi
	movzwl	hrdbf_open_tmp+34(%rip), %ecx
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %rsi
	call	ddec
	movl	$.LC83, %esi
	movq	%rbx, %rdi
	call	dcat
	jmp	.L1629
.L1677:
	testl	%edi, %edi
	movq	%rbp, hrdbf_open_tmp(%rip)
	sete	%al
	movq	%r12, hrdbf_open_tmp+8(%rip)
	movzbl	%al, %edx
	movb	$1, hrdbf_open_tmp+40(%rip)
	movq	$1, hrdbf_open_tmp+24(%rip)
	movb	%al, %dh
	leaq	0(%rbp,%r9), %rax
	xorl	%r9d, %r9d
	movq	%rax, 24(%rsp)
	movzwl	16(%rsp), %eax
	movw	%dx, hrdbf_open_tmp+38(%rip)
	movl	%eax, 32(%rsp)
	testq	%rsi, %rsi
	je	.L1688
	movq	%rbx, 8(%rsp)
	movq	%r13, %r11
	movq	%rsi, %r13
	movw	%r15w, 38(%rsp)
	movl	%r14d, %r15d
	movq	%r10, %r14
	movq	%r12, %r10
	movq	%rbp, 40(%rsp)
	movq	%r9, %rbp
.L1687:
	movq	24(%rsp), %rax
	addq	$1, %rbp
	movzbl	(%rax), %r12d
	cmpb	$32, %r12b
	je	.L1681
	cmpb	$42, %r12b
	jne	.L1768
.L1681:
	movq	%rbp, hrdbf_open_tmp+24(%rip)
	movl	$1, %esi
	movl	%edi, %ebx
	movw	%dx, 48(%rsp)
.L1686:
	leaq	80(%rsp), %rdx
	movl	$hrdbf_open_tmp, %edi
	movq	%r8, 72(%rsp)
	movq	%r11, 64(%rsp)
	movq	%r10, 56(%rsp)
	movl	%esi, 52(%rsp)
	call	hrdbf_get
	movl	52(%rsp), %esi
	movq	56(%rsp), %r10
	testl	%eax, %eax
	movq	64(%rsp), %r11
	movq	72(%rsp), %r8
	jne	.L1769
	addl	$1, %esi
	cmpl	%esi, 32(%rsp)
	jnb	.L1686
	addq	%r14, 24(%rsp)
	movzwl	48(%rsp), %edx
	movl	%ebx, %edi
	cmpq	%rbp, %r13
	jne	.L1687
	movl	%r15d, %r14d
	movq	8(%rsp), %rbx
	movq	40(%rsp), %rbp
	movq	%r10, %r12
	movzwl	38(%rsp), %r15d
	movq	%r11, %r13
.L1688:
	movzwl	16(%rsp), %eax
	movw	%r14w, 32(%rbx)
	xorl	%ecx, %ecx
	movq	$1, hrdbf_open_tmp+24(%rip)
	movw	%r15w, 34(%rbx)
	movq	%rbp, (%rbx)
	movq	%r12, 8(%rbx)
	movl	%edi, 16(%rbx)
	movq	$1, 24(%rbx)
	movw	%dx, 38(%rbx)
	movq	%r13, 48(%rbx)
	movq	%r8, 56(%rbx)
	movw	%ax, 36(%rbx)
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movl	$75, %eax
.L1680:
	cmpl	%esi, %ecx
	jnb	.L1770
	leaq	-11(%rax), %rdx
.L1689:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, (%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L1689
	movzwl	hrdbf_open_tmp(%rax), %edx
	addl	$1, %ecx
	movw	%dx, (%rbx,%rax)
	movzbl	hrdbf_open_tmp+2(%rax), %edx
	movb	%dl, 2(%rbx,%rax)
	movzwl	hrdbf_open_tmp+3(%rax), %edx
	movw	%dx, 3(%rbx,%rax)
	addq	$16, %rax
	jmp	.L1680
.L1769:
	movq	8(%rsp), %rbx
	movl	%esi, 24(%rsp)
	movl	$.LC85, %esi
	movl	%r12d, %r11d
	movl	%eax, 16(%rsp)
	movq	%rbx, %rdi
	call	dset
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call	ddec
	movl	$.LC88, %esi
	movq	%rbx, %rdi
	call	dcat
	movl	24(%rsp), %ecx
	movq	%rbx, %rdi
	leal	3(%rcx), %esi
	leal	-1(%rcx), %ebp
	salq	$4, %rsi
	addq	$hrdbf_open_tmp, %rsi
	call	dname
	movl	16(%rsp), %eax
	movl	$.LC37, %esi
	cmpl	$4, %eax
	jne	.L1683
	movl	$.LC36, %esi
.L1683:
	movq	%rbx, %rdi
	movl	%eax, 8(%rsp)
	call	dcat
	movl	%ebp, %edx
	movl	8(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, hrdbf_open_tmp+75(%rdx)
	je	.L1771
.L1684:
	cmpb	$42, %r11b
	jne	.L1627
	movl	$.LC90, %esi
	movq	%rbx, %rdi
	movl	%eax, 8(%rsp)
	call	dcat
	movl	8(%rsp), %eax
	jmp	.L1627
.L1661:
	movl	$.LC51, %esi
	movq	%rbx, %rdi
	call	dset
	movq	24(%rsp), %rax
	movq	%rbx, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call	dname
	movl	$.LC73, %esi
	call	dcat
	movq	%r15, %rax
	movb	$0, 81(%rsp)
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+75(%rax), %eax
	leal	-32(%rax), %edx
	cmpb	$94, %dl
	jbe	.L1670
	movl	$63, %eax
.L1670:
	leaq	80(%rsp), %rsi
	movq	%rbx, %rdi
	movb	%al, 80(%rsp)
	call	dcat
	movl	$.LC74, %esi
	movq	%rbx, %rdi
	call	dcat
	jmp	.L1653
.L1770:
	movb	$1, 40(%rbx)
	xorl	%eax, %eax
	jmp	.L1627
.L1768:
	movq	8(%rsp), %rbx
	movl	$.LC85, %esi
	movq	%rbx, %rdi
	call	dset
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call	ddec
	movl	$.LC86, %esi
	movq	%rbx, %rdi
	call	dcat
	movzbl	%r12b, %esi
	movq	%rbx, %rdi
	call	dhex
	movl	$.LC87, %esi
	movq	%rbx, %rdi
	call	dcat
	movl	$5, %eax
	jmp	.L1627
.L1771:
	movl	$.LC89, %esi
	movq	%rbx, %rdi
	call	dcat
	movl	8(%rsp), %eax
	jmp	.L1684
	.size	hrdbf_open_memo, .-hrdbf_open_memo
	.p2align 4
	.globl	hrdbf_open
	.type	hrdbf_open, @function
hrdbf_open:
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp	hrdbf_open_memo
	.size	hrdbf_open, .-hrdbf_open
	.p2align 4
	.type	hrdbf_file_refresh_locked, @function
hrdbf_file_refresh_locked:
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
	call	hrdbf_refresh_bytes.constprop.0
	testq	%rax, %rax
	je	.L1775
	movq	32960(%rbp), %rdx
	movzbl	(%rax), %esi
	movq	%rax, %rbx
	movq	(%rsp), %r12
	cmpb	(%rdx), %sil
	jne	.L1778
	movzbl	28(%rax), %eax
	cmpb	28(%rdx), %al
	jne	.L1778
	cmpb	$1, %al
	ja	.L1778
	movzwl	32(%rbp), %ecx
	cmpq	%rcx, %r12
	jb	.L1778
	movl	$8, %eax
.L1781:
	movzbl	(%rdx,%rax), %edi
	cmpb	%dil, (%rbx,%rax)
	jne	.L1778
	addq	$1, %rax
	cmpq	$12, %rax
	jne	.L1781
	cmpq	$32, %rcx
	jbe	.L1782
	movl	$32, %eax
	jmp	.L1785
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1783:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L1782
.L1785:
	movzbl	(%rdx,%rax), %edi
	cmpb	%dil, (%rbx,%rax)
	je	.L1783
	.p2align 4
	.p2align 3
.L1778:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L1775:
	movl	$7, %r8d
.L1773:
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
.L1782:
	movl	16(%rbp), %eax
	cmpl	%eax, 4(%rbx)
	jb	.L1778
	cmpb	$-125, %sil
	je	.L1798
	cmpb	$-11, %sil
	je	.L1798
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
.L1787:
	movq	%rbx, %rsi
	movq	%rbp, %rdi
	movq	%r15, %rcx
	movq	%r12, %rdx
	call	hrdbf_open_memo
	movq	32968(%rbp), %rsi
	movq	32960(%rbp), %rdi
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1805
	movl	$11, %r9d
	xorl	%edx, %edx
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	(%rsp), %rax
	movq	32976(%rbp), %rdi
	movq	%rbx, 32960(%rbp)
	movq	%rax, 32968(%rbp)
	testq	%rdi, %rdi
	je	.L1793
	movq	32984(%rbp), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L1793:
	movq	8(%rsp), %rax
	movl	16(%rbp), %esi
	movq	%r15, 32976(%rbp)
	movq	%rax, 32984(%rbp)
	movl	%r13d, %eax
	movq	%rsi, %rdx
	movzbl	%ah, %ecx
	testb	%ah, %ah
	jne	.L1794
	cmpq	%r14, %rsi
	jnb	.L1795
.L1794:
	leaq	1(%rsi), %r14
	movl	$1, %ecx
.L1795:
	testb	%r13b, %r13b
	movq	%r14, 24(%rbp)
	setne	%al
	testl	%edx, %edx
	movb	%cl, 39(%rbp)
	sete	%dl
	orl	%edx, %eax
	movb	%al, 38(%rbp)
	jmp	.L1773
	.p2align 4,,10
	.p2align 3
.L1798:
	cmpb	$0, 34056(%rbp)
	je	.L1778
	movq	34048(%rbp), %rdi
	leaq	8(%rsp), %rdx
	movl	$512, %esi
	call	hrdbf_refresh_bytes.constprop.0
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1790
	movq	8(%rsp), %r8
	jmp	.L1787
.L1805:
	movq	32984(%rbp), %r8
	movq	32976(%rbp), %rcx
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	movq	%rbp, %rdi
	call	hrdbf_open_memo
	movl	$11, %r8d
	xorl	%edx, %edx
	movq	%rbx, %rdi
	movq	%r14, 24(%rbp)
	movq	%r8, %rax
	movq	%r12, %rsi
	movw	%r13w, 38(%rbp)
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%r15, %r15
	je	.L1775
	movq	8(%rsp), %rsi
	movq	%r8, %rax
	movq	%r15, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L1775
.L1790:
	movl	$11, %eax
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r15, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L1775
	.size	hrdbf_file_refresh_locked, .-hrdbf_file_refresh_locked
	.p2align 4
	.globl	hrv_date
	.type	hrv_date, @function
hrv_date:
	movl	%edi, %edi
	movl	$11, %eax
	movq	%rdi, %rdx
	ret
	.size	hrv_date, .-hrv_date
	.p2align 4
	.globl	hrv_number
	.type	hrv_number, @function
hrv_number:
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
	movzbl	%dil, %edx
	cmpb	$12, %dil
	jbe	.L1826
	movl	$4, %eax
	cmpl	$17, %edx
	jne	.L1808
.L1826:
	cmpl	$12, %edx
	je	.L1833
	cmpl	$5, %edx
	je	.L1812
	shrq	$8, %rdi
	movl	$4, %eax
	jne	.L1834
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.L1808
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.L1808
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L1808
	movabsq	$3777893186295716171, %rax
	mulq	%rsi
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.L1808
	movabsq	$2951479051793528259, %rdi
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
	je	.L1825
	cmpl	$11, %edx
	ja	.L1825
	movl	days.1(,%rdx,4), %eax
	cmpq	$2, %rdi
	je	.L1835
.L1814:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1833:
	movq	%rdi, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	jne	.L1808
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.L1836
.L1808:
	ret
	.p2align 4,,10
	.p2align 3
.L1812:
	movabsq	$-9223372036854775803, %rax
	cmpq	%rax, %rdi
	setne	%al
	shrq	$63, %rdi
	andl	%edi, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1836:
	testb	$-1, %dh
	jne	.L1808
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
.L1834:
	ret
	.p2align 4,,10
	.p2align 3
.L1825:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1835:
	testb	$3, %cl
	jne	.L1814
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.L1815
	addl	$1, %eax
	jmp	.L1814
.L1815:
	rorl	$4, %ecx
	xorl	%edx, %edx
	cmpl	$10737418, %ecx
	setbe	%dl
	addl	%edx, %eax
	jmp	.L1814
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
	movzbl	%dil, %eax
	movl	$63, %edx
	cmpb	$17, %dil
	ja	.L1837
	movzbl	CSWTCH.1949(%rax), %edx
.L1837:
	movl	%edx, %eax
	ret
	.size	hrv_valtype, .-hrv_valtype
	.p2align 4
	.globl	hrv_i64
	.type	hrv_i64, @function
hrv_i64:
	pushq	%rbx
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	movzbl	%dil, %ebx
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1845
	cmpl	$12, %ebx
	je	.L1852
	testl	%ebx, %ebx
	je	.L1843
	cmpl	$9, %ebx
	je	.L1843
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L1852:
	testl	$65280, %r9d
	jne	.L1853
.L1843:
	movq	%r10, (%r11)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L1845:
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L1853:
	movl	$2, %eax
	popq	%rbx
	ret
	.size	hrv_i64, .-hrv_i64
	.p2align 4
	.globl	hrv_equal
	.type	hrv_equal, @function
hrv_equal:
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
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1854
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1873
	movzbl	%r9b, %r14d
	movzbl	%bl, %r13d
	cmpb	$11, %r9b
	jne	.L1856
	cmpl	$11, %r13d
	jne	.L1856
.L1869:
	xorl	%eax, %eax
	cmpq	%r11, %rbp
	sete	%al
	movl	%eax, (%r12)
.L1854:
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
.L1856:
	cmpl	$1, %r14d
	je	.L1874
	cmpl	$1, %r13d
	je	.L1874
	cmpl	$3, %r14d
	jne	.L1860
	cmpl	$3, %r13d
	jne	.L1860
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
.L1860:
	movq	%r9, %rdi
	movq	%r11, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1862
	cmpl	$12, %r14d
	je	.L1894
	testl	%r14d, %r14d
	je	.L1865
	cmpl	$9, %r14d
	je	.L1865
.L1862:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r11, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1895
.L1871:
	movl	$1, %r10d
	jmp	.L1854
	.p2align 4,,10
	.p2align 3
.L1894:
	testl	$65280, %r9d
	jne	.L1862
.L1865:
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1862
	cmpl	$12, %r13d
	je	.L1896
	testl	%r13d, %r13d
	je	.L1869
	cmpl	$9, %r13d
	jne	.L1862
	jmp	.L1869
	.p2align 4,,10
	.p2align 3
.L1873:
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
.L1874:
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
.L1896:
	testb	$-1, %bh
	je	.L1869
	jmp	.L1862
	.p2align 4,,10
	.p2align 3
.L1895:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1871
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmove	%edx, %eax
	movl	%eax, (%r12)
	jmp	.L1854
	.size	hrv_equal, .-hrv_equal
	.p2align 4
	.globl	hrv_compare
	.type	hrv_compare, @function
hrv_compare:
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
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1897
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1911
	movq	%r9, %rdi
	movq	%r11, %rsi
	movzbl	%r9b, %r13d
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1899
	cmpl	$12, %r13d
	je	.L1921
	testl	%r13d, %r13d
	je	.L1901
	cmpl	$9, %r13d
	je	.L1901
.L1899:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r11, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1922
.L1907:
	movl	$1, %r10d
.L1897:
	addq	$40, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1921:
	testl	$65280, %r9d
	jne	.L1899
.L1901:
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1899
	movzbl	%bl, %eax
	cmpb	$12, %bl
	je	.L1923
	testl	%eax, %eax
	je	.L1904
	cmpl	$9, %eax
	jne	.L1899
	jmp	.L1904
	.p2align 4,,10
	.p2align 3
.L1911:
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
.L1923:
	testb	$-1, %bh
	jne	.L1899
.L1904:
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
.L1922:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1907
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rax
	comisd	%xmm1, %xmm0
	ja	.L1908
	xorl	%eax, %eax
	comisd	%xmm0, %xmm1
	seta	%al
.L1908:
	movq	%rax, (%r12)
	jmp	.L1897
	.size	hrv_compare, .-hrv_compare
	.p2align 4
	.globl	hrv_empty
	.type	hrv_empty, @function
hrv_empty:
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1928
	movzbl	%r9b, %ecx
	cmpb	$17, %r9b
	ja	.L1930
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.L1926
	cmpl	$1, %ecx
	jne	.L1930
	movl	$1, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1926:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1930:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1928:
	movl	$4, %eax
	ret
	.size	hrv_empty, .-hrv_empty
	.p2align 4
	.globl	hrv_render
	.type	hrv_render, @function
hrv_render:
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
	call	hrv_validate
	movl	$4, %r8d
	testl	%eax, %eax
	jne	.L1931
	movl	%eax, %r8d
	movq	%r10, %rcx
	cmpl	$11, %r12d
	je	.L1989
	cmpl	$12, %r12d
	jne	.L1958
	movl	%ebx, %r14d
	movl	$1, %esi
	movzbl	%bh, %ebx
	movabsq	$-3689348814741910323, %r12
	shrl	$16, %r14d
	negq	%rcx
	leaq	-1(%rsp), %r13
	cmovs	%r10, %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.L1939:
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
	ja	.L1939
	movl	%edx, %r12d
	cmpl	%edx, %ebx
	jb	.L1990
	movl	$1, %ecx
.L1940:
	leal	1(%rcx,%rbx), %eax
.L1941:
	movq	%r10, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rdx, %r11
	jb	.L1942
	movq	%rdx, 0(%rbp)
	cmpl	%eax, %r14d
	jb	.L1991
	subl	%eax, %r14d
	movq	%r9, %rax
	movl	%r14d, %edx
	addq	%r9, %rdx
	testl	%r14d, %r14d
	je	.L1950
	movq	%rdx, %rsi
	subq	%r9, %rsi
	andl	$1, %esi
	je	.L1949
	leaq	1(%r9), %rax
	movb	$32, (%r9)
	cmpq	%rax, %rdx
	je	.L1950
	.p2align 4
	.p2align 4
	.p2align 3
.L1949:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %rdx
	jne	.L1949
.L1950:
	testq	%r10, %r10
	jns	.L1948
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.L1948:
	leal	-1(%rbx), %esi
	leal	(%rcx,%rsi), %eax
	leal	(%r14,%rax), %r10d
	jmp	.L1952
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L1962:
	movl	%edx, %eax
.L1952:
	movl	%r10d, %edx
	movl	$48, %edi
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1951
	movl	%eax, %edi
	movzbl	(%rsp,%rdi), %edi
.L1951:
	movb	%dil, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%eax, %ebx
	jne	.L1962
	testl	%ebx, %ebx
	je	.L1931
	leal	(%r14,%rcx), %eax
	movb	$46, (%r9,%rax)
	leal	(%rbx,%rax), %edx
.L1955:
	movl	%edx, %eax
	subl	%esi, %eax
	cmpl	%r12d, %esi
	jb	.L1953
.L1992:
	movb	$48, (%r9,%rax)
	subl	$1, %esi
	movl	%edx, %eax
	subl	%esi, %eax
	cmpl	%r12d, %esi
	jnb	.L1992
.L1953:
	movl	%esi, %ecx
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, (%r9,%rax)
	subl	$1, %esi
	jnb	.L1955
.L1931:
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
.L1958:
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
.L1989:
	cmpq	$7, %r11
	jbe	.L1942
	movq	$8, 0(%rbp)
	testq	%r10, %r10
	jne	.L1935
	movl	$36, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.L1937:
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
	jne	.L1937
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
.L1990:
	movl	%edx, %ecx
	subl	%ebx, %ecx
	testl	%ebx, %ebx
	jne	.L1940
	movl	%ecx, %eax
	jmp	.L1941
	.p2align 4,,10
	.p2align 3
.L1935:
	movabsq	$3777893186295716171, %rax
	movb	$47, 2(%r9)
	movabsq	$2951479051793528259, %rdi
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
.L1942:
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
.L1991:
	testl	%r14d, %r14d
	je	.L1931
	leaq	(%r9,%rdx), %rax
	andl	$1, %edx
	je	.L1945
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	je	.L1931
	.p2align 5
	.p2align 4
	.p2align 3
.L1945:
	movb	$42, (%r9)
	addq	$2, %r9
	movb	$42, -1(%r9)
	cmpq	%r9, %rax
	jne	.L1945
	jmp	.L1931
	.size	hrv_render, .-hrv_render
	.p2align 4
	.globl	hrv_arith
	.type	hrv_arith, @function
hrv_arith:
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
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1993
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1993
	leal	-43(%rbx), %r14d
	andl	$-3, %r14d
	je	.L2039
	cmpl	$42, %ebx
	je	.L2039
	leal	-37(%rbx), %ecx
	movl	$1, %r9d
	cmpl	$57, %ecx
	ja	.L1993
	movl	$1, %eax
	salq	%cl, %rax
	movq	%rax, %r15
	andl	$1376, %r15d
	jne	.L2007
	movabsq	$144115188075855873, %rdx
	testq	%rdx, %rax
	je	.L1993
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r10, %rdi
	movq	%r11, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L2019
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	hrv_to_double
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.L2019
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	je	.L2054
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabsq	$9223372036854775807, %rsi
	movabsq	$9223372036854775807, %rax
	andq	%rcx, %rax
	movq	%xmm1, %rdx
	andq	%rdx, %rsi
	testq	%rdx, %rdx
	js	.L2055
	testq	%rsi, %rsi
	jne	.L2030
.L2025:
	testq	%rax, %rax
	je	.L2037
	movabsq	$9218868437227405312, %rax
	testq	%rcx, %rcx
	cmovs	%rax, %r15
.L2023:
	movq	$517, 0(%r13)
	movq	%r15, 8(%r13)
.L1993:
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
.L2039:
	movq	%r10, %rdi
	movq	%r11, %rsi
	movzbl	%r10b, %r9d
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2007
	cmpl	$12, %r9d
	je	.L2056
	testl	%r9d, %r9d
	je	.L1999
	cmpl	$9, %r9d
	jne	.L2007
.L1999:
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	hrv_validate
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.L2007
	movzbl	%bpl, %eax
	cmpb	$12, %bpl
	je	.L2057
	testl	%eax, %eax
	je	.L2002
	cmpl	$9, %eax
	je	.L2002
	.p2align 4
	.p2align 3
.L2007:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r10, %rdi
	movq	%r11, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L2019
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	hrv_to_double
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.L2019
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.L2058
	testl	%r14d, %r14d
	je	.L2059
	cmpl	$42, %ebx
	je	.L2060
	pxor	%xmm0, %xmm0
	ucomisd	%xmm0, %xmm1
	jp	.L2040
	je	.L2035
.L2040:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.L2013:
	movq	%rax, 0(%r13)
	movsd	%xmm0, 8(%r13)
	jmp	.L1993
	.p2align 4,,10
	.p2align 3
.L2056:
	testl	$65280, %r10d
	je	.L1999
	jmp	.L2007
	.p2align 4,,10
	.p2align 3
.L2057:
	testl	$65280, %ebp
	jne	.L2007
.L2002:
	movq	$0, 0(%r13)
	cmpl	$43, %ebx
	je	.L2061
	testl	%r14d, %r14d
	je	.L2062
	imulq	%r11, %r12
	movq	%r12, 8(%r13)
	jmp	.L1993
	.p2align 4,,10
	.p2align 3
.L2019:
	movl	$1, %r9d
	jmp	.L1993
	.p2align 4,,10
	.p2align 3
.L2054:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.L2021
	jne	.L2021
	pxor	%xmm0, %xmm0
	movups	%xmm0, 0(%r13)
	jmp	.L1993
	.p2align 4,,10
	.p2align 3
.L2061:
	addq	%r11, %r12
	movq	%r12, 8(%r13)
	jmp	.L1993
	.p2align 4,,10
	.p2align 3
.L2058:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.L2052:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L2013
	.p2align 4,,10
	.p2align 3
.L2021:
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
	movq	40(%rsp), %r15
	jmp	.L2023
	.p2align 4,,10
	.p2align 3
.L2035:
	movl	$5, %r9d
	jmp	.L1993
	.p2align 4,,10
	.p2align 3
.L2055:
	testq	%rsi, %rsi
	je	.L2025
	movabsq	$4841369599423283199, %rdx
	movq	%rax, %xmm1
	cmpq	%rax, %rdx
	jb	.L2026
	cvttsd2siq	%xmm1, %rdx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rdx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.L2036
	je	.L2026
.L2036:
	movabsq	$9221120237041090560, %r15
	jmp	.L2023
	.p2align 4,,10
	.p2align 3
.L2059:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.L2052
.L2037:
	movabsq	$4607182418800017408, %r15
	jmp	.L2023
.L2062:
	subq	%r12, %r11
	movq	%r11, 8(%r13)
	jmp	.L1993
.L2060:
	mulsd	32(%rsp), %xmm1
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	cmova	%rdx, %rax
	salq	$8, %rax
	movapd	%xmm1, %xmm0
	orq	$5, %rax
	jmp	.L2013
.L2030:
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
	movq	40(%rsp), %r15
	jmp	.L2023
.L2026:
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
	movsd	40(%rsp), %xmm2
	cmpq	%rax, %rdx
	jb	.L2053
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.L2053
	pxor	%xmm0, %xmm0
	subsd	%xmm2, %xmm0
	movq	%xmm0, %r15
	jmp	.L2023
.L2053:
	movq	%xmm2, %r15
	jmp	.L2023
	.size	hrv_arith, .-hrv_arith
	.section	.rodata.str1.1
.LC93:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
	movl	$.LC93, %eax
	cmpl	$5, %edi
	ja	.L2063
	movl	%edi, %edi
	movq	CSWTCH.1976(,%rdi,8), %rax
.L2063:
	ret
	.size	hrv_error_name, .-hrv_error_name
	.p2align 4
	.globl	hrdbf_fmt_fixed
	.type	hrdbf_fmt_fixed, @function
hrdbf_fmt_fixed:
	cmpl	$32, %edx
	ja	.L2189
	pushq	%r15
	movq	%xmm0, %rax
	pushq	%r14
	movq	%rax, %rcx
	movq	%rax, %r14
	pushq	%r13
	shrq	$63, %r14
	pushq	%r12
	movl	%edx, %r12d
	movabsq	$9218868437227405312, %rdx
	pushq	%rbp
	andq	%rdx, %rcx
	pushq	%rbx
	subq	$888, %rsp
	cmpq	%rdx, %rcx
	je	.L2069
	movabsq	$4503599627370495, %rdx
	movq	%rdi, %rbx
	movl	%esi, %ebp
	andq	%rax, %rdx
	testq	%rcx, %rcx
	je	.L2190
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
	je	.L2074
.L2073:
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r13
	.p2align 4
	.p2align 3
.L2081:
	testl	%edi, %edi
	je	.L2084
	movl	%edi, %r11d
	movq	%r13, %rcx
	xorl	%eax, %eax
	leaq	0(%r13,%r11,4), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.L2082:
	movl	(%rcx), %esi
	addq	$4, %rcx
	leaq	(%rsi,%rsi,4), %rsi
	addq	%rsi, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r9
	jne	.L2082
	testq	%rax, %rax
	je	.L2084
	movl	%eax, 224(%rsp,%r11,4)
	addl	$1, %edi
	movl	$1, %r10d
.L2084:
	addl	$1, %r8d
	cmpl	%r12d, %r8d
	jb	.L2081
	testb	%r10b, %r10b
	je	.L2074
	movl	%edi, 512(%rsp)
.L2074:
	movl	%r12d, %eax
	addq	%rdx, %rax
	movl	%eax, %esi
	js	.L2191
	movq	%r13, %rdi
	call	bn_shl
	movl	512(%rsp), %r9d
.L2091:
	movabsq	$19342813113834067, %r8
	xorl	%r10d, %r10d
	movl	%r10d, %edx
	cmpl	$1, %r9d
	je	.L2103
	.p2align 4
	.p2align 3
.L2107:
	cmpl	$48, %r10d
	je	.L2100
	leal	-1(%r9), %eax
	testl	%r9d, %r9d
	je	.L2192
.L2098:
	leaq	0(%r13,%rax,4), %rsi
	xorl	%ecx, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.L2101:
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
	jne	.L2101
	movl	%ecx, %esi
	cmpl	$1, %r9d
	je	.L2193
	leal	-1(%r9), %edx
	movq	%rdx, %rax
	leaq	0(%r13,%rdx,4), %rdx
	jmp	.L2104
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2106:
	subq	$4, %rdx
	cmpl	$1, %eax
	je	.L2133
	subl	$1, %eax
.L2104:
	movl	(%rdx), %edi
	movl	%r9d, %ecx
	movl	%eax, %r9d
	testl	%edi, %edi
	je	.L2106
	movl	%esi, 32(%rsp,%r10,4)
	movl	%ecx, %r9d
	addq	$1, %r10
.L2196:
	movl	%r10d, %edx
	cmpl	$1, %r9d
	jne	.L2107
.L2103:
	movl	224(%rsp), %eax
	testl	%eax, %eax
	je	.L2108
	xorl	%eax, %eax
	movl	$1, %r9d
	cmpl	$48, %edx
	jne	.L2098
.L2100:
	movl	$48, %r13d
.L2128:
	movl	32(%rsp), %edx
	subl	$1, %r13d
.L2110:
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
.L2111:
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
	ja	.L2111
	leal	-1(%r8), %eax
	leaq	528(%rsp), %r15
	movl	%r8d, %esi
	movq	%rax, %rdi
	movq	%r15, %rdx
	addq	%r9, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L2112:
	movzbl	(%rax), %ecx
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	movq	%rax, %rcx
	subq	$1, %rax
	cmpq	%rcx, %r9
	jne	.L2112
	testl	%r13d, %r13d
	je	.L2113
	movq	%r14, (%rsp)
	leaq	32(%rsp), %r11
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	movq	%r8, 8(%rsp)
	leaq	(%r11,%rax,4), %r10
	.p2align 4
	.p2align 3
.L2115:
	movl	%edi, %r14d
	movl	(%r10), %edx
	addl	$9, %edi
	movl	%edi, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.L2114:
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
	jne	.L2114
	leaq	-4(%r10), %rdx
	cmpq	%r10, %r11
	je	.L2194
	movq	%rdx, %r10
	jmp	.L2115
.L2190:
	testq	%rdx, %rdx
	jne	.L2195
	testq	%r14, %r14
	je	.L2130
	testl	%esi, %esi
	je	.L2069
	movb	$45, (%rdi)
	movl	$1, %edx
	jmp	.L2075
	.p2align 4,,10
	.p2align 3
.L2133:
	movl	$1, %ecx
	movl	%esi, 32(%rsp,%r10,4)
	addq	$1, %r10
	movl	%ecx, %r9d
	jmp	.L2196
.L2130:
	xorl	%edx, %edx
.L2075:
	testl	%r12d, %r12d
	je	.L2076
	leal	2(%rdx,%r12), %esi
	cmpl	%esi, %ebp
	jnb	.L2197
.L2069:
	xorl	%eax, %eax
.L2066:
	addq	$888, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2189:
	xorl	%eax, %eax
	ret
.L2195:
	movq	%rdx, 224(%rsp)
	shrq	$32, %rdx
	jne	.L2079
	movl	$1, 512(%rsp)
	movq	$-1074, %rdx
	movl	$1, %edi
	testl	%r12d, %r12d
	jne	.L2073
.L2080:
	movl	$1074, %esi
	leaq	224(%rsp), %r13
	jmp	.L2090
	.p2align 4,,10
	.p2align 3
.L2194:
	movq	8(%rsp), %r8
	leal	0(%r13,%r13,8), %esi
	movq	(%rsp), %r14
	addl	%r8d, %esi
	cmpl	%esi, %r12d
	jnb	.L2180
.L2116:
	movl	%esi, %ecx
	subl	%r12d, %ecx
	testl	%r12d, %r12d
	jne	.L2119
	leal	(%rcx,%r14), %eax
	cmpl	%eax, %ebp
	jb	.L2069
	xorl	%r9d, %r9d
	testq	%r14, %r14
	je	.L2120
	movb	$45, (%rbx)
	movl	$1, %r9d
.L2120:
	movl	%ecx, %edi
	movl	%r9d, %r8d
	movq	%r15, %rax
	addq	%r15, %rdi
	subl	%r15d, %r8d
	.p2align 5
	.p2align 4
	.p2align 3
.L2122:
	movzbl	(%rax), %r10d
	leal	(%r8,%rax), %edx
	addq	$1, %rax
	movb	%r10b, (%rbx,%rdx)
	cmpq	%rax, %rdi
	jne	.L2122
	leal	(%r9,%rcx), %eax
	testl	%r12d, %r12d
	je	.L2066
	jmp	.L2123
	.p2align 4,,10
	.p2align 3
.L2113:
	cmpl	%r8d, %r12d
	jb	.L2116
.L2180:
	leal	2(%r12,%r14), %eax
	cmpl	%eax, %ebp
	jb	.L2069
	testq	%r14, %r14
	jne	.L2138
	movq	%rbx, %rdx
	movl	$1, %eax
.L2118:
	movb	$48, (%rdx)
.L2123:
	cmpl	%r12d, %esi
	movl	%r12d, %edi
	leal	1(%rax), %r8d
	movl	%eax, %edx
	cmovbe	%esi, %edi
	movb	$46, (%rbx,%rdx)
	subl	%edi, %r12d
	je	.L2124
	leal	1(%r12,%rax), %ecx
	movl	%r8d, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L2125:
	movl	%eax, %edx
	addl	$1, %eax
	movb	$48, (%rbx,%rdx)
	cmpl	%eax, %ecx
	jne	.L2125
	addl	%r12d, %r8d
.L2124:
	subl	%edi, %esi
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2126:
	leal	(%rax,%rsi), %ecx
	leal	(%r8,%rax), %edx
	addl	$1, %eax
	movzbl	528(%rsp,%rcx), %ecx
	movb	%cl, (%rbx,%rdx)
	cmpl	%edi, %eax
	jb	.L2126
	leal	(%r8,%rdi), %eax
	jmp	.L2066
.L2108:
	testl	%edx, %edx
	jne	.L2198
	xorl	%r13d, %r13d
	jmp	.L2110
.L2191:
	negl	%esi
.L2090:
	movq	%r13, %rdi
	call	bn_shr_round
	movl	512(%rsp), %r9d
	cmpl	$3, %eax
	je	.L2092
	cmpl	$2, %eax
	jne	.L2091
	testb	$1, 224(%rsp)
	je	.L2091
.L2092:
	testl	%r9d, %r9d
	je	.L2132
	movl	%r9d, %edx
	movq	%r13, %rcx
	movl	$1, %eax
	leaq	0(%r13,%rdx,4), %rsi
.L2096:
	movl	(%rcx), %edi
	addq	$4, %rcx
	addq	%rdi, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L2096
	testq	%rax, %rax
	je	.L2091
	addl	$1, %r9d
.L2095:
	movl	%r9d, 512(%rsp)
	movl	$1, 224(%rsp,%rdx,4)
	jmp	.L2091
.L2138:
	movl	$1, %ecx
.L2117:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rdx
	movl	$2, %eax
	movl	$1, %r9d
.L2121:
	cmpl	%esi, %r12d
	jnb	.L2118
	jmp	.L2120
.L2076:
	leal	1(%rdx), %eax
	cmpl	%eax, %ebp
	jb	.L2069
	movb	$48, (%rbx,%rdx)
	jmp	.L2066
.L2197:
	leal	2(%rdx), %eax
	movl	$11824, %r8d
	movw	%r8w, (%rbx,%rdx)
	movl	%eax, %edx
.L2077:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, (%rbx,%rcx)
	cmpl	%esi, %edx
	jne	.L2077
	addl	%r12d, %eax
	jmp	.L2066
.L2132:
	movl	$1, %r9d
	xorl	%edx, %edx
	jmp	.L2095
.L2079:
	movl	$2, 512(%rsp)
	testl	%r12d, %r12d
	je	.L2080
	movq	$-1074, %rdx
	movl	$2, %edi
	jmp	.L2073
.L2192:
	leaq	32(%rsp), %rax
	testb	$1, %r10b
	je	.L2099
	movl	$0, (%rax,%r10,4)
	addq	$1, %r10
	cmpl	$48, %r10d
	je	.L2100
.L2099:
	movl	$0, (%rax,%r10,4)
	movl	$0, 4(%rax,%r10,4)
	addq	$2, %r10
	cmpl	$48, %r10d
	jne	.L2099
	jmp	.L2100
.L2193:
	movl	%ecx, 32(%rsp,%r10,4)
	addq	$1, %r10
	movl	%r10d, %edx
	jmp	.L2103
.L2198:
	movl	%edx, %r13d
	jmp	.L2128
.L2119:
	leal	1(%rsi,%r14), %eax
	cmpl	%eax, %ebp
	jb	.L2069
	testq	%r14, %r14
	jne	.L2117
	movq	%rbx, %rdx
	movl	$1, %eax
	xorl	%r9d, %r9d
	jmp	.L2121
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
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
	ja	.L2202
	movq	%xmm0, %rbx
	movq	%xmm0, 56(%rsp)
	movabsq	$9218868437227405312, %rdx
	movq	%rbx, %rax
	andq	%rdx, %rax
	cmpq	%rdx, %rax
	je	.L2202
	movabsq	$4503599627370495, %rdx
	movq	%rdi, %r11
	andq	%rbx, %rdx
	movq	%rdx, 16(%rsp)
	testq	%rax, %rax
	je	.L2490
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
.L2206:
	movl	%edx, 64(%rsp)
	movl	$340, %r8d
	xorl	%ebp, %ebp
	leaq	64(%rsp), %rbx
	movl	%eax, 68(%rsp)
	movl	%r9d, 352(%rsp)
	.p2align 4
	.p2align 3
.L2209:
	testl	%r9d, %r9d
	je	.L2212
	movl	%r9d, %edx
	movq	%rbx, %r10
	xorl	%eax, %eax
	leaq	(%rbx,%rdx,4), %r12
	.p2align 5
	.p2align 4
	.p2align 3
.L2210:
	movl	(%r10), %r13d
	addq	$4, %r10
	leaq	0(%r13,%r13,4), %r13
	addq	%r13, %rax
	movl	%eax, -4(%r10)
	shrq	$32, %rax
	cmpq	%r12, %r10
	jne	.L2210
	testq	%rax, %rax
	je	.L2212
	movl	%eax, 64(%rsp,%rdx,4)
	addl	$1, %r9d
	movl	$1, %ebp
.L2212:
	subl	$1, %r8d
	jne	.L2209
	testb	%bpl, %bpl
	je	.L2216
	movl	%r9d, 352(%rsp)
.L2216:
	movl	%ecx, 32(%rsp)
	movq	%r11, 8(%rsp)
	testl	%esi, %esi
	js	.L2217
	movl	%edi, %esi
	movq	%rbx, %rdi
	call	bn_shl
	movq	8(%rsp), %r11
	movl	32(%rsp), %ecx
	movl	352(%rsp), %r9d
.L2218:
	movabsq	$19342813113834067, %rbp
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	movl	%r12d, %r8d
	cmpl	$1, %r9d
	je	.L2229
	.p2align 4
	.p2align 3
.L2233:
	cmpl	$80, %r12d
	je	.L2226
	leal	-1(%r9), %eax
	testl	%r9d, %r9d
	je	.L2491
.L2224:
	leaq	(%rbx,%rax,4), %rdi
	xorl	%esi, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.L2227:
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
	jne	.L2227
	movl	%esi, %edi
	cmpl	$1, %r9d
	je	.L2492
	leal	-1(%r9), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rdx
	jmp	.L2230
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2232:
	subq	$4, %rdx
	movl	$1, %r10d
	cmpl	$1, %eax
	je	.L2349
	subl	$1, %eax
.L2230:
	movl	(%rdx), %r8d
	movl	%r9d, %esi
	movl	%eax, %r9d
	testl	%r8d, %r8d
	je	.L2232
	movl	%edi, 1280(%rsp,%r12,4)
	movl	%esi, %r9d
	addq	$1, %r12
.L2498:
	movl	%r12d, %r8d
	cmpl	$1, %r9d
	jne	.L2233
.L2229:
	movl	64(%rsp), %edx
	testl	%edx, %edx
	je	.L2493
	movl	$1, %r9d
	cmpl	$80, %r8d
	je	.L2494
	xorl	%eax, %eax
	jmp	.L2224
.L2361:
	movl	%eax, %esi
.L2329:
	cmpl	$1, %esi
	je	.L2318
	leal	-1(%rsi), %edi
	cmpb	$48, 1600(%rsp,%rdi)
	movq	%rdi, %rax
	je	.L2361
.L2321:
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
	jns	.L2495
	cmpq	%rdi, %rax
	jl	.L2496
.L2202:
	xorl	%edi, %edi
.L2199:
	addq	$2328, %rsp
	movl	%edi, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2490:
	testq	%rdx, %rdx
	jne	.L2497
	testl	%ecx, %ecx
	je	.L2207
	leal	2(%rcx), %edi
	cmpl	%edi, 24(%rsp)
	jb	.L2202
	leaq	2(%r11), %rax
	movl	$11824, %r10d
	leaq	(%rax,%rcx), %rdx
	andl	$1, %ecx
	movw	%r10w, (%r11)
	je	.L2208
	movb	$48, (%rax)
	leaq	3(%r11), %rax
	cmpq	%rax, %rdx
	je	.L2199
.L2208:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rax, %rdx
	jne	.L2208
	jmp	.L2199
	.p2align 4,,10
	.p2align 3
.L2349:
	movl	$1, %esi
	movl	%edi, 1280(%rsp,%r12,4)
	addq	$1, %r12
	movl	%esi, %r9d
	jmp	.L2498
.L2493:
	testb	%r10b, %r10b
	je	.L2235
	movl	$1, 352(%rsp)
.L2235:
	testl	%r8d, %r8d
	jne	.L2237
	testl	%ecx, %ecx
	je	.L2207
	leal	2(%rcx), %edi
	cmpl	%edi, 24(%rsp)
	jb	.L2202
	movl	$11824, %eax
	movw	%ax, (%r11)
	leaq	2(%r11), %rax
	leaq	(%rax,%rcx), %rdx
	andl	$1, %ecx
	je	.L2240
	movb	$48, (%rax)
	leaq	3(%r11), %rax
	cmpq	%rax, %rdx
	je	.L2199
.L2240:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rax, %rdx
	jne	.L2240
	jmp	.L2199
.L2497:
	movq	16(%rsp), %rax
	movl	%eax, %edx
	shrq	$32, %rax
	jne	.L2499
	movl	$-1074, 28(%rsp)
	xorl	%eax, %eax
	movl	$-734, %edi
	movl	$-734, %esi
	movl	$1, %r9d
	jmp	.L2206
.L2491:
	leaq	1280(%rsp), %rax
	testb	$1, %r12b
	je	.L2225
	movl	$0, (%rax,%r12,4)
	addq	$1, %r12
	cmpl	$80, %r12d
	je	.L2226
.L2225:
	movl	$0, (%rax,%r12,4)
	movl	$0, 4(%rax,%r12,4)
	addq	$2, %r12
	cmpl	$80, %r12d
	jne	.L2225
.L2226:
	testb	%r10b, %r10b
	je	.L2238
	movl	%r9d, 352(%rsp)
.L2238:
	movl	$80, %r8d
.L2237:
	leal	-1(%r8), %eax
	movl	$1, %r10d
	leaq	976(%rsp), %rbp
	movl	$3435973837, %ebx
	movl	1280(%rsp,%rax,4), %edx
	movq	%rax, %rdi
	leaq	975(%rsp), %r12
.L2241:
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
	ja	.L2241
	leal	-1(%r9), %eax
	leaq	1600(%rsp), %r12
	movl	%r9d, %r15d
	movq	%rax, %rbx
	movq	%r12, %rdx
	addq	%rbp, %rax
.L2242:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rbp, %rsi
	jne	.L2242
	testl	%edi, %edi
	je	.L2243
	leaq	1280(%rsp), %r14
	leal	-2(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %r13
.L2245:
	movq	%r13, 8(%rsp)
	movl	%ebx, %r15d
	movl	0(%r13), %edx
	addl	$9, %ebx
	movl	%ebx, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.L2244:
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
	jne	.L2244
	movq	8(%rsp), %r13
	leaq	-4(%r13), %rax
	cmpq	%r13, %r14
	je	.L2500
	movq	%rax, %r13
	jmp	.L2245
.L2500:
	leal	-9(%r8,%r8,8), %r15d
	addl	%r9d, %r15d
.L2243:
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
.L2247:
	testl	%r8d, %r8d
	je	.L2250
	movl	%r8d, %edi
	movq	%r10, %rdx
	xorl	%eax, %eax
	leaq	(%r10,%rdi,4), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L2248:
	movl	(%rdx), %r9d
	addq	$4, %rdx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rsi, %rdx
	jne	.L2248
	testq	%rax, %rax
	je	.L2250
	movl	%eax, 368(%rsp,%rdi,4)
	addl	$1, %r8d
	movl	$1, %r13d
.L2250:
	subl	$1, %ebx
	jne	.L2247
	testb	%r13b, %r13b
	je	.L2254
	movl	%r8d, 656(%rsp)
.L2254:
	movl	28(%rsp), %r13d
	movq	%r10, %rdi
	movl	%ecx, 48(%rsp)
	movq	%r11, 32(%rsp)
	leal	339(%r13), %esi
	movl	%esi, 8(%rsp)
	call	bn_shl
	cmpl	$-1074, %r13d
	movl	8(%rsp), %esi
	movabsq	$4503599627370496, %rax
	setne	%r13b
	cmpq	%rax, 16(%rsp)
	movq	32(%rsp), %r11
	sete	%al
	movl	48(%rsp), %ecx
	andb	%al, %r13b
	je	.L2255
	movq	.LC95(%rip), %rax
	movl	$340, %r9d
	xorl	%r14d, %r14d
	movl	%ebx, %edx
	movl	$2, %r10d
	leaq	672(%rsp), %r8
	movl	$2, 960(%rsp)
	movq	%rax, 672(%rsp)
	.p2align 4
	.p2align 3
.L2256:
	testl	%r10d, %r10d
	je	.L2259
	movl	%r10d, 8(%rsp)
	movl	%r10d, %ebx
	movq	%r8, %rsi
	xorl	%eax, %eax
	leaq	(%r8,%rbx,4), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.L2257:
	movl	(%rsi), %r10d
	addq	$4, %rsi
	leaq	(%r10,%r10,4), %r10
	addq	%rax, %r10
	movq	%r10, %rax
	movl	%r10d, -4(%rsi)
	shrq	$32, %rax
	cmpq	%rsi, %rdi
	jne	.L2257
	movl	8(%rsp), %r10d
	testq	%rax, %rax
	je	.L2259
	movl	%eax, 672(%rsp,%rbx,4)
	movl	%r13d, %r14d
	addl	$1, %r10d
.L2259:
	subl	$1, %r9d
	jne	.L2256
	movl	%edx, %ebx
	testb	%r14b, %r14b
	je	.L2263
	movl	%r10d, 960(%rsp)
.L2263:
	movl	28(%rsp), %esi
	movq	%r8, %rdi
	movl	%ecx, 32(%rsp)
	movq	%r11, 8(%rsp)
	addl	$338, %esi
	call	bn_shl
	movl	32(%rsp), %ecx
	movq	8(%rsp), %r11
.L2275:
	cmpl	$1, %r15d
	je	.L2265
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
.L2304:
	movl	%r13d, 8(%rsp)
	movq	%r12, %rcx
	xorl	%esi, %esi
	leaq	(%r12,%r13), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.L2276:
	movzbl	(%rcx), %eax
	leaq	(%rsi,%rsi,4), %rdx
	addq	$1, %rcx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rdx,2), %rsi
	cmpq	%rdi, %rcx
	jne	.L2276
	cmpb	$53, (%r12,%r13)
	ja	.L2277
	je	.L2501
.L2278:
	movl	28(%rsp), %r8d
	movq	%r8, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.L2354
	movl	%esi, %edx
	xorl	%eax, %eax
	movl	$1, %edi
.L2281:
	movl	%edx, 976(%rsp)
	movl	%ecx, %r10d
	xorl	%r8d, %r8d
	xorl	%r11d, %r11d
	movl	%eax, 980(%rsp)
	movl	%edi, 1264(%rsp)
	testl	%ecx, %ecx
	je	.L2284
	.p2align 4
	.p2align 3
.L2283:
	testl	%edi, %edi
	je	.L2287
	movl	%edi, %esi
	movq	%rbp, %rdx
	xorl	%eax, %eax
	leaq	0(%rbp,%rsi,4), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L2285:
	movl	(%rdx), %r9d
	addq	$4, %rdx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rcx
	jne	.L2285
	testq	%rax, %rax
	je	.L2287
	movl	%eax, 976(%rsp,%rsi,4)
	addl	$1, %edi
	movl	$1, %r11d
.L2287:
	addl	$1, %r8d
	cmpl	%r8d, %r10d
	jne	.L2283
	testb	%r11b, %r11b
	je	.L2284
	movl	%edi, 1264(%rsp)
.L2284:
	movl	%r10d, %esi
	movq	%rbp, %rdi
	call	bn_shl
	movl	1264(%rsp), %eax
	cmpl	%ebx, %eax
	jne	.L2489
	leal	-1(%rbx), %edx
	jmp	.L2295
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2297:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	672(%rsp,%rcx,4), %edi
	cmpl	%edi, 976(%rsp,%rcx,4)
	jne	.L2489
.L2295:
	cmpl	$-1, %edx
	jne	.L2297
	movl	32(%rsp), %ecx
	cmpl	%ecx, %eax
	jne	.L2298
	xorl	%ecx, %ecx
.L2294:
	subl	$1, %eax
	jmp	.L2299
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2302:
	movl	%eax, %edx
	subl	$1, %eax
	movl	368(%rsp,%rdx,4), %edi
	cmpl	%edi, 976(%rsp,%rdx,4)
	jne	.L2502
.L2299:
	cmpl	$-1, %eax
	jne	.L2302
	xorl	%eax, %eax
.L2301:
	testl	%eax, %eax
	sete	%al
.L2300:
	testl	%ecx, %ecx
	je	.L2298
	testb	%al, %al
	jne	.L2298
.L2293:
	cmpq	$18, %r14
	setne	%dl
	cmpl	%r15d, %r14d
	setb	%al
	addq	$1, %r14
	addq	$1, %r13
	testb	%al, %dl
	jne	.L2304
	movl	48(%rsp), %ebx
	movq	40(%rsp), %r11
	movl	52(%rsp), %ecx
.L2265:
	movl	$17, %eax
	cmpl	%eax, %r15d
	cmovbe	%r15d, %eax
	movl	%eax, 8(%rsp)
.L2305:
	movl	8(%rsp), %r8d
	movq	%r12, %rdx
	xorl	%edi, %edi
	leaq	(%r12,%r8), %rsi
.L2306:
	movzbl	(%rdx), %eax
	leaq	(%rdi,%rdi,4), %rdi
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rdi,2), %rdi
	cmpq	%rdx, %rsi
	jne	.L2306
	cmpl	%r15d, 8(%rsp)
	jnb	.L2307
	cmpb	$53, 1600(%rsp,%r8)
	ja	.L2308
	jne	.L2307
	testb	$1, %dil
	jne	.L2308
	movl	8(%rsp), %eax
	addl	$1, %eax
	cmpl	%r15d, %eax
	jb	.L2309
	jmp	.L2307
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L2503:
	addq	$1, %rax
	cmpl	%r15d, %eax
	jnb	.L2307
.L2309:
	cmpb	$48, (%r12,%rax)
	je	.L2503
.L2308:
	addq	$1, %rdi
.L2307:
	movabsq	$-3689348814741910323, %r8
	xorl	%esi, %esi
.L2310:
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
	ja	.L2310
	cmpl	%esi, 8(%rsp)
	jb	.L2311
	subl	$341, %r15d
	movl	%r9d, %edx
.L2312:
	movl	%esi, %edi
	movq	%r12, %rax
	leal	(%rdx,%r12), %r8d
	addq	%r12, %rdi
.L2313:
	movl	%r8d, %edx
	subl	%eax, %edx
	addq	$1, %rax
	movzbl	976(%rsp,%rdx), %edx
	movb	%dl, -1(%rax)
	cmpq	%rdi, %rax
	jne	.L2313
	cmpl	$1, %esi
	je	.L2314
.L2505:
	leal	-1(%rsi), %edx
	cmpb	$48, 1600(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.L2504
	movl	%eax, %esi
	cmpl	$1, %esi
	jne	.L2505
.L2314:
	leal	1(%r15), %eax
	movl	%ecx, %edx
	cltq
	addq	%rdx, %rax
	testq	%rax, %rax
	jle	.L2317
.L2318:
	cmpb	$48, 1600(%rsp)
	movl	$1, %esi
	jne	.L2321
	testl	%r15d, %r15d
	jns	.L2506
	testl	%ecx, %ecx
	je	.L2207
	movl	24(%rsp), %eax
	movl	$400, %esi
	cmpq	%rsi, %rax
	cmovg	%rsi, %rax
	leaq	2(%rdx), %rsi
	cmpq	%rsi, %rax
	jl	.L2202
	movb	$48, (%r11)
	movl	$1, %esi
	movl	$1, %edi
	jmp	.L2334
	.p2align 4,,10
	.p2align 3
.L2501:
	testb	$1, %sil
	jne	.L2277
	cmpl	%r15d, %r14d
	jnb	.L2278
	movq	%r14, %rax
	jmp	.L2279
.L2507:
	addq	$1, %rax
	cmpl	%r15d, %eax
	jnb	.L2278
.L2279:
	cmpb	$48, (%r12,%rax)
	je	.L2507
.L2277:
	addq	$1, %rsi
	jmp	.L2278
.L2489:
	movl	32(%rsp), %ecx
	jb	.L2508
	cmpl	%ecx, %eax
	je	.L2357
	jnb	.L2293
.L2476:
	movl	48(%rsp), %ebx
	movq	40(%rsp), %r11
	movl	52(%rsp), %ecx
	jmp	.L2305
.L2298:
	testb	$1, 16(%rsp)
	jne	.L2293
	jmp	.L2476
	.p2align 4,,10
	.p2align 3
.L2508:
	cmpl	%ecx, %eax
	jne	.L2293
	movl	$-1, %ecx
	jmp	.L2294
.L2354:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.L2280:
	movabsq	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.L2280
	cmpl	%r9d, 8(%rsp)
	jnb	.L2282
	movabsq	$-3689348814741910323, %rax
	movq	%r8, %rcx
	mulq	%rsi
	subq	%r13, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
.L2282:
	movl	%esi, %edx
	shrq	$32, %rsi
	movl	%esi, %eax
	je	.L2355
	movl	$2, %edi
	jmp	.L2281
.L2502:
	jnb	.L2358
	cmpl	$1, %ecx
	je	.L2476
	movl	$-1, %eax
	jmp	.L2301
.L2357:
	movl	$1, %ecx
	jmp	.L2294
.L2358:
	xorl	%eax, %eax
	jmp	.L2300
.L2207:
	movl	24(%rsp), %r9d
	testl	%r9d, %r9d
	je	.L2202
	movb	$48, (%r11)
	movl	$1, %edi
	jmp	.L2199
.L2217:
	negl	%edi
	movl	%edi, %esi
	movq	%rbx, %rdi
	call	bn_shr_round
	movq	8(%rsp), %r11
	movl	32(%rsp), %ecx
	cmpl	$1, %eax
	movl	352(%rsp), %r9d
	jbe	.L2218
	testl	%r9d, %r9d
	je	.L2348
	movl	%r9d, %edx
	movq	%rbx, %rsi
	movl	$1, %eax
	leaq	(%rbx,%rdx,4), %rdi
.L2221:
	movl	(%rsi), %r8d
	addq	$4, %rsi
	addq	%r8, %rax
	movl	%eax, -4(%rsi)
	shrq	$32, %rax
	cmpq	%rdi, %rsi
	jne	.L2221
	testq	%rax, %rax
	je	.L2218
	addl	$1, %r9d
.L2220:
	movl	%r9d, 352(%rsp)
	movl	$1, 64(%rsp,%rdx,4)
	jmp	.L2218
.L2311:
	subl	$340, %r15d
	leal	-1(%r9), %edx
	movl	%r9d, %esi
	jmp	.L2312
.L2255:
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
.L2267:
	testl	%r9d, %r9d
	je	.L2270
	movl	%r9d, %r14d
	movq	%r8, %rsi
	xorl	%eax, %eax
	leaq	(%r8,%r14,4), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.L2268:
	movl	(%rsi), %edx
	addq	$4, %rsi
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rax, %rdx
	movq	%rdx, %rax
	movl	%edx, -4(%rsi)
	shrq	$32, %rax
	cmpq	%rsi, %rdi
	jne	.L2268
	testq	%rax, %rax
	je	.L2270
	movl	%eax, 672(%rsp,%r14,4)
	addl	$1, %r9d
	movl	$1, %r13d
.L2270:
	subl	$1, %r10d
	jne	.L2267
	movl	8(%rsp), %esi
	testb	%r13b, %r13b
	je	.L2274
	movl	%r9d, 960(%rsp)
.L2274:
	movq	%r8, %rdi
	movl	%ecx, 28(%rsp)
	movq	%r11, 8(%rsp)
	call	bn_shl
	movq	8(%rsp), %r11
	movl	28(%rsp), %ecx
	jmp	.L2275
.L2355:
	xorl	%eax, %eax
	movl	$1, %edi
	jmp	.L2281
.L2504:
	leal	1(%r15), %r9d
	movl	%ecx, %edx
	movslq	%r9d, %rax
	addq	%rdx, %rax
	testq	%rax, %rax
	jle	.L2317
	movl	%esi, %edi
	cmpq	%rax, %rdi
	jle	.L2321
	cmpb	$52, 1600(%rsp,%rax)
	movl	%eax, %esi
	jbe	.L2329
	leal	-1(%rax), %r10d
	movq	%r10, %rax
	addq	%r12, %r10
	movq	%r10, %rdi
	jmp	.L2328
.L2360:
	movq	%r8, %rdi
.L2328:
	movzbl	(%rdi), %r8d
	cmpb	$57, %r8b
	jne	.L2509
	movb	$48, (%rdi)
	leaq	-1(%rdi), %r8
	cmpq	%rdi, %r12
	jne	.L2360
	movb	$49, 1600(%rsp)
	movl	%r9d, %r15d
	jmp	.L2329
.L2317:
	testq	%rax, %rax
	jne	.L2320
	cmpb	$52, 1600(%rsp)
	jbe	.L2320
	movl	%ecx, %r15d
	movb	$49, 1600(%rsp)
	movl	$1, %esi
	negl	%r15d
	jmp	.L2321
.L2320:
	movb	$48, 1600(%rsp)
	movl	$1, %eax
	xorl	%r15d, %r15d
.L2322:
	leaq	1(%rax,%rdx), %rsi
	testl	%ecx, %ecx
	movl	$400, %edi
	cmovne	%rsi, %rax
	movl	24(%rsp), %esi
	cmpq	%rdi, %rsi
	cmovg	%rdi, %rsi
	cmpq	%rsi, %rax
	jg	.L2202
	movl	$1, %esi
.L2345:
	xorl	%eax, %eax
	jmp	.L2341
.L2364:
	movl	%edi, %ebx
.L2341:
	movl	$48, %r8d
	cmpl	%esi, %eax
	jnb	.L2340
	movzbl	(%r12,%rax), %r8d
.L2340:
	leal	1(%rbx), %edi
	addq	$1, %rax
	movl	%ebx, %ebx
	movb	%r8b, (%r11,%rbx)
	cmpl	%eax, %r15d
	jnb	.L2364
	jmp	.L2342
.L2495:
	cmpq	%rdi, %rax
	jg	.L2202
	movq	%r11, %rax
	movl	$1, %edi
.L2338:
	testl	%r15d, %r15d
	jns	.L2345
	movb	$48, (%rax)
.L2342:
	testl	%ecx, %ecx
	je	.L2199
.L2334:
	movl	%edi, %eax
	leal	1(%rcx), %r8d
	movl	%edi, %r9d
	movslq	%r15d, %rcx
	movb	$46, (%r11,%rax)
	leal	1(%r15), %eax
	leaq	1(%rcx,%rdx), %r10
	subl	%r15d, %r9d
	cltq
.L2344:
	leal	(%r9,%rax), %edx
	movl	$48, %ecx
	testq	%rax, %rax
	js	.L2343
	cmpl	%esi, %eax
	jnb	.L2343
	movzbl	(%r12,%rax), %ecx
.L2343:
	addq	$1, %rax
	movb	%cl, (%r11,%rdx)
	cmpq	%rax, %r10
	jne	.L2344
	addl	%r8d, %edi
	jmp	.L2199
.L2494:
	testb	%r10b, %r10b
	je	.L2238
	movl	$1, 352(%rsp)
	jmp	.L2238
.L2496:
	movb	$45, (%r11)
	leaq	1(%r11), %rax
	movl	$2, %edi
	movl	$1, %ebx
	jmp	.L2338
.L2499:
	movl	$-734, %edi
	movl	$-1074, 28(%rsp)
	movl	$-734, %esi
	movl	$2, %r9d
	jmp	.L2206
.L2506:
	leal	1(%r15), %eax
	cltq
	jmp	.L2322
.L2492:
	movl	%esi, 1280(%rsp,%r12,4)
	addq	$1, %r12
	movl	%r12d, %r8d
	jmp	.L2229
	.p2align 4,,10
	.p2align 3
.L2348:
	movl	$1, %r9d
	xorl	%edx, %edx
	jmp	.L2220
.L2509:
	subl	%r10d, %eax
	addl	%eax, %edi
	leal	1(%r8), %eax
	movl	%edi, %edi
	movb	%al, 1600(%rsp,%rdi)
	jmp	.L2329
	.size	hrdbf_fmt_harbour, .-hrdbf_fmt_harbour
	.p2align 4
	.globl	hrdbf_write_char
	.type	hrdbf_write_char, @function
hrdbf_write_char:
	cmpb	$67, 11(%rsi)
	movl	$3, %eax
	jne	.L2510
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.L2512
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2513:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2513
	movzbl	12(%rsi), %eax
.L2512:
	cmpq	%rax, %rcx
	jnb	.L2515
	.p2align 5
	.p2align 4
	.p2align 3
.L2514:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jb	.L2514
.L2515:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2510:
	ret
	.size	hrdbf_write_char, .-hrdbf_write_char
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.type	hrdbf_write_number_scaled, @function
hrdbf_write_number_scaled:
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
	jne	.L2523
	movzbl	13(%r10), %r13d
	movl	$4, %eax
	cmpb	$17, %r13b
	ja	.L2523
	movzbl	12(%r10), %ebp
	cmpb	%bpl, %r13b
	jnb	.L2551
	cmpl	$17, %ecx
	ja	.L2551
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.L2525
	negq	%rsi
	movl	$1, %r8d
.L2525:
	movzbl	%r13b, %r14d
	cmpl	%ecx, %r14d
	jb	.L2585
	cmpl	%r14d, %ecx
	jnb	.L2528
	movabsq	$1844674407370955161, %rdx
	movl	%r14d, %edi
	xorl	%eax, %eax
	subl	%ecx, %edi
	jmp	.L2531
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2529:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	je	.L2528
.L2531:
	cmpq	%rsi, %rdx
	jnb	.L2529
	movzwl	14(%r10), %eax
	leaq	(%r11,%rax), %rdx
	leal	-1(%rbp), %eax
	andl	$1, %eax
	movb	$42, (%rdx)
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%ebp, %eax
	jnb	.L2540
	testl	%ecx, %ecx
	je	.L2530
	movl	$2, %eax
	movb	$42, 1(%rdx)
	cmpl	%ebp, %eax
	jnb	.L2540
	.p2align 5
	.p2align 4
	.p2align 3
.L2530:
	movb	$42, (%rdx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rdx)
	cmpl	%ebp, %eax
	jb	.L2530
	.p2align 4
	.p2align 3
.L2540:
	xorl	%eax, %eax
.L2523:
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
.L2551:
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
.L2585:
	subl	%r14d, %ecx
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L2527:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.L2527
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq	%rdi
	movq	%rax, %rsi
	cmpq	%rdi, %rdx
	sbbq	$-1, %rsi
.L2528:
	movabsq	$-3689348814741910323, %r9
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.L2532:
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
	ja	.L2532
	cmpl	%ecx, %r14d
	jb	.L2533
	movzbl	%bpl, %edx
	leal	2(%r8,%r14), %eax
	cmpl	%eax, %edx
	jb	.L2534
	movl	$1, %r9d
	testl	%r8d, %r8d
	je	.L2536
	movl	%r8d, %esi
.L2535:
	movb	$45, 48(%rsp)
	movl	$2, %r9d
	movl	$1, %r8d
.L2541:
	cmpl	%ecx, %r14d
	jnb	.L2536
	leal	(%r8,%rsi), %r9d
	leal	(%r12,%r8), %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L2542:
	movl	%esi, %edx
	movl	%r8d, %eax
	subl	%r8d, %edx
	addl	$1, %r8d
	movzbl	(%rsp,%rdx), %edx
	movb	%dl, 48(%rsp,%rax)
	cmpl	%r8d, %r9d
	jne	.L2542
	testb	%r13b, %r13b
	jne	.L2544
.L2545:
	movzwl	14(%r10), %ecx
	leaq	48(%rsp), %r8
	movl	%ebp, %edx
	movl	%ebx, %esi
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
.L2533:
	movl	%ecx, %esi
	subl	%r14d, %esi
	testb	%r13b, %r13b
	jne	.L2586
	xorl	%eax, %eax
.L2537:
	addl	%esi, %eax
	movzbl	%bpl, %edx
	addl	%r8d, %eax
	cmpl	%eax, %edx
	jb	.L2534
	movl	$1, %r9d
	testl	%r8d, %r8d
	je	.L2541
	jmp	.L2535
	.p2align 4,,10
	.p2align 3
.L2534:
	movzwl	14(%r10), %eax
	leaq	(%r11,%rax), %rcx
	leal	-1(%rdx), %eax
	andl	$1, %eax
	movb	$42, (%rcx)
	movl	%eax, %esi
	movl	$1, %eax
	cmpl	%edx, %eax
	jnb	.L2540
	testl	%esi, %esi
	je	.L2539
	movl	$2, %eax
	movb	$42, 1(%rcx)
	cmpl	%edx, %eax
	jnb	.L2540
	.p2align 5
	.p2align 4
	.p2align 3
.L2539:
	movb	$42, (%rcx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rcx)
	cmpl	%edx, %eax
	jb	.L2539
	jmp	.L2540
	.p2align 4,,10
	.p2align 3
.L2536:
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
.L2544:
	cmpl	%ecx, %r14d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r14d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r14d
	je	.L2546
	leal	1(%r9,%r14), %edi
	movl	%eax, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L2547:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.L2547
	addl	%r14d, %eax
.L2546:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L2548:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.L2548
	jmp	.L2545
.L2586:
	leal	1(%r14), %eax
	jmp	.L2537
	.size	hrdbf_write_number_scaled, .-hrdbf_write_number_scaled
	.p2align 4
	.type	hrdbf_total_store, @function
hrdbf_total_store:
	testl	%ecx, %ecx
	je	.L2598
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
	jmp	.L2590
	.p2align 4,,10
	.p2align 3
.L2602:
	movzwl	62(%r12), %eax
	cmpb	$42, (%rbx,%rax)
	je	.L2592
	addq	$2, %r13
	addq	$8, %r15
	cmpq	%r13, %rbp
	je	.L2601
.L2590:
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
	call	hrdbf_write_number_scaled
	testl	%eax, %eax
	je	.L2602
.L2592:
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
.L2601:
	addq	$8, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2598:
	movl	$1, %eax
	ret
	.size	hrdbf_total_store, .-hrdbf_total_store
	.p2align 4
	.globl	hrdbf_write_number_double
	.type	hrdbf_write_number_double, @function
hrdbf_write_number_double:
	movzbl	11(%rsi), %edx
	movl	$3, %eax
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.L2611
	pushq	%r12
	movl	$4, %eax
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$400, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.L2603
	cmpb	12(%rsi), %dl
	jnb	.L2603
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call	hrdbf_fmt_harbour
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.L2603
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call	put_number.isra.0
.L2603:
	addq	$400, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L2611:
	ret
	.size	hrdbf_write_number_double, .-hrdbf_write_number_double
	.p2align 4
	.globl	hrdbf_write_date
	.type	hrdbf_write_date, @function
hrdbf_write_date:
	cmpb	$68, 11(%rsi)
	movl	$3, %r8d
	jne	.L2631
	movzwl	14(%rsi), %esi
	testl	%edx, %edx
	je	.L2619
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
	ja	.L2631
	cmpl	$9999, %edx
	jbe	.L2631
	testl	%eax, %eax
	je	.L2631
	movl	$3518437209, %r10d
	imulq	%r9, %r10
	shrq	$45, %r10
	cmpl	$12, %ecx
	je	.L2622
	movl	$1, %edx
	movl	$30, %r11d
	salq	%cl, %rdx
	testl	$2640, %edx
	jne	.L2617
	movl	$31, %r11d
	cmpl	$2, %ecx
	jne	.L2617
	movl	$28, %r11d
	testb	$3, %r10b
	jne	.L2617
	imull	$-1030792151, %r10d, %edx
	movl	$29, %r11d
	rorl	$2, %edx
	cmpl	$42949672, %edx
	ja	.L2617
	imull	$-1030792151, %r10d, %edx
	xorl	%r11d, %r11d
	rorl	$4, %edx
	cmpl	$10737419, %edx
	setb	%r11b
	addl	$28, %r11d
	.p2align 4
	.p2align 3
.L2617:
	movl	$5, %r8d
	cmpl	%eax, %r11d
	jb	.L2631
	imulq	$1801439851, %r9, %rdx
	pushq	%rbp
	movl	$3435973837, %ebp
	movl	%r10d, %r11d
	movq	.LC97(%rip), %xmm0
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
.L2619:
	movq	.LC96(%rip), %xmm0
	xorl	%r8d, %r8d
	movq	%xmm0, (%rdi,%rsi)
.L2631:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2622:
	movl	$31, %r11d
	jmp	.L2617
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.L2635
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.L2635:
	ret
	.size	hrdbf_write_logical, .-hrdbf_write_logical
	.p2align 4
	.globl	hrdbf_write_blank
	.type	hrdbf_write_blank, @function
hrdbf_write_blank:
	movzbl	11(%rsi), %eax
	movzwl	14(%rsi), %ecx
	cmpb	$67, %al
	je	.L2646
	cmpb	$78, %al
	je	.L2646
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L2648
	movl	$1053269, %edx
	btq	%rax, %rdx
	jnc	.L2648
	movl	$1049093, %edx
	btq	%rax, %rdx
	setnc	%dl
	sall	$5, %edx
	jmp	.L2641
	.p2align 4,,10
	.p2align 3
.L2646:
	movl	$32, %edx
.L2641:
	movzbl	12(%rsi), %esi
	testl	%esi, %esi
	je	.L2645
	subl	$1, %esi
	leaq	(%rdi,%rcx), %rax
	leaq	1(%rdi,%rcx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, %rsi
	subq	%rax, %rsi
	andl	$1, %esi
	je	.L2644
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.L2645
	.p2align 4
	.p2align 4
	.p2align 3
.L2644:
	movb	%dl, (%rax)
	addq	$2, %rax
	movb	%dl, -1(%rax)
	cmpq	%rcx, %rax
	jne	.L2644
.L2645:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2648:
	movl	$3, %eax
	ret
	.size	hrdbf_write_blank, .-hrdbf_write_blank
	.p2align 4
	.globl	hrdbf_write_ts
	.type	hrdbf_write_ts, @function
hrdbf_write_ts:
	movzwl	14(%rsi), %eax
	movq	%rdx, %rcx
	shrq	$32, %rcx
	addq	%rax, %rdi
	movzbl	11(%rsi), %eax
	cmpb	$64, %al
	je	.L2666
	movl	$3, %esi
	cmpb	$84, %al
	jne	.L2661
.L2666:
	movq	%rdi, %rax
	leaq	4(%rdi), %rsi
.L2664:
	movb	%cl, (%rax)
	addq	$1, %rax
	shrq	$8, %rcx
	cmpq	%rsi, %rax
	jne	.L2664
	movl	%edx, 4(%rdi)
	xorl	%esi, %esi
.L2661:
	movl	%esi, %eax
	ret
	.size	hrdbf_write_ts, .-hrdbf_write_ts
	.p2align 4
	.globl	hrdbf_write_double_raw
	.type	hrdbf_write_double_raw, @function
hrdbf_write_double_raw:
	cmpb	$66, 11(%rsi)
	movl	$3, %eax
	jne	.L2671
	cmpb	$8, 12(%rsi)
	jne	.L2671
	movzwl	14(%rsi), %ecx
	movq	%xmm0, %rdx
	xorl	%eax, %eax
	leaq	(%rdi,%rcx), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L2673:
	leal	0(,%rax,8), %ecx
	movq	%rdx, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L2673
	xorl	%eax, %eax
.L2671:
	ret
	.size	hrdbf_write_double_raw, .-hrdbf_write_double_raw
	.p2align 4
	.globl	hrdbf_write_int64_scaled
	.type	hrdbf_write_int64_scaled, @function
hrdbf_write_int64_scaled:
	movq	%rsi, %r9
	movq	%rdi, %r8
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r9)
	jne	.L2677
	cmpb	$8, 12(%r9)
	jne	.L2677
	movl	$4, %eax
	cmpl	$17, %ecx
	ja	.L2677
	movzbl	13(%r9), %edx
	cmpl	%ecx, %edx
	jb	.L2679
	movabsq	$922337203685477580, %r10
	movl	%edx, %r11d
	xorl	%eax, %eax
	movabsq	$1844674407370955160, %rdi
	subl	%ecx, %r11d
	cmpl	%edx, %ecx
	jne	.L2680
	jmp	.L2681
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2699:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%r11d, %eax
	jnb	.L2681
.L2680:
	leaq	(%rsi,%r10), %rdx
	cmpq	%rdx, %rdi
	jnb	.L2699
	movl	$4, %eax
.L2677:
	ret
	.p2align 4,,10
	.p2align 3
.L2679:
	subl	%edx, %ecx
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4
	.p2align 4
	.p2align 3
.L2682:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.L2682
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rcx, %rdi
	jg	.L2683
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rax
.L2683:
	movzwl	14(%r9), %ecx
	leaq	(%r8,%rcx), %rdx
	leaq	8(%r8,%rcx), %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.L2685:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.L2685
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2681:
	movzwl	14(%r9), %edx
	leaq	(%r8,%rdx), %rax
	leaq	8(%r8,%rdx), %rdx
	.p2align 4
	.p2align 4
	.p2align 3
.L2686:
	movb	%sil, (%rax)
	addq	$1, %rax
	shrq	$8, %rsi
	cmpq	%rdx, %rax
	jne	.L2686
	xorl	%eax, %eax
	ret
	.size	hrdbf_write_int64_scaled, .-hrdbf_write_int64_scaled
	.p2align 4
	.globl	hrdbf_write_int64_double
	.type	hrdbf_write_int64_double, @function
hrdbf_write_int64_double:
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L2700
	cmpb	$8, 12(%rsi)
	jne	.L2700
	movzbl	13(%rsi), %edx
	testb	%dl, %dl
	je	.L2702
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %dl
	je	.L2703
	mulsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	$1, %edx
	je	.L2702
	.p2align 4
	.p2align 4
	.p2align 3
.L2703:
	mulsd	%xmm1, %xmm0
	addl	$2, %eax
	mulsd	%xmm1, %xmm0
	cmpl	%eax, %edx
	jne	.L2703
.L2702:
	comisd	.LC98(%rip), %xmm0
	movl	$4, %eax
	ja	.L2700
	movsd	.LC99(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2700
	cvttsd2siq	%xmm0, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC35(%rip), %xmm0
	jnb	.L2726
	movsd	.LC100(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rdx
.L2706:
	movzwl	14(%rsi), %ecx
	leaq	(%rdi,%rcx), %rax
	leaq	8(%rdi,%rcx), %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.L2708:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.L2708
	xorl	%eax, %eax
.L2700:
	ret
	.p2align 4,,10
	.p2align 3
.L2726:
	addq	$1, %rdx
	jmp	.L2706
	.size	hrdbf_write_int64_double, .-hrdbf_write_int64_double
	.p2align 4
	.globl	hrdbf_write_int32_scaled
	.type	hrdbf_write_int32_scaled, @function
hrdbf_write_int32_scaled:
	movq	%rsi, %r9
	movq	%rdi, %r8
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r9)
	jne	.L2727
	cmpb	$4, 12(%r9)
	jne	.L2727
	movzbl	13(%r9), %r10d
	cmpb	$17, %r10b
	ja	.L2744
	cmpl	$17, %ecx
	ja	.L2744
	movzbl	%r10b, %edx
	cmpl	%ecx, %edx
	jb	.L2729
	movabsq	$922337203685477580, %r10
	movl	%edx, %r11d
	xorl	%eax, %eax
	movabsq	$1844674407370955160, %rdi
	subl	%ecx, %r11d
	cmpl	%edx, %ecx
	jne	.L2730
	jmp	.L2731
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2749:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%r11d, %eax
	jnb	.L2731
.L2730:
	leaq	(%rsi,%r10), %rdx
	cmpq	%rdx, %rdi
	jnb	.L2749
.L2744:
	movl	$4, %eax
.L2727:
	ret
	.p2align 4,,10
	.p2align 3
.L2729:
	subl	%edx, %ecx
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4
	.p2align 4
	.p2align 3
.L2732:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.L2732
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rax, %r11
	movq	%rax, %rcx
	movzwl	14(%r9), %eax
	addq	%rax, %r8
	testb	%r10b, %r10b
	je	.L2733
	movq	%rdx, %rax
	negq	%rax
	cmovs	%rdx, %rax
	addq	%rax, %rax
	cmpq	%rdi, %rax
	jge	.L2750
.L2734:
	movl	$2147483648, %edx
	movl	$4, %eax
	addq	%rcx, %rdx
	shrq	$32, %rdx
	jne	.L2727
	movl	%ecx, (%r8)
.L2736:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2731:
	movzwl	14(%r9), %eax
	movl	$2147483648, %edx
	addq	%rsi, %rdx
	addq	%rax, %r8
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.L2727
	movl	%esi, (%r8)
	jmp	.L2736
	.p2align 4,,10
	.p2align 3
.L2750:
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rcx
	jmp	.L2734
	.p2align 4,,10
	.p2align 3
.L2733:
	movl	$2147483648, %edx
	movl	$4, %eax
	addq	%r11, %rdx
	shrq	$32, %rdx
	jne	.L2727
	movl	%r11d, (%r8)
	jmp	.L2736
	.size	hrdbf_write_int32_scaled, .-hrdbf_write_int32_scaled
	.p2align 4
	.globl	hrdbf_write_int32_double
	.type	hrdbf_write_int32_double, @function
hrdbf_write_int32_double:
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L2751
	cmpb	$4, 12(%rsi)
	jne	.L2751
	movzbl	13(%rsi), %edx
	testb	%dl, %dl
	je	.L2753
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %dl
	je	.L2754
	mulsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	%edx, %eax
	je	.L2775
	.p2align 4
	.p2align 4
	.p2align 3
.L2754:
	mulsd	%xmm1, %xmm0
	addl	$2, %eax
	mulsd	%xmm1, %xmm0
	cmpl	%edx, %eax
	jne	.L2754
.L2775:
	comisd	.LC101(%rip), %xmm0
	movl	$4, %eax
	ja	.L2751
	movsd	.LC102(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2751
	cvttsd2siq	%xmm0, %rcx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rcx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC35(%rip), %xmm0
	jnb	.L2777
	movsd	.LC100(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rcx
.L2756:
	movzwl	14(%rsi), %eax
	movl	$2147483648, %edx
	addq	%rcx, %rdx
	addq	%rax, %rdi
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.L2751
	movl	%ecx, (%rdi)
	xorl	%eax, %eax
.L2751:
	ret
	.p2align 4,,10
	.p2align 3
.L2777:
	addq	$1, %rcx
	jmp	.L2756
	.p2align 4,,10
	.p2align 3
.L2753:
	comisd	.LC101(%rip), %xmm0
	movl	$4, %eax
	ja	.L2751
	movsd	.LC102(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2751
	cvttsd2siq	%xmm0, %rcx
	jmp	.L2756
	.size	hrdbf_write_int32_double, .-hrdbf_write_int32_double
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.L2778
	movzwl	14(%rsi), %ecx
	addq	%rcx, %rdi
	movzbl	12(%rsi), %ecx
	cmpb	$4, %cl
	je	.L2798
	cmpb	$10, %cl
	jne	.L2778
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.L2782:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %rcx
	jne	.L2782
	testl	%edx, %edx
	je	.L2783
	movl	$10, %ecx
	movl	$3435973837, %r10d
	.p2align 6
	.p2align 4
	.p2align 3
.L2784:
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
	jbe	.L2783
	testl	%r9d, %r9d
	jne	.L2784
.L2783:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2778:
	ret
	.p2align 4,,10
	.p2align 3
.L2798:
	leaq	4(%rdi), %rax
.L2781:
	movb	%dl, (%rdi)
	addq	$1, %rdi
	shrl	$8, %edx
	cmpq	%rax, %rdi
	jne	.L2781
	xorl	%eax, %eax
	ret
	.size	hrdbf_write_memo_ptr, .-hrdbf_write_memo_ptr
	.p2align 4
	.globl	hrdbf_write_deleted
	.type	hrdbf_write_deleted, @function
hrdbf_write_deleted:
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
	je	.L2805
	xorl	%esi, %esi
	movq	34032(%rdi), %rdi
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movb	$0, 34040(%r8)
	movq	$0, 34032(%r8)
	testq	%rax, %rax
	js	.L2818
.L2805:
	xorl	%r9d, %r9d
.L2804:
	cmpb	$0, 34056(%r8)
	je	.L2807
	xorl	%esi, %esi
	movq	34048(%r8), %rdi
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	movl	$7, %eax
	movb	$0, 34056(%r8)
	movq	$0, 34048(%r8)
	cmovs	%eax, %r9d
.L2807:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2808
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2812
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.L2808:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2802
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2812
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.L2802:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2818:
	movl	$7, %r9d
	jmp	.L2804
	.p2align 4,,10
	.p2align 3
.L2812:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
	pushq	%rbp
	movl	$hrdbf_wa_tab+15360, %r8d
	xorl	%ebp, %ebp
	xorl	%edx, %edx
	pushq	%rbx
	movl	$11, %ebx
	.p2align 4
	.p2align 3
.L2820:
	leaq	-15360(%r8), %r9
	movq	%r9, %r10
	.p2align 4
	.p2align 3
.L2827:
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
	je	.L2822
	movq	36120(%r10), %rsi
	movq	%rbx, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2822
	movq	$0, 36104(%r10)
	movq	$0, 36120(%r10)
.L2822:
	movq	36112(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2825
	movq	36128(%r10), %rsi
	movq	%rbx, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2825
	movq	$0, 36112(%r10)
	movq	$0, 36128(%r10)
.L2825:
	addq	$1920, %r10
	cmpq	%r8, %r10
	jne	.L2827
	movq	%r9, %rdi
	addl	$1, %ebp
	call	hrdbf_file_close
	leaq	160912(%r10), %r8
	xorl	%edx, %edx
	cmpl	$8, %ebp
	jne	.L2820
	xorl	%esi, %esi
	movl	$60, %eax
	movl	$1, %edi
	movq	%rsi, %rdx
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
	je	.L2832
	.p2align 4
	.p2align 4
	.p2align 3
.L2833:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.L2833
.L2832:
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
.LC103:
	.string	"hbc: DBF navigation, area/lock or order changes inside callback are unsupported\n"
	.text
	.p2align 4
	.type	hrdbf_app_no_callback.part.0, @function
hrdbf_app_no_callback.part.0:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_no_callback.part.0, .-hrdbf_app_no_callback.part.0
	.section	.rodata.str1.8
	.align 8
.LC104:
	.string	"hbc: invalid or nested DBF callback\n"
	.align 8
.LC105:
	.string	"hbc: DBF callback changed its current record or area\n"
	.text
	.p2align 4
	.type	hrdbf_app_call_block, @function
hrdbf_app_call_block:
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	%rbx, %rbp
	imulq	$160912, %rbx, %rbx
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %r12
	testq	%rdi, %rdi
	je	.L2838
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L2838
	movl	%esi, hrdbf_callback_mode(%rip)
	call	*%rdi
	cmpl	%ebp, hrdbf_wa_cur(%rip)
	movl	$0, hrdbf_callback_mode(%rip)
	jne	.L2840
	cmpb	$0, 40(%rbx)
	je	.L2840
	cmpq	%r12, 24(%rbx)
	jne	.L2840
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.L2840:
	movl	$.LC105, %edi
	call	hrdbf_app_fail
.L2838:
	movl	$.LC104, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_call_block, .-hrdbf_app_call_block
	.section	.rodata.str1.8
	.align 8
.LC106:
	.string	"hbc: DBF maximum 8 index bags per area\n"
	.text
	.p2align 4
	.type	hrdbf_app_new_order, @function
hrdbf_app_new_order:
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$160912, %rcx, %rcx
	movl	hrdbf_wa_tab+119220(%rcx), %eax
	cmpl	$8, %eax
	je	.L2850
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
.L2848:
	movl	$0, hrdbf_wa_tab+49600(%rax)
	addq	$1088, %rax
	movl	$0, hrdbf_wa_tab+49056(%rax)
	cmpq	%rdx, %rax
	jne	.L2848
	ret
.L2850:
	movl	$.LC106, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_new_order, .-hrdbf_app_new_order
	.section	.rodata.str1.8
	.align 8
.LC107:
	.string	"hbc: OrdScope character bound requires character key and at most 255 bytes\n"
	.align 8
.LC109:
	.string	"hbc: OrdScope numeric index requires numeric bound\n"
	.align 8
.LC112:
	.string	"hbc: OrdScope nonfinite numeric bound\n"
	.align 8
.LC113:
	.string	"hbc: OrdScope numeric bound outside NTX width\n"
	.align 8
.LC114:
	.string	"hbc: OrdScope bound type incompatible with current index\n"
	.text
	.p2align 4
	.type	hrdbf_app_scope_encode, @function
hrdbf_app_scope_encode:
	pushq	%r12
	movq	%rdx, %rax
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %rcx
	movl	hrdbf_wa_tab+119216(%rcx), %edi
	movq	%rdi, %rdx
	salq	$4, %rdx
	subq	%rdi, %rdx
	movzbl	%sil, %edi
	salq	$7, %rdx
	leal	-2(%rdi), %r11d
	leaq	hrdbf_wa_tab(%rcx,%rdx), %rdx
	andl	$-3, %r11d
	movzwl	34252(%rdx), %ecx
	movzwl	34254(%rdx), %r9d
	movq	%rsi, (%rbx)
	movq	%rax, 8(%rbx)
	movl	34352(%rdx), %edx
	movl	%ecx, 20(%rbx)
	movl	$0, 24(%rbx)
	jne	.L2852
	movq	%rcx, %r10
	testq	%rax, %rax
	je	.L2936
	movq	-8(%rax), %rdi
	cmpl	$8, %edx
	je	.L2857
	testl	%edx, %edx
	jne	.L2855
	imulq	$10057, %r8, %r8
	leaq	4(%r9,%r8), %rdx
	salq	$4, %rdx
	cmpb	$67, hrdbf_wa_tab+11(%rdx)
	jne	.L2855
.L2857:
	cmpq	$255, %rdi
	ja	.L2855
	movl	%edi, 24(%rbx)
	cmpq	%r10, %rdi
	jnb	.L2937
	movl	%edi, 20(%rbx)
	testq	%rdi, %rdi
	je	.L2860
	movl	%edi, %ecx
.L2900:
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.L2864:
	movzbl	(%rax,%rdx), %esi
	movb	%sil, 283(%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jb	.L2864
.L2863:
	testl	%ecx, %ecx
	je	.L2860
	movl	%ecx, %edx
	movq	%rbx, %rsi
	addq	%rax, %rdx
	subq	%rax, %rsi
	.p2align 4
	.p2align 4
	.p2align 3
.L2866:
	movzbl	(%rax), %ecx
	movb	%cl, 28(%rsi,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2866
	jmp	.L2860
	.p2align 4,,10
	.p2align 3
.L2852:
	cmpl	$7, %edx
	je	.L2905
	cmpl	$2, %edx
	je	.L2905
	cmpl	$11, %edi
	jne	.L2891
	cmpl	$3, %edx
	je	.L2892
	testl	%edx, %edx
	jne	.L2891
	imulq	$10057, %r8, %r8
	leaq	4(%r9,%r8), %rdx
	salq	$4, %rdx
	cmpb	$68, hrdbf_wa_tab+11(%rdx)
	jne	.L2891
	testq	%rax, %rax
	jne	.L2898
	movq	.LC96(%rip), %rax
	movq	%rax, 28(%rbx)
	jmp	.L2867
	.p2align 4,,10
	.p2align 3
.L2936:
	cmpl	$8, %edx
	je	.L2861
	testl	%edx, %edx
	jne	.L2855
	imulq	$10057, %r8, %r8
	leaq	4(%r9,%r8), %rax
	salq	$4, %rax
	cmpb	$67, hrdbf_wa_tab+11(%rax)
	jne	.L2855
	testw	%cx, %cx
	je	.L2860
.L2861:
	movl	$0, 20(%rbx)
.L2860:
	movdqa	.LC108(%rip), %xmm0
	movups	%xmm0, (%rbx)
.L2867:
	movl	$1, 16(%rbx)
	addq	$32, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L2905:
	testl	%edi, %edi
	sete	%r10b
	cmpl	$9, %edi
	sete	%cl
	orb	%cl, %r10b
	je	.L2870
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
.L2871:
	movsd	.LC110(%rip), %xmm1
	comisd	%xmm0, %xmm1
	jb	.L2876
	comisd	.LC111(%rip), %xmm0
	jb	.L2876
	cmpl	$2, %edx
	je	.L2938
	imulq	$10057, %r8, %r8
	leaq	4(%r9,%r8), %rdx
	salq	$4, %rdx
	movdqa	hrdbf_wa_tab(%rdx), %xmm1
	xorl	%edx, %edx
	movaps	%xmm1, (%rsp)
	movw	%dx, 14(%rsp)
	testb	%r10b, %r10b
	jne	.L2939
	cmpl	$12, %edi
	je	.L2940
	leaq	16(%rsp), %r12
	movq	%rsp, %rsi
	movq	%rsp, %rbp
	movq	%r12, %rdi
	call	hrdbf_write_number_double
.L2887:
	testl	%eax, %eax
	jne	.L2890
	leaq	28(%rbx), %rdx
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call	nxnum_record
	testl	%eax, %eax
	jne	.L2867
.L2890:
	movl	$.LC113, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2937:
	testq	%rdi, %rdi
	jne	.L2900
	jmp	.L2863
	.p2align 4,,10
	.p2align 3
.L2870:
	cmpl	$12, %edi
	je	.L2941
	cmpl	$5, %edi
	jne	.L2874
	movq	%rax, %rcx
	testq	%rsi, %rsi
	js	.L2942
.L2875:
	movq	%rsi, %r11
	movq	%rcx, 8(%rbx)
	movq	%rcx, %xmm0
	btrq	$63, %r11
	movq	%r11, (%rbx)
	jmp	.L2871
	.p2align 4,,10
	.p2align 3
.L2892:
	movl	%eax, %edi
	call	cxjulian
	movabsq	$-9223372036854775808, %rsi
	testl	%eax, %eax
	je	.L2896
	pxor	%xmm2, %xmm2
	cvtsi2sdl	%eax, %xmm2
	movq	%xmm2, %rax
	movq	%rax, %rsi
	notq	%rsi
	testq	%rax, %rax
	js	.L2896
	btcq	$63, %rax
	movq	%rax, %rsi
	.p2align 4
	.p2align 3
.L2896:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L2897:
	movq	%rsi, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.L2897
	jmp	.L2867
	.p2align 4,,10
	.p2align 3
.L2898:
	leaq	35(%rbx), %rcx
	leaq	27(%rbx), %r8
	movl	$3435973837, %edi
	.p2align 6
	.p2align 4
	.p2align 3
.L2899:
	movl	%eax, %edx
	subq	$1, %rcx
	imulq	%rdi, %rdx
	shrq	$35, %rdx
	leal	(%rdx,%rdx,4), %esi
	addl	%esi, %esi
	subl	%esi, %eax
	addl	$48, %eax
	movb	%al, 1(%rcx)
	movl	%edx, %eax
	cmpq	%rcx, %r8
	jne	.L2899
	jmp	.L2867
	.p2align 4,,10
	.p2align 3
.L2939:
	leaq	16(%rsp), %r12
	xorl	%ecx, %ecx
	movq	%rax, %rdx
	movq	%rsp, %rsi
	movq	%r12, %rdi
	movq	%rsp, %rbp
	call	hrdbf_write_number_scaled
	jmp	.L2887
	.p2align 4,,10
	.p2align 3
.L2938:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.L2907
	movabsq	$-9223372036854775808, %rsi
	jne	.L2907
.L2883:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L2884:
	movq	%rsi, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.L2884
	jmp	.L2867
.L2942:
	movq	(%rax), %rcx
	jmp	.L2875
.L2907:
	movq	%xmm0, %rax
	movq	%rax, %rsi
	notq	%rsi
	testq	%rax, %rax
	js	.L2883
	btcq	$63, %rax
	movq	%rax, %rsi
	jmp	.L2883
.L2940:
	movl	%esi, %ecx
	leaq	16(%rsp), %r12
	movq	%rax, %rdx
	movq	%rsp, %rsi
	movzbl	%ch, %ecx
	movq	%r12, %rdi
	movq	%rsp, %rbp
	call	hrdbf_write_number_scaled
	jmp	.L2887
.L2941:
	movl	%esi, %ecx
	pxor	%xmm0, %xmm0
	movzbl	%ch, %ebp
	cvtsi2sdq	%rax, %xmm0
	leal	-1(%rbp), %ecx
	testl	%ebp, %ebp
	je	.L2871
	movsd	.LC0(%rip), %xmm1
	testb	$1, %bpl
	je	.L2873
	divsd	%xmm1, %xmm0
	leal	-2(%rbp), %ecx
	cmpl	$1, %ebp
	je	.L2871
	.p2align 4
	.p2align 4
	.p2align 3
.L2873:
	subl	$2, %ecx
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %ecx
	jne	.L2873
	jmp	.L2871
.L2891:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
.L2855:
	movl	$.LC107, %edi
	call	hrdbf_app_fail
.L2876:
	movl	$.LC112, %edi
	call	hrdbf_app_fail
.L2874:
	movl	$.LC109, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_scope_encode, .-hrdbf_app_scope_encode
	.section	.rodata.str1.8
	.align 8
.LC115:
	.string	"hbc: DBF record mutation/maintenance with custom tags is not yet supported\n"
	.text
	.p2align 4
	.type	hrdbf_app_guard_custom_write, @function
hrdbf_app_guard_custom_write:
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rsi
	addq	$hrdbf_wa_tab, %rsi
	movl	119220(%rsi), %eax
	testl	%eax, %eax
	je	.L2943
	movq	%rax, %rdi
	salq	$4, %rdi
	subq	%rax, %rdi
	salq	$7, %rdi
	addq	%rsi, %rdi
	.p2align 4
	.p2align 3
.L2949:
	movl	36140(%rsi), %r10d
	testl	%r10d, %r10d
	je	.L2945
	movl	36096(%rsi), %ecx
	cmpl	$1, %ecx
	je	.L2946
	movq	%rsi, %rax
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jne	.L2947
	jmp	.L2945
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2957:
	addl	$1, %edx
	addq	$208, %rax
	cmpl	%edx, %ecx
	je	.L2945
.L2947:
	movl	34472(%rax), %r8d
	testl	%r8d, %r8d
	je	.L2957
.L2948:
	movl	$.LC115, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2946:
	movl	34264(%rsi), %r9d
	testl	%r9d, %r9d
	jne	.L2948
	.p2align 4
	.p2align 3
.L2945:
	addq	$1920, %rsi
	cmpq	%rdi, %rsi
	jne	.L2949
.L2943:
	ret
	.size	hrdbf_app_guard_custom_write, .-hrdbf_app_guard_custom_write
	.section	.rodata.str1.8
	.align 8
.LC116:
	.string	"hbc: DBF record mutation on a table with a modification stamp is outside this increment\n"
	.align 8
.LC117:
	.string	"hbc: DBF record mutation on a table with a four-byte memo pointer is outside this increment\n"
	.text
	.p2align 4
	.type	hrdbf_app_guard_record_layout, @function
hrdbf_app_guard_record_layout:
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rax
	movzwl	hrdbf_wa_tab+36(%rax), %ecx
	testl	%ecx, %ecx
	je	.L2958
	imulq	$10057, %rsi, %r8
	leal	-1(%rcx), %edi
	leaq	hrdbf_wa_tab+75(%rax), %rdx
	leaq	(%r8,%rdi), %rcx
	salq	$4, %rcx
	addq	$hrdbf_wa_tab+91, %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.L2961:
	cmpb	$61, (%rdx)
	je	.L2969
	addq	$16, %rdx
	cmpq	%rcx, %rdx
	jne	.L2961
	imulq	$160912, %rsi, %rsi
	leaq	1(%r8,%rdi), %rdx
	salq	$4, %rdx
	jmp	.L2963
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2962:
	addq	$16, %rax
	cmpq	%rdx, %rax
	je	.L2958
.L2963:
	cmpb	$77, hrdbf_wa_tab+75(%rax)
	jne	.L2962
	cmpb	$4, hrdbf_wa_tab+76(%rax)
	jne	.L2962
	movq	hrdbf_wa_tab(%rsi), %rcx
	cmpb	$-11, (%rcx)
	je	.L2962
	movl	$.LC117, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2958:
	ret
.L2969:
	movl	$.LC116, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_guard_record_layout, .-hrdbf_app_guard_record_layout
	.section	.rodata.str1.1
.LC119:
	.string	"hbc: DBF commit guard failed\n"
.LC120:
	.string	"hbc: DBF commit flush failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_commit_current, @function
hrdbf_app_commit_current:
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
	je	.L2970
	leaq	hrdbf_wa_tab(%rdx), %r10
	movl	34028(%r10), %r11d
	testl	%r11d, %r11d
	je	.L2970
	cmpl	$3, 34020(%r10)
	movl	$0, 4(%rsp)
	movq	%r14, %rax
	je	.L3011
.L2972:
	movl	%eax, %ebx
	imulq	$160912, %rbx, %rbx
	movl	hrdbf_wa_tab+119220(%rbx), %esi
	leaq	hrdbf_wa_tab(%rbx), %r15
	testl	%esi, %esi
	je	.L2991
	movq	%r10, 8(%rsp)
	leaq	hrdbf_wa_tab+34224(%rbx), %r12
	movl	$1, %r13d
	xorl	%ebp, %ebp
	addq	$hrdbf_wa_tab+123576, %rbx
	.p2align 4
	.p2align 3
.L2976:
	movq	%rbx, %rsi
	movq	%r12, %rdi
	call	hrntx_file_flush
	testl	%eax, %eax
	sete	%al
	addl	$1, %ebp
	addq	$1920, %r12
	addq	$4096, %rbx
	movzbl	%al, %eax
	andl	%eax, %r13d
	cmpl	119220(%r15), %ebp
	jb	.L2976
	movq	8(%rsp), %r10
.L2975:
	imulq	$160912, %r14, %rax
	cmpb	$0, hrdbf_wa_tab+34056(%rax)
	leaq	hrdbf_wa_tab(%rax), %r8
	je	.L2977
	movl	$74, %r9d
	.p2align 4
	.p2align 3
.L2978:
	xorl	%esi, %esi
	movq	34048(%r8), %rdi
	movq	%r9, %rax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2978
	notq	%rax
	shrq	$63, %rax
	andl	%eax, %r13d
.L2977:
	imulq	$160912, %r14, %r8
	movl	$74, %r9d
	addq	$hrdbf_wa_tab, %r8
	.p2align 4
	.p2align 3
.L2979:
	xorl	%esi, %esi
	movq	34032(%r8), %rdi
	movq	%r9, %rax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2979
	notq	%rax
	shrq	$63, %rax
	andl	%eax, %r13d
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rcx
	movq	%rax, %rdx
	movl	hrdbf_wa_tab+119220(%rcx), %ecx
	testl	%ecx, %ecx
	je	.L2980
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	movl	$257, %ebx
	movl	$74, %ebp
	movq	$-100, %r9
	movq	%r10, %r15
	.p2align 4
	.p2align 3
.L2984:
	imulq	$160912, %rax, %rax
	movq	%r12, %rcx
	salq	$12, %rcx
	cmpq	$0, hrdbf_wa_tab+36104(%rax,%r14)
	leaq	hrdbf_wa_tab+123576(%rax,%rcx), %rsi
	je	.L2981
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L2982:
	movq	%rbx, %rax
	movq	%r9, %rdi
	movl	$524290, %edx
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2982
	testq	%rax, %rax
	js	.L2992
	xorl	%edx, %edx
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.L2983:
	movq	%rbp, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2983
	movq	%rax, %r10
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	orq	%rax, %r10
	movl	hrdbf_wa_cur(%rip), %edx
	notq	%r10
	shrq	$63, %r10
	andl	%r10d, %r13d
.L2981:
	movl	%edx, %eax
	addq	$1, %r12
	addq	$1920, %r14
	imulq	$160912, %rax, %rcx
	cmpl	%r12d, hrdbf_wa_tab+119220(%rcx)
	ja	.L2984
	movq	%r15, %r10
.L2980:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	jne	.L2985
.L2988:
	testl	%r13d, %r13d
	je	.L2986
.L2970:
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
.L2992:
	movl	hrdbf_wa_cur(%rip), %edx
	xorl	%r13d, %r13d
	jmp	.L2981
.L3011:
	movl	34024(%r10), %r9d
	testl	%r9d, %r9d
	jne	.L2972
	pxor	%xmm0, %xmm0
	movq	34032(%r10), %r9
	leal	37(%rdi), %esi
	leaq	16(%rsp), %rdx
	movaps	%xmm0, 16(%rsp)
	movl	$1, %r8d
	movslq	%esi, %rsi
	movaps	%xmm0, 32(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movq	%r9, %rdi
	movw	%r8w, 16(%rsp)
	movl	$72, %r8d
	movups	%xmm0, 24(%rsp)
	.p2align 4
	.p2align 3
.L2973:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2973
	testq	%rax, %rax
	js	.L2974
	movl	$1, 4(%rsp)
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.L2972
.L2985:
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	leaq	16(%rsp), %rdx
	movq	34032(%r10), %rdi
	movaps	%xmm0, 16(%rsp)
	movl	$72, %r8d
	movl	$37, %esi
	movaps	%xmm0, 32(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movw	%ax, 16(%rsp)
	movups	%xmm0, 24(%rsp)
	.p2align 4
	.p2align 3
.L2987:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2987
	testq	%rax, %rax
	jns	.L2988
.L2986:
	movl	$.LC120, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2991:
	movl	$1, %r13d
	jmp	.L2975
.L2974:
	movl	$.LC119, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_commit_current, .-hrdbf_app_commit_current
	.section	.rodata.str1.8
	.align 8
.LC122:
	.string	"hbc: DBF import snapshot release failed\n"
	.text
	.p2align 4
	.type	hrdbf_transfer_release.part.0, @function
hrdbf_transfer_release.part.0:
	movl	$.LC122, %edi
	call	hrdbf_app_fail
	.size	hrdbf_transfer_release.part.0, .-hrdbf_transfer_release.part.0
	.p2align 4
	.type	hrdbf_csv_reserve, @function
hrdbf_csv_reserve:
	movq	8(%rdi), %rax
	movl	$1073741824, %edx
	subq	%rax, %rdx
	cmpq	%rsi, %rdx
	jb	.L3036
	pushq	%r12
	addq	%rsi, %rax
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	movq	16(%rdi), %rbx
	cmpq	%rax, %rbx
	jnb	.L3016
	testq	%rbx, %rbx
	jne	.L3019
	movl	$4096, %ebx
	cmpq	$4096, %rax
	jbe	.L3018
	.p2align 3
	.p2align 4
	.p2align 3
.L3019:
	addq	%rbx, %rbx
	cmpq	%rax, %rbx
	jb	.L3019
.L3018:
	movl	$9, %r12d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$34, %r10d
	movq	$-1, %r8
	movq	%r12, %rax
	movq	%rbx, %rsi
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L3020
	testq	%r12, %r12
	je	.L3020
	cmpq	$0, 8(%rbp)
	je	.L3021
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L3022:
	movq	0(%rbp), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	8(%rbp), %rax
	jb	.L3022
.L3021:
	movq	0(%rbp), %rdi
	testq	%rdi, %rdi
	je	.L3023
	movq	16(%rbp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3037
.L3023:
	movq	%r12, 0(%rbp)
	movq	%rbx, 16(%rbp)
.L3016:
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L3020:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L3036:
	xorl	%eax, %eax
	ret
.L3037:
	call	hrdbf_transfer_release.part.0
	.size	hrdbf_csv_reserve, .-hrdbf_csv_reserve
	.section	.rodata.str1.1
.LC123:
	.string	"hbc: DBF index flush failed\n"
.LC124:
	.string	"hbc: DBF index close failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_close_orders, @function
hrdbf_app_close_orders:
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
	jnb	.L3044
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
.L3043:
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L3049
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L3050
	movl	%ebx, %eax
	salq	$12, %rax
	movb	$0, hrdbf_wa_tab+123576(%r13,%rax)
	leaq	-8704(%r14), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L3042:
	movl	$0, hrdbf_wa_tab+49600(%rax)
	addq	$1088, %rax
	movl	$0, hrdbf_wa_tab+49056(%rax)
	cmpq	%r14, %rax
	jne	.L3042
	addl	$1, %ebx
	addq	$1920, %rbp
	addq	$4096, %r12
	addq	$8704, %r14
	cmpl	hrdbf_wa_tab+119220(%r13), %ebx
	jb	.L3043
.L3044:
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
.L3049:
	movl	$.LC123, %edi
	call	hrdbf_app_fail
.L3050:
	movl	$.LC124, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_close_orders, .-hrdbf_app_close_orders
	.section	.rodata.str1.8
	.align 8
.LC125:
	.string	"hbc: DBF import write failed; restore backup\n"
	.text
	.p2align 4
	.type	hrdbf_transfer_publish.isra.0, @function
hrdbf_transfer_publish.isra.0:
	pushq	%r13
	movl	%ecx, %r13d
	pushq	%r12
	movq	%rsi, %r12
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rbx
	movq	%rdi, %rbx
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	je	.L3052
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%rbp, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3054
	movl	$.LC125, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3052:
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3054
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
.L3054:
	call	hrdbf_transfer_release.part.0
	.size	hrdbf_transfer_publish.isra.0, .-hrdbf_transfer_publish.isra.0
	.p2align 4
	.type	hrdbf_app_import_text_impl, @function
hrdbf_app_import_text_impl:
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
	jne	.L3081
	movl	hrdbf_wa_cur(%rip), %r15d
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	xorl	%esi, %esi
	movl	%edx, %r12d
	imulq	$160912, %r15, %rax
	leaq	hrdbf_wa_tab(%rax), %r13
	movq	%r13, %rdi
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.L3081
	movl	34028(%r13), %eax
	testl	%eax, %eax
	je	.L3081
	cmpl	$1, 34020(%r13)
	jne	.L3081
	movl	156344(%r13), %eax
	testl	%eax, %eax
	jne	.L3081
	movl	119220(%r13), %r14d
	testl	%r14d, %r14d
	jne	.L3081
	movl	156348(%r13), %r11d
	testl	%r11d, %r11d
	jne	.L3081
	movq	156800(%r13), %rax
	movq	%rax, 80(%rsp)
	testq	%rax, %rax
	jne	.L3081
	movl	156476(%r13), %r10d
	testl	%r10d, %r10d
	jne	.L3081
	call	hrdbf_app_has_unopened_sibling
	movl	%eax, 88(%rsp)
	testl	%eax, %eax
	jne	.L3081
	leaq	0(,%r15,4), %rcx
	movq	%r13, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.L3060:
	movl	156640(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L3081
	movl	156640(%rax), %esi
	testl	%esi, %esi
	jne	.L3081
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.L3060
	movq	8(%rsp), %rdi
	movl	%esi, 168(%rsp)
	call	hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.L3081
	movq	8(%rsp), %rdi
	leaq	752(%rsp), %rdx
	movq	%r13, %rsi
	call	hrdbf_transfer_project
	testl	%eax, %eax
	je	.L3081
	movl	20(%rsp), %r8d
	movq	%rbp, %rsi
	movl	%r12d, %edx
	movq	%rbx, %rdi
	leaq	1280(%rsp), %r14
	movq	%r14, %rcx
	call	hrdbf_text_path
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.L3081
	movl	1264(%rsp), %eax
	movl	%eax, 40(%rsp)
	movl	%eax, 44(%rsp)
	testl	%eax, %eax
	jne	.L3062
	imulq	$160912, %r15, %rax
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	movl	%eax, 44(%rsp)
.L3062:
	movl	$526336, %esi
	.p2align 4
	.p2align 3
.L3063:
	movl	$2, %eax
	movq	%r14, %rdi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3063
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.L3081
	movl	$5, %eax
	movq	%rbx, %rdi
	leaq	496(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3394
	movq	520(%rsp), %rax
	andl	$61440, %eax
	cmpq	$32768, %rax
	je	.L3066
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
	.p2align 4
	.p2align 3
#NO_APP
.L3081:
	xorl	%eax, %eax
.L3056:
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
.L3066:
	movl	$73, %eax
	movl	$6, %esi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3394
	movl	$8, %r8d
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 72(%rsp)
	movq	%rax, %r12
	movq	%rax, %r14
	cmpq	$1073741824, %rax
	ja	.L3398
	xorl	%esi, %esi
	movq	%r8, %rax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3399
	testq	%r12, %r12
	je	.L3193
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movl	$9, %eax
	xorl	%edi, %edi
	movq	$-1, %r8
	movq	%r12, %rsi
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %rsi
	movq	%rax, %r8
	addq	$4095, %rax
	cmpq	$4094, %rax
	ja	.L3400
.L3072:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L3081
	.p2align 4,,10
	.p2align 3
.L3394:
	movl	$3, %eax
	xorl	%esi, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L3081
.L3398:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L3081
.L3193:
	movq	$0, 24(%rsp)
.L3071:
	movq	%rbx, %rdi
	.p2align 4
	.p2align 3
.L3076:
	xorl	%eax, %eax
	leaq	200(%rsp), %rsi
	movl	$1, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3076
	movq	%rdi, %rbx
	movq	%rax, %r8
	testq	%rax, %rax
	je	.L3077
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L3067:
	movq	24(%rsp), %r8
	testq	%r8, %r8
	je	.L3081
	movq	72(%rsp), %r14
.L3080:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r8, %rdi
	movq	%r14, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L3081
.L3180:
	call	hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.L3399:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L3081
.L3077:
	movl	$8, %eax
	movl	$2, %edx
	movq	%r8, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	%rax, %r12
	movl	$3, %eax
	je	.L3401
	movq	%rbx, %rdi
	movq	%r8, %rsi
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L3067
.L3400:
	movq	%rsi, 24(%rsp)
	xorl	%r10d, %r10d
	testq	%rsi, %rsi
	je	.L3072
	movq	%rbx, %rdi
	movq	%rsi, %rbx
	.p2align 4
	.p2align 3
.L3073:
	movq	%r12, %rdx
	leaq	(%r8,%r10), %rsi
	movq	%r9, %rax
	subq	%r10, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3074
	testq	%rax, %rax
	jle	.L3075
	cmpq	%rax, %rdx
	jb	.L3075
	addq	%rax, %r10
.L3074:
	cmpq	%r12, %r10
	jb	.L3073
	movq	%rdi, %rbx
	jmp	.L3071
.L3075:
	xorl	%edx, %edx
	movq	%rbx, %r8
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L3080
.L3401:
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3067
	cmpq	$2, 72(%rsp)
	jbe	.L3082
	movq	24(%rsp), %rax
	cmpb	$-17, (%rax)
	je	.L3402
.L3084:
	movq	72(%rsp), %rax
	movq	24(%rsp), %rbx
	leaq	-1(%rax), %r12
	cmpb	$26, -1(%rbx,%rax)
	cmovne	%rax, %r12
.L3086:
	imulq	$160912, %r15, %rax
	movzwl	hrdbf_wa_tab+34(%rax), %edx
	movl	hrdbf_wa_tab+16(%rax), %ebx
	imulq	%rdx, %rbx
	movzwl	hrdbf_wa_tab+32(%rax), %edx
	addq	%rdx, %rbx
	cmpq	%rbx, hrdbf_wa_tab+32968(%rax)
	jb	.L3199
	movq	%rbx, %rsi
	pxor	%xmm0, %xmm0
	leaq	208(%rsp), %rdi
	movq	$0, 208(%rsp)
	movq	hrdbf_wa_tab+32960(%rax), %rbp
	movups	%xmm0, 216(%rsp)
	call	hrdbf_csv_reserve
	movq	208(%rsp), %rsi
	movq	224(%rsp), %rcx
	movq	%rsi, 48(%rsp)
	movq	%rcx, 64(%rsp)
	testl	%eax, %eax
	je	.L3200
	movq	216(%rsp), %rcx
	movq	%rcx, %rdi
	testq	%rbx, %rbx
	je	.L3087
	xorl	%eax, %eax
	addq	%rsi, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L3088:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L3088
	movq	%rdi, %rax
	addq	%rbx, %rax
	movq	%rax, %rdi
.L3087:
	imulq	$10057, %r15, %r8
	xorl	%ecx, %ecx
	movl	$0, 172(%rsp)
	movabsq	$17592186053632, %rbp
	imulq	$160912, %r15, %rax
	movl	$0, 92(%rsp)
	movq	%rdi, %r9
	movq	$0, 160(%rsp)
	movq	%r15, 128(%rsp)
	movq	%r8, %r14
	leaq	hrdbf_wa_tab(%rax), %rbx
.L3176:
	movl	16(%rbx), %eax
	movl	92(%rsp), %esi
	movq	%rcx, 32(%rsp)
	notl	%eax
	cmpl	%esi, %eax
	je	.L3397
	movzwl	34(%rbx), %eax
	leaq	208(%rsp), %rdi
	movq	%r9, 216(%rsp)
	leaq	1(%rax), %rsi
	movq	48(%rsp), %rax
	movq	%rax, 208(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 224(%rsp)
	call	hrdbf_csv_reserve
	movq	224(%rsp), %rsi
	movq	216(%rsp), %r9
	movl	%eax, %r15d
	movq	208(%rsp), %rax
	movq	%rsi, 64(%rsp)
	movq	%rax, 48(%rsp)
	testl	%r15d, %r15d
	je	.L3397
	addq	%r9, %rax
	movq	32(%rsp), %rcx
	movq	%rax, 104(%rsp)
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	104(%rsp), %rsi
	je	.L3092
	.p2align 5
	.p2align 4
	.p2align 3
.L3090:
	movb	$32, (%rsi,%rax)
	movzwl	34(%rbx), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L3090
.L3092:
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
.L3091:
	cmpl	%r11d, %r15d
	je	.L3403
	movl	40(%rsp), %r8d
	leal	1(%r15), %ebx
	testl	%r8d, %r8d
	je	.L3093
	movq	56(%rsp), %rax
	movzwl	(%rax), %r15d
	subl	$1, %r15d
.L3093:
	movq	32(%rsp), %rax
	movl	20(%rsp), %edi
	leaq	(%rax,%r15), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	testl	%edi, %edi
	je	.L3094
	leaq	4(%r14,%r15), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %edi
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r12, %rax
	subq	%rcx, %rax
	cmpq	%rdi, %rax
	jb	.L3397
	testq	%rdi, %rdi
	je	.L3096
	movq	24(%rsp), %rdx
	xorl	%eax, %eax
	leaq	(%rdx,%rcx), %r9
	.p2align 4
	.p2align 3
.L3099:
	movzbl	(%r9,%rax), %r8d
	movl	%r8d, %edx
	cmpb	$31, %r8b
	ja	.L3219
	cmpl	$9, %r8d
	je	.L3219
.L3397:
	xorl	%r12d, %r12d
.L3085:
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
	je	.L3179
	movq	72(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3180
.L3179:
	movq	48(%rsp), %rdi
	testq	%rdi, %rdi
	je	.L3181
	movq	64(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3180
.L3181:
	testb	$1, 88(%rsp)
	je	.L3220
	movl	92(%rsp), %eax
	testl	%eax, %eax
	je	.L3220
	movl	168(%rsp), %ecx
	movq	80(%rsp), %rdx
	movq	%r12, %rsi
	movq	%r13, %rdi
	call	hrdbf_transfer_publish.isra.0
	movl	$1, %eax
	jmp	.L3056
	.p2align 4,,10
	.p2align 3
.L3219:
	cmpl	$127, %r8d
	je	.L3397
	movb	%dl, 240(%rsp,%rax)
	addq	$1, %rax
	leaq	240(%rsp), %r8
	cmpq	%rax, %rdi
	jne	.L3099
	leaq	4(%r14,%r15), %rdx
	addq	%rax, %rcx
	salq	$4, %rdx
	movq	%rcx, 96(%rsp)
	addq	$hrdbf_wa_tab, %rdx
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.L3404
	.p2align 4
	.p2align 3
.L3104:
	movq	%r8, %rcx
	xorl	%edx, %edx
	jmp	.L3131
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L3134:
	addq	$1, %rdx
	leaq	1(%rdi), %rcx
	cmpq	%rax, %rdx
	je	.L3405
.L3131:
	cmpb	$32, (%rcx)
	movq	%rcx, %rdi
	je	.L3134
	jmp	.L3136
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L3208:
	movq	%r10, %rax
.L3136:
	cmpq	%rax, %rdx
	jnb	.L3135
	cmpb	$32, -1(%r8,%rax)
	leaq	-1(%rax), %r10
	je	.L3208
.L3135:
	subq	%rdx, %rax
	movl	%r9d, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.L3137
	leaq	4(%r14,%r15), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %ecx
	cmpq	%rax, %rcx
	jb	.L3397
.L3188:
	xorl	%edx, %edx
	testq	%rcx, %rcx
	je	.L3143
	.p2align 6
	.p2align 4
	.p2align 3
.L3139:
	movl	$32, %r8d
	cmpq	%rax, %rdx
	jnb	.L3142
	movzbl	(%rdi,%rdx), %r8d
.L3142:
	movb	%r8b, 496(%rsp,%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L3139
.L3143:
	leaq	200(%rsp), %rdx
	leaq	496(%rsp), %rdi
	movl	%r11d, 120(%rsp)
	movq	%rsi, 112(%rsp)
	call	hrdbf_number
	testl	%eax, %eax
	jne	.L3397
	leaq	4(%r14,%r15), %rax
	movq	112(%rsp), %rsi
	movl	120(%rsp), %r11d
	salq	$4, %rax
	movq	200(%rsp), %rdx
	movq	104(%rsp), %rdi
	movzbl	hrdbf_wa_tab+13(%rax), %ecx
	movl	%r11d, 112(%rsp)
	leaq	hrdbf_wa_tab(%rax), %r15
	call	hrdbf_write_number_scaled
	testl	%eax, %eax
	jne	.L3397
	movzwl	14(%r15), %eax
	movq	104(%rsp), %rsi
	movq	96(%rsp), %rcx
	movl	112(%rsp), %r11d
	cmpb	$42, (%rsi,%rax)
	setne	%al
	movzbl	%al, %eax
.L3145:
	addq	$2, 56(%rsp)
	testl	%eax, %eax
	je	.L3397
.L3129:
	movl	%ebx, %r15d
	jmp	.L3091
	.p2align 4,,10
	.p2align 3
.L3094:
	cmpq	%r12, %rcx
	jb	.L3406
	movl	$0, %eax
	je	.L3407
	.p2align 4
	.p2align 3
.L3110:
	leaq	1(%rcx), %rdi
	movq	%rdi, 96(%rsp)
	movq	24(%rsp), %rdi
	movzbl	(%rdi,%rcx), %edx
	cmpl	$44, %edx
	je	.L3118
	cmpl	$13, %edx
	je	.L3408
	cmpl	$10, %edx
	jne	.L3397
	cmpl	%r11d, %ebx
	jne	.L3397
.L3120:
	leaq	4(%r14,%r15), %rdx
	salq	$4, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.L3121
	leaq	240(%rsp), %r8
	testq	%rax, %rax
	jne	.L3104
	movl	%r9d, %ecx
	andl	$-9, %ecx
	cmpb	$70, %cl
	jne	.L3189
	movzbl	12(%rdx), %ecx
	movq	%r8, %rdi
	jmp	.L3188
	.p2align 4,,10
	.p2align 3
.L3405:
	leaq	(%r8,%rax), %rdi
	movl	%r9d, %eax
	andl	$-9, %eax
	cmpb	$70, %al
	jne	.L3409
	leaq	4(%r14,%r15), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %ecx
	xorl	%eax, %eax
	jmp	.L3188
	.p2align 4,,10
	.p2align 3
.L3220:
	testq	%r12, %r12
	je	.L3184
	movq	80(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3180
.L3184:
	movslq	88(%rsp), %rax
	jmp	.L3056
	.p2align 4,,10
	.p2align 3
.L3406:
	movq	24(%rsp), %rdi
	movq	%r12, %r10
	xorl	%eax, %eax
	leaq	239(%rsp), %r9
	subq	%rcx, %r10
	cmpb	$34, (%rdi,%rcx)
	je	.L3410
	movq	%rsi, 112(%rsp)
	movq	24(%rsp), %rsi
	movl	%ebx, 96(%rsp)
	jmp	.L3113
	.p2align 4,,10
	.p2align 3
.L3116:
	addq	$1, %rcx
	movzbl	%dl, %edi
	cmpb	$34, %dl
	je	.L3397
	cmpq	$255, %rax
	je	.L3397
	cmpl	$31, %edi
	seta	%bl
	cmpl	$9, %edi
	sete	%r8b
	orb	%bl, %r8b
	je	.L3397
	cmpl	$127, %edi
	je	.L3397
	addq	$1, %rax
	movb	%dl, (%r9,%rax)
	cmpq	%r10, %rax
	je	.L3395
.L3113:
	movzbl	(%rsi,%rcx), %edx
	cmpb	$44, %dl
	ja	.L3116
	btq	%rdx, %rbp
	jnc	.L3116
.L3395:
	movl	96(%rsp), %ebx
	movq	112(%rsp), %rsi
.L3109:
	cmpq	%r12, %rcx
	jne	.L3110
	cmpl	%r11d, %ebx
	jne	.L3397
	movq	%r12, 96(%rsp)
	jmp	.L3120
	.p2align 4,,10
	.p2align 3
.L3137:
	cmpb	$68, %r9b
	je	.L3411
.L3147:
	cmpb	$76, %r9b
	jne	.L3397
	testq	%rax, %rax
	jne	.L3412
.L3396:
	movq	104(%rsp), %rsi
	movl	$70, %edx
	imulq	$10057, 128(%rsp), %rax
	leaq	4(%rax,%r15), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %eax
	addq	%rsi, %rax
.L3161:
	addq	$2, 56(%rsp)
	movq	96(%rsp), %rcx
	movb	%dl, (%rax)
	jmp	.L3129
	.p2align 4,,10
	.p2align 3
.L3121:
	movzbl	12(%rdx), %ecx
	cmpq	%rax, %rcx
	jb	.L3397
	movzwl	14(%rdx), %ecx
	movq	104(%rsp), %rsi
	addq	%rsi, %rcx
	testq	%rax, %rax
	je	.L3126
	leaq	240(%rsp), %r8
.L3125:
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.L3127:
	movzbl	(%r8,%rdx), %esi
	movb	%sil, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jne	.L3127
.L3126:
	imulq	$10057, 128(%rsp), %rdx
	leaq	4(%rdx,%r15), %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rsi
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
	cmpq	%rdx, %rax
	jnb	.L3130
	.p2align 5
	.p2align 4
	.p2align 3
.L3128:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rsi), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L3128
.L3130:
	movq	96(%rsp), %rcx
.L3101:
	addq	$2, 56(%rsp)
	jmp	.L3129
	.p2align 4,,10
	.p2align 3
.L3409:
	xorl	%eax, %eax
	cmpb	$68, %r9b
	jne	.L3147
.L3288:
	xorl	%edx, %edx
.L3150:
	movq	104(%rsp), %rdi
	movl	%r11d, 112(%rsp)
	call	hrdbf_write_date
	movq	96(%rsp), %rcx
	movl	112(%rsp), %r11d
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	jmp	.L3145
.L3082:
	movq	72(%rsp), %rax
	testq	%rax, %rax
	je	.L3196
	movq	24(%rsp), %rsi
	leaq	-1(%rax), %rbx
	movq	%rax, %r12
	movq	%rbx, 64(%rsp)
	cmpb	$26, -1(%rsi,%rax)
	jne	.L3086
	testq	%rbx, %rbx
	jne	.L3413
	movl	%ebp, 88(%rsp)
	xorl	%r12d, %r12d
	movl	$0, 92(%rsp)
	movq	$0, 80(%rsp)
	movq	$0, 48(%rsp)
	movq	$1, 72(%rsp)
	jmp	.L3085
	.p2align 4,,10
	.p2align 3
.L3199:
	movq	$0, 64(%rsp)
	xorl	%r12d, %r12d
	movl	$0, 92(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L3085
	.p2align 4,,10
	.p2align 3
.L3410:
	leaq	1(%rcx), %rdx
	cmpq	%r12, %rdx
	jnb	.L3397
	movq	24(%rsp), %r10
	leaq	239(%rsp), %r9
	jmp	.L3107
	.p2align 4,,10
	.p2align 3
.L3108:
	cmpq	$255, %rax
	je	.L3204
	cmpl	$31, %r8d
	ja	.L3112
	cmpl	$9, %r8d
	je	.L3112
	cmpl	$13, %r8d
	je	.L3205
	cmpl	$10, %r8d
	jne	.L3397
.L3205:
	movq	%rcx, %rdx
.L3111:
	addq	$1, %rax
	movb	%dil, (%r9,%rax)
	cmpq	%r12, %rdx
	jnb	.L3397
.L3107:
	movzbl	(%r10,%rdx), %r8d
	leaq	1(%rdx), %rcx
	movl	%r8d, %edi
	cmpb	$34, %r8b
	jne	.L3108
	cmpq	%r12, %rcx
	jnb	.L3109
	cmpb	$34, (%r10,%rcx)
	jne	.L3110
	addq	$2, %rdx
	cmpq	$255, %rax
	jne	.L3111
	jmp	.L3397
	.p2align 4,,10
	.p2align 3
.L3112:
	cmpl	$127, %r8d
	je	.L3397
	jmp	.L3205
.L3402:
	cmpb	$-69, 1(%rax)
	jne	.L3084
	cmpb	$-65, 2(%rax)
	je	.L3199
	movq	72(%rsp), %rbx
	leaq	-1(%rbx), %r12
	cmpb	$26, -1(%rax,%rbx)
	cmovne	%rbx, %r12
	jmp	.L3086
.L3411:
	testq	$-9, %rax
	jne	.L3397
	leaq	8(%rcx), %rdi
	xorl	%edx, %edx
	testq	%rax, %rax
	je	.L3288
	.p2align 5
	.p2align 4
	.p2align 3
.L3152:
	movzbl	(%rcx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.L3397
	leal	(%rdx,%rdx,4), %edx
	addq	$1, %rcx
	leal	-48(%rax,%rdx,2), %edx
	cmpq	%rcx, %rdi
	jne	.L3152
	testl	%edx, %edx
	je	.L3397
	jmp	.L3150
.L3408:
	movq	96(%rsp), %rdi
	cmpq	%r12, %rdi
	je	.L3397
	movq	24(%rsp), %rdx
	cmpb	$10, (%rdx,%rdi)
	jne	.L3397
	cmpl	%r11d, %ebx
	jne	.L3397
	addq	$2, %rcx
	movq	%rcx, 96(%rsp)
	jmp	.L3120
	.p2align 4,,10
	.p2align 3
.L3118:
	cmpl	%r11d, %ebx
	jne	.L3120
	jmp	.L3397
.L3412:
	movzbl	(%rdi), %edx
	leal	-97(%rdx), %ecx
	cmpb	$25, %cl
	ja	.L3155
	cmpq	$1, %rax
	jne	.L3397
	leal	-32(%rdx), %ecx
	cmpb	$102, %dl
	je	.L3159
	cmpb	$84, %cl
	jne	.L3397
.L3159:
	movzbl	%cl, %ecx
.L3162:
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
	jmp	.L3161
.L3200:
	movl	$0, 88(%rsp)
	xorl	%r12d, %r12d
	movl	$0, 92(%rsp)
	jmp	.L3085
.L3403:
	movl	136(%rsp), %r15d
	movq	144(%rsp), %r9
	movq	152(%rsp), %rbx
	cmpq	%r12, %rcx
	je	.L3165
	movl	20(%rsp), %edx
	testl	%edx, %edx
	jne	.L3414
.L3165:
	addq	$1, 160(%rsp)
	movq	8(%rsp), %rax
	testq	%rax, %rax
	je	.L3168
	movq	32(%rax), %rax
	cmpq	$1, %rax
	je	.L3415
	cmpq	$2, %rax
	je	.L3416
.L3171:
	cmpl	$1, 172(%rsp)
	je	.L3172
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
	jne	.L3173
	cmpq	$0, 16(%rax)
	je	.L3168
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
.L3186:
	movq	8(%rsp), %rax
	movq	16(%rax), %rdi
	testq	%rdi, %rdi
	je	.L3175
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
	call	hrdbf_app_call_block
	movzwl	112(%rsp), %esi
	movq	136(%rsp), %r10
	movq	120(%rsp), %r8
	testq	%rax, %rax
	movl	152(%rsp), %r11d
	movq	%r10, 24(%r15)
	movq	176(%rsp), %r9
	movw	%si, 6(%r8)
	movq	184(%rsp), %rcx
	jne	.L3175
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
.L3172:
	cmpq	%r12, %rcx
	jb	.L3176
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %rbx
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L3214
	testq	%rbx, %rbx
	je	.L3214
	movq	80(%rsp), %rax
	movq	%rbx, %r12
	movq	%r14, %rcx
	jmp	.L3177
.L3178:
	movzbl	(%rcx,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax,%rbx)
.L3177:
	cmpq	%rbp, %rax
	jb	.L3178
	movl	168(%rsp), %esi
	movq	%rbx, %rdi
	call	hrdbf_file_stamp
	movq	%rbp, 80(%rsp)
	movq	%rbp, %rdx
	testl	%eax, %eax
	jne	.L3085
	movq	%rbx, %rsi
	movl	$hrdbf_maintenance_view, %edi
	call	hrdbf_open
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 88(%rsp)
	jmp	.L3085
	.p2align 4,,10
	.p2align 3
.L3155:
	cmpq	$1, %rax
	jne	.L3397
	movzbl	%dl, %ecx
	cmpb	$84, %dl
	je	.L3162
	cmpl	$70, %ecx
	je	.L3162
	cmpl	$63, %ecx
	jne	.L3397
	jmp	.L3396
.L3404:
	movzwl	14(%rdx), %ecx
	movq	104(%rsp), %rsi
	addq	%rsi, %rcx
	jmp	.L3125
.L3189:
	movq	%r8, %rdi
	cmpb	$68, %r9b
	jne	.L3147
	jmp	.L3288
.L3175:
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
.L3168:
	imulq	$160912, 128(%rsp), %rax
	addl	$1, 92(%rsp)
	movzwl	hrdbf_wa_tab+34(%rax), %eax
	addq	%rax, %r9
	jmp	.L3172
.L3096:
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.L3101
	movl	%r9d, %eax
	andl	$-9, %eax
	cmpb	$70, %al
	jne	.L3187
	movq	%rcx, 96(%rsp)
	jmp	.L3143
.L3196:
	movq	$0, 64(%rsp)
	xorl	%r12d, %r12d
	movl	%ebp, 88(%rsp)
	movl	$0, 92(%rsp)
	movq	$0, 80(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L3085
.L3204:
	movl	$0, 88(%rsp)
	xorl	%r12d, %r12d
	jmp	.L3085
.L3414:
	movq	24(%rsp), %rax
	cmpb	$13, (%rax,%rcx)
	je	.L3417
.L3166:
	movq	24(%rsp), %rax
	cmpb	$10, (%rax,%rcx)
	jne	.L3397
	addq	$1, %rcx
	jmp	.L3165
.L3415:
	movq	8(%rsp), %rax
	movq	160(%rsp), %rsi
	cmpq	%rsi, 40(%rax)
	jb	.L3172
	jmp	.L3171
.L3416:
	movq	8(%rsp), %rax
	movq	160(%rsp), %rsi
	cmpq	%rsi, 40(%rax)
	je	.L3171
	jmp	.L3172
.L3187:
	cmpb	$68, %r9b
	je	.L3211
	movq	%rcx, 96(%rsp)
	xorl	%eax, %eax
	leaq	240(%rsp), %rdi
	jmp	.L3147
.L3173:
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
	call	hrdbf_app_call_block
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
	jne	.L3186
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
	jmp	.L3172
.L3417:
	addq	$1, %rcx
	cmpq	%r12, %rcx
	je	.L3397
	jmp	.L3166
.L3407:
	cmpl	%r11d, %ebx
	jne	.L3397
	imulq	$10057, 128(%rsp), %rdx
	leaq	4(%rdx,%r15), %rdx
	salq	$4, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.L3418
	movl	%r9d, %ecx
	andl	$-9, %ecx
	cmpb	$70, %cl
	jne	.L3190
	movq	%r12, 96(%rsp)
	movzbl	12(%rdx), %ecx
	leaq	240(%rsp), %rdi
	jmp	.L3188
.L3214:
	movq	%rbp, 80(%rsp)
	jmp	.L3397
.L3211:
	movq	%rcx, 96(%rsp)
	jmp	.L3288
.L3413:
	movq	%rbx, %r12
	jmp	.L3086
.L3190:
	movq	%r12, 96(%rsp)
	cmpb	$68, %r9b
	je	.L3288
	leaq	240(%rsp), %rdi
	jmp	.L3147
.L3418:
	movzwl	14(%rdx), %ecx
	movq	104(%rsp), %rsi
	movq	%r12, 96(%rsp)
	addq	%rsi, %rcx
	jmp	.L3126
	.size	hrdbf_app_import_text_impl, .-hrdbf_app_import_text_impl
	.section	.rodata.str1.8
	.align 8
.LC126:
	.string	"hbc: DBF predicate cannot write a record\n"
	.section	.rodata.str1.1
.LC127:
	.string	"hbc: DBF no workarea is open\n"
	.section	.rodata.str1.8
	.align 8
.LC128:
	.string	"hbc: DBF delete/recall requires a readonly=.F. open\n"
	.align 8
.LC129:
	.string	"hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\n"
	.align 8
.LC130:
	.string	"hbc: structural CDX present but not admitted (one tag, subset, size or format)\n"
	.align 8
.LC131:
	.string	"hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC132:
	.string	"hbc: DBF production index missing\n"
	.align 8
.LC133:
	.string	"hbc: shared production CDX writes require FLock\n"
	.align 8
.LC134:
	.string	"hbc: shared DBF write requires RLock/FLock\n"
	.text
	.p2align 4
	.type	hrdbf_app_require_flag_writable, @function
hrdbf_app_require_flag_writable:
	cmpl	$1, hrdbf_callback_mode(%rip)
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	je	.L3438
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.L3439
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.L3440
	movl	156344(%rbx), %ebp
	cmpl	$2, %ebp
	je	.L3441
	cmpl	$3, %ebp
	je	.L3442
	cmpl	$4, %ebp
	je	.L3443
	call	hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.L3426
	cmpl	$1, %ebp
	jne	.L3444
	cmpl	$3, 34020(%rbx)
	jne	.L3419
.L3428:
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+34024(%r12), %eax
	testl	%eax, %eax
	jne	.L3419
	movl	$.LC133, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3426:
	cmpl	$3, 34020(%rbx)
	je	.L3445
.L3419:
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L3445:
	movl	34024(%rbx), %eax
	cmpl	$1, %ebp
	je	.L3428
	testl	%eax, %eax
	jne	.L3419
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+32992(%rax), %edx
	movq	hrdbf_wa_tab+24(%rax), %rcx
	addq	$hrdbf_wa_tab, %rax
	testl	%edx, %edx
	je	.L3431
	imulq	$40228, %r12, %r12
	addq	%rdx, %r12
	leaq	hrdbf_wa_tab(,%r12,4), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L3432:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rcx
	je	.L3419
	addq	$4, %rax
	cmpq	%rsi, %rax
	jne	.L3432
.L3431:
	movl	$.LC134, %edi
	call	hrdbf_app_fail
.L3443:
	movl	$.LC131, %edi
	call	hrdbf_app_fail
.L3442:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
.L3441:
	movl	$.LC129, %edi
	call	hrdbf_app_fail
.L3440:
	movl	$.LC128, %edi
	call	hrdbf_app_fail
.L3439:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L3438:
	movl	$.LC126, %edi
	call	hrdbf_app_fail
.L3444:
	movl	$.LC132, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_require_flag_writable, .-hrdbf_app_require_flag_writable
	.section	.rodata.str1.8
	.align 8
.LC135:
	.string	"hbc: DBF field write requires a readonly=.F. open\n"
	.text
	.p2align 4
	.type	hrdbf_app_require_writable, @function
hrdbf_app_require_writable:
	cmpl	$1, hrdbf_callback_mode(%rip)
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	je	.L3465
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.L3466
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.L3467
	movl	156344(%rbx), %ebp
	cmpl	$2, %ebp
	je	.L3468
	cmpl	$3, %ebp
	je	.L3469
	cmpl	$4, %ebp
	je	.L3470
	call	hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.L3453
	cmpl	$1, %ebp
	jne	.L3471
	cmpl	$3, 34020(%rbx)
	jne	.L3456
.L3455:
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+34024(%r12), %eax
	testl	%eax, %eax
	jne	.L3456
	movl	$.LC133, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3453:
	cmpl	$3, 34020(%rbx)
	je	.L3472
.L3456:
	popq	%rbx
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_guard_record_layout
	.p2align 4,,10
	.p2align 3
.L3472:
	movl	34024(%rbx), %eax
	cmpl	$1, %ebp
	je	.L3455
	testl	%eax, %eax
	jne	.L3456
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+32992(%rax), %edx
	movq	hrdbf_wa_tab+24(%rax), %rcx
	addq	$hrdbf_wa_tab, %rax
	testl	%edx, %edx
	je	.L3458
	imulq	$40228, %r12, %r12
	addq	%rdx, %r12
	leaq	hrdbf_wa_tab(,%r12,4), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L3459:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rcx
	je	.L3456
	addq	$4, %rax
	cmpq	%rsi, %rax
	jne	.L3459
.L3458:
	movl	$.LC134, %edi
	call	hrdbf_app_fail
.L3470:
	movl	$.LC131, %edi
	call	hrdbf_app_fail
.L3469:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
.L3468:
	movl	$.LC129, %edi
	call	hrdbf_app_fail
.L3467:
	movl	$.LC135, %edi
	call	hrdbf_app_fail
.L3466:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L3465:
	movl	$.LC126, %edi
	call	hrdbf_app_fail
.L3471:
	movl	$.LC132, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_require_writable, .-hrdbf_app_require_writable
	.section	.rodata.str1.8
	.align 8
.LC136:
	.string	"hbc: DBF maintenance requires exclusive writable open\n"
	.align 8
.LC137:
	.string	"hbc: DBF maintenance cannot use previously closed index bags; reopen and attach all indexes\n"
	.align 8
.LC138:
	.string	"hbc: DBF maintenance requires clearing active relations first\n"
	.align 8
.LC139:
	.string	"hbc: DBF maintenance index sibling path too long\n"
	.align 8
.LC140:
	.string	"hbc: DBF maintenance found unopened sibling index\n"
	.text
	.p2align 4
	.type	hrdbf_app_maintenance_guard, @function
hrdbf_app_maintenance_guard:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.L3486
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$160912, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.L3487
	movl	34028(%rbx), %r9d
	testl	%r9d, %r9d
	je	.L3476
	cmpl	$1, 34020(%rbx)
	jne	.L3476
	call	hrdbf_app_require_writable
	movl	156348(%rbx), %r8d
	testl	%r8d, %r8d
	jne	.L3488
	leaq	0(,%rbp,4), %rcx
	movq	%rbx, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.L3481:
	movl	156640(%rdx), %edi
	testl	%edi, %edi
	jne	.L3479
	movl	156640(%rax), %esi
	testl	%esi, %esi
	jne	.L3479
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.L3481
	imulq	$160912, %rbp, %rbp
	movq	hrdbf_wa_tab+123568(%rbp), %rax
	addq	$4, %rax
	cmpq	$4095, %rax
	ja	.L3489
	call	hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	jne	.L3490
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L3479:
	movl	$.LC138, %edi
	call	hrdbf_app_fail
.L3476:
	movl	$.LC136, %edi
	call	hrdbf_app_fail
.L3488:
	movl	$.LC137, %edi
	call	hrdbf_app_fail
.L3487:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L3486:
	call	hrdbf_app_no_callback.part.0
.L3490:
	movl	$.LC140, %edi
	call	hrdbf_app_fail
.L3489:
	movl	$.LC139, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_maintenance_guard, .-hrdbf_app_maintenance_guard
	.section	.rodata.str1.8
	.align 8
.LC141:
	.string	"hbc: DBF field decoding failed\n"
	.align 8
.LC142:
	.string	"hbc: DBF field string allocation failed\n"
	.align 8
.LC143:
	.string	"hbc: DBF memo string allocation failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
	pushq	%rbx
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L3520
	testq	%rdi, %rdi
	jle	.L3493
	leaq	hrdbf_wa_tab(%rax), %rcx
	movzwl	36(%rcx), %eax
	cmpq	%rdi, %rax
	jge	.L3494
.L3493:
	movl	$1, %eax
	xorl	%edx, %edx
.L3495:
	addq	$336, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L3494:
	movq	%rsp, %rdx
	movq	%rsi, %rbx
	movl	%edi, %esi
	movq	%rcx, %rdi
	call	hrdbf_get
	movzbl	1(%rsp), %edx
	movq	8(%rsp), %rdi
	testl	%eax, %eax
	jne	.L3521
	movzbl	(%rsp), %ecx
	cmpb	$67, %cl
	je	.L3522
	cmpb	$77, %cl
	je	.L3523
	movzbl	2(%rsp), %eax
	cmpb	$66, %cl
	je	.L3524
	subl	$61, %ecx
	cmpb	$23, %cl
	ja	.L3508
	movl	$1, %esi
	salq	%cl, %rsi
	testl	$8388617, %esi
	jne	.L3509
	testl	$135680, %esi
	jne	.L3507
	cmpb	$7, %cl
	jne	.L3508
	movl	40(%rsp), %ecx
	movl	$11, %eax
	movq	%rcx, %rdx
	jmp	.L3495
	.p2align 4,,10
	.p2align 3
.L3523:
	leaq	80(%rsp), %rax
	testq	%rdi, %rdi
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rsi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rcx
	testq	%rax, %rax
	je	.L3525
.L3505:
	addq	$336, %rsp
	movl	$4, %eax
	movq	%rcx, %rdx
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L3522:
	movzbl	%dl, %esi
	testq	%rdi, %rdi
	je	.L3526
.L3498:
	call	*%rbx
	movq	%rax, %rcx
	testq	%rax, %rax
	jne	.L3505
	movl	$.LC142, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3524:
	cmpb	$0, 24(%rsp)
	jne	.L3527
.L3507:
	salq	$16, %rdx
	salq	$8, %rax
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.L3495
	.p2align 4,,10
	.p2align 3
.L3527:
	salq	$8, %rax
	movq	32(%rsp), %rdx
	orq	$5, %rax
	jmp	.L3495
	.p2align 4,,10
	.p2align 3
.L3526:
	leaq	80(%rsp), %rdi
	movq	%rdi, %rax
	leaq	(%rdi,%rsi), %rcx
	testb	%dl, %dl
	je	.L3498
	testb	$1, %cl
	je	.L3500
	leaq	81(%rsp), %rax
	movb	$32, (%rdi)
	cmpq	%rax, %rcx
	je	.L3498
	.p2align 4
	.p2align 4
	.p2align 3
.L3500:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %rcx
	jne	.L3500
	jmp	.L3498
	.p2align 4,,10
	.p2align 3
.L3508:
	movzbl	56(%rsp), %ecx
	movl	$3, %eax
	movq	%rcx, %rdx
	jmp	.L3495
	.p2align 4,,10
	.p2align 3
.L3509:
	movq	48(%rsp), %rdx
	movl	$17, %eax
	jmp	.L3495
.L3520:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L3521:
	movl	$.LC141, %edi
	call	hrdbf_app_fail
.L3525:
	movl	$.LC143, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata.str1.1
.LC144:
	.string	"\n"
	.text
	.p2align 4
	.type	hrdbf_app_field_missing, @function
hrdbf_app_field_missing:
	movl	$1, %r10d
	movq	%rdi, %r8
	movq	%rsi, %r9
	pushq	%rbx
	movl	$2, %edi
	movq	%r10, %rax
	movl	$hrdbf_app_pre_field, %esi
	movl	$43, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%r10, %rax
	movq	%r8, %rsi
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC144, %esi
	movq	%r10, %rax
	movq	%r10, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %ecx
	leaq	hrdbf_wa_tab(%rdx), %rbx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	call	hrntx_file_close
	movq	%rbx, %rdi
	call	hrdbf_file_close
	xorl	%esi, %esi
	movl	$60, %eax
	movq	%r10, %rdi
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata.str1.8
	.align 8
.LC145:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata.str1.1
.LC146:
	.string	"DBF sharing/lock conflict"
.LC147:
	.string	"DBF snapshot lock conflict"
.LC148:
	.string	"OS seek failed"
.LC149:
	.string	"file size "
.LC150:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata.str1.8
	.align 8
.LC151:
	.string	"out of memory snapshotting the file"
	.section	.rodata.str1.1
.LC152:
	.string	"OS read failed"
	.section	.rodata.str1.8
	.align 8
.LC153:
	.string	"file changed size while being read"
	.align 8
.LC154:
	.string	"shared write rejects unsupported DBF header flags"
	.text
	.p2align 4
	.globl	hrdbf_file_open
	.type	hrdbf_file_open, @function
hrdbf_file_open:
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
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L3532
	movl	%r13d, %eax
	movb	$0, 34057(%rbp)
	movl	$0, %r10d
	movl	$257, %r8d
	andl	$-3, %eax
	movl	%r13d, 34020(%rbp)
	movq	$-100, %rdi
	cmpl	$1, %eax
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 34028(%rbp)
	sete	%al
	movzbl	%al, %eax
	leaq	524288(%rax,%rax), %rdx
	.p2align 4
	.p2align 3
.L3533:
	movq	%r8, %rax
	movq	%r12, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %rbx
	cmpq	$-4, %rax
	je	.L3533
	testq	%rax, %rax
	js	.L3588
	movl	$73, %eax
	cmpl	$1, %r13d
	jle	.L3589
	movl	$5, %esi
	movq	%rbx, %rdi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3537
	pxor	%xmm0, %xmm0
	movl	$72, %r8d
	movl	$37, %esi
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movups	%xmm0, 40(%rsp)
	.p2align 4
	.p2align 3
.L3541:
	movq	%r8, %rax
	movq	%rbx, %rdi
	leaq	32(%rsp), %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3541
	testq	%rax, %rax
	js	.L3590
.L3538:
	movl	$8, %r8d
	xorl	%r15d, %r15d
	movq	%rbx, %rdi
	movl	$2, %edx
	movq	%r8, %rax
	movq	%r15, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r14
	testq	%rax, %rax
	js	.L3591
	cmpq	$32, %rax
	jle	.L3592
	cmpq	$1073741824, %rax
	jg	.L3593
	movq	%r8, %rax
	movq	%r15, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3594
	movq	%r14, 32968(%rbp)
	xorl	%r9d, %r9d
	movq	%r15, %rdi
	movq	%r14, %rsi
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
	jnb	.L3595
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L3548
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	testq	%rdx, %rdx
	jne	.L3549
	jmp	.L3550
	.p2align 4,,10
	.p2align 3
.L3597:
	movq	32960(%rbp), %rsi
.L3549:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
	movq	%rbx, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3551
	testq	%rax, %rax
	jle	.L3596
	addq	%rax, %r8
.L3551:
	movq	32968(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.L3597
.L3550:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.L3553:
	movq	%r8, %rax
	movq	%rbx, %rdi
	movl	$1, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3553
	testq	%rax, %rax
	jne	.L3598
	movq	32960(%rbp), %rsi
	cmpl	$3, %r13d
	je	.L3599
.L3555:
	movzbl	(%rsi), %eax
	cmpb	$-125, %al
	je	.L3566
	cmpb	$-11, %al
	je	.L3566
.L3556:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call	hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L3565
	cmpl	$1, %r13d
	jle	.L3560
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movl	$72, %r8d
	movl	$37, %esi
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movw	%ax, 32(%rsp)
	movups	%xmm0, 40(%rsp)
	.p2align 4
	.p2align 3
.L3559:
	movq	%r8, %rax
	movq	%rbx, %rdi
	leaq	32(%rsp), %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3559
	testq	%rax, %rax
	js	.L3586
.L3560:
	movq	%rbx, 34032(%rbp)
	movb	$1, 34040(%rbp)
	jmp	.L3530
	.p2align 4,,10
	.p2align 3
.L3589:
	movl	$6, %esi
	movq	%rbx, %rdi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L3538
.L3537:
	movq	%rax, 8(%rsp)
	movq	%rax, %rdx
	movl	$.LC146, %esi
.L3587:
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	call	ferr
	movq	8(%rsp), %rax
	movl	$7, %r10d
	addq	$13, %rax
	testq	$-3, %rax
	sete	%r12b
	jmp	.L3540
.L3588:
	movq	%rax, %rdx
	movl	$.LC145, %esi
	movq	%rbp, %rdi
	call	ferr
	.p2align 4
	.p2align 3
.L3532:
	movl	$7, %r10d
.L3530:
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
.L3595:
	movq	$0, 32960(%rbp)
.L3548:
	movl	$.LC151, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$8, %r10d
	movq	$0, 32968(%rbp)
	call	fset
	.p2align 4
	.p2align 3
.L3540:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L3561
	xorl	%r12d, %r12d
	movl	$7, %r10d
.L3561:
	movq	%rbp, %rdi
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L3532
	movl	%r12d, hrdbf_open_conflict(%rip)
	jmp	.L3530
	.p2align 4,,10
	.p2align 3
.L3592:
	movl	$.LC38, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$1, %r10d
	call	fset
	jmp	.L3540
	.p2align 4,,10
	.p2align 3
.L3596:
	movq	%rax, %rdx
	movl	$.LC152, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	call	ferr
	movl	$7, %r10d
	jmp	.L3540
	.p2align 4,,10
	.p2align 3
.L3591:
	movq	%rax, %rdx
	movl	$.LC148, %esi
	movq	%rbp, %rdi
	call	ferr
.L3586:
	xorl	%r12d, %r12d
	movl	$7, %r10d
	jmp	.L3540
	.p2align 4,,10
	.p2align 3
.L3593:
	movl	$.LC149, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$4, %r10d
	call	fset
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	fdec
	movl	$.LC150, %esi
	movq	%rbp, %rdi
	call	fcat
	jmp	.L3540
.L3590:
	movq	%rax, 8(%rsp)
	movq	%rax, %rdx
	movl	$.LC147, %esi
	jmp	.L3587
.L3565:
	xorl	%r12d, %r12d
	jmp	.L3540
.L3566:
	movl	34028(%rbp), %edx
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call	load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L3565
	movq	32960(%rbp), %rsi
	jmp	.L3556
.L3594:
	movl	$.LC148, %esi
	movq	%rbp, %rdi
	call	fset
	jmp	.L3586
.L3599:
	cmpb	$1, 28(%rsi)
	jbe	.L3555
	movl	$.LC154, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$3, %r10d
	call	fset
	jmp	.L3540
.L3598:
	movl	$.LC153, %esi
	movq	%rbp, %rdi
	call	fset
	jmp	.L3586
	.size	hrdbf_file_open, .-hrdbf_file_open
	.p2align 4
	.globl	hrdbf_file_lock
	.type	hrdbf_file_lock, @function
hrdbf_file_lock:
	cmpb	$0, 40(%rdi)
	je	.L3629
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$32, %rsp
	movl	34028(%rdi), %eax
	testl	%eax, %eax
	je	.L3609
	movl	34020(%rdi), %eax
	cmpl	$1, %eax
	je	.L3604
	movl	34024(%rdi), %r11d
	testl	%r11d, %r11d
	jne	.L3604
	cmpl	$3, %eax
	jne	.L3609
	movl	32992(%rdi), %r10d
	testl	%r10d, %r10d
	jne	.L3609
	pxor	%xmm0, %xmm0
	movl	$1, %r9d
	movq	%rsp, %rdx
	movdqa	.LC155(%rip), %xmm3
	movaps	%xmm0, (%rsp)
	movq	34032(%rdi), %rdi
	movl	$37, %esi
	movl	$72, %r8d
	movw	%r9w, (%rsp)
	movaps	%xmm0, 16(%rsp)
	movups	%xmm3, 8(%rsp)
	.p2align 4
	.p2align 3
.L3605:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3605
	testq	%rax, %rax
	js	.L3609
	pxor	%xmm0, %xmm0
	movdqa	.LC118(%rip), %xmm4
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
.L3606:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3606
	testq	%rax, %rax
	js	.L3630
	movq	%rbx, %rdi
	call	hrdbf_file_refresh_locked
	movq	%rsp, %rdx
	testl	%eax, %eax
	jne	.L3631
	movl	$1, 34024(%rbx)
	.p2align 4
	.p2align 3
.L3604:
	movl	$1, %eax
.L3600:
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L3630:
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
.L3608:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3608
	.p2align 4
	.p2align 3
.L3609:
	xorl	%eax, %eax
	jmp	.L3600
	.p2align 4,,10
	.p2align 3
.L3629:
	xorl	%eax, %eax
	ret
.L3631:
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
.L3611:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3611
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
.L3612:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3612
	xorl	%eax, %eax
	jmp	.L3600
	.size	hrdbf_file_lock, .-hrdbf_file_lock
	.p2align 4
	.globl	hrdbf_file_rlock_at
	.type	hrdbf_file_rlock_at, @function
hrdbf_file_rlock_at:
	cmpb	$0, 40(%rdi)
	je	.L3670
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$32, %rsp
	movl	34028(%rdi), %r8d
	testl	%r8d, %r8d
	je	.L3634
	leaq	-1(%rsi), %rax
	movl	$4294967294, %edx
	movq	%rsi, %rbp
	cmpq	%rax, %rdx
	jb	.L3634
	movl	34020(%rdi), %eax
	cmpl	$1, %eax
	je	.L3636
	movl	34024(%rdi), %edi
	testl	%edi, %edi
	jne	.L3636
	cmpl	$3, %eax
	jne	.L3634
	movl	32992(%rbx), %esi
	testl	%esi, %esi
	je	.L3639
	movl	%esi, %edx
	movq	%rbx, %rax
	leaq	(%rbx,%rdx,4), %rcx
	jmp	.L3641
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L3674:
	addq	$4, %rax
	cmpq	%rax, %rcx
	je	.L3673
.L3641:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rbp
	jne	.L3674
.L3640:
	movl	$1, %eax
	jmp	.L3632
.L3648:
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
.L3650:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3650
	.p2align 4
	.p2align 3
.L3634:
	xorl	%eax, %eax
.L3632:
	addq	$32, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L3670:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3636:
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
.L3673:
	cmpl	$255, %esi
	ja	.L3634
.L3639:
	pxor	%xmm0, %xmm0
	movl	$1, %esi
	movq	%rsp, %rdx
	movabsq	$9223372028264841216, %r12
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
.L3643:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3643
	testq	%rax, %rax
	js	.L3634
	pxor	%xmm0, %xmm0
	movdqa	.LC118(%rip), %xmm3
	movl	$38, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movups	%xmm3, 8(%rsp)
	.p2align 4
	.p2align 3
.L3644:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3644
	testq	%rax, %rax
	js	.L3675
	movq	%rbx, %rdi
	call	hrdbf_file_refresh_locked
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
.L3647:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3647
	testl	%r9d, %r9d
	jne	.L3648
	testq	%rax, %rax
	js	.L3648
	cmpl	%ebp, 16(%rbx)
	jb	.L3648
	movl	32992(%rbx), %eax
	leal	1(%rax), %edx
	movl	%edx, 32992(%rbx)
	movl	%ebp, 32996(%rbx,%rax,4)
	jmp	.L3640
.L3675:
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
.L3646:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3646
	jmp	.L3634
	.size	hrdbf_file_rlock_at, .-hrdbf_file_rlock_at
	.p2align 4
	.globl	hrdbf_file_rlock
	.type	hrdbf_file_rlock, @function
hrdbf_file_rlock:
	cmpb	$0, 39(%rdi)
	jne	.L3676
	movq	24(%rdi), %rsi
	testq	%rsi, %rsi
	je	.L3676
	movl	16(%rdi), %eax
	cmpq	%rsi, %rax
	jb	.L3676
	jmp	hrdbf_file_rlock_at
	.p2align 4,,10
	.p2align 3
.L3676:
	xorl	%eax, %eax
	ret
	.size	hrdbf_file_rlock, .-hrdbf_file_rlock
	.p2align 4
	.globl	hrdbf_file_runlock_at
	.type	hrdbf_file_runlock_at, @function
hrdbf_file_runlock_at:
	cmpl	$3, 34020(%rdi)
	jne	.L3701
	movl	34024(%rdi), %edx
	movq	%rdi, %r8
	testl	%edx, %edx
	jne	.L3701
	leaq	-1(%rsi), %rax
	movl	$4294967294, %edx
	cmpq	%rax, %rdx
	jb	.L3701
	movl	32992(%rdi), %edx
	testl	%edx, %edx
	je	.L3701
	xorl	%r9d, %r9d
	jmp	.L3690
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L3684:
	addq	$1, %r9
	cmpq	%rdx, %r9
	je	.L3701
.L3690:
	movl	32996(%r8,%r9,4), %eax
	cmpq	%rsi, %rax
	jne	.L3684
	subq	$40, %rsp
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movq	34032(%r8), %rdi
	movaps	%xmm0, (%rsp)
	movq	%rsp, %rdx
	movl	$72, %r10d
	movw	%ax, (%rsp)
	movabsq	$9223372028264841216, %rax
	movaps	%xmm0, 16(%rsp)
	addq	%rax, %rsi
	movq	$1, 16(%rsp)
	movq	%rsi, 8(%rsp)
	movl	$37, %esi
	.p2align 4
	.p2align 3
.L3685:
	movq	%r10, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3685
	movl	$7, %edx
	testq	%rax, %rax
	js	.L3682
	movl	32992(%r8), %esi
	leal	1(%r9), %eax
	cmpl	%esi, %eax
	jnb	.L3689
	.p2align 5
	.p2align 4
	.p2align 3
.L3688:
	movl	32996(%r8,%rax,4), %ecx
	leal	-1(%rax), %edx
	addq	$1, %rax
	movl	%ecx, 32996(%r8,%rdx,4)
	cmpl	%esi, %eax
	jb	.L3688
.L3689:
	subl	$1, %esi
	xorl	%edx, %edx
	movl	%esi, 32992(%r8)
.L3682:
	movl	%edx, %eax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3701:
	xorl	%eax, %eax
	ret
	.size	hrdbf_file_runlock_at, .-hrdbf_file_runlock_at
	.p2align 4
	.globl	hrdbf_file_unlock
	.type	hrdbf_file_unlock, @function
hrdbf_file_unlock:
	cmpl	$3, 34020(%rdi)
	je	.L3705
	xorl	%eax, %eax
	ret
.L3705:
	pushq	%rbx
	movq	%rdi, %r9
	subq	$32, %rsp
	movl	34024(%rdi), %eax
	testl	%eax, %eax
	jne	.L3727
.L3707:
	movl	32992(%r9), %eax
	movl	$1, %ebx
	pxor	%xmm0, %xmm0
	movabsq	$9223372028264841216, %r10
	movq	%rsp, %rdx
	movl	$72, %r8d
	movl	$37, %esi
	.p2align 4
	.p2align 3
.L3713:
	testl	%eax, %eax
	je	.L3712
	subl	$1, %eax
	movl	$2, %r11d
	movaps	%xmm0, (%rsp)
	movabsq	$4294967296, %rcx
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
.L3715:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3715
	testq	%rax, %rax
	js	.L3711
	movl	32992(%r9), %eax
	subl	$1, %eax
	cmpl	$3, 34020(%r9)
	movl	%eax, 32992(%r9)
	je	.L3713
.L3712:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	ret
.L3711:
	addq	$32, %rsp
	movl	$7, %eax
	popq	%rbx
	ret
.L3727:
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movq	%rsp, %rdx
	movl	$37, %esi
	movaps	%xmm0, (%rsp)
	movq	34032(%rdi), %rdi
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movw	%ax, (%rsp)
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L3708:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3708
	testq	%rax, %rax
	js	.L3711
	pxor	%xmm0, %xmm0
	movl	$2, %ebx
	movl	$37, %esi
	movq	34032(%r9), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.LC155(%rip), %xmm0
	movw	%bx, (%rsp)
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L3710:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3710
	testq	%rax, %rax
	js	.L3711
	cmpl	$3, 34020(%r9)
	movl	$0, 34024(%r9)
	je	.L3707
	jmp	.L3712
	.size	hrdbf_file_unlock, .-hrdbf_file_unlock
	.p2align 4
	.globl	hrdbf_file_write_record
	.type	hrdbf_file_write_record, @function
hrdbf_file_write_record:
	movl	34028(%rdi), %r10d
	movl	$6, %eax
	testl	%r10d, %r10d
	je	.L3780
	cmpb	$0, 34040(%rdi)
	movq	%rdi, %r8
	je	.L3780
	cmpb	$0, 40(%rdi)
	je	.L3780
	subq	$40, %rsp
	cmpl	$3, 34020(%rdi)
	movq	%rsi, %r10
	je	.L3730
.L3783:
	movl	$1, %eax
	testq	%r10, %r10
	je	.L3728
	movl	16(%r8), %edx
	movl	$1, %eax
	cmpq	%r10, %rdx
	jb	.L3728
.L3739:
	movzwl	34(%r8), %edx
	subq	$1, %r10
	movzwl	32(%r8), %eax
	movl	$18, %r9d
	movq	32960(%r8), %rsi
	imulq	%rdx, %r10
	addq	%rax, %r10
	addq	%r10, %rsi
	testq	%rdx, %rdx
	je	.L3732
	.p2align 4
	.p2align 3
.L3731:
	movq	34032(%r8), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3731
	testq	%rax, %rax
	jle	.L3759
	cmpq	%rax, %rdx
	jb	.L3759
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L3731
.L3732:
	cmpl	$3, 34020(%r8)
	je	.L3784
.L3741:
	xorl	%eax, %eax
.L3728:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3780:
	ret
	.p2align 4,,10
	.p2align 3
.L3730:
	movl	34024(%rdi), %r9d
	testl	%r9d, %r9d
	jne	.L3783
	movl	32992(%rdi), %edx
	testl	%edx, %edx
	je	.L3728
	movq	%rdi, %rax
	leaq	(%rdi,%rdx,4), %rcx
	jmp	.L3735
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L3786:
	addq	$4, %rax
	cmpq	%rax, %rcx
	je	.L3785
.L3735:
	movl	32996(%rax), %edx
	cmpq	%rdx, %r10
	jne	.L3786
	movl	$1, %eax
	testq	%r10, %r10
	je	.L3728
	movl	16(%r8), %edx
	cmpq	%r10, %rdx
	jb	.L3728
	pxor	%xmm0, %xmm0
	movl	$1, %eax
	movq	%rsp, %rdx
	movl	$38, %esi
	movaps	%xmm0, (%rsp)
	movq	34032(%r8), %rdi
	movl	$72, %r9d
	movaps	%xmm0, 16(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movw	%ax, (%rsp)
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L3738:
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3738
	testq	%rax, %rax
	jns	.L3739
	jmp	.L3747
	.p2align 4,,10
	.p2align 3
.L3759:
	cmpl	$3, 34020(%r8)
	je	.L3787
.L3747:
	movl	$7, %eax
	jmp	.L3728
	.p2align 4,,10
	.p2align 3
.L3784:
	movl	34024(%r8), %ecx
	testl	%ecx, %ecx
	jne	.L3741
	pxor	%xmm0, %xmm0
	movl	$2, %edx
	movl	$37, %esi
	movq	34032(%r8), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movw	%dx, (%rsp)
	movq	%rsp, %rdx
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L3748:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3748
	testq	%rax, %rax
	js	.L3747
	xorl	%eax, %eax
	jmp	.L3728
	.p2align 4,,10
	.p2align 3
.L3785:
	movl	$6, %eax
	jmp	.L3728
	.p2align 4,,10
	.p2align 3
.L3787:
	movl	34024(%r8), %edi
	testl	%edi, %edi
	jne	.L3747
	pxor	%xmm0, %xmm0
	movl	$2, %esi
	movq	34032(%r8), %rdi
	movq	%rsp, %rdx
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movw	%si, (%rsp)
	movl	$37, %esi
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L3746:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3746
	jmp	.L3747
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append_ex
	.type	hrdbf_file_append_ex, @function
hrdbf_file_append_ex:
	movl	34028(%rdi), %ecx
	testl	%ecx, %ecx
	je	.L3788
	cmpb	$0, 34040(%rdi)
	je	.L3788
	cmpb	$0, 40(%rdi)
	je	.L3788
	cmpl	$3, 34020(%rdi)
	je	.L3795
.L3790:
	jmp	hrdbf_file_append_ex.part.0
	.p2align 4,,10
	.p2align 3
.L3795:
	movl	34024(%rdi), %eax
	testl	%eax, %eax
	jne	.L3790
.L3788:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append_ex, .-hrdbf_file_append_ex
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
	movl	34028(%rdi), %edx
	testl	%edx, %edx
	je	.L3796
	cmpb	$0, 34040(%rdi)
	je	.L3796
	cmpb	$0, 40(%rdi)
	je	.L3796
	cmpl	$3, 34020(%rdi)
	je	.L3803
.L3798:
	xorl	%edx, %edx
	jmp	hrdbf_file_append_ex.part.0
	.p2align 4,,10
	.p2align 3
.L3803:
	movl	34024(%rdi), %eax
	testl	%eax, %eax
	jne	.L3798
.L3796:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append, .-hrdbf_file_append
	.p2align 4
	.globl	hrdbf_file_write_memo
	.type	hrdbf_file_write_memo, @function
hrdbf_file_write_memo:
	movl	34028(%rdi), %r8d
	testl	%r8d, %r8d
	je	.L3820
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$56, %rsp
	cmpb	$0, 34056(%rdi)
	je	.L3823
	cmpb	$0, 40(%rdi)
	je	.L3823
	cmpl	$3, 34020(%rdi)
	movq	%rsi, %rbp
	movq	%rdx, %r13
	movq	%rcx, %r12
	jne	.L3806
	movl	34024(%rdi), %esi
	testl	%esi, %esi
	jne	.L3806
	movl	32992(%rdi), %edx
	movq	24(%rdi), %rcx
	testl	%edx, %edx
	je	.L3823
	movq	%rdi, %rax
	leaq	(%rdi,%rdx,4), %rsi
	jmp	.L3809
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L3841:
	addq	$4, %rax
	cmpq	%rax, %rsi
	je	.L3823
.L3809:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rcx
	jne	.L3841
	pxor	%xmm0, %xmm0
	movl	$1, %eax
	movl	$38, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, 16(%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 32(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movw	%ax, 16(%rsp)
	movups	%xmm0, 24(%rsp)
	.p2align 4
	.p2align 3
.L3810:
	movq	%r8, %rax
	leaq	16(%rsp), %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3810
	movl	$7, %r8d
	testq	%rax, %rax
	js	.L3804
	movq	34048(%rbx), %rdi
	leaq	8(%rsp), %rdx
	movl	$512, %esi
	movq	$0, 8(%rsp)
	movq	32976(%rbx), %r14
	movq	32984(%rbx), %r15
	call	hrdbf_refresh_bytes.constprop.0
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.L3812
	movq	8(%rsp), %rsi
	cmpq	32984(%rbx), %rsi
	jnb	.L3813
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L3812:
	movl	$7, %r8d
.L3814:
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
.L3818:
	movq	%r9, %rax
	leaq	16(%rsp), %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3818
	testq	%rax, %rax
	movl	$7, %eax
	cmovs	%eax, %r8d
	jmp	.L3804
	.p2align 4,,10
	.p2align 3
.L3823:
	movl	$6, %r8d
.L3804:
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
.L3806:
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
	jmp	hrdbf_file_write_memo_locked.part.0
	.p2align 4,,10
	.p2align 3
.L3820:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3813:
	movl	34028(%rbx), %ecx
	movq	%rax, 48(%rbx)
	movl	$6, %r8d
	movq	%rax, 32976(%rbx)
	movq	%rsi, 32984(%rbx)
	movq	%rsi, 56(%rbx)
	testl	%ecx, %ecx
	je	.L3815
	cmpb	$0, 34056(%rbx)
	je	.L3815
	cmpb	$0, 40(%rbx)
	je	.L3815
	movq	%r12, %rcx
	movq	%r13, %rdx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call	hrdbf_file_write_memo_locked.part.0
	movl	%eax, %r8d
.L3815:
	testq	%r14, %r14
	je	.L3814
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r15, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L3814
	jmp	.L3812
	.size	hrdbf_file_write_memo, .-hrdbf_file_write_memo
	.p2align 4
	.globl	hrntx_find_field
	.type	hrntx_find_field, @function
hrntx_find_field:
	movq	%rdx, %r9
	subq	$1, %rdx
	pushq	%rbp
	pushq	%rbx
	movzwl	36(%rdi), %ebp
	cmpq	$10, %rdx
	ja	.L3842
	testw	%bp, %bp
	je	.L3852
	movq	%rdi, %rbx
	movq	%rsi, %r10
	movq	%rdi, %r8
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.L3844:
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L3851:
	movzbl	64(%r8,%rcx), %eax
	testb	%al, %al
	je	.L3846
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
	jne	.L3846
	addq	$1, %rcx
	cmpq	%rcx, %r9
	jne	.L3851
.L3845:
	cmpq	$11, %rcx
	je	.L3855
	movl	%r11d, %eax
	salq	$4, %rax
	addq	%rbx, %rax
	cmpb	$0, 64(%rcx,%rax)
	je	.L3855
.L3850:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%ebp, %r11d
	jne	.L3844
.L3842:
	movl	%ebp, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3846:
	cmpq	%rcx, %r9
	jne	.L3850
	jmp	.L3845
	.p2align 4,,10
	.p2align 3
.L3855:
	movl	%r11d, %ebp
	popq	%rbx
	movl	%ebp, %eax
	popq	%rbp
	ret
.L3852:
	xorl	%ebp, %ebp
	jmp	.L3842
	.size	hrntx_find_field, .-hrntx_find_field
	.section	.rodata.str1.1
.LC156:
	.string	".NOT."
.LC157:
	.string	"!"
.LC158:
	.string	"("
.LC159:
	.string	".T."
.LC160:
	.string	".F."
.LC161:
	.string	"=="
.LC162:
	.string	"<>"
.LC163:
	.string	"!="
.LC164:
	.string	"<="
.LC165:
	.string	">="
.LC166:
	.string	"="
.LC167:
	.string	"<"
.LC168:
	.string	">"
	.text
	.p2align 4
	.type	cxprimary, @function
cxprimary:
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
	jbe	.L4047
.L3860:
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
.L4047:
	leal	1(%rbp), %eax
	movl	$.LC156, %esi
	movq	%rdi, %rbx
	movl	%eax, 24(%rdi)
	call	cxtok
	testl	%eax, %eax
	jne	.L3865
	movl	$.LC157, %esi
	call	cxtok
	testl	%eax, %eax
	je	.L4048
.L3865:
	movq	%rbx, %rdi
	call	cxprimary
	movl	%eax, %r14d
	movl	24(%rbx), %eax
	leal	-1(%rax), %ebp
	testl	%r14d, %r14d
	je	.L3864
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L3937
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-128, 64(%rdx,%rax)
.L3864:
	movl	%ebp, 24(%rbx)
	jmp	.L3860
	.p2align 4,,10
	.p2align 3
.L4048:
	movl	$.LC158, %esi
	call	cxtok
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.L4049
	movl	$.LC159, %esi
	call	cxtok
	testl	%eax, %eax
	je	.L3869
	movq	32(%rdi), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L3864
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-125, 64(%rdx,%rax)
.L4046:
	movl	$1, %r14d
	jmp	.L3864
	.p2align 4,,10
	.p2align 3
.L3937:
	xorl	%r14d, %r14d
	jmp	.L3864
	.p2align 4,,10
	.p2align 3
.L4049:
	call	cxor
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.L3868
.L4045:
	movl	24(%rbx), %eax
	leal	-1(%rax), %ebp
	jmp	.L3864
	.p2align 4,,10
	.p2align 3
.L3869:
	movl	$.LC160, %esi
	call	cxtok
	testl	%eax, %eax
	je	.L4050
	movq	32(%rdi), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L3864
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-124, 64(%rdx,%rax)
	jmp	.L4046
	.p2align 4,,10
	.p2align 3
.L3868:
	movl	$.LC23, %esi
	movq	%rbx, %rdi
	call	cxtok
	movl	%eax, %r14d
	jmp	.L4045
.L4050:
	movq	16(%rdi), %r15
	movq	8(%rdi), %r13
	movq	%r15, %r12
	cmpq	%r13, %r15
	jnb	.L3874
	movq	(%rdi), %rdx
	jmp	.L3875
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L3877:
	addq	$1, %r15
	movq	%r15, 16(%rbx)
	cmpq	%r13, %r15
	je	.L4051
.L3875:
	movzbl	(%rdx,%r15), %eax
	cmpb	$32, %al
	je	.L3877
	cmpb	$9, %al
	je	.L3877
	movq	16(%rbx), %r12
	cmpq	%r13, %r12
	jnb	.L3878
	movabsq	$288230372997595135, %rsi
	jmp	.L3882
	.p2align 4,,10
	.p2align 3
.L3879:
	subl	$65, %eax
	cmpb	$57, %al
	ja	.L3878
	btq	%rax, %rsi
	jnc	.L3878
.L3880:
	addq	$1, %r12
	movq	%r12, 16(%rbx)
	cmpq	%r13, %r12
	je	.L3878
.L3882:
	movzbl	(%rdx,%r12), %eax
	cmpb	$57, %al
	ja	.L3879
	cmpb	$47, %al
	ja	.L3880
.L3878:
	movq	%r12, %rax
	subq	%r15, %rax
	cmpq	$7, %rax
	je	.L4023
.L4044:
	movq	16(%rbx), %r12
.L3874:
	cmpq	%r12, %r15
	jnb	.L3864
	movq	40(%rbx), %rax
	movq	(%rbx), %rcx
	movq	%r12, %rdx
	subq	%r15, %rdx
	leaq	(%rcx,%r15), %rsi
	movq	%rax, %rdi
	movq	%rax, %r15
	movq	%rcx, 8(%rsp)
	movq	%rax, 16(%rsp)
	call	hrntx_find_field
	movzwl	36(%r15), %r15d
	movl	%eax, %r12d
	cmpl	%r15d, %eax
	jnb	.L3864
	cmpl	$126, %r12d
	ja	.L3864
	movl	$.LC161, %esi
	movq	%rbx, %rdi
	call	cxtok
	testl	%eax, %eax
	jne	.L3894
	movl	$.LC162, %esi
	call	cxtok
	testl	%eax, %eax
	jne	.L3895
	movl	$.LC163, %esi
	call	cxtok
	testl	%eax, %eax
	jne	.L3895
	movl	$.LC164, %esi
	call	cxtok
	testl	%eax, %eax
	jne	.L3940
	movl	$.LC165, %esi
	call	cxtok
	testl	%eax, %eax
	movl	%eax, 28(%rsp)
	jne	.L3941
	movl	$.LC166, %esi
	call	cxtok
	movl	28(%rsp), %r9d
	movl	%eax, %edx
	movl	%r12d, %eax
	testl	%edx, %edx
	jne	.L3896
	movl	$.LC167, %esi
	call	cxtok
	testl	%eax, %eax
	jne	.L3942
	movl	$.LC168, %esi
	call	cxtok
	movq	16(%rsp), %rcx
	movl	$4, %r9d
	movl	%eax, %esi
	movl	%r12d, %eax
	movq	%rax, %rdx
	salq	$4, %rdx
	movzbl	75(%rdx,%rcx), %edx
	testl	%esi, %esi
	je	.L4052
.L3896:
	movq	16(%rsp), %rcx
	movq	%rax, %rdx
	salq	$4, %rdx
	cmpb	$78, 75(%rdx,%rcx)
	jne	.L3864
.L3935:
	movq	16(%rsp), %rcx
	salq	$4, %rax
	addq	%rcx, %rax
	cmpb	$16, 76(%rax)
	ja	.L3864
	movzbl	77(%rax), %ecx
	cmpb	$16, %cl
	ja	.L3864
	jmp	.L3900
.L4054:
	movq	8(%rsp), %rsi
	movzbl	(%rsi,%rax), %edx
	cmpb	$32, %dl
	je	.L3902
	cmpb	$9, %dl
	jne	.L4053
.L3902:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
.L3900:
	movq	16(%rbx), %rax
	cmpq	%r13, %rax
	jb	.L4054
	jmp	.L3908
	.p2align 4,,10
	.p2align 3
.L4051:
	movq	%r15, %r12
	jmp	.L3874
.L4023:
	movzbl	(%rdx,%r15), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	cmpb	$68, %al
	jne	.L4044
	movzbl	1(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.L3886
	subl	$32, %eax
.L3886:
	cmpb	$69, %al
	jne	.L4044
	movzbl	2(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.L3887
	subl	$32, %eax
.L3887:
	cmpb	$76, %al
	jne	.L4044
	movzbl	3(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.L3888
	subl	$32, %eax
.L3888:
	cmpb	$69, %al
	jne	.L4044
	movzbl	4(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.L3889
	subl	$32, %eax
.L3889:
	cmpb	$84, %al
	jne	.L4044
	movzbl	5(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.L3890
	subl	$32, %eax
.L3890:
	cmpb	$69, %al
	jne	.L4044
	movzbl	6(%rdx,%r15), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.L3891
	subl	$32, %eax
.L3891:
	cmpb	$68, %al
	jne	.L4044
	movl	$.LC158, %esi
	movq	%rbx, %rdi
	call	cxtok
	testl	%eax, %eax
	jne	.L4055
	movq	%r12, 16(%rbx)
	jmp	.L3874
.L4052:
	cmpb	$76, %dl
	jne	.L3864
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L3864
	leal	1(%rax), %ecx
	addl	$1, %r12d
	movl	%ecx, 60(%rdx)
	movb	%r12b, 64(%rdx,%rax)
	jmp	.L4046
.L3895:
	movl	$1, %r9d
	movl	%r12d, %eax
	jmp	.L3896
.L3894:
	movl	%r12d, %eax
	movq	16(%rsp), %rcx
	movq	%rax, %rdx
	salq	$4, %rdx
	movzbl	75(%rdx,%rcx), %edx
	cmpb	$78, %dl
	je	.L4056
	cmpb	$67, %dl
	je	.L3924
	jmp	.L3864
.L4057:
	movq	8(%rsp), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpb	$32, %dl
	je	.L3926
	cmpb	$9, %dl
	jne	.L3927
.L3926:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
.L3924:
	movq	16(%rbx), %rax
	cmpq	%r13, %rax
	jb	.L4057
	cmpq	%rax, %r13
	je	.L3864
.L3927:
	movq	8(%rsp), %rcx
	leaq	(%rcx,%rax), %r9
	movzbl	(%r9), %edx
	cmpb	$39, %dl
	je	.L3948
	cmpb	$34, %dl
	jne	.L3864
.L3948:
	leaq	1(%rax), %rsi
	movq	%rsi, 16(%rbx)
	movq	%rsi, %rax
	movzbl	(%r9), %edi
	jmp	.L3929
.L4058:
	movq	8(%rsp), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpb	%dl, %dil
	je	.L3932
	subl	$32, %edx
	addq	$1, %rax
	cmpb	$94, %dl
	ja	.L3864
	movq	%rax, 16(%rbx)
.L3929:
	cmpq	%r13, %rax
	jb	.L4058
	cmpq	%rax, %r13
	je	.L3864
.L3932:
	movq	%rax, %r11
	subq	%rsi, %r11
	cmpq	$63, %r11
	ja	.L3864
	movq	32(%rbx), %rdx
	movl	60(%rdx), %ecx
	cmpl	$63, %ecx
	ja	.L3864
	leal	1(%rcx), %r10d
	movl	%ecx, %edi
	movl	%r10d, 60(%rdx)
	movb	$-120, 64(%rdx,%rdi)
	cmpl	$64, %r10d
	je	.L3864
	leal	2(%rcx), %edi
	addl	$1, %r12d
	movl	%edi, 60(%rdx)
	movb	%r12b, 64(%rdx,%r10)
	cmpl	$64, %edi
	je	.L3864
	addl	$3, %ecx
	movl	%ecx, 60(%rdx)
	movl	%eax, %ecx
	subl	%esi, %ecx
	xorl	%esi, %esi
	movb	%cl, 64(%rdx,%rdi)
.L3933:
	cmpq	%rsi, %r11
	je	.L4059
	movl	60(%rdx), %ecx
	cmpl	$63, %ecx
	ja	.L3864
	addq	$1, %rsi
	leal	1(%rcx), %r8d
	movzbl	(%r9,%rsi), %edi
	movl	%r8d, 60(%rdx)
	movb	%dil, 64(%rdx,%rcx)
	jmp	.L3933
.L4056:
	movl	$6, %r9d
	jmp	.L3935
.L3941:
	movl	$5, %r9d
	movl	%r12d, %eax
	jmp	.L3896
.L3940:
	movl	$3, %r9d
	movl	%r12d, %eax
	jmp	.L3896
.L4059:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
	jmp	.L4046
.L4061:
	movq	8(%rsp), %rsi
	movzbl	(%rsi,%rax), %edx
	leaq	1(%rax), %rsi
	cmpb	$32, %dl
	je	.L3910
	cmpb	$9, %dl
	jne	.L4060
.L3910:
	movq	%rsi, 16(%rbx)
	movq	%rsi, %rax
.L3908:
	cmpq	%r13, %rax
	jb	.L4061
	xorl	%r15d, %r15d
	leaq	1(%rax), %rsi
.L3909:
	movl	%r9d, 28(%rsp)
	xorl	%r11d, %r11d
	xorl	%eax, %eax
	xorl	%r10d, %r10d
	xorl	%edi, %edi
.L3917:
	leaq	-1(%rsi), %rdx
	cmpq	%r13, %rdx
	jnb	.L3914
	movq	8(%rsp), %r8
	movzbl	-1(%r8,%rsi), %edx
	cmpl	$46, %edx
	jne	.L3913
	testl	%r11d, %r11d
	jne	.L3913
	cmpq	%r13, %rsi
	jb	.L4062
.L3914:
	movl	28(%rsp), %r9d
	testl	%eax, %eax
	je	.L3864
	movabsq	$922337203685477580, %rax
	jmp	.L3919
.L3921:
	cmpq	%rdi, %rax
	jb	.L3864
	imulq	$10, %rdi, %rdi
	addl	$1, %r10d
.L3919:
	cmpl	%ecx, %r10d
	jb	.L3921
	testl	%r15d, %r15d
	je	.L3922
	negq	%rdi
.L3922:
	movq	32(%rbx), %rsi
	movl	60(%rsi), %eax
	cmpl	$63, %eax
	ja	.L3864
	leal	1(%rax), %ecx
	movl	%eax, %edx
	movl	%ecx, 60(%rsi)
	movb	$-122, 64(%rsi,%rdx)
	cmpl	$64, %ecx
	je	.L3864
	leal	2(%rax), %edx
	addl	$1, %r12d
	movl	%edx, 60(%rsi)
	movb	%r12b, 64(%rsi,%rcx)
	cmpl	$64, %edx
	je	.L3864
	addl	$3, %eax
	xorl	%ecx, %ecx
	movl	%eax, 60(%rsi)
	movb	%r9b, 64(%rsi,%rdx)
.L3923:
	cmpl	$63, %eax
	ja	.L3864
	leal	1(%rax), %edx
	movl	%edx, 60(%rsi)
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	addl	$8, %ecx
	movb	%dl, 64(%rsi,%rax)
	addq	$1, %rax
	cmpl	$64, %ecx
	jne	.L3923
	jmp	.L4046
.L4062:
	movzbl	(%r8,%rsi), %edx
	movb	%dl, 16(%rsp)
	subl	$48, %edx
	cmpb	$9, %dl
	ja	.L3914
	movq	%rsi, 16(%rbx)
	movl	$1, %r11d
.L3915:
	addq	$1, %rsi
	jmp	.L3917
.L3913:
	leal	-48(%rdx), %r8d
	cmpl	$9, %r8d
	ja	.L3914
	movq	%rsi, 16(%rbx)
	cmpl	%ecx, %r10d
	jb	.L3916
	testl	%r11d, %r11d
	je	.L3916
	cmpl	$48, %edx
	jne	.L3864
	movl	$1, %r11d
	movl	$1, %eax
	jmp	.L3915
.L3916:
	movabsq	$9223372036854775807, %rax
	movl	$10, %r9d
	xorl	%edx, %edx
	subq	%r8, %rax
	divq	%r9
	cmpq	%rdi, %rax
	jb	.L3864
	imulq	$10, %rdi, %rdi
	movl	$1, %eax
	addq	%r8, %rdi
	testl	%r11d, %r11d
	je	.L3915
	addl	$1, %r10d
	movl	%r11d, %eax
	jmp	.L3915
.L3942:
	movl	$2, %r9d
	movl	%r12d, %eax
	jmp	.L3896
.L4055:
	movl	$.LC23, %esi
	call	cxtok
	movl	%eax, %r14d
	testl	%eax, %eax
	je	.L3864
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L3937
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-123, 64(%rdx,%rax)
	jmp	.L3864
.L4053:
	subl	$65, %edx
	addq	%rax, %rsi
	cmpb	$57, %dl
	ja	.L3908
	movabsq	$288230372997595135, %r11
	btq	%rdx, %r11
	jnc	.L3908
	movq	%rax, %rdx
	jmp	.L3907
.L3903:
	subl	$65, %edi
	cmpb	$57, %dil
	ja	.L3905
	btq	%rdi, %r11
	jnc	.L3905
.L3904:
	addq	$1, %rdx
	movq	%rdx, 16(%rbx)
	cmpq	%r13, %rdx
	je	.L3905
.L3907:
	movq	8(%rsp), %rdi
	movzbl	(%rdi,%rdx), %edi
	cmpb	$57, %dil
	ja	.L3903
	cmpb	$47, %dil
	ja	.L3904
.L3905:
	movq	16(%rsp), %r13
	subq	%rax, %rdx
	movb	%cl, 28(%rsp)
	movl	%r9d, 8(%rsp)
	movq	%r13, %rdi
	call	hrntx_find_field
	movl	%eax, %edx
	cmpl	%r15d, %eax
	jnb	.L3864
	cmpl	$126, %eax
	ja	.L3864
	movl	%eax, %eax
	salq	$4, %rax
	addq	%rax, %r13
	cmpb	$78, 75(%r13)
	jne	.L3864
	cmpb	$16, 76(%r13)
	ja	.L3864
	movzbl	28(%rsp), %ecx
	cmpb	77(%r13), %cl
	movl	8(%rsp), %r9d
	jne	.L3864
	movq	32(%rbx), %rax
	movl	60(%rax), %ecx
	cmpl	$63, %ecx
	ja	.L3864
	leal	1(%rcx), %esi
	movl	%ecx, %edi
	movl	%esi, 60(%rax)
	movb	$-121, 64(%rax,%rdi)
	cmpl	$64, %esi
	je	.L3864
	leal	2(%rcx), %edi
	addl	$1, %r12d
	movl	%edi, 60(%rax)
	movb	%r12b, 64(%rax,%rsi)
	cmpl	$64, %edi
	je	.L3864
	leal	3(%rcx), %esi
	movl	%esi, 60(%rax)
	movb	%r9b, 64(%rax,%rdi)
	cmpl	$64, %esi
	je	.L3864
	addl	$4, %ecx
	addl	$1, %edx
	movl	%ecx, 60(%rax)
	movb	%dl, 64(%rax,%rsi)
	jmp	.L4046
.L4060:
	movq	8(%rsp), %rdx
	xorl	%r15d, %r15d
	addq	%rdx, %rax
	movzbl	(%rax), %edx
	subl	$43, %edx
	andb	$-3, %dl
	jne	.L3909
	xorl	%r15d, %r15d
	movq	%rsi, 16(%rbx)
	cmpb	$45, (%rax)
	sete	%r15b
	jmp	.L3911
.L4031:
	movq	8(%rsp), %rax
	movzbl	(%rax,%rsi), %eax
	addq	$1, %rsi
	cmpb	$32, %al
	je	.L3912
	cmpb	$9, %al
	jne	.L3909
.L3912:
	movq	%rsi, 16(%rbx)
.L3911:
	cmpq	%rsi, %r13
	jne	.L4031
	leaq	1(%r13), %rsi
	jmp	.L3909
	.size	cxprimary, .-cxprimary
	.section	.rodata.str1.1
.LC169:
	.string	".AND."
	.text
	.p2align 4
	.type	cxand, @function
cxand:
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$8, %rsp
	call	cxprimary
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.L4066
	.p2align 4
	.p2align 3
.L4064:
	movl	$.LC169, %esi
	movq	%rbx, %rdi
	call	cxtok
	testl	%eax, %eax
	je	.L4063
	movq	%rbx, %rdi
	call	cxprimary
	testl	%eax, %eax
	je	.L4066
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L4066
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-127, 64(%rdx,%rax)
	jmp	.L4064
	.p2align 4,,10
	.p2align 3
.L4066:
	xorl	%ebp, %ebp
.L4063:
	addq	$8, %rsp
	movl	%ebp, %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	cxand, .-cxand
	.section	.rodata.str1.1
.LC170:
	.string	".OR."
	.text
	.p2align 4
	.type	cxor, @function
cxor:
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$8, %rsp
	call	cxand
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.L4077
	.p2align 4
	.p2align 3
.L4075:
	movl	$.LC170, %esi
	movq	%rbx, %rdi
	call	cxtok
	testl	%eax, %eax
	je	.L4074
	movq	%rbx, %rdi
	call	cxand
	testl	%eax, %eax
	je	.L4077
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L4077
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-126, 64(%rdx,%rax)
	jmp	.L4075
	.p2align 4,,10
	.p2align 3
.L4077:
	xorl	%ebp, %ebp
.L4074:
	addq	$8, %rsp
	movl	%ebp, %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	cxor, .-cxor
	.section	.rodata.str1.1
.LC171:
	.string	"UPPER"
.LC172:
	.string	"LOWER"
.LC173:
	.string	"DTOS"
.LC174:
	.string	"LEFT"
.LC175:
	.string	"RIGHT"
.LC176:
	.string	"SUBSTR"
	.text
	.p2align 4
	.type	nxkcomponent, @function
nxkcomponent:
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
	cmpq	%r11, %r10
	jnb	.L4184
	movq	(%rdi), %rcx
	jmp	.L4088
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4089:
	addq	$1, %r10
	movq	%r10, 16(%r12)
	cmpq	%r11, %r10
	je	.L4184
.L4088:
	movzbl	(%rcx,%r10), %eax
	cmpb	$32, %al
	je	.L4089
	cmpb	$9, %al
	je	.L4089
	movq	16(%r12), %rdx
	cmpq	%r11, %rdx
	jnb	.L4087
	movabsq	$288230372997595135, %rsi
	jmp	.L4093
	.p2align 4,,10
	.p2align 3
.L4090:
	subl	$65, %eax
	cmpb	$57, %al
	ja	.L4087
	btq	%rax, %rsi
	jnc	.L4087
.L4091:
	addq	$1, %rdx
	movq	%rdx, 16(%r12)
	cmpq	%r11, %rdx
	je	.L4087
.L4093:
	movzbl	(%rcx,%rdx), %eax
	cmpb	$57, %al
	ja	.L4090
	cmpb	$47, %al
	ja	.L4091
.L4087:
	movl	%edx, %r9d
	subl	%r10d, %r9d
	je	.L4096
	movq	32(%r12), %r13
	movl	148(%r13), %ebx
	cmpl	$7, %ebx
	jbe	.L4191
.L4096:
	xorl	%eax, %eax
.L4085:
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
.L4184:
	movq	%r10, %rdx
	jmp	.L4087
	.p2align 4,,10
	.p2align 3
.L4191:
	movl	$40, %esi
	movq	%r12, %rdi
	call	nxkchar
	movq	(%r12), %rdi
	leaq	(%rdi,%r10), %rsi
	testl	%eax, %eax
	je	.L4139
	movl	%r9d, %edx
	movl	$85, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L4098:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.L4185
	movzbl	.LC171+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.L4192
	cmpq	%rdx, %rcx
	jne	.L4098
.L4185:
	movl	$76, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L4099:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.L4186
	movzbl	.LC172+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.L4193
	cmpq	%rdx, %rcx
	jne	.L4099
.L4186:
	movl	$68, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L4104:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.L4187
	movzbl	.LC173+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.L4194
	cmpq	%rdx, %rcx
	jne	.L4104
.L4187:
	movl	$76, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L4108:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.L4188
	movzbl	.LC174+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.L4195
	cmpq	%rdx, %rcx
	jne	.L4108
.L4188:
	movl	$82, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L4112:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.L4189
	movzbl	.LC175+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.L4196
	cmpq	%rdx, %rcx
	jne	.L4112
.L4189:
	movl	$83, %r8d
	xorl	%ecx, %ecx
.L4116:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.L4096
	movzbl	.LC176+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.L4197
	cmpq	%rdx, %rcx
	jne	.L4116
	jmp	.L4096
	.p2align 4,,10
	.p2align 3
.L4139:
	xorl	%ebp, %ebp
.L4097:
	movq	24(%r12), %r14
	movl	%r9d, %edx
	movq	%r14, %rdi
	call	hrntx_find_field
	movl	%eax, %r11d
	movzwl	36(%r14), %eax
	cmpl	%eax, %r11d
	jnb	.L4096
	movl	%r11d, %eax
	salq	$4, %rax
	addq	%rax, %r14
	movzbl	76(%r14), %r15d
	testl	%r15d, %r15d
	je	.L4096
	movzbl	75(%r14), %eax
	cmpl	$3, %ebp
	je	.L4198
	cmpb	$67, %al
	jne	.L4096
	leal	-1(%rbp), %eax
	movl	%r15d, 8(%rsp)
	cmpl	$1, %eax
	jbe	.L4150
	cmpl	$3, %ebp
	ja	.L4133
	xorl	%ebp, %ebp
	xorl	%r9d, %r9d
.L4134:
	movzwl	28(%r13), %edx
	movl	%edx, %eax
	addl	%r15d, %edx
	cmpl	%edx, 40(%r12)
	jb	.L4096
	leaq	(%rbx,%rbx,2), %rdx
	leal	1(%rbx), %ecx
	leaq	0(%r13,%rdx,2), %rdx
	movl	%ecx, 148(%r13)
	movw	%r11w, 152(%rdx)
	movb	%r9b, 154(%rdx)
	movb	%r15b, 155(%rdx)
	movb	%bpl, 156(%rdx)
	cmpl	$1, %ecx
	jne	.L4138
	movw	%r11w, 30(%r13)
.L4138:
	addl	%r15d, %eax
	movw	%ax, 28(%r13)
	movl	$1, %eax
	jmp	.L4085
.L4192:
	cmpq	%rdx, %rcx
	jne	.L4185
	movl	$1, %ebp
	jmp	.L4103
.L4193:
	cmpq	%rdx, %rcx
	jne	.L4186
	movl	$2, %ebp
.L4103:
	movq	16(%r12), %rax
	cmpq	%r11, %rax
	jb	.L4122
	jmp	.L4180
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4125:
	addq	$1, %rax
	movq	%rax, 16(%r12)
	cmpq	%rax, %r11
	je	.L4180
.L4122:
	movzbl	(%rdi,%rax), %edx
	leaq	(%rdi,%rax), %rsi
	cmpb	$32, %dl
	je	.L4125
	cmpb	$9, %dl
	je	.L4125
	movq	16(%r12), %rdx
	cmpq	%r11, %rdx
	jnb	.L4124
	movabsq	$288230372997595135, %r8
	jmp	.L4129
	.p2align 4,,10
	.p2align 3
.L4126:
	subl	$65, %ecx
	cmpb	$57, %cl
	ja	.L4124
	btq	%rcx, %r8
	jnc	.L4124
.L4127:
	addq	$1, %rdx
	movq	%rdx, 16(%r12)
	cmpq	%rdx, %r11
	je	.L4124
.L4129:
	movzbl	(%rdi,%rdx), %ecx
	cmpb	$57, %cl
	ja	.L4126
	cmpb	$47, %cl
	ja	.L4127
.L4124:
	movl	%edx, %r9d
	subl	%eax, %r9d
	jmp	.L4097
	.p2align 4,,10
	.p2align 3
.L4180:
	leaq	(%rdi,%rax), %rsi
	movq	%rax, %rdx
	jmp	.L4124
.L4198:
	cmpl	$8, %r15d
	jne	.L4096
	cmpb	$68, %al
	jne	.L4096
	movl	$8, 8(%rsp)
.L4137:
	xorl	%ebp, %ebp
	xorl	%r9d, %r9d
.L4132:
	movl	$41, %esi
	movq	%r12, %rdi
	call	nxkchar
	testl	%eax, %eax
	je	.L4096
	movl	8(%rsp), %r15d
	jmp	.L4134
.L4194:
	cmpq	%rdx, %rcx
	jne	.L4187
	movl	$3, %ebp
	jmp	.L4103
.L4150:
	xorl	%r9d, %r9d
	jmp	.L4132
.L4195:
	cmpq	%rdx, %rcx
	jne	.L4188
	movl	$4, %ebp
	jmp	.L4103
.L4133:
	movl	$44, %esi
	movq	%r12, %rdi
	call	nxkchar
	testl	%eax, %eax
	je	.L4096
	leaq	12(%rsp), %rsi
	call	nxknum
	testl	%eax, %eax
	je	.L4096
	movl	12(%rsp), %r14d
	cmpl	$6, %ebp
	je	.L4199
	cmpl	%r14d, %r15d
	cmovbe	%r15d, %r14d
	movl	%r14d, 8(%rsp)
	cmpl	$5, %ebp
	jne	.L4137
	subl	%r14d, %r15d
	movl	%r15d, %r9d
.L4190:
	xorl	%ebp, %ebp
	jmp	.L4132
.L4196:
	cmpq	%rdx, %rcx
	jne	.L4189
	movl	$5, %ebp
	jmp	.L4103
.L4197:
	movl	$6, %ebp
	cmpq	%rdx, %rcx
	je	.L4103
	jmp	.L4096
.L4199:
	cmpl	%r14d, %r15d
	jb	.L4096
	movl	$44, %esi
	call	nxkchar
	testl	%eax, %eax
	je	.L4096
	leaq	8(%rsp), %rsi
	call	nxknum
	testl	%eax, %eax
	je	.L4096
	leal	-1(%r14), %r9d
	subl	%r9d, %r15d
	cmpl	8(%rsp), %r15d
	jnb	.L4190
	movl	%r15d, 8(%rsp)
	xorl	%ebp, %ebp
	jmp	.L4132
	.size	nxkcomponent, .-nxkcomponent
	.p2align 4
	.globl	hrntx_filter_uses
	.type	hrntx_filter_uses, @function
hrntx_filter_uses:
	movl	60(%rdi), %r8d
	xorl	%eax, %eax
	testl	%r8d, %r8d
	jne	.L4206
	ret
	.p2align 4,,10
	.p2align 3
.L4202:
	cmpl	$135, %ecx
	je	.L4214
	cmpl	$136, %ecx
	je	.L4215
	cmpl	%esi, %ecx
	je	.L4212
	movl	%edx, %eax
.L4203:
	cmpl	%r8d, %eax
	jnb	.L4216
.L4206:
	movl	%eax, %ecx
	leal	1(%rax), %edx
	movzbl	64(%rdi,%rcx), %ecx
	cmpl	$134, %ecx
	jne	.L4202
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.L4212
	addl	$11, %eax
	cmpl	%r8d, %eax
	jb	.L4206
.L4216:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L4214:
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.L4212
	leal	3(%rax), %edx
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.L4212
	addl	$4, %eax
	jmp	.L4203
	.p2align 4,,10
	.p2align 3
.L4215:
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.L4212
	leal	2(%rax), %edx
	movzbl	64(%rdi,%rdx), %edx
	leal	3(%rdx,%rax), %eax
	jmp	.L4203
	.p2align 4,,10
	.p2align 3
.L4212:
	movl	$1, %eax
	ret
	.size	hrntx_filter_uses, .-hrntx_filter_uses
	.p2align 4
	.type	hrdbf_app_deleted_filter, @function
hrdbf_app_deleted_filter:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$160912, %r10, %r10
	movl	hrdbf_wa_tab+119220(%r10), %eax
	testl	%eax, %eax
	je	.L4223
	pushq	%rbx
	movq	%rax, %rbx
	addq	$hrdbf_wa_tab+34224, %r10
	xorl	%r11d, %r11d
	salq	$4, %rbx
	subq	%rax, %rbx
	salq	$7, %rbx
.L4222:
	movl	1872(%r10), %eax
	cmpl	$1, %eax
	jbe	.L4219
	leaq	(%rax,%rax,2), %rdx
	leaq	208(%r10), %rdi
	leaq	(%rax,%rdx,4), %r9
	salq	$4, %r9
	addq	%rdi, %r9
	.p2align 4
	.p2align 3
.L4220:
	movl	$133, %esi
	call	hrntx_filter_uses
	testl	%eax, %eax
	jne	.L4217
	addq	$208, %rdi
	cmpq	%r9, %rdi
	jne	.L4220
.L4221:
	addq	$1920, %r11
	addq	$1920, %r10
	cmpq	%rbx, %r11
	jne	.L4222
	xorl	%eax, %eax
.L4217:
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L4219:
	movl	$133, %esi
	movq	%r10, %rdi
	call	hrntx_filter_uses
	testl	%eax, %eax
	je	.L4221
	jmp	.L4217
.L4223:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_deleted_filter, .-hrdbf_app_deleted_filter
	.p2align 4
	.globl	hrntx_filter_match
	.type	hrntx_filter_match, @function
hrntx_filter_match:
	movl	44(%rdi), %ecx
	movl	$1, %eax
	testl	%ecx, %ecx
	je	.L4269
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
	je	.L4256
	movzwl	34(%rsi), %eax
	leal	-1(%rdx), %r8d
	movq	%rsi, %r15
	xorl	%r12d, %r12d
	movabsq	$141733920801, %r9
	xorl	%ebx, %ebx
	imulq	%rax, %r8
	movzwl	32(%rsi), %eax
	addq	%rax, %r8
	addq	(%rsi), %r8
	jmp	.L4255
	.p2align 4,,10
	.p2align 3
.L4273:
	leal	-1(%rbp), %eax
	xorl	%ecx, %ecx
	salq	$4, %rax
	movzwl	78(%rax,%r15), %eax
	movzbl	(%r8,%rax), %eax
	subl	$84, %eax
	cmpb	$37, %al
	ja	.L4234
	btq	%rax, %r9
	setc	%cl
.L4234:
	movl	%r12d, %eax
	movl	%edx, %ebx
	addl	$1, %r12d
	movb	%cl, 32(%rsp,%rax)
.L4235:
	cmpl	%r14d, %ebx
	jnb	.L4272
.L4255:
	movl	%ebx, %eax
	leal	1(%rbx), %edx
	movzbl	64(%r13,%rax), %ebp
	cmpl	$127, %ebp
	jbe	.L4273
	leal	-131(%rbp), %eax
	cmpl	$1, %eax
	jbe	.L4274
	cmpl	$133, %ebp
	je	.L4275
	cmpl	$128, %ebp
	je	.L4276
	leal	-134(%rbp), %eax
	cmpl	$1, %eax
	jbe	.L4277
	cmpl	$136, %ebp
	je	.L4278
	leal	-1(%r12), %ecx
	movzbl	32(%rsp,%rcx), %edi
	movq	%rcx, %rax
	leal	-2(%r12), %ecx
	movzbl	32(%rsp,%rcx), %r10d
	movl	%edi, %esi
	orb	%r10b, %sil
	setne	%sil
	cmpl	$129, %ebp
	jne	.L4254
	testb	%r10b, %r10b
	setne	%sil
	testb	%dil, %dil
	setne	%dil
	andl	%edi, %esi
.L4254:
	movl	%edx, %ebx
	movb	%sil, 32(%rsp,%rcx)
	movl	%eax, %r12d
	cmpl	%r14d, %ebx
	jb	.L4255
	.p2align 4
	.p2align 3
.L4272:
	cmpl	$1, %r12d
	je	.L4279
.L4256:
	xorl	%eax, %eax
.L4230:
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
.L4274:
	movl	%r12d, %eax
	cmpl	$131, %ebp
	movl	%edx, %ebx
	sete	32(%rsp,%rax)
	addl	$1, %r12d
	jmp	.L4235
	.p2align 4,,10
	.p2align 3
.L4275:
	movl	%r12d, %eax
	cmpb	$42, (%r8)
	movl	%edx, %ebx
	sete	32(%rsp,%rax)
	addl	$1, %r12d
	jmp	.L4235
	.p2align 4,,10
	.p2align 3
.L4276:
	leal	-1(%r12), %eax
	movl	%edx, %ebx
	cmpb	$0, 32(%rsp,%rax)
	sete	32(%rsp,%rax)
	jmp	.L4235
	.p2align 4,,10
	.p2align 3
.L4277:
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
	call	hrdbf_number
	movl	%eax, %ecx
	testl	%eax, %eax
	jne	.L4240
	xorl	%edx, %edx
	cmpl	$135, %ebp
	movq	(%rsp), %r8
	movl	8(%rsp), %r11d
	movabsq	$141733920801, %r9
	movl	12(%rsp), %r10d
	je	.L4280
	.p2align 5
	.p2align 4
	.p2align 3
.L4241:
	movl	%r10d, %eax
	addl	$1, %r10d
	movzbl	64(%r13,%rax), %eax
	salq	%cl, %rax
	addl	$8, %ecx
	orq	%rax, %rdx
	cmpl	$64, %ecx
	jne	.L4241
	addl	$11, %ebx
.L4242:
	movq	16(%rsp), %rax
	testl	%r11d, %r11d
	je	.L4263
	cmpl	$6, %r11d
	je	.L4263
	cmpl	$1, %r11d
	je	.L4281
	cmpl	$2, %r11d
	je	.L4282
	cmpl	$3, %r11d
	je	.L4283
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setge	%cl
	cmpl	$4, %r11d
	je	.L4284
.L4245:
	movl	%r12d, %eax
	addl	$1, %r12d
	movb	%cl, 32(%rsp,%rax)
	jmp	.L4235
	.p2align 4,,10
	.p2align 3
.L4278:
	leal	2(%rbx), %eax
	leal	3(%rbx), %esi
	movzbl	64(%r13,%rax), %ebx
	movzbl	64(%r13,%rdx), %eax
	xorl	%edx, %edx
	salq	$4, %rax
	movq	%rbx, %rcx
	addq	%r15, %rax
	cmpb	60(%rax), %bl
	je	.L4285
.L4251:
	movl	%r12d, %eax
	addl	%esi, %ebx
	addl	$1, %r12d
	movb	%dl, 32(%rsp,%rax)
	jmp	.L4235
	.p2align 4,,10
	.p2align 3
.L4280:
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
	call	hrdbf_number
	testl	%eax, %eax
	jne	.L4240
	movq	24(%rsp), %rdx
	movq	(%rsp), %r8
	movabsq	$141733920801, %r9
	movl	8(%rsp), %r11d
	jmp	.L4242
	.p2align 4,,10
	.p2align 3
.L4279:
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
.L4269:
	ret
.L4285:
	movzwl	62(%rax), %edi
	movl	%esi, %edx
	testq	%rbx, %rbx
	je	.L4261
	xorl	%eax, %eax
	addq	%r8, %rdi
	addq	%r13, %rdx
	jmp	.L4252
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4286:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L4261
.L4252:
	movzbl	64(%rax,%rdx), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.L4286
	xorl	%edx, %edx
	jmp	.L4251
	.p2align 4,,10
	.p2align 3
.L4263:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	sete	%cl
	jmp	.L4245
.L4281:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setne	%cl
	jmp	.L4245
.L4282:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setl	%cl
	jmp	.L4245
.L4283:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setle	%cl
	jmp	.L4245
.L4261:
	movl	$1, %edx
	jmp	.L4251
.L4284:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setg	%cl
	jmp	.L4245
.L4240:
	movl	$-1, %eax
	jmp	.L4230
	.size	hrntx_filter_match, .-hrntx_filter_match
	.section	.rodata.str1.8
	.align 8
.LC177:
	.string	"hbc: invalid numeric data in DBF filter\n"
	.text
	.p2align 4
	.type	hrdbf_app_visible, @function
hrdbf_app_visible:
	testq	%rdi, %rdi
	je	.L4293
	movq	%rdi, %rdx
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %ecx
	cmpq	%rdx, %rcx
	jb	.L4293
	movl	hrdbf_app_set_del(%rip), %ecx
	testl	%ecx, %ecx
	je	.L4289
	movzwl	hrdbf_wa_tab+34(%rax), %r8d
	movzwl	hrdbf_wa_tab+32(%rax), %esi
	leaq	-1(%rdx), %rcx
	imulq	%r8, %rcx
	addq	hrdbf_wa_tab(%rax), %rcx
	cmpb	$42, (%rcx,%rsi)
	je	.L4293
.L4289:
	imulq	$160912, %rdi, %rdi
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rdi), %rbp
	subq	$8, %rsp
	movq	156800(%rbp), %rax
	testq	%rax, %rax
	jne	.L4297
	addq	$hrdbf_wa_tab+156432, %rdi
	movq	%rbp, %rsi
	call	hrntx_filter_match
	cmpl	$-1, %eax
	je	.L4298
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L4293:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L4297:
	movq	24(%rbp), %r13
	movzwl	hrdbf_wa_tab+38(%rdi), %r12d
	movq	%rdx, 24(%rbp)
	xorl	%edx, %edx
	movw	%dx, hrdbf_wa_tab+38(%rdi)
	leaq	hrdbf_wa_tab+32(%rdi), %rbx
	movl	$1, %esi
	movq	%rax, %rdi
	call	hrdbf_app_call_block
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
.L4298:
	movl	$.LC177, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_visible, .-hrdbf_app_visible
	.p2align 4
	.type	hrdbf_app_view_visible, @function
hrdbf_app_view_visible:
	movl	hrdbf_wa_cur(%rip), %ecx
	pushq	%r12
	pushq	%rbp
	imulq	$160912, %rcx, %rax
	pushq	%rbx
	movq	%rdi, %rbx
	movl	hrdbf_wa_tab+119236(%rax), %r8d
	testl	%r8d, %r8d
	jne	.L4306
.L4300:
	leaq	1(%rbx), %rdi
	popq	%rbx
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_visible
	.p2align 4,,10
	.p2align 3
.L4306:
	movl	hrdbf_wa_tab+119216(%rax), %esi
	movq	%rsi, %rdx
	salq	$4, %rdx
	subq	%rsi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.L4300
	movl	36140(%rax), %edi
	xorl	%edx, %edx
	testl	%edi, %edi
	je	.L4301
	movl	36100(%rax), %eax
	movq	%rax, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	salq	$6, %rdx
.L4301:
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
	call	hrdbf_app_scope_match
	testl	%eax, %eax
	je	.L4299
	movq	hrdbf_wa_tab+34240(%r12,%rbp), %rax
	movl	(%rax,%rbx,8), %edi
	popq	%rbx
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_visible
	.p2align 4,,10
	.p2align 3
.L4299:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_app_view_visible, .-hrdbf_app_view_visible
	.p2align 4
	.type	hrdbf_app_view_edge, @function
hrdbf_app_view_edge:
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
	je	.L4308
	movl	hrdbf_wa_tab+119216(%rdx), %esi
	movq	%rsi, %rcx
	salq	$4, %rcx
	subq	%rsi, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rdx
	cmpq	$0, 34224(%rdx)
	je	.L4308
	movl	34248(%rdx), %r14d
.L4309:
	testq	%r14, %r14
	je	.L4310
	leaq	-1(%r14), %r13
	movq	%r13, %rbx
	jmp	.L4313
	.p2align 4,,10
	.p2align 3
.L4312:
	subq	$1, %rbx
	jb	.L4310
.L4313:
	movq	%r13, %rbp
	subq	%rbx, %rbp
	testl	%r12d, %r12d
	cmovne	%rbx, %rbp
	movq	%rbp, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4312
	popq	%rbx
	movq	%rbp, %rdi
	xorl	%esi, %esi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_view_place
	.p2align 4,,10
	.p2align 3
.L4308:
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+16(%rax), %r14d
	jmp	.L4309
	.p2align 4,,10
	.p2align 3
.L4310:
	popq	%rbx
	movq	%r14, %rdi
	popq	%rbp
	movl	$1, %esi
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_view_place
	.size	hrdbf_app_view_edge, .-hrdbf_app_view_edge
	.p2align 4
	.type	hrdbf_app_raw_top, @function
hrdbf_app_raw_top:
	movl	hrdbf_wa_cur(%rip), %r11d
	pushq	%rbx
	imulq	$160912, %r11, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rbx)
	je	.L4334
	leaq	hrdbf_wa_tab(%rbx), %r10
	movl	$0, 119232(%r10)
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.L4335
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.L4336
	movl	119216(%r10), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rbx,%rax)
	je	.L4329
	movl	119236(%r10), %ecx
	testl	%ecx, %ecx
	jne	.L4330
.L4329:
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
.L4330:
	movq	$0, 119224(%r10)
	call	hrdbf_app_order_sync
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
.L4335:
	xorl	%edi, %edi
	popq	%rbx
	jmp	hrdbf_app_view_edge
	.p2align 4,,10
	.p2align 3
.L4336:
	movl	16(%r10), %esi
	testq	%rsi, %rsi
	je	.L4331
	movzwl	32(%r10), %eax
	movzwl	34(%r10), %edi
	movl	$1, %edx
	addq	hrdbf_wa_tab(%rbx), %rax
	jmp	.L4326
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4327:
	leaq	1(%rdx), %rcx
	addq	%rdi, %rax
	cmpq	%rdx, %rsi
	je	.L4332
	movq	%rcx, %rdx
.L4326:
	cmpb	$42, (%rax)
	je	.L4327
	cmpq	%rdx, %rsi
	movq	%rdx, %rcx
	setb	%bl
.L4325:
	imulq	$160912, %r11, %r11
	movzbl	%bl, %eax
	movb	%bl, %ah
	movq	%rcx, hrdbf_wa_tab+24(%r11)
	movw	%ax, hrdbf_wa_tab+38(%r11)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L4332:
	movl	$1, %ebx
	jmp	.L4325
.L4331:
	movl	$1, %ebx
	movl	$1, %ecx
	jmp	.L4325
.L4334:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_raw_top, .-hrdbf_app_raw_top
	.section	.rodata.str1.8
	.align 8
.LC178:
	.string	"hbc: DBF maintenance index publication failed; restore backup\n"
	.text
	.p2align 4
	.type	hrdbf_app_maintenance_publish, @function
hrdbf_app_maintenance_publish:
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
	je	.L4341
	.p2align 4
	.p2align 3
.L4340:
	movq	%rbx, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L4345
	addl	$1, %r12d
	addq	$1920, %rbp
	addq	$4096, %rbx
	cmpl	hrdbf_wa_tab+119220(%r13), %r12d
	jb	.L4340
.L4341:
	imulq	$160912, %r14, %r14
	xorl	%edi, %edi
	call	hrdbf_app_commit_current
	movl	$0, hrdbf_wa_tab+119240(%r14)
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_raw_top
.L4345:
	movl	$.LC178, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_maintenance_publish, .-hrdbf_app_maintenance_publish
	.section	.rodata.str1.8
	.align 8
.LC180:
	.string	"hbc: text export failed and the incomplete new path could not be removed\n"
	.text
	.p2align 4
	.type	hrdbf_app_export_text_impl, @function
hrdbf_app_export_text_impl:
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
	jne	.L4359
	movl	hrdbf_wa_cur(%rip), %r15d
	imulq	$160912, %r15, %r9
	movq	%r15, %r13
	leaq	hrdbf_wa_tab(%r9), %rbx
	movl	156352(%rbx), %eax
	movl	%eax, 28(%rsp)
	testl	%eax, %eax
	jne	.L4359
	movq	%rdi, %r14
	movq	%rsi, %rbp
	movq	%rbx, %rdi
	movl	$1, %esi
	movl	%edx, %r12d
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.L4359
	cmpl	$1, 156344(%rbx)
	ja	.L4359
	leaq	0(,%r15,4), %rcx
	movq	%rbx, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.L4350:
	movl	156640(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L4359
	movl	156640(%rax), %r8d
	testl	%r8d, %r8d
	jne	.L4359
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.L4350
	movq	8(%rsp), %rdi
	call	hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.L4359
	leaq	512(%rsp), %rdx
	movq	%rbx, %rsi
	call	hrdbf_transfer_project
	testl	%eax, %eax
	jne	.L4636
	.p2align 4
	.p2align 3
.L4359:
	xorl	%eax, %eax
.L4346:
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
.L4636:
	movl	24(%rsp), %r8d
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r14, %rdi
	leaq	1040(%rsp), %rcx
	call	hrdbf_text_path
	testl	%eax, %eax
	je	.L4359
	leaq	144(%rsp), %rax
	pxor	%xmm0, %xmm0
	movl	$1, %esi
	movq	$0, 144(%rsp)
	movq	%rax, %rdi
	movups	%xmm0, 152(%rsp)
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.L4359
	movq	160(%rsp), %rax
	movq	144(%rsp), %r12
	movq	152(%rsp), %r8
	movq	%rax, 16(%rsp)
	call	hrdbf_app_view_count
	movq	8(%rsp), %rdi
	movq	%rax, %r11
	testq	%rdi, %rdi
	je	.L4460
	movq	32(%rdi), %rax
	movq	%rax, %rdx
	andq	$-3, %rdx
	cmpq	$1, %rdx
	je	.L4352
	cmpq	$0, 24(%rdi)
	je	.L4460
	testq	%rax, %rax
	je	.L4352
.L4460:
	xorl	%edi, %edi
.L4351:
	cmpq	%r11, %rdi
	jnb	.L4353
.L4362:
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
	jmp	.L4455
	.p2align 4,,10
	.p2align 3
.L4638:
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.L4363
	movq	34240(%rax), %rax
	movl	(%rax,%r14,8), %r12d
	testq	%r13, %r13
	je	.L4368
.L4365:
	movq	32(%r13), %rax
	cmpq	$1, %rax
	je	.L4637
	cmpq	$2, %rax
	jne	.L4370
	cmpq	%r12, 40(%r13)
	jne	.L4629
.L4370:
	movq	%r14, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4629
	movq	48(%rsp), %rax
	movq	24(%r13), %rdi
	leaq	hrdbf_wa_tab(%rax), %rbp
	movq	24(%rbp), %rax
	movzbl	39(%rbp), %edx
	movq	%rax, 8(%rsp)
	movq	88(%rsp), %rax
	movzwl	6(%rax), %ecx
	testq	%rdi, %rdi
	je	.L4375
	movq	88(%rsp), %rax
	movw	%cx, 56(%rsp)
	xorl	%ecx, %ecx
	movl	$1, %esi
	movq	%r12, 24(%rbp)
	movw	%cx, 6(%rax)
	movb	%dl, 120(%rsp)
	call	hrdbf_app_call_block
	movq	8(%rsp), %rcx
	movq	88(%rsp), %rdi
	movq	%rcx, 24(%rbp)
	movzwl	56(%rsp), %ecx
	movw	%cx, 6(%rdi)
	testq	%rax, %rax
	je	.L4589
	movq	24(%rbp), %rax
	movzbl	38(%rbp), %ecx
	movzbl	120(%rsp), %edx
	movq	%rax, 8(%rsp)
.L4375:
	movq	16(%r13), %rdi
	addq	$1, 104(%rsp)
	movb	%cl, 120(%rsp)
	movb	%dl, 56(%rsp)
	testq	%rdi, %rdi
	je	.L4377
	movq	48(%rsp), %rax
	xorl	%edx, %edx
	movl	$1, %esi
	leaq	hrdbf_wa_tab(%rax), %rbp
	movq	%r12, hrdbf_wa_tab+24(%rax)
	movq	88(%rsp), %rax
	movw	%dx, 6(%rax)
	call	hrdbf_app_call_block
	movq	8(%rsp), %rdi
	movzbl	120(%rsp), %ecx
	movzbl	56(%rsp), %edx
	movq	%rdi, 24(%rbp)
	movb	%cl, 38(%rbp)
	movb	%dl, 39(%rbp)
	testq	%rax, %rax
	jne	.L4377
.L4378:
	cmpq	$2, 32(%r13)
	je	.L4589
.L4629:
	leaq	1(%r14), %rbp
.L4373:
	movq	%rbp, %r14
	cmpq	%rbp, 72(%rsp)
	je	.L4589
	movl	hrdbf_wa_cur(%rip), %eax
.L4455:
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %esi
	testl	%esi, %esi
	jne	.L4638
.L4363:
	leaq	1(%r14), %rbp
	movq	%rbp, %r12
	testq	%r13, %r13
	jne	.L4365
	movq	%r14, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4373
.L4367:
	movq	48(%rsp), %rax
	addq	$1, 104(%rsp)
	movq	hrdbf_wa_tab+24(%rax), %rax
	movq	%rax, 8(%rsp)
.L4380:
	movq	48(%rsp), %rdi
	movl	hrdbf_wa_tab+16(%rdi), %edx
	leaq	hrdbf_wa_tab(%rdi), %rax
	cmpq	%r12, %rdx
	jb	.L4574
	movl	1024(%rsp), %ecx
	movq	%r12, 24(%rax)
	movl	%ecx, 120(%rsp)
	testl	%ecx, %ecx
	je	.L4383
	movzwl	512(%rsp), %ebp
.L4454:
	movl	24(%rsp), %r12d
	testl	%r12d, %r12d
	jne	.L4461
	movl	$1, %r12d
.L4385:
	cmpl	$1, %r12d
	jbe	.L4412
	movq	32(%rsp), %rax
	leaq	144(%rsp), %rdi
	movl	$1, %esi
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rdi
	movq	144(%rsp), %rbx
	movq	%rdi, 16(%rsp)
	testl	%eax, %eax
	je	.L4582
	movq	152(%rsp), %rax
	leaq	1(%rax), %rcx
	movb	$44, (%rbx,%rax)
	movq	%rcx, 32(%rsp)
.L4412:
	movq	40(%rsp), %rdi
	leaq	256(%rsp), %rdx
	movl	%ebp, %esi
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L4582
	movzbl	256(%rsp), %eax
	cmpb	$67, %al
	je	.L4639
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L4640
	cmpb	$68, %al
	je	.L4641
	cmpb	$76, %al
	je	.L4449
	.p2align 4
	.p2align 3
.L4582:
	imulq	$160912, %r15, %rax
	movq	%rbx, %r12
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%rbx, hrdbf_wa_tab+24(%rax)
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4358
.L4427:
	movslq	28(%rsp), %rax
	jmp	.L4346
.L4352:
	imulq	$160912, %r15, %rax
	cmpb	$0, hrdbf_wa_tab+39(%rax)
	leaq	hrdbf_wa_tab(%rax), %rsi
	jne	.L4353
	movl	119236(%rsi), %edi
	testl	%edi, %edi
	je	.L4354
	movl	119216(%rsi), %edx
	imulq	$1920, %rdx, %rdx
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rdx)
	je	.L4354
	cmpl	$0, 119240(%rsi)
	jne	.L4355
	movq	119224(%rsi), %rax
	movq	%rax, %rdi
	cmpq	%r11, %rax
	jnb	.L4355
	call	hrdbf_app_view_rec
	cmpq	24(%rsi), %rax
	je	.L4362
.L4355:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L4359
.L4358:
	call	hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.L4383:
	cmpw	$0, 36(%rax)
	movl	$1, %ebp
	jne	.L4454
.L4410:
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
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rsi
	movq	144(%rsp), %rbx
	movl	%eax, %edx
	movq	152(%rsp), %rax
	movq	%rsi, 16(%rsp)
	testl	%edx, %edx
	je	.L4476
	leaq	2(%rax), %rdi
	movl	$2573, %ecx
	movq	%rdi, 32(%rsp)
	movw	%cx, (%rbx,%rax)
	testq	%r13, %r13
	jne	.L4378
	jmp	.L4629
	.p2align 4,,10
	.p2align 3
.L4461:
	leaq	176(%rsp), %rax
	movl	$1, 64(%rsp)
	movl	%ebp, %esi
	movq	%rax, 56(%rsp)
.L4384:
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
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L4582
	movzbl	176(%rsp), %eax
	cmpb	$67, %al
	je	.L4642
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L4643
	cmpb	$68, %al
	je	.L4644
	cmpb	$76, %al
	jne	.L4582
	cmpb	$76, %bpl
	jne	.L4582
	cmpb	$0, 232(%rsp)
	movl	$70, %eax
	je	.L4403
	movl	$84, %eax
.L4403:
	movb	%al, 256(%rsp)
.L4398:
	movq	32(%rsp), %rax
	leaq	144(%rsp), %rdi
	movq	%r12, %rsi
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rdi
	movq	144(%rsp), %rbx
	movq	%rdi, 16(%rsp)
	testl	%eax, %eax
	je	.L4582
	movq	152(%rsp), %rcx
	xorl	%eax, %eax
	leaq	256(%rsp), %rdi
	movq	%rcx, 32(%rsp)
	addq	%rbx, %rcx
	testq	%r12, %r12
	je	.L4635
	.p2align 4
	.p2align 4
	.p2align 3
.L4405:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.L4405
	addq	%r12, 32(%rsp)
.L4407:
	movl	64(%rsp), %eax
	movl	120(%rsp), %r10d
	addl	$1, %eax
	testl	%r10d, %r10d
	jne	.L4458
	movq	48(%rsp), %rdi
	movzwl	hrdbf_wa_tab+36(%rdi), %edx
	cmpl	%eax, %edx
	jb	.L4410
.L4478:
	movl	%eax, %esi
.L4409:
	movl	%eax, 64(%rsp)
	jmp	.L4384
	.p2align 4,,10
	.p2align 3
.L4639:
	movzbl	257(%rsp), %eax
	movq	264(%rsp), %rcx
	xorl	%edx, %edx
	movq	96(%rsp), %rsi
	movq	%rax, 128(%rsp)
	testq	%rax, %rax
	jne	.L4416
	jmp	.L4418
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4419:
	movl	$1, %edx
	testq	%rax, %rax
	je	.L4645
	movq	%rax, %rsi
.L4416:
	movq	%rax, %rbp
	leaq	-1(%rax), %rax
	cmpb	$32, -1(%rcx,%rbp)
	je	.L4419
	movq	%rsi, 96(%rsp)
	testb	%dl, %dl
	je	.L4425
	movq	%rsi, 128(%rsp)
.L4425:
	movq	%rcx, %rdx
	leaq	0(%rbp,%rcx), %rsi
	xorl	%edi, %edi
	jmp	.L4424
	.p2align 4,,10
	.p2align 3
.L4647:
	cmpl	$13, %eax
	je	.L4422
	cmpl	$10, %eax
	jne	.L4582
.L4422:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.L4646
.L4424:
	movzbl	(%rdx), %eax
	cmpl	$31, %eax
	ja	.L4421
	cmpl	$9, %eax
	jne	.L4647
.L4421:
	cmpl	$127, %eax
	je	.L4582
	cmpl	$34, %eax
	sete	%al
	movzbl	%al, %eax
	addq	%rax, %rdi
	jmp	.L4422
	.p2align 4,,10
	.p2align 3
.L4637:
	movq	104(%rsp), %rax
	cmpq	40(%r13), %rax
	jb	.L4370
.L4589:
	movq	32(%rsp), %r8
	movq	%rbx, %r12
.L4353:
	movq	%r8, %rdx
	movq	%r12, %rsi
	leaq	1040(%rsp), %rdi
	call	hrdbf_app_create_new
	movl	%eax, 28(%rsp)
.L4382:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4358
	cmpl	$-1, 28(%rsp)
	jne	.L4427
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L4456:
	addq	$1, %rdx
	cmpb	$0, .LC180(%rdx)
	jne	.L4456
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC180, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L4359
	.p2align 4,,10
	.p2align 3
.L4640:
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
	call	hrv_render
	testl	%eax, %eax
	jne	.L4582
	movq	128(%rsp), %rax
	movq	56(%rsp), %rdx
	testq	%rax, %rax
	je	.L4582
	xorl	%ebp, %ebp
	jmp	.L4435
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L4437:
	addq	$1, %rbp
	cmpq	%rax, %rbp
	je	.L4582
.L4435:
	cmpb	$32, (%rdx,%rbp)
	je	.L4437
	cmpq	%rax, %rbp
	je	.L4582
	cmpb	$42, 176(%rsp,%rbp)
	je	.L4582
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
	call	hrdbf_csv_reserve
	movq	32(%rsp), %rcx
	movq	56(%rsp), %rdx
	movq	160(%rsp), %rdi
	testl	%eax, %eax
	movq	144(%rsp), %rbx
	movq	%rdi, 16(%rsp)
	je	.L4582
	movq	152(%rsp), %r8
	xorl	%eax, %eax
	addq	%rbp, %rdx
	leaq	(%rbx,%r8), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.L4441:
	movzbl	(%rdx,%rax), %esi
	movb	%sil, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L4441
	leaq	(%rcx,%r8), %rax
	movq	%rax, 32(%rsp)
.L4448:
	movl	120(%rsp), %esi
	leal	1(%r12), %ebp
	testl	%esi, %esi
	jne	.L4453
	movq	48(%rsp), %rax
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	cmpl	%ebp, %eax
	jb	.L4410
.L4474:
	movl	%ebp, %r12d
	jmp	.L4385
.L4449:
	cmpb	$0, 312(%rsp)
	movl	$70, %ebp
	je	.L4450
	movl	$84, %ebp
.L4450:
	movq	32(%rsp), %rax
	movl	$1, %esi
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	movb	%bpl, 176(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rcx
	movq	144(%rsp), %rbx
	movq	%rcx, 16(%rsp)
	testl	%eax, %eax
	je	.L4582
	movq	152(%rsp), %rax
	movl	120(%rsp), %edi
	leaq	1(%rax), %rsi
	movb	%bpl, (%rbx,%rax)
	leal	1(%r12), %ebp
	movq	%rsi, 32(%rsp)
	testl	%edi, %edi
	je	.L4624
	.p2align 4
	.p2align 3
.L4453:
	cmpl	%ebp, 120(%rsp)
	jb	.L4410
	movl	%r12d, %eax
	movl	%ebp, %r12d
	movzwl	512(%rsp,%rax,2), %ebp
	jmp	.L4385
	.p2align 4,,10
	.p2align 3
.L4368:
	movq	%r14, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4629
	testq	%r12, %r12
	jne	.L4367
.L4574:
	movq	%rbx, %r12
	jmp	.L4382
	.p2align 4,,10
	.p2align 3
.L4642:
	movzbl	177(%rsp), %edx
	movl	%edx, %ecx
	testb	%dl, %dl
	je	.L4389
	movq	184(%rsp), %rbp
	subl	$1, %edx
	movq	%rbp, %rax
	leaq	1(%rbp,%rdx), %rdi
	.p2align 4
	.p2align 3
.L4391:
	movzbl	(%rax), %edx
	cmpl	$31, %edx
	seta	%sil
	cmpl	$9, %edx
	sete	%r8b
	orb	%r8b, %sil
	je	.L4582
	cmpl	$127, %edx
	je	.L4582
	addq	$1, %rax
	cmpq	%rdi, %rax
	jne	.L4391
	movq	32(%rsp), %rax
	movzbl	%cl, %r12d
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	movq	%r12, %rsi
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rcx
	movq	144(%rsp), %rbx
	movq	%rcx, 16(%rsp)
	testl	%eax, %eax
	je	.L4582
	movq	152(%rsp), %rsi
	xorl	%eax, %eax
	leaq	(%rbx,%rsi), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L4393:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.L4393
	leaq	(%rsi,%r12), %rax
	movq	%rax, 32(%rsp)
	jmp	.L4407
	.p2align 4,,10
	.p2align 3
.L4645:
	movq	%rsi, 96(%rsp)
	movq	$0, 128(%rsp)
.L4418:
	movl	$2, %esi
	xorl	%ebp, %ebp
	.p2align 4
	.p2align 3
.L4417:
	movq	32(%rsp), %rax
	leaq	144(%rsp), %rdi
	movq	%rcx, 56(%rsp)
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rsi
	movq	56(%rsp), %rcx
	testl	%eax, %eax
	movq	144(%rsp), %rbx
	movq	%rsi, 16(%rsp)
	jne	.L4426
	imulq	$160912, %r15, %rax
	movq	%rbx, %r12
	movq	8(%rsp), %rbx
	movq	%rbx, hrdbf_wa_tab+24(%rax)
.L4597:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L4427
	jmp	.L4358
	.p2align 4,,10
	.p2align 3
.L4646:
	leaq	2(%rdi,%rbp), %rsi
	jmp	.L4417
	.p2align 4,,10
	.p2align 3
.L4641:
	movl	296(%rsp), %r8d
	testl	%r8d, %r8d
	je	.L4448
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
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rsi
	movq	56(%rsp), %rdx
	testl	%eax, %eax
	movq	144(%rsp), %rbx
	movq	%rsi, 16(%rsp)
	je	.L4648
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
.L4447:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L4447
	leaq	8(%rdi), %rax
	movq	%rax, 32(%rsp)
	jmp	.L4448
	.p2align 4,,10
	.p2align 3
.L4377:
	testq	%r12, %r12
	jne	.L4380
	jmp	.L4574
	.p2align 4,,10
	.p2align 3
.L4458:
	cmpl	%eax, 120(%rsp)
	jb	.L4410
	movl	64(%rsp), %edx
	movzwl	512(%rsp,%rdx,2), %esi
	jmp	.L4409
	.p2align 4,,10
	.p2align 3
.L4643:
	movzbl	178(%rsp), %ecx
	movq	192(%rsp), %rdx
	leaq	128(%rsp), %rsi
	leaq	256(%rsp), %rdi
	call	hrdbf_write_number_scaled
	testl	%eax, %eax
	jne	.L4582
	cmpb	$42, 256(%rsp)
	jne	.L4398
	jmp	.L4582
	.p2align 4,,10
	.p2align 3
.L4426:
	movq	152(%rsp), %rdx
	movb	$34, (%rbx,%rdx)
	leaq	1(%rdx), %rax
	testq	%rbp, %rbp
	je	.L4428
	addq	%rcx, %rbp
	jmp	.L4430
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4468:
	movq	%rsi, %rax
.L4429:
	addq	$1, %rcx
	cmpq	%rbp, %rcx
	je	.L4428
.L4430:
	movzbl	(%rcx), %edx
	leaq	1(%rax), %rsi
	movb	%dl, (%rbx,%rax)
	cmpb	$34, %dl
	jne	.L4468
	movb	$34, (%rbx,%rsi)
	addq	$2, %rax
	jmp	.L4429
	.p2align 4,,10
	.p2align 3
.L4428:
	movl	120(%rsp), %r9d
	leaq	1(%rax), %rcx
	movb	$34, (%rbx,%rax)
	leal	1(%r12), %ebp
	movq	%rcx, 32(%rsp)
	testl	%r9d, %r9d
	jne	.L4453
.L4624:
	imulq	$160912, %r15, %rax
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	cmpl	%ebp, %eax
	jnb	.L4474
	jmp	.L4410
	.p2align 4,,10
	.p2align 3
.L4644:
	movl	216(%rsp), %edx
	leaq	128(%rsp), %rsi
	leaq	256(%rsp), %rdi
	call	hrdbf_write_date
	testl	%eax, %eax
	je	.L4398
	jmp	.L4582
.L4476:
	movl	$0, 28(%rsp)
	movq	%rbx, %r12
	jmp	.L4382
.L4648:
	movq	8(%rsp), %rax
	movq	%rbx, %r12
	movq	%rax, 24(%rdx)
	jmp	.L4597
.L4389:
	movq	32(%rsp), %rax
	xorl	%esi, %esi
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call	hrdbf_csv_reserve
	movq	160(%rsp), %rcx
	movq	144(%rsp), %rbx
	movq	%rcx, 16(%rsp)
	testl	%eax, %eax
	je	.L4582
	movq	152(%rsp), %rax
	movq	%rax, 32(%rsp)
.L4635:
	movl	64(%rsp), %eax
	movl	120(%rsp), %edx
	addl	$1, %eax
	testl	%edx, %edx
	jne	.L4458
	imulq	$160912, %r15, %rdx
	movzwl	hrdbf_wa_tab+36(%rdx), %edx
	cmpl	%eax, %edx
	jnb	.L4478
	jmp	.L4410
	.p2align 4,,10
	.p2align 3
.L4354:
	imulq	$160912, %r15, %rax
	movq	hrdbf_wa_tab+24(%rax), %rax
	testq	%rax, %rax
	je	.L4353
	subq	$1, %rax
	movq	%rax, %rdi
	jmp	.L4351
	.size	hrdbf_app_export_text_impl, .-hrdbf_app_export_text_impl
	.section	.rodata.str1.8
	.align 8
.LC182:
	.string	"hbc: SORT/TOTAL failed; incomplete new path could not be removed\n"
	.text
	.p2align 4
	.type	hrdbf_sort_total_impl, @function
hrdbf_sort_total_impl:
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
	jne	.L4702
	movl	%eax, %r11d
	imulq	$160912, %r11, %rax
	movq	%r11, 8(%rsp)
	movl	hrdbf_wa_tab+156352(%rax), %ebx
	leaq	hrdbf_wa_tab(%rax), %r12
	testl	%ebx, %ebx
	jne	.L4702
	movq	%rdi, %r10
	movq	%rsi, %r9
	movq	%r12, %rdi
	movl	$1, %esi
	movq	%rdx, %rbp
	movq	%rcx, %rbx
	call	hrdbf_transfer_plain_profile
	movl	%eax, %r13d
	testl	%eax, %eax
	je	.L4702
	cmpl	$1, 156344(%r12)
	ja	.L4702
	leaq	0(,%r11,4), %rcx
	movq	%r12, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.L4653:
	movl	156640(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.L4702
	movl	156640(%rax), %r14d
	testl	%r14d, %r14d
	jne	.L4702
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.L4653
	leaq	-1(%r9), %rax
	cmpq	$4094, %rax
	ja	.L4702
	movq	%r9, %rsi
	xorl	%eax, %eax
	jmp	.L4655
	.p2align 4,,10
	.p2align 3
.L4903:
	cmpl	$46, %edx
	cmove	%rax, %rsi
.L4654:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %r9
	je	.L4902
	movq	%rdx, %rax
.L4655:
	movzbl	(%r10,%rax), %edx
	testl	%edx, %edx
	je	.L4702
	movb	%dl, 1120(%rsp,%rax)
	cmpl	$47, %edx
	je	.L4759
	cmpl	$92, %edx
	jne	.L4903
.L4759:
	movq	%r9, %rsi
	jmp	.L4654
	.p2align 4,,10
	.p2align 3
.L4902:
	movzbl	-1(%r10,%r9), %ecx
	cmpb	$47, %cl
	sete	%dl
	cmpb	$92, %cl
	sete	%cl
	orb	%cl, %dl
	jne	.L4702
	cmpq	%rsi, %r9
	je	.L4904
	movq	%r9, %rax
	subq	%rsi, %rax
	cmpq	$4, %rax
	jne	.L4702
	movzbl	1(%r10,%rsi), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.L4702
	movzbl	2(%r10,%rsi), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.L4702
	movzbl	3(%r10,%rsi), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.L4702
	movq	%r9, %rax
.L4657:
	movb	$0, 1120(%rsp,%rax)
	leaq	-1(%rbx), %rax
	cmpq	$4095, %rax
	ja	.L4702
	leaq	352(%rsp), %r9
	xorl	%r11d, %r11d
	movl	%r13d, 16(%rsp)
	movq	$0, 608(%rsp)
	movq	%r9, %r13
	movl	%r14d, 28(%rsp)
	movl	%r11d, %r14d
.L4685:
	movq	%rbp, %rsi
	leaq	608(%rsp), %rcx
	movq	%rbx, %rdx
	movq	%r12, %rdi
	call	hrdbf_sort_field
	movl	%eax, %esi
	testl	%eax, %eax
	je	.L4702
	cmpl	$64, %r14d
	je	.L4702
	testl	%r14d, %r14d
	je	.L4662
	leaq	352(%rsp), %rax
	jmp	.L4663
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L4905:
	addq	$4, %rax
	cmpq	%rax, %r13
	je	.L4662
.L4663:
	movzwl	(%rax), %edx
	cmpl	%edx, %esi
	jne	.L4905
	.p2align 4
	.p2align 3
.L4702:
	xorl	%eax, %eax
.L4649:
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
.L4662:
	movq	608(%rsp), %r8
	xorl	%ecx, %ecx
	movl	%ecx, %edx
	movq	%r8, %rax
	cmpq	%rbx, %r8
	jb	.L4664
	jmp	.L4906
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L4668:
	addq	$1, %rax
	cmpq	%rax, %rbx
	je	.L4907
	movq	%rax, %r15
.L4664:
	movzbl	0(%rbp,%rax), %ecx
	movl	%edx, %edi
	cmpb	$32, %cl
	sete	%dl
	cmpb	$9, %cl
	sete	%cl
	orb	%cl, %dl
	jne	.L4668
	movl	%edx, %ecx
	testb	%dil, %dil
	je	.L4669
	movl	(%rsp), %edi
	movq	%r15, 608(%rsp)
	testl	%edi, %edi
	je	.L4908
	movl	%r14d, %r11d
	movl	28(%rsp), %r14d
	movq	%r15, %rax
.L4667:
	movl	%r11d, %edx
	leal	1(%r11), %edi
	xorl	%ecx, %ecx
	leaq	352(%rsp,%rdx,4), %rdx
	movl	%edi, 28(%rsp)
	movw	%si, (%rdx)
	movw	%cx, 2(%rdx)
	cmpq	%rax, %rbx
	je	.L4702
	leaq	1(%rax), %rdx
	cmpb	$124, 0(%rbp,%rax)
	movq	%rdx, 608(%rsp)
	jne	.L4702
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
.L4691:
	leaq	608(%rsp), %rcx
	movq	%rbp, %rdx
	movq	%r12, %rsi
	movq	%rdi, 16(%rsp)
	call	hrdbf_sort_field
	testl	%eax, %eax
	je	.L4702
	movl	64(%rsp), %edi
	cmpl	$64, %edi
	je	.L4702
	movzwl	352(%rsp), %edx
	cmpl	%edx, %eax
	je	.L4702
	leal	-1(%rax), %edx
	leaq	4(%rdx,%r15), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+11(%rdx), %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.L4702
	testl	%edi, %edi
	movq	16(%rsp), %rdi
	je	.L4686
	movq	%r14, %rdx
	jmp	.L4687
.L4909:
	addq	$2, %rdx
	cmpq	%rdx, %r13
	je	.L4686
.L4687:
	movzwl	(%rdx), %ecx
	cmpl	%ecx, %eax
	jne	.L4909
	jmp	.L4702
	.p2align 4,,10
	.p2align 3
.L4907:
	movl	(%rsp), %r8d
	movq	%rbx, 608(%rsp)
	testl	%r8d, %r8d
	je	.L4774
.L4892:
	movl	%r14d, %r11d
	movl	28(%rsp), %r14d
	jmp	.L4667
.L4904:
	addq	$5, %rax
	cmpq	$4095, %rax
	ja	.L4702
	movl	$1717724206, 1120(%rsp,%r9)
	jmp	.L4657
.L4669:
	movl	(%rsp), %eax
	testl	%eax, %eax
	je	.L4775
	movl	%r14d, %r11d
	movq	%r8, %rax
	movl	28(%rsp), %r14d
	jmp	.L4667
.L4906:
	movl	(%rsp), %edx
	testl	%edx, %edx
	jne	.L4892
.L4774:
	xorl	%r11d, %r11d
	xorl	%edi, %edi
	.p2align 4
	.p2align 3
.L4666:
	movw	%si, 0(%r13)
	addl	$1, %r14d
	movb	%r11b, 2(%r13)
	movb	%dil, 3(%r13)
	cmpq	%rax, %rbx
	je	.L4910
.L4683:
	leaq	1(%rax), %rdx
	addq	$4, %r13
	cmpb	$44, 0(%rbp,%rax)
	movq	%rdx, 608(%rsp)
	je	.L4685
	jmp	.L4702
.L4908:
	cmpq	%rbx, %r15
	jnb	.L4911
.L4758:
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
.L4670:
	cmpb	$47, %dl
	jne	.L4912
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rbx
	je	.L4702
	movzbl	0(%rbp,%rdx), %edx
	addq	$2, %rax
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r9b
	cmovb	%ecx, %edx
	cmpb	$68, %dl
	sete	%cl
	cmpb	$65, %dl
	je	.L4776
	testb	%cl, %cl
	jne	.L4776
	cmpb	$67, %dl
	jne	.L4702
	testb	%dil, %dil
	jne	.L4702
	cmpb	$67, 11(%r10)
	jne	.L4702
	movl	$1, %edi
	jmp	.L4896
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4679:
	addq	$1, %rax
.L4896:
	cmpq	%rbx, %rax
	jnb	.L4666
	movzbl	0(%rbp,%rax), %edx
	cmpb	$32, %dl
	je	.L4679
	cmpb	$9, %dl
	je	.L4679
	movl	$1, %ecx
	cmpq	%rbx, %rax
	jb	.L4670
	jmp	.L4666
	.p2align 4,,10
	.p2align 3
.L4776:
	testl	%r8d, %r8d
	jne	.L4702
	movl	16(%rsp), %r8d
	movl	%ecx, %r11d
	jmp	.L4896
.L4912:
	testb	%cl, %cl
	jne	.L4666
	movw	%si, 0(%r13)
	addl	$1, %r14d
	movq	%r15, %rax
	movb	%r11b, 2(%r13)
	movb	%dil, 3(%r13)
	jmp	.L4683
.L4775:
	movq	%r8, %r15
	jmp	.L4758
.L4910:
	movl	%r14d, %r11d
	xorl	%eax, %eax
	movl	28(%rsp), %r14d
	movl	%eax, 64(%rsp)
	movl	%r11d, 28(%rsp)
.L4682:
	call	hrdbf_app_view_count
	movq	%rax, %rbx
	cmpq	$268435456, %rax
	ja	.L4702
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 48(%rsp)
	movq	%rax, %rbp
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L4702
	testq	%rbp, %rbp
	je	.L4702
	movq	%rbp, 72(%rsp)
	testq	%rbx, %rbx
	je	.L4694
	xorl	%r15d, %r15d
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L4696:
	movq	%r13, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4695
	movq	%r13, %rdi
	call	hrdbf_app_view_rec
	movl	%eax, 0(%rbp,%r15,4)
	addq	$1, %r15
.L4695:
	addq	$1, %r13
	cmpq	%r13, %rbx
	jne	.L4696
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
	jb	.L4699
.L4698:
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 40(%rsp)
	cmpq	$-4095, %rax
	jb	.L4700
	movl	$11, %eax
.L4899:
	movq	16(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L4702
.L4703:
	call	hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.L4699:
	movl	$11, %eax
	xorl	%edx, %edx
.L4901:
	movq	16(%rsp), %rsi
	movq	%rbp, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L4702
	jmp	.L4703
	.p2align 4,,10
	.p2align 3
.L4700:
	cmpq	$0, 40(%rsp)
	je	.L4704
	imulq	$160912, 8(%rsp), %rcx
	xorl	%eax, %eax
	movq	40(%rsp), %rsi
	cmpw	$0, hrdbf_wa_tab+32(%rcx)
	leaq	hrdbf_wa_tab(%rcx), %rdx
	je	.L4709
.L4705:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rsi,%rax)
	movzwl	32(%rdx), %ecx
	addq	$1, %rax
	cmpq	%rcx, %rax
	jb	.L4705
.L4709:
	imulq	$160912, 8(%rsp), %r9
	movq	40(%rsp), %rax
	movb	$0, 28(%rax)
	movzwl	hrdbf_wa_tab+32(%r9), %eax
	movq	%rax, 56(%rsp)
	movl	(%rsp), %eax
	testl	%eax, %eax
	je	.L4913
	cmpq	$0, 32(%rsp)
	je	.L4710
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
.L4729:
	movl	(%r11), %r10d
	testl	%ebx, %ebx
	jne	.L4914
	movl	140(%rsp), %ebx
	testl	%ebx, %ebx
	je	.L4888
	movq	48(%rsp), %rax
	movzwl	hrdbf_wa_tab+34(%rax), %eax
.L4715:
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
	jbe	.L4719
	.p2align 5
	.p2align 4
	.p2align 3
.L4716:
	movzbl	1(%rdi,%rax), %edx
	movb	%dl, 1(%rsi,%rax)
	addq	$1, %rax
	movzwl	34(%r8), %edx
	leal	1(%rax), %ecx
	cmpl	%edx, %ecx
	jb	.L4716
.L4719:
	movl	64(%rsp), %r8d
	leaq	608(%rsp), %rax
	testl	%r8d, %r8d
	je	.L4897
	movq	%r9, %rdx
	subq	%rax, %rdx
	andl	$8, %edx
	je	.L4717
	leaq	616(%rsp), %rax
	movq	$0, 608(%rsp)
	cmpq	%rax, %r9
	je	.L4873
	.p2align 5
	.p2align 4
	.p2align 3
.L4717:
	movq	$0, (%rax)
	addq	$16, %rax
	movq	$0, -8(%rax)
	cmpq	%rax, %r9
	jne	.L4717
.L4873:
	movl	%r10d, %eax
.L4720:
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
	jmp	.L4725
	.p2align 4,,10
	.p2align 3
.L4916:
	movabsq	$9223372036854775807, %rsi
	subq	%rax, %rsi
	cmpq	%rdx, %rsi
	jl	.L4888
.L4724:
	addq	%rdx, %rax
	movq	%rax, 608(%rsp,%rbx,8)
	addq	$1, %rbx
	cmpq	%rbx, %r13
	je	.L4915
.L4725:
	movzwl	(%r15,%rbx,2), %esi
	movq	%r12, %rdi
	leaq	144(%rsp), %rdx
	movq	%xmm3, 24(%r14)
	call	hrdbf_get
	movq	%rbp, 24(%r14)
	testl	%eax, %eax
	jne	.L4888
	movq	160(%rsp), %rax
	movq	608(%rsp,%rbx,8), %rdx
	testq	%rax, %rax
	jg	.L4916
	je	.L4724
	movabsq	$-9223372036854775808, %rsi
	subq	%rax, %rsi
	cmpq	%rdx, %rsi
	jle	.L4724
.L4888:
	movq	72(%rsp), %rbp
.L4726:
	movl	$11, %r8d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4703
	movq	%r8, %rax
	jmp	.L4901
.L4915:
	movl	96(%rsp), %r10d
	movq	104(%rsp), %r11
	movq	112(%rsp), %r9
.L4897:
	addq	$1, (%rsp)
	movq	32(%rsp), %rdi
	movl	%r10d, %ebx
	addq	$4, %r11
	movq	(%rsp), %rax
	cmpq	%rdi, %rax
	jne	.L4729
	movl	88(%rsp), %r14d
	movq	72(%rsp), %rbp
.L4727:
	testl	%ebx, %ebx
	jne	.L4917
.L4710:
	xorl	%r13d, %r13d
.L4730:
	movq	40(%rsp), %r15
	movq	56(%rsp), %rbx
	movl	%r14d, %esi
	movb	$26, (%r15,%rbx)
	movq	%r15, %rdi
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.L4751
	addq	$1, %rbx
	movq	%r15, %rsi
	movl	$hrdbf_maintenance_view, %edi
	movq	%rbx, %rdx
	call	hrdbf_open
	testl	%eax, %eax
	jne	.L4751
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
	call	hrdbf_app_create_new
	movl	%eax, %r8d
.L4743:
	movl	$11, %r9d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4703
	testq	%r13, %r13
	je	.L4754
	movq	16(%rsp), %rsi
	movq	%r9, %rax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4703
.L4754:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbp, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4703
	movslq	%r8d, %rax
	cmpl	$-1, %r8d
	jne	.L4649
	.p2align 4
	.p2align 4
	.p2align 3
.L4755:
	addq	$1, %rdx
	cmpb	$0, .LC182(%rdx)
	jne	.L4755
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC182, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L4702
.L4914:
	movq	%r12, %rbp
	movl	%r10d, %r15d
	movq	%r11, %r14
	movq	%r9, %r12
.L4728:
	movl	28(%rsp), %r8d
	movl	%r15d, %edx
	movl	%ebx, %esi
	movq	%rbp, %rdi
	leaq	140(%rsp), %r9
	leaq	352(%rsp), %rcx
	call	hrdbf_sort_compare
	movl	%eax, %edx
	movl	140(%rsp), %eax
	testl	%edx, %edx
	je	.L4712
	movq	%r12, %r9
	movq	%rbp, %r12
	testl	%eax, %eax
	je	.L4888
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
	call	hrdbf_total_store
	testl	%eax, %eax
	je	.L4888
	movq	48(%rsp), %rax
	addl	$1, 88(%rsp)
	movq	112(%rsp), %r9
	movq	104(%rsp), %r11
	movzwl	hrdbf_wa_tab+34(%rax), %eax
	movl	96(%rsp), %r10d
	addq	%rax, %rbx
	movq	%rbx, 56(%rsp)
	jmp	.L4715
.L4712:
	testl	%eax, %eax
	je	.L4888
	cmpl	$0, 64(%rsp)
	je	.L4918
	movq	%r12, %r9
	movq	%r14, %r11
	movq	%rbp, %r12
	movl	%r15d, %eax
	movl	%ebx, %r10d
	jmp	.L4720
.L4913:
	cmpq	$1, 32(%rsp)
	jbe	.L4772
	xorl	%r13d, %r13d
	movq	16(%rsp), %rsi
	orq	$-1, %r8
	xorl	%r9d, %r9d
	movl	$34, %r10d
	movl	$9, %eax
	movq	%r13, %rdi
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %rbx
	cmpq	$-4095, %rax
	jb	.L4733
	movl	$11, %r8d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4703
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%rbp, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L4702
	jmp	.L4703
.L4704:
	movq	16(%rsp), %rsi
	movq	40(%rsp), %rdx
	movl	$11, %eax
	movq	%rbp, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L4702
	jmp	.L4703
.L4694:
	imulq	$160912, 8(%rsp), %rax
	movzwl	hrdbf_wa_tab+32(%rax), %esi
	movzwl	hrdbf_wa_tab+34(%rax), %ecx
	xorl	%eax, %eax
	movq	%rax, 32(%rsp)
	jmp	.L4698
.L4686:
	movw	%ax, 0(%r13)
	movq	608(%rsp), %rax
	addl	$1, 64(%rsp)
	cmpq	%rbp, %rax
	jb	.L4688
	jmp	.L4689
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4690:
	addq	$1, %rax
	cmpq	%rax, %rbp
	je	.L4881
.L4688:
	movzbl	(%r12,%rax), %edx
	cmpb	$32, %dl
	je	.L4690
	cmpb	$9, %dl
	je	.L4690
.L4689:
	cmpq	%rax, %rbp
	je	.L4881
	leaq	1(%rax), %rdx
	addq	$2, %r13
	cmpb	$44, (%r12,%rax)
	movq	%rdx, 608(%rsp)
	je	.L4691
	jmp	.L4702
.L4733:
	testq	%rax, %rax
	je	.L4735
	movq	%rax, (%rsp)
	movq	32(%rsp), %rcx
	movq	%rax, %r10
	movq	%r12, %rdi
	movq	72(%rsp), %r13
	movl	$1, %edx
.L4736:
	cmpq	%rcx, %rdx
	jnb	.L4919
	leaq	(%rdx,%rdx), %rbx
	xorl	%eax, %eax
	movq	%r13, %r11
	movq	%rbx, 64(%rsp)
.L4745:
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
	jmp	.L4738
.L4739:
	movl	0(%rbp,%r14,4), %edx
	cmpq	%r10, %r15
	jb	.L4920
.L4741:
	addq	$1, %r14
.L4740:
	movl	140(%rsp), %r8d
	movl	%edx, -4(%r13,%r12,4)
	addq	$1, %r12
	testl	%r8d, %r8d
	je	.L4890
.L4738:
	leaq	-1(%r12), %rax
	cmpq	%rbx, %rax
	jnb	.L4921
	cmpq	%rbx, %r14
	jne	.L4739
.L4742:
	movl	0(%rbp,%r15,4), %edx
	addq	$1, %r15
	jmp	.L4740
.L4920:
	movl	0(%rbp,%r15,4), %esi
	movl	28(%rsp), %r8d
	leaq	140(%rsp), %r9
	leaq	352(%rsp), %rcx
	movq	%r10, 120(%rsp)
	movl	%edx, 112(%rsp)
	movq	%rdi, 104(%rsp)
	call	hrdbf_sort_compare
	movq	104(%rsp), %rdi
	movl	112(%rsp), %edx
	cmpl	$1, %eax
	movq	120(%rsp), %r10
	jne	.L4742
	jmp	.L4741
.L4921:
	movq	72(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r11
	movq	%r13, %r10
	movq	88(%rsp), %rdx
	movq	48(%rsp), %rbp
	cmpq	%rcx, %rax
	jb	.L4745
	movq	64(%rsp), %rbx
	movq	%r11, %r13
	xchgq	%r10, %r13
	movq	%rbx, %rdx
	jmp	.L4736
.L4890:
	movq	(%rsp), %r13
	movq	48(%rsp), %rbp
	jmp	.L4743
.L4772:
	xorl	%r13d, %r13d
.L4732:
	movq	56(%rsp), %rdi
	movq	72(%rsp), %r10
	xorl	%r14d, %r14d
	imulq	$160912, 8(%rsp), %rax
	addq	$hrdbf_wa_tab, %rax
.L4749:
	movq	40(%rsp), %rbx
	leaq	(%rbx,%rdi), %r8
	movq	32(%rsp), %rbx
	cmpq	%rbx, %r14
	je	.L4922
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
	jbe	.L4747
	xorl	%esi, %esi
	addq	%r9, %rcx
.L4748:
	movzbl	1(%rcx,%rsi), %edx
	movb	%dl, 1(%r8,%rsi)
	addq	$1, %rsi
	movzwl	34(%rax), %r9d
	leal	1(%rsi), %r11d
	movq	%r9, %rdx
	cmpl	%r9d, %r11d
	jb	.L4748
.L4747:
	addq	%rdx, %rdi
	addq	$1, %r14
	jmp	.L4749
.L4881:
	movl	%ebx, %r14d
	movq	%rdi, %r12
	jmp	.L4682
.L4735:
	movl	$11, %r8d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L4703
	movq	%r8, %rax
	jmp	.L4899
.L4751:
	xorl	%r8d, %r8d
	jmp	.L4743
.L4917:
	movq	40(%rsp), %rax
	movq	56(%rsp), %rbx
	leaq	224(%rsp), %rdx
	leaq	608(%rsp), %r8
	movl	64(%rsp), %ecx
	movq	%r12, %rsi
	leaq	(%rax,%rbx), %rdi
	call	hrdbf_total_store
	testl	%eax, %eax
	je	.L4726
	imulq	$160912, 8(%rsp), %rax
	addl	$1, %r14d
	movzwl	hrdbf_wa_tab+34(%rax), %eax
	addq	%rax, %rbx
	movq	%rbx, 56(%rsp)
	jmp	.L4710
.L4918:
	addq	$1, (%rsp)
	addq	$4, %r14
	movq	(%rsp), %rax
	cmpq	%rax, 32(%rsp)
	je	.L4889
	movl	(%r14), %r15d
	jmp	.L4728
.L4911:
	movq	%r15, %rax
	xorl	%r11d, %r11d
	xorl	%edi, %edi
	jmp	.L4666
.L4889:
	movq	%rbp, %r12
	movl	88(%rsp), %r14d
	movq	72(%rsp), %rbp
	jmp	.L4727
.L4922:
	movq	%rdi, 56(%rsp)
	jmp	.L4730
.L4919:
	movq	%r13, 72(%rsp)
	movq	(%rsp), %r13
	jmp	.L4732
	.size	hrdbf_sort_total_impl, .-hrdbf_sort_total_impl
	.p2align 4
	.globl	hrntx_filter_compile
	.type	hrntx_filter_compile, @function
hrntx_filter_compile:
	movq	$0, 56(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 48(%rdi)
	testq	%rcx, %rcx
	je	.L4940
	pushq	%r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	subq	$48, %rsp
	cmpq	$200, %rcx
	ja	.L4928
	movq	%rdx, %r12
	testq	%rdx, %rdx
	je	.L4928
	movq	%rdi, 32(%rsp)
	movq	%rdi, %rbx
	movq	%rsp, %rdi
	movq	%rdx, (%rsp)
	movq	%rcx, 8(%rsp)
	movq	$0, 16(%rsp)
	movl	$0, 24(%rsp)
	movq	%rsi, 40(%rsp)
	call	cxor
	testl	%eax, %eax
	jne	.L4944
.L4928:
	xorl	%eax, %eax
.L4923:
	addq	$48, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L4944:
	movq	16(%rsp), %rax
	movq	8(%rsp), %rcx
	cmpq	%rcx, %rax
	jnb	.L4929
	movq	(%rsp), %rsi
	jmp	.L4930
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4931:
	addq	$1, %rax
	movq	%rax, 16(%rsp)
	cmpq	%rax, %rcx
	je	.L4929
.L4930:
	movzbl	(%rsi,%rax), %edx
	cmpb	$32, %dl
	je	.L4931
	cmpb	$9, %dl
	je	.L4931
.L4929:
	cmpq	%rax, %rbp
	jne	.L4928
	movl	$1, 44(%rbx)
	movl	$1, %eax
	movq	%r12, 48(%rbx)
	movl	%ebp, 56(%rbx)
	jmp	.L4923
	.p2align 4,,10
	.p2align 3
.L4940:
	movl	$1, %eax
	ret
	.size	hrntx_filter_compile, .-hrntx_filter_compile
	.p2align 4
	.globl	hrntx_key_compile
	.type	hrntx_key_compile, @function
hrntx_key_compile:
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
	ja	.L4949
	movq	%rdx, %r14
	testq	%rdx, %rdx
	jne	.L4946
.L4949:
	xorl	%ebp, %ebp
.L4945:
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
.L4946:
	movq	%rdi, 32(%rsp)
	movq	%rdi, %rbx
	movq	%rsp, %rdi
	movq	%rcx, %r13
	movq	%rdx, (%rsp)
	movq	%rsp, %r12
	movq	%rcx, 8(%rsp)
	movq	%rsi, 24(%rsp)
	movl	%r8d, 40(%rsp)
	movq	$0, 16(%rsp)
	call	nxkcomponent
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.L4949
	movq	16(%rsp), %rax
	.p2align 4
	.p2align 3
.L4955:
	cmpq	%r13, %rax
	jb	.L4950
	jmp	.L4953
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4952:
	addq	$1, %rax
	cmpq	%rax, %r13
	je	.L4953
.L4950:
	movzbl	(%r14,%rax), %edx
	cmpb	$32, %dl
	je	.L4952
	cmpb	$9, %dl
	je	.L4952
	cmpq	%r13, %rax
	jnb	.L4953
	cmpb	$43, %dl
	jne	.L4954
	jmp	.L4968
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4957:
	addq	$1, %rax
	cmpq	%rax, %r13
	je	.L4956
.L4954:
	movzbl	(%r14,%rax), %edx
	cmpb	$32, %dl
	je	.L4957
	cmpb	$9, %dl
	je	.L4957
	.p2align 4
	.p2align 3
.L4953:
	cmpq	%r13, %rax
	jne	.L4949
.L4956:
	cmpw	$0, 28(%rbx)
	je	.L4949
	movq	%r14, 136(%rbx)
	movl	%r13d, 144(%rbx)
	movl	$8, 128(%rbx)
	jmp	.L4945
	.p2align 4,,10
	.p2align 3
.L4968:
	addq	$1, %rax
	movq	%r12, %rdi
	movq	%rax, 16(%rsp)
	call	nxkcomponent
	movl	%eax, %edx
	movq	16(%rsp), %rax
	testl	%edx, %edx
	jne	.L4955
	jmp	.L4949
	.size	hrntx_key_compile, .-hrntx_key_compile
	.p2align 4
	.type	nxshape, @function
nxshape:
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
	call	hrntx_find_field
	movzwl	36(%rbx), %edx
	movq	$0, 144(%rbp)
	movq	$0, 136(%rbp)
	movl	$0, 128(%rbp)
	cmpl	%edx, %eax
	jnb	.L4985
	movl	%eax, %edx
	salq	$4, %rdx
	addq	%rdx, %rbx
	movzbl	76(%rbx), %edi
	movzbl	75(%rbx), %edx
	movl	%edi, %ecx
	cmpl	$78, %edx
	je	.L4986
	cmpl	$64, %edx
	je	.L4978
	cmpl	$84, %edx
	je	.L4978
	xorl	%esi, %esi
	cmpl	$68, %edx
	je	.L4987
	cmpl	$67, %edx
	jne	.L4969
	xorl	%esi, %esi
	testl	%edi, %edi
	setne	%sil
	jmp	.L4974
	.p2align 4,,10
	.p2align 3
.L4978:
	movl	$1, %esi
	movl	$17, %ecx
.L4974:
	movw	%ax, 30(%rbp)
	movw	%cx, 28(%rbp)
.L4969:
	addq	$8, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L4986:
	xorl	%esi, %esi
	cmpl	$16, %edi
	ja	.L4969
	movzbl	77(%rbx), %edx
	testb	%dl, %dl
	je	.L4973
	addl	$2, %edx
	cmpl	%edx, %edi
	jb	.L4969
.L4973:
	movl	$7, 128(%rbp)
	xorl	%esi, %esi
	testl	%edi, %edi
	setne	%sil
	jmp	.L4974
	.p2align 4,,10
	.p2align 3
.L4985:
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
	jmp	hrntx_key_compile
	.p2align 4,,10
	.p2align 3
.L4987:
	cmpl	$8, %edi
	jne	.L4969
	movl	$1, %esi
	movl	$8, %ecx
	jmp	.L4974
	.size	nxshape, .-nxshape
	.p2align 4
	.type	cxshape, @function
cxshape:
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
	call	hrntx_find_field
	movzwl	36(%rbx), %edx
	movq	$0, 144(%rbp)
	movq	$0, 136(%rbp)
	movl	$0, 128(%rbp)
	cmpl	%edx, %eax
	jnb	.L4997
	movw	%ax, 30(%rbp)
	movl	%eax, %eax
	salq	$4, %rax
	addq	%rax, %rbx
	movzbl	75(%rbx), %eax
	cmpb	$67, %al
	je	.L4998
	xorl	%edx, %edx
	cmpb	$78, %al
	je	.L4999
	cmpb	$68, %al
	je	.L5000
.L4988:
	addq	$8, %rsp
	movl	%edx, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L4999:
	cmpb	$16, 76(%rbx)
	ja	.L4988
	movl	$2, 128(%rbp)
	movl	$8, %edx
	movw	%dx, 28(%rbp)
.L4993:
	movl	$1, %edx
	jmp	.L4988
	.p2align 4,,10
	.p2align 3
.L4997:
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
	jmp	hrntx_key_compile
	.p2align 4,,10
	.p2align 3
.L4998:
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
.L5000:
	movl	$3, 128(%rbp)
	movl	$8, %eax
	movw	%ax, 28(%rbp)
	jmp	.L4993
	.size	cxshape, .-cxshape
	.p2align 4
	.globl	hrntx_key_encode
	.type	hrntx_key_encode, @function
hrntx_key_encode:
	pushq	%r13
	movq	%rdi, %r11
	pushq	%r12
	pushq	%rbp
	leal	-1(%rdx), %ebp
	pushq	%rbx
	movzwl	34(%rsi), %eax
	movq	(%rsi), %r12
	imulq	%rax, %rbp
	movzwl	32(%rsi), %eax
	addq	%rax, %rbp
	movl	148(%rdi), %eax
	testl	%eax, %eax
	je	.L5001
	movq	%rsi, %rbx
	movq	%rcx, %r9
	addq	$152, %rdi
	xorl	%eax, %eax
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L5008:
	movzwl	(%rdi), %edx
	salq	$4, %rdx
	movzwl	78(%rdx,%rbx), %ecx
	movzbl	2(%rdi), %edx
	addq	%rbp, %rdx
	addq	%rdx, %rcx
	cmpb	$0, 3(%rdi)
	je	.L5003
	xorl	%esi, %esi
	leaq	(%r12,%rcx), %r8
	jmp	.L5007
	.p2align 4,,10
	.p2align 3
.L5004:
	cmpb	$2, %dl
	jne	.L5006
	movzbl	%cl, %edx
	leal	32(%rcx), %r13d
	subl	$65, %edx
	cmpl	$26, %edx
	cmovb	%r13d, %ecx
.L5006:
	leal	1(%rax), %edx
	movb	%cl, (%r9,%rax)
	movzbl	3(%rdi), %eax
	addq	$1, %rsi
	cmpl	%eax, %esi
	movl	%edx, %eax
	jnb	.L5003
.L5007:
	movzbl	4(%rdi), %edx
	movzbl	(%r8,%rsi), %ecx
	cmpb	$1, %dl
	jne	.L5004
	leal	-97(%rcx), %r13d
	leal	-32(%rcx), %edx
	cmpb	$26, %r13b
	cmovb	%edx, %ecx
	jmp	.L5006
	.p2align 4,,10
	.p2align 3
.L5003:
	addl	$1, %r10d
	addq	$6, %rdi
	cmpl	148(%r11), %r10d
	jb	.L5008
.L5001:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.size	hrntx_key_encode, .-hrntx_key_encode
	.p2align 4
	.type	nxrecord_key, @function
nxrecord_key:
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
	je	.L5031
	movzbl	75(%rdx), %edx
	cmpb	$78, %dl
	je	.L5032
	cmpb	$64, %dl
	je	.L5018
	cmpb	$84, %dl
	je	.L5018
	xorl	%eax, %eax
	cmpw	$0, 28(%rdi)
	je	.L5023
	.p2align 5
	.p2align 4
	.p2align 3
.L5019:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	movzwl	28(%rdi), %edx
	addq	$1, %rax
	cmpl	%edx, %eax
	jb	.L5019
.L5023:
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L5018:
	movl	(%rsi), %edi
	movl	4(%rsi), %eax
	movl	%edi, %esi
	orl	%eax, %esi
	je	.L5033
	movl	%eax, %esi
	movq	%rcx, %rdx
	call	hrntx_ts_key.part.0
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L5031:
	movq	%rax, %rsi
	movl	%r8d, %edx
	call	hrntx_key_encode
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L5032:
	addq	$4, %r9
	movq	%rcx, %rdx
	addq	$8, %rsp
	salq	$4, %r9
	leaq	(%rax,%r9), %rdi
	jmp	nxnum_record
.L5033:
	movb	$48, (%rcx)
	leaq	17(%rcx), %rax
	addq	$1, %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.L5022:
	movb	$48, (%rcx)
	addq	$2, %rcx
	movb	$48, -1(%rcx)
	cmpq	%rax, %rcx
	jne	.L5022
	jmp	.L5023
	.size	nxrecord_key, .-nxrecord_key
	.p2align 4
	.type	nxvisit, @function
nxvisit:
	cmpl	$64, %edx
	je	.L5106
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	%esi, %ebx
	subq	$328, %rsp
	testl	%esi, %esi
	je	.L5038
	testl	$1023, %esi
	jne	.L5038
	movq	(%rdi), %rsi
	movl	%ebx, %r13d
	movq	%rdi, %rbp
	movq	8(%rsi), %rax
	subq	$1024, %rax
	cmpq	%r13, %rax
	jb	.L5038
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
	jne	.L5038
	movq	(%rsi), %r15
	orl	%edx, %ecx
	movb	%cl, (%rax)
	movzwl	32(%rdi), %eax
	addq	%r15, %r13
	movzwl	0(%r13), %r9d
	cmpw	%r9w, %ax
	jb	.L5038
	testw	%r9w, %r9w
	jne	.L5076
	testl	%r12d, %r12d
	je	.L5076
	.p2align 4
	.p2align 3
.L5038:
	movl	$1, %eax
.L5034:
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
.L5076:
	leal	4(%rax,%rax), %r11d
	xorl	%r10d, %r10d
.L5043:
	movzwl	%r10w, %eax
	leal	2(%rax,%rax), %eax
	cltq
	movzwl	0(%r13,%rax), %edi
	movq	%rdi, %rax
	cmpl	%r11d, %edi
	jl	.L5038
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rsi
	cmpq	$1024, %rax
	ja	.L5038
	testw	%r10w, %r10w
	je	.L5040
	movzwl	%r10w, %edx
	movq	%r13, %rax
	leal	(%rdi,%rsi), %r14d
	leaq	0(%r13,%rdx,2), %r8
	.p2align 4
	.p2align 3
.L5042:
	movzwl	2(%rax), %edx
	leal	(%rdx,%rsi), %ecx
	cmpl	%ecx, %edi
	jge	.L5041
	cmpl	%r14d, %edx
	jl	.L5038
.L5041:
	addq	$2, %rax
	cmpq	%r8, %rax
	jne	.L5042
.L5040:
	addl	$1, %r10d
	cmpw	%r10w, %r9w
	jnb	.L5043
	movzwl	2(%r13), %eax
	movl	0(%r13,%rax), %eax
	movl	%eax, 16(%rsp)
	testl	%eax, %eax
	jne	.L5044
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.L5109
	cmpl	%r12d, %eax
	jne	.L5038
.L5044:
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
.L5046:
	movq	8(%rsp), %rax
	movzwl	2(%rax), %ebx
	movl	0(%r13,%rbx), %esi
	movq	%rbx, %r15
	testl	%esi, %esi
	setne	%al
	cmpb	23(%rsp), %al
	jne	.L5038
	movl	16(%rsp), %eax
	testl	%eax, %eax
	jne	.L5047
.L5049:
	movq	8(%rsp), %rdi
	cmpq	%rdi, 24(%rsp)
	je	.L5069
	movl	4(%r13,%rbx), %ebx
	testl	%ebx, %ebx
	je	.L5051
	movq	8(%rbp), %rax
	movl	16(%rax), %eax
	cmpl	%ebx, %eax
	jb	.L5051
	cmpl	%eax, 36(%rbp)
	jnb	.L5051
	leal	-1(%rbx), %eax
	movl	$1, %edi
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	24(%rbp), %rax
	andl	$7, %ecx
	movzbl	(%rax), %edx
	sall	%cl, %edi
	testb	%dil, %dl
	jne	.L5051
	orl	%edi, %edx
	movb	%dl, (%rax)
	movq	8(%rbp), %rsi
	movl	%ebx, %edx
	movq	0(%rbp), %rdi
	movq	%rsi, 56(%rsp)
	movq	%rdi, 48(%rsp)
	call	hrntx_filter_match
	cmpl	$1, %eax
	jne	.L5051
	movq	56(%rsp), %rsi
	movq	48(%rsp), %rdi
	leaq	64(%rsp), %r14
	movl	%ebx, %edx
	movq	%r14, %rcx
	call	nxrecord_key
	movl	%eax, %esi
	testl	%eax, %eax
	je	.L5051
	movl	40(%rsp), %eax
	movq	48(%rsp), %rdi
	leal	8(%rax,%r15), %eax
	movl	%eax, %r15d
	movzwl	28(%rdi), %eax
	movq	%r15, %xmm0
	testq	%rax, %rax
	je	.L5054
	xorl	%edx, %edx
	leaq	(%r12,%r15), %rcx
	jmp	.L5055
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5111:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L5110
.L5055:
	movzbl	(%r14,%rdx), %r11d
	cmpb	%r11b, (%rcx,%rdx)
	je	.L5111
.L5051:
	movl	$4, %eax
	jmp	.L5034
	.p2align 4,,10
	.p2align 3
.L5106:
	movl	$1, %eax
	ret
.L5047:
	movl	44(%rsp), %eax
	movq	%rbp, %rdi
	leal	1(%rax), %edx
	call	nxvisit
	testl	%eax, %eax
	je	.L5049
	jmp	.L5034
	.p2align 4,,10
	.p2align 3
.L5110:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	jne	.L5057
.L5072:
	movq	16(%rdi), %r10
	xorl	%edx, %edx
.L5058:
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
	jne	.L5046
.L5069:
	xorl	%eax, %eax
	jmp	.L5034
.L5109:
	movl	%r12d, 40(%rbp)
	jmp	.L5044
.L5057:
	movq	16(%rdi), %r10
	leal	-1(%rdx), %ecx
	addq	%r12, %rax
	leaq	(%r10,%rcx,8), %rcx
	movl	4(%rcx), %r11d
	movl	(%rcx), %r14d
	leaq	(%rax,%r11), %r8
	leaq	(%r12,%r11), %rcx
	jmp	.L5062
.L5059:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.L5070
.L5062:
	movq	%rcx, %rax
	subq	%r11, %rax
	movzbl	(%rax,%r15), %eax
	cmpb	%al, (%rcx)
	je	.L5059
	movl	$-1, %eax
	cmovnb	%esi, %eax
	cmpl	$0, 44(%rbp)
	jns	.L5064
	xorl	%ecx, %ecx
	cmpl	$1, %eax
	sete	%cl
	movl	%ecx, 44(%rbp)
.L5064:
	cmpl	$0, 44(%rbp)
	jle	.L5065
	addl	$1, %eax
	je	.L5038
.L5073:
	cmpl	%ebx, %r14d
	jb	.L5058
	andb	$1, %sil
	jne	.L5058
	jmp	.L5038
.L5054:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	je	.L5072
	movq	16(%rdi), %r10
	leal	-1(%rdx), %eax
	movl	(%r10,%rax,8), %r14d
.L5070:
	cmpl	$0, 36(%rdi)
	jne	.L5051
	xorl	%esi, %esi
	xorl	%eax, %eax
	cmpl	$0, 44(%rbp)
	jg	.L5073
.L5074:
	testl	%eax, %eax
	jne	.L5058
	cmpl	%ebx, %r14d
	jb	.L5058
	jmp	.L5038
.L5065:
	subl	$1, %eax
	je	.L5038
	orl	$-1, %eax
	jmp	.L5074
	.size	nxvisit, .-nxvisit
	.p2align 4
	.type	cxencode, @function
cxencode:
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
	je	.L5154
	cmpl	$2, %ecx
	je	.L5155
	cmpl	$3, %ecx
	je	.L5124
	xorl	%edx, %edx
	cmpw	$0, 28(%rdi)
	je	.L5156
	.p2align 5
	.p2align 4
	.p2align 3
.L5125:
	movzbl	(%rax,%rdx), %ecx
	movb	%cl, (%r11,%rdx)
	movzwl	28(%rdi), %ecx
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.L5125
	ret
	.p2align 4,,10
	.p2align 3
.L5156:
	ret
	.p2align 4,,10
	.p2align 3
.L5155:
	movzbl	76(%rdx), %ecx
	movabsq	$-9223372036854775808, %rdx
	testb	%cl, %cl
	je	.L5121
	movsd	.LC183(%rip), %xmm3
	addq	%rax, %rcx
	xorl	%edi, %edi
	xorl	%esi, %esi
	movsd	.LC0(%rip), %xmm2
	pxor	%xmm0, %xmm0
	jmp	.L5117
	.p2align 4,,10
	.p2align 3
.L5158:
	cmpl	$46, %edx
	je	.L5135
	subl	$48, %edx
	cmpl	$9, %edx
	ja	.L5116
	mulsd	%xmm2, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdl	%edx, %xmm1
	addsd	%xmm1, %xmm0
	testl	%edi, %edi
	je	.L5116
	mulsd	%xmm2, %xmm3
	.p2align 4
	.p2align 3
.L5116:
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.L5157
.L5117:
	movzbl	(%rax), %edx
	cmpl	$45, %edx
	jne	.L5158
	addq	$1, %rax
	movl	$1, %esi
	cmpq	%rcx, %rax
	jne	.L5117
.L5157:
	testl	%esi, %esi
	je	.L5118
	xorpd	.LC184(%rip), %xmm0
.L5118:
	divsd	%xmm3, %xmm0
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.L5139
	movabsq	$-9223372036854775808, %rdx
	je	.L5121
.L5139:
	movq	%xmm0, %rax
	movq	%rax, %rdx
	notq	%rdx
	testq	%rax, %rax
	jns	.L5159
.L5121:
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L5122:
	movq	%rdx, %rax
	addq	$1, %r11
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r11)
	cmpl	$-8, %ecx
	jne	.L5122
	ret
	.p2align 4,,10
	.p2align 3
.L5135:
	movl	$1, %edi
	jmp	.L5116
	.p2align 4,,10
	.p2align 3
.L5124:
	leaq	8(%rax), %rsi
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L5128:
	movzbl	(%rax), %edx
	leal	-48(%rdx), %ecx
	cmpb	$9, %cl
	ja	.L5127
	leal	(%rdi,%rdi,4), %ecx
	leal	-48(%rdx,%rcx,2), %edi
.L5127:
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L5128
	call	cxjulian
	movabsq	$-9223372036854775808, %rdx
	testl	%eax, %eax
	je	.L5131
	pxor	%xmm4, %xmm4
	cvtsi2sdl	%eax, %xmm4
	movq	%xmm4, %rax
	movq	%rax, %rdx
	notq	%rdx
	testq	%rax, %rax
	jns	.L5160
.L5131:
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L5132:
	movq	%rdx, %rax
	addq	$1, %r11
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r11)
	cmpl	$-8, %ecx
	jne	.L5132
	ret
	.p2align 4,,10
	.p2align 3
.L5154:
	movq	%r11, %rcx
	movl	%r8d, %edx
	jmp	hrntx_key_encode
.L5159:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.L5121
.L5160:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.L5131
	.size	cxencode, .-cxencode
	.p2align 4
	.type	cxvisit, @function
cxvisit:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$600, %rsp
	movq	$512, 40(%rsp)
	cmpl	$64, %edx
	je	.L5164
	movl	%esi, %eax
	cmpl	$1023, %esi
	ja	.L5226
.L5164:
	movl	$1, %eax
.L5161:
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
.L5226:
	movl	%esi, %ebp
	andl	$511, %ebp
	jne	.L5164
	movq	8(%rdi), %rcx
	movl	%edx, %esi
	movl	%eax, %r8d
	movq	%rdi, %rbx
	leaq	-512(%rcx), %rdx
	cmpq	%r8, %rdx
	jb	.L5164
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
	jne	.L5164
	orl	%ecx, %edi
	xorl	%ecx, %ecx
	movb	%dil, (%rdx)
	addq	(%rbx), %r8
	testl	%esi, %esi
	movzwl	(%r8), %edx
	sete	%cl
	movl	%edx, %edi
	cmpl	%edx, %ecx
	je	.L5165
	cmpl	$1, %esi
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.L5164
.L5165:
	movl	%esi, %edx
	movl	4(%r8), %r9d
	leaq	(%rbx,%rdx,4), %rdx
	movl	64(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L5167
	cmpl	%r9d, %ecx
	jne	.L5164
	cmpl	%eax, 320(%rdx)
	jne	.L5164
.L5169:
	movl	8(%r8), %ecx
	cmpl	$-1, %ecx
	je	.L5170
	cmpl	$1023, %ecx
	jbe	.L5164
	testl	$511, %ecx
	jne	.L5164
	movq	8(%rbx), %r14
	movl	%ecx, %r9d
	leaq	-512(%r14), %r10
	cmpq	%r9, %r10
	jb	.L5164
.L5170:
	movzwl	2(%r8), %r12d
	andl	$2, %edi
	movl	%eax, 64(%rdx)
	movl	%ecx, 320(%rdx)
	movq	%r12, %r15
	je	.L5171
	movl	60(%rbx), %eax
	testl	%eax, %eax
	js	.L5227
	cmpl	%esi, %eax
	jne	.L5164
.L5173:
	movq	24(%rbx), %rax
	leaq	48(%rsp), %rdx
	movq	%r8, %rdi
	movzwl	28(%rax), %ebp
	movl	%ebp, %esi
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L5164
	testl	%r12d, %r12d
	je	.L5174
	movq	%r8, 16(%rsp)
	movl	%ebp, %ecx
	movl	%r12d, 24(%rsp)
	movw	%r15w, 30(%rsp)
	movl	%eax, %r15d
.L5187:
	leaq	36(%rsp), %rax
	movl	%r15d, %edx
	pushq	%rax
	movq	24(%rsp), %rdi
	leaq	48(%rsp), %r9
	leaq	88(%rsp), %r8
	leaq	56(%rsp), %rsi
	call	cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.L5164
	movl	36(%rsp), %r12d
	testl	%r12d, %r12d
	je	.L5176
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%r12d, %eax
	jb	.L5176
	cmpl	%eax, 56(%rbx)
	jnb	.L5176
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
	jne	.L5176
	orl	%esi, %ecx
	movl	%r12d, %edx
	movb	%cl, (%rax)
	movq	24(%rbx), %r13
	movq	16(%rbx), %rsi
	movq	%r13, %rdi
	movq	%rsi, (%rsp)
	call	hrntx_filter_match
	cmpl	$1, %eax
	jne	.L5176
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
	call	cxencode
	movzwl	28(%r13), %esi
	movq	%rsi, %rdi
	testq	%rsi, %rsi
	je	.L5177
	xorl	%ecx, %ecx
	jmp	.L5178
.L5228:
	addq	$1, %rcx
	cmpq	%rcx, %rsi
	je	.L5177
.L5178:
	movzbl	0(%rbp,%rcx), %eax
	cmpb	%al, 80(%rsp,%rcx)
	je	.L5228
.L5176:
	movl	$4, %eax
	jmp	.L5161
	.p2align 4,,10
	.p2align 3
.L5167:
	cmpl	$-1, %r9d
	jne	.L5164
	jmp	.L5169
.L5171:
	testl	%r12d, %r12d
	je	.L5164
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %edi
	movl	$500, %eax
	leal	8(%rdi), %r10d
	movq	%rdi, %rcx
	divl	%r10d
	cmpl	%r12d, %eax
	jb	.L5164
	leal	1(%rsi), %eax
	movl	%r12d, 12(%rsp)
	movl	56(%rbx), %r10d
	movq	%r8, %r14
	movl	%eax, (%rsp)
.L5190:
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
	call	cxvisit
	testl	%eax, %eax
	jne	.L5161
	movl	56(%rbx), %r10d
	cmpl	%r12d, %r10d
	je	.L5164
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
	jne	.L5164
	movq	(%rdx), %r9
	testq	%rcx, %rcx
	je	.L5188
	movl	%r13d, %esi
	xorl	%edx, %edx
	addq	%r9, %rdi
	addq	%r14, %rsi
	jmp	.L5189
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5229:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	je	.L5188
.L5189:
	movzbl	(%rdi,%rdx), %r11d
	cmpb	%r11b, 12(%rdx,%rsi)
	je	.L5229
	jmp	.L5164
.L5227:
	movl	%esi, 60(%rbx)
	jmp	.L5173
.L5188:
	addl	$1, %ebp
	cmpl	%ebp, 12(%rsp)
	je	.L5161
	movzwl	%r8w, %edi
	jmp	.L5190
.L5177:
	cmpq	$0, 48(%rbx)
	jne	.L5230
	movzwl	12(%rsp), %eax
	movzwl	(%rsp), %r13d
	movzwl	28(%rsp), %ecx
	movq	24(%rbx), %rsi
	imull	%r14d, %eax
	addl	%r13d, %eax
	addl	%ecx, %eax
.L5182:
	movl	56(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.L5231
.L5183:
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
	je	.L5220
	movzwl	28(%rsi), %ecx
	jmp	.L5187
.L5230:
	movl	56(%rbx), %ecx
	movq	24(%rbx), %rsi
	movl	%edi, %eax
	imull	%ecx, %eax
	cmpw	$0, 28(%rsi)
	je	.L5180
	xorl	%ecx, %ecx
.L5181:
	movq	48(%rbx), %rsi
	movzbl	80(%rsp,%rcx), %edi
	leal	(%rax,%rcx), %edx
	addq	$1, %rcx
	movb	%dil, (%rsi,%rdx)
	movq	24(%rbx), %rsi
	movzwl	28(%rsi), %edx
	cmpl	%edx, %ecx
	jb	.L5181
	jmp	.L5182
.L5231:
	movq	16(%rsi), %r8
	leal	-1(%rcx), %edi
	movzwl	28(%rsi), %r9d
	movq	(%rsi), %r13
	leaq	(%r8,%rdi,8), %rdi
	movl	(%rdi), %r8d
	movl	4(%rdi), %ebp
	testq	%r9, %r9
	je	.L5184
	xorl	%edi, %edi
	addq	%r13, %rbp
	jmp	.L5186
.L5185:
	addq	$1, %rdi
	cmpq	%rdi, %r9
	je	.L5184
.L5186:
	movzbl	80(%rsp,%rdi), %edx
	cmpb	%dl, 0(%rbp,%rdi)
	je	.L5185
	jb	.L5183
	jmp	.L5164
.L5191:
	movq	16(%rsi), %r8
	leal	-1(%rcx), %edi
	movl	(%r8,%rdi,8), %r8d
.L5184:
	cmpl	$0, 36(%rsi)
	jne	.L5164
	cmpl	%r12d, %r8d
	jb	.L5183
	jmp	.L5164
.L5220:
	movzwl	30(%rsp), %r15d
.L5174:
	movl	64(%rsp), %edx
	movq	40(%rsp), %rax
	imulq	%r15, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	50(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%al
	movzbl	%al, %eax
	jmp	.L5161
.L5180:
	testl	%ecx, %ecx
	jne	.L5191
	xorl	%eax, %eax
	jmp	.L5183
	.size	cxvisit, .-cxvisit
	.p2align 4
	.type	hrcdx_build_tree, @function
hrcdx_build_tree:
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
	je	.L5235
	cmpb	$0, 40(%r8)
	je	.L5235
	movzwl	28(%rcx), %r9d
	movq	%rcx, %rbp
	testw	%r9w, %r9w
	je	.L5235
	cmpq	$0, (%rsp)
	je	.L5235
	movl	16(%r8), %ebx
	movl	128(%rcx), %ecx
	movq	%rdx, %rdi
	movq	%rbx, %r15
	movq	%rbx, 8(%rsp)
	movq	%rbx, %r10
	salq	$4, %r15
	movq	%r15, %rax
	testl	%ecx, %ecx
	jne	.L5383
.L5236:
	cmpq	%rax, 288(%rsp)
	jb	.L5235
	testl	%r10d, %r10d
	movl	$1, %edx
	movl	$1, %ecx
	movl	$1, %esi
	cmovne	%r10d, %edx
	jmp	.L5237
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5239:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L5238
.L5237:
	movl	%esi, %eax
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%edx, %eax
	jb	.L5239
	movl	$16, %eax
	cmpl	%eax, %ecx
	cmovb	%eax, %ecx
.L5238:
	movl	%r10d, 16(%rsp)
	movzwl	%r9w, %r14d
	movl	$1, %eax
	movl	%ecx, %r10d
	movl	$3, %r12d
.L5244:
	movl	$1, %ecx
	jmp	.L5240
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5242:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L5241
.L5240:
	movl	%eax, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%r14d, %edx
	jb	.L5242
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
	je	.L5241
	movl	$1, %edx
	movq	8(%rsp), %rsi
	salq	%cl, %rdx
	leaq	-1(%rdx), %r11
	cmpq	%rsi, %r11
	jnb	.L5243
.L5241:
	cmpl	$6, %r12d
	je	.L5235
	addl	$1, %r12d
	jmp	.L5244
.L5243:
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
	jne	.L5235
	cmpq	$488, %rcx
	jbe	.L5384
	.p2align 4
	.p2align 3
.L5235:
	xorl	%esi, %esi
.L5232:
	addq	$232, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L5383:
	movzwl	%r9w, %eax
	imulq	%rbx, %rax
	addq	%r15, %rax
	jmp	.L5236
.L5384:
	movl	40(%rbp), %esi
	testl	%esi, %esi
	je	.L5247
	movl	24(%rbp), %eax
	cmpl	%eax, %r10d
	jb	.L5235
	testl	%eax, %eax
	je	.L5247
	cmpq	$0, 16(%rbp)
	je	.L5235
.L5247:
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
	jmp	.L5246
.L5386:
	movl	24(%rbp), %eax
	cmpq	%rax, %r13
	jnb	.L5382
	movq	16(%rbp), %rax
	movl	(%rax,%r13,8), %r15d
	testl	%r15d, %r15d
	je	.L5235
.L5248:
	cmpl	%r15d, 56(%rsp)
	jb	.L5235
	movl	%r15d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrntx_filter_match
	cmpl	$-1, %eax
	je	.L5235
	testl	%eax, %eax
	je	.L5249
	movq	24(%rsp), %rax
	movq	(%rsp), %rsi
	movl	128(%rbp), %edx
	salq	$4, %rax
	addq	%rsi, %rax
	movl	%r15d, (%rax)
	testl	%edx, %edx
	jne	.L5385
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
.L5251:
	addq	$1, 24(%rsp)
.L5249:
	movq	48(%rsp), %rax
	addq	$1, %r13
	addq	%rax, %rbx
.L5246:
	testl	%r12d, %r12d
	jne	.L5386
	movq	8(%rsp), %rax
	cmpq	%rax, %r13
	jnb	.L5382
	leal	1(%r13), %r15d
	jmp	.L5248
.L5385:
	movq	%rbx, %rcx
	movl	%r15d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movq	%rax, 128(%rsp)
	call	cxencode
	movq	128(%rsp), %rax
	movl	40(%rbp), %r12d
	movq	%rbx, 8(%rax)
	jmp	.L5251
.L5382:
	movq	24(%rsp), %rax
	movzwl	80(%rsp), %r9d
	movl	88(%rsp), %r11d
	movl	96(%rsp), %r12d
	shrq	%rax
	movl	104(%rsp), %ebx
	movq	112(%rsp), %r13
	movl	176(%rsp), %r14d
	movq	120(%rsp), %rdi
	je	.L5387
	movq	%rdi, 56(%rsp)
	movq	%rax, %r15
	movq	%r13, 8(%rsp)
	movl	%ebx, %r13d
	movl	%r9d, %ebx
	movq	%rbp, 72(%rsp)
	movl	%r11d, %ebp
.L5256:
	subq	$1, %r15
	movq	24(%rsp), %rdx
	movq	(%rsp), %rdi
	movl	%r14d, %ecx
	movq	%r15, %rsi
	call	cxsort_sift
	testq	%r15, %r15
	jne	.L5256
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
.L5259:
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
	call	cxsort_sift
	cmpq	$1, %rbx
	movl	80(%rsp), %ecx
	jne	.L5259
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
	je	.L5294
.L5261:
	movq	24(%rsp), %rax
	movq	(%rsp), %rsi
	xorl	%ecx, %ecx
	salq	$4, %rax
	movq	%rsi, %r8
	leaq	(%rax,%rsi), %r10
	jmp	.L5266
.L5263:
	movl	(%r8), %edx
	addq	%rsi, %rax
	addq	$1, %rcx
	movl	%edx, (%rax)
	movq	8(%r8), %rdx
	movq	%rdx, 8(%rax)
.L5265:
	addq	$16, %r8
	cmpq	%r10, %r8
	je	.L5388
.L5266:
	movq	%rcx, %rax
	salq	$4, %rax
	testq	%rcx, %rcx
	je	.L5263
	movq	8(%r8), %r15
	movq	-8(%rsi,%rax), %rbp
	movq	%rax, 8(%rsp)
	xorl	%edx, %edx
	jmp	.L5264
.L5389:
	movq	48(%rsp), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jnb	.L5265
.L5264:
	movzbl	(%r15,%rdx), %eax
	cmpb	%al, 0(%rbp,%rdx)
	je	.L5389
	movq	8(%rsp), %rax
	jmp	.L5263
.L5294:
	movq	24(%rsp), %rax
	movq	56(%rsp), %r15
	xorl	%edx, %edx
	movq	%rdi, %rsi
	leaq	-1(%rax,%r15), %rcx
	movq	%rcx, %rax
	divq	%r15
	movq	%rax, 128(%rsp)
	cmpq	%r15, %rcx
	jb	.L5268
	cmpq	$1, %rax
	leaq	-1(%rax), %rsi
	sete	32(%rsp)
	salq	$9, %rax
	movq	%rsi, 72(%rsp)
	movq	%rax, %rsi
.L5262:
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
.L5275:
	movq	72(%rsp), %rdi
	movq	104(%rsp), %rdx
	movq	%r9, %rcx
	cmpq	%rdi, %r12
	movq	%r11, %rdi
	cmovne	56(%rsp), %rdx
	subq	%r9, %rdi
	andl	$16, %edi
	je	.L5270
	leaq	16(%r9), %rcx
	movups	%xmm0, (%r9)
	cmpq	%rcx, %r11
	je	.L5372
	.p2align 4
	.p2align 4
	.p2align 3
.L5270:
	movups	%xmm0, (%rcx)
	addq	$32, %rcx
	movups	%xmm0, -16(%rcx)
	cmpq	%rcx, %r11
	jne	.L5270
.L5372:
	movl	%edx, %edi
	movw	%dx, 8(%rsp)
	shrw	$8, %di
	movb	%dl, 8(%rsp)
	movw	%di, 144(%rsp)
	testq	%r12, %r12
	jne	.L5365
	cmpb	$0, 32(%rsp)
	je	.L5390
	movb	$-1, 8(%rsp)
	movl	$3, %r8d
	movl	$-1, %edi
	movl	$-1, %r13d
	movb	$-1, 64(%rsp)
	movl	$-1, %r15d
	movb	$-1, 96(%rsp)
	movb	$-1, 88(%rsp)
	movb	$-1, 80(%rsp)
.L5271:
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
	je	.L5280
	movq	(%rsp), %rdi
	movq	192(%rsp), %rcx
	movq	%r10, %r8
	leaq	(%r10,%rdx), %r15
	salq	$4, %r8
	salq	$4, %r15
	addq	%rdi, %r8
	leaq	(%rcx,%r9), %r13
	addq	%rdi, %r15
.L5279:
	movq	%rsi, 8(%rsp)
	movl	(%r8), %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L5277:
	leal	0(,%rdi,8), %ecx
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%r9,%rdi)
	addq	$1, %rdi
	cmpq	%rdi, %rax
	jne	.L5277
	movq	8(%rsp), %rsi
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.L5278:
	movq	8(%r8), %rcx
	movzbl	(%rcx,%rdx), %ecx
	movb	%cl, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%r14d, %edx
	jb	.L5278
	addq	$16, %r8
	subq	%rsi, %r13
	addq	%rdi, %r9
	cmpq	%r8, %r15
	jne	.L5279
.L5280:
	movq	56(%rsp), %rdi
	subq	%rdi, 104(%rsp)
	addq	$1, %r12
	movq	%rbx, %r9
	addl	$512, %ebp
	addq	$512, %r11
	addq	%rdi, %r10
	movq	128(%rsp), %rdi
	cmpq	%rdi, %r12
	je	.L5368
	addq	$512, %rbx
	jmp	.L5275
.L5365:
	leal	-1024(%rbp), %edi
	movl	%edi, %ecx
	movl	%edi, %r13d
	movzbl	%ch, %ecx
	movl	%ecx, 8(%rsp)
	movl	%edi, %ecx
	shrl	$24, %edi
	shrl	$16, %ecx
	movb	%cl, 64(%rsp)
.L5273:
	movq	72(%rsp), %rcx
	cmpq	%rcx, %r12
	je	.L5300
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
	jmp	.L5271
.L5390:
	testq	%r12, %r12
	jne	.L5365
	movb	$-1, 64(%rsp)
	movl	$-1, %edi
	movl	$-1, %r13d
	movb	$-1, 8(%rsp)
	jmp	.L5273
.L5392:
	movq	136(%rsp), %r13
.L5268:
	movq	40(%rsp), %rax
	movl	%edi, 0(%r13,%rax)
	jmp	.L5232
.L5368:
	movq	200(%rsp), %rsi
	movq	216(%rsp), %rdi
	movq	208(%rsp), %r13
	addq	%rdi, %rsi
	cmpq	$1, 128(%rsp)
	je	.L5268
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	movq	24(%rsp), %r15
	pxor	%xmm0, %xmm0
	movq	184(%rsp), %r9
	movq	%r13, 136(%rsp)
	movd	.LC8(%rip), %xmm1
	movq	%rdi, 120(%rsp)
	movq	%rsi, %rdi
	divq	%r9
	leaq	-1(%r9), %r12
	movq	%r12, %r13
	movq	56(%rsp), %r12
	movq	%rax, 144(%rsp)
.L5293:
	movq	128(%rsp), %r10
	xorl	%edx, %edx
	leaq	(%r10,%r13), %rcx
	movq	%rcx, %rax
	divq	%r9
	movq	%rax, 24(%rsp)
	movq	%rax, 128(%rsp)
	cmpq	%r9, %rcx
	jb	.L5289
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
.L5288:
	cmpq	%r10, %r9
	movq	%r10, %rsi
	movq	%rbx, %rdi
	movq	%rbp, %rdx
	cmovbe	%r9, %rsi
	subq	%rbp, %rdi
	andl	$16, %edi
	je	.L5284
	leaq	16(%rbp), %rdx
	movups	%xmm0, 0(%rbp)
	cmpq	%rdx, %rbx
	je	.L5371
	.p2align 4
	.p2align 4
	.p2align 3
.L5284:
	movups	%xmm0, (%rdx)
	addq	$32, %rdx
	movups	%xmm0, -16(%rdx)
	cmpq	%rdx, %rbx
	jne	.L5284
.L5371:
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
	jnb	.L5286
	movl	%eax, %edx
.L5286:
	movl	%edx, 8(%rbp)
	testq	%rsi, %rsi
	je	.L5292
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
.L5291:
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
.L5290:
	movq	8(%r8), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 12(%r9,%rax)
	addq	$1, %rax
	cmpl	%r14d, %eax
	jb	.L5290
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
	jne	.L5291
	movq	56(%rsp), %rcx
	movq	64(%rsp), %rbx
	movl	72(%rsp), %eax
	movq	80(%rsp), %r11
	movq	88(%rsp), %r10
	movq	96(%rsp), %r9
	movq	104(%rsp), %r8
.L5292:
	movq	24(%rsp), %rsi
	movq	112(%rsp), %rdi
	subq	%r9, %r10
	movq	%r8, %rbp
	addq	%rdi, 32(%rsp)
	addq	%r9, %r11
	addl	$512, %eax
	addq	$512, %rbx
	cmpq	%rsi, %rcx
	jnb	.L5377
	addq	$512, %r8
	jmp	.L5288
.L5377:
	movq	152(%rsp), %r13
	movq	160(%rsp), %rsi
	movq	168(%rsp), %rdi
.L5289:
	movq	24(%rsp), %rax
	salq	$9, %rax
	addq	%rax, %rsi
	cmpq	%r12, 144(%rsp)
	jnb	.L5391
	movq	%r15, %r12
.L5282:
	cmpq	$1, 24(%rsp)
	movq	%rdi, 120(%rsp)
	jbe	.L5392
	movq	%rsi, %rdi
	jmp	.L5293
.L5391:
	imulq	%r9, %r12
	jmp	.L5282
.L5388:
	movq	%rcx, 24(%rsp)
.L5258:
	cmpq	$0, 24(%rsp)
	jne	.L5294
.L5267:
	movq	$0, 72(%rsp)
	movl	$512, %esi
	movq	$1, 128(%rsp)
	movq	$0, 24(%rsp)
	jmp	.L5262
.L5300:
	movb	$-1, 96(%rsp)
	movl	$2, %r8d
	movl	$-1, %r15d
	movb	$-1, 88(%rsp)
	movb	$-1, 80(%rsp)
	jmp	.L5271
.L5387:
	xorl	%edx, %edx
	movl	$488, %eax
	divq	64(%rsp)
	cmpl	$0, 36(%rbp)
	movq	%rax, 56(%rsp)
	je	.L5258
	cmpq	$0, 24(%rsp)
	je	.L5267
	jmp	.L5261
	.size	hrcdx_build_tree, .-hrcdx_build_tree
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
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
	je	.L5415
	movq	34240(%rax), %rsi
	movl	%r12d, %ecx
	xorl	%eax, %eax
	jmp	.L5397
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5395:
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.L5394
.L5397:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rbx, %rdx
	jne	.L5395
	imulq	$160912, %r13, %r13
	movq	%rax, hrdbf_wa_tab+119224(%r13)
.L5393:
	addq	$280, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L5415:
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.L5394:
	movq	%r15, %rax
	imulq	$160912, %r13, %rdx
	salq	$4, %rax
	subq	%r15, %rax
	salq	$7, %rax
	movq	%rcx, hrdbf_wa_tab+119224(%rdx)
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	movl	34268(%rax), %ecx
	testl	%ecx, %ecx
	je	.L5432
.L5398:
	testq	%rbx, %rbx
	je	.L5393
	imulq	$160912, %r13, %rax
	movl	hrdbf_wa_tab+16(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %rsi
	cmpq	%rbx, %rdx
	jb	.L5393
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
	je	.L5399
	call	cxencode
.L5402:
	xorl	%r9d, %r9d
	testl	%r12d, %r12d
	je	.L5401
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
.L5414:
	movl	%r12d, %r8d
	subl	%r9d, %r8d
	shrl	%r8d
	leal	(%r8,%r9), %eax
	leaq	(%r15,%rax,8), %r10
	movq	%rax, %r8
	movl	4(%r10), %edx
	testq	%rdi, %rdi
	je	.L5403
	xorl	%eax, %eax
	leaq	0(%r13,%rdx), %rsi
	jmp	.L5411
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5404:
	addq	$1, %rax
	cmpq	%rax, %rdi
	je	.L5403
.L5411:
	movzbl	(%rsi,%rax), %ecx
	movzbl	0(%rbp,%rax), %edx
	cmpb	%dl, %cl
	je	.L5404
	movl	34428(%r11), %eax
	jnb	.L5429
	testl	%eax, %eax
	jne	.L5419
	.p2align 4
	.p2align 3
.L5408:
	leal	1(%r8), %r9d
.L5407:
	cmpl	%r12d, %r9d
	jb	.L5414
	movq	8(%rsp), %r13
.L5401:
	imulq	$160912, %r13, %rax
	movq	%r9, hrdbf_wa_tab+119224(%rax)
	movl	$1, hrdbf_wa_tab+119240(%rax)
	jmp	.L5393
	.p2align 4,,10
	.p2align 3
.L5432:
	movl	34260(%rax), %edx
	testl	%edx, %edx
	jne	.L5398
	movl	34264(%rax), %eax
	testl	%eax, %eax
	je	.L5393
	jmp	.L5398
	.p2align 4,,10
	.p2align 3
.L5403:
	movl	(%r10), %eax
	testl	%r14d, %r14d
	je	.L5412
	movl	34428(%r11), %edx
	cmpq	%rbx, %rax
	jb	.L5413
	testl	%edx, %edx
	jne	.L5408
	.p2align 4
	.p2align 3
.L5419:
	movl	%r8d, %r12d
	jmp	.L5407
	.p2align 4,,10
	.p2align 3
.L5429:
	testl	%eax, %eax
	jne	.L5408
	movl	%r8d, %r12d
	jmp	.L5407
	.p2align 4,,10
	.p2align 3
.L5412:
	cmpq	%rbx, %rax
	jnb	.L5419
	jmp	.L5408
	.p2align 4,,10
	.p2align 3
.L5413:
	testl	%edx, %edx
	jne	.L5419
	jmp	.L5408
.L5399:
	call	nxrecord_key
	testl	%eax, %eax
	jne	.L5402
	jmp	.L5393
	.size	hrdbf_app_cursor_replant, .-hrdbf_app_cursor_replant
	.p2align 4
	.globl	hrntx_key_uses
	.type	hrntx_key_uses, @function
hrntx_key_uses:
	cmpl	$8, 128(%rdi)
	jne	.L5434
	movl	148(%rdi), %eax
	testl	%eax, %eax
	je	.L5440
	leaq	(%rax,%rax,2), %rax
	leaq	(%rdi,%rax,2), %rdx
	jmp	.L5437
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5442:
	addq	$6, %rdi
	cmpq	%rdx, %rdi
	je	.L5441
.L5437:
	movzwl	152(%rdi), %eax
	cmpl	%eax, %esi
	jne	.L5442
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L5434:
	movzwl	30(%rdi), %eax
	cmpl	%esi, %eax
	sete	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L5441:
	xorl	%eax, %eax
	ret
.L5440:
	ret
	.size	hrntx_key_uses, .-hrntx_key_uses
	.p2align 4
	.globl	hrntx_close
	.type	hrntx_close, @function
hrntx_close:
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
	ja	.L5548
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rsi, %r12
	pushq	%rbp
	pushq	%rbx
	subq	$344, %rsp
	testq	%rsi, %rsi
	je	.L5448
	movq	%rdx, %r13
	testl	$1023, %edx
	jne	.L5448
	movq	%rcx, %rbp
	testq	%rcx, %rcx
	je	.L5448
	cmpb	$0, 40(%rcx)
	je	.L5448
	movzwl	(%rsi), %eax
	subl	$6, %eax
	cmpw	$1, %ax
	ja	.L5450
	movzwl	278(%rsi), %eax
	cmpw	$1, %ax
	ja	.L5450
	cmpw	$1, 280(%rsi)
	ja	.L5450
	movl	%eax, 36(%rdi)
	cmpw	$7, (%rsi)
	movq	%rdi, %rbx
	leaq	282(%rsi), %rax
	leaq	538(%rsi), %rdx
	jne	.L5457
	xorl	%r14d, %r14d
	jmp	.L5451
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5453:
	addq	$1, %r14
	cmpq	$256, %r14
	je	.L5450
.L5451:
	cmpb	$0, 282(%r12,%r14)
	jne	.L5453
	movq	%r8, 16(%rsp)
	movq	%r9, 8(%rsp)
	testq	%r14, %r14
	je	.L5450
	leaq	282(%r12), %rdx
	movq	%r14, %rcx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L5450
	cmpq	$255, %r14
	movq	8(%rsp), %r9
	movq	16(%rsp), %r8
	leaq	283(%r14), %rax
	jne	.L5454
	jmp	.L5456
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5551:
	addq	$1, %rax
	cmpq	$538, %rax
	je	.L5456
.L5454:
	cmpb	$0, (%r12,%rax)
	je	.L5551
	.p2align 4
	.p2align 3
.L5450:
	movl	$2, %eax
	jmp	.L5444
	.p2align 4,,10
	.p2align 3
.L5448:
	movl	$1, %eax
.L5444:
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
.L5548:
	movl	$1, %eax
	ret
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L5552:
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.L5456
.L5457:
	cmpb	$0, (%rax)
	je	.L5552
	jmp	.L5450
	.p2align 4,,10
	.p2align 3
.L5456:
	leaq	550(%r12), %rax
	leaq	1024(%r12), %rdx
	jmp	.L5455
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L5554:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5553
.L5455:
	cmpb	$0, (%rax)
	je	.L5554
	jmp	.L5450
.L5553:
	movzwl	14(%r12), %r14d
	leal	-1(%r14), %eax
	cmpw	$254, %ax
	ja	.L5448
	movzwl	%r14w, %r10d
	movzwl	12(%r12), %edx
	leal	8(%r10), %eax
	cmpl	%eax, %edx
	jne	.L5448
	movzwl	18(%r12), %r15d
	leal	-1(%r15), %eax
	cmpw	$509, %ax
	ja	.L5448
	movl	%r15d, %eax
	shrw	%ax
	cmpw	%ax, 20(%r12)
	jne	.L5448
	leal	1(%r15), %eax
	cltq
	imulq	%rdx, %rax
	leal	4(%r15,%r15), %edx
	movslq	%edx, %rdx
	addq	%rdx, %rax
	cmpq	$1024, %rax
	ja	.L5448
	xorl	%ecx, %ecx
	jmp	.L5458
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5459:
	addq	$1, %rcx
	cmpq	$256, %rcx
	je	.L5450
.L5458:
	cmpb	$0, 22(%r12,%rcx)
	jne	.L5459
	movq	%r8, 24(%rsp)
	movq	%r9, 16(%rsp)
	movl	%r10d, 8(%rsp)
	testq	%rcx, %rcx
	je	.L5450
	leaq	22(%r12), %rdx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call	nxshape
	testl	%eax, %eax
	je	.L5450
	cmpw	28(%rbx), %r14w
	jne	.L5450
	xorl	%eax, %eax
	cmpl	$7, 128(%rbx)
	movzwl	30(%rbx), %ecx
	movzwl	16(%r12), %edx
	movl	8(%rsp), %r10d
	movq	16(%rsp), %r9
	movq	24(%rsp), %r8
	jne	.L5460
	movzwl	%cx, %eax
	salq	$4, %rax
	movzbl	77(%rax,%rbp), %eax
.L5460:
	cmpl	%eax, %edx
	jne	.L5450
	movl	16(%rbp), %eax
	cmpq	%rax, %r9
	jb	.L5492
	testq	%r8, %r8
	jne	.L5499
	testl	%eax, %eax
	jne	.L5492
.L5499:
	movq	%r13, %rdx
	addq	$7, %rax
	shrq	$10, %rdx
	shrq	$3, %rax
	addq	$7, %rdx
	shrq	$3, %rdx
	cmpq	$0, 400(%rsp)
	je	.L5492
	addq	%rdx, %rax
	cmpq	%rax, 408(%rsp)
	jb	.L5492
	xorl	%esi, %esi
.L5462:
	movq	400(%rsp), %rdi
	movb	$0, (%rdi,%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jne	.L5462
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
	call	nxvisit
	movl	68(%rsp), %r15d
	cmpl	$0, 76(%rsp)
	movq	8(%rsp), %r8
	movl	%r15d, 24(%rbx)
	js	.L5555
	setne	%r12b
.L5464:
	movzbl	%r12b, %edx
	movl	%edx, 204(%rbx)
	testl	%eax, %eax
	je	.L5556
.L5472:
	movq	%rbx, %rdi
	movl	%eax, 8(%rsp)
	call	hrntx_close
	movl	8(%rsp), %eax
	jmp	.L5444
.L5492:
	movl	$3, %eax
	jmp	.L5444
.L5555:
	cmpw	$0, 280(%r12)
	setne	%r12b
	jmp	.L5464
.L5556:
	cmpl	$0, 44(%rbx)
	jne	.L5466
	cmpl	$0, 36(%rbx)
	jne	.L5466
	xorl	%eax, %eax
	cmpl	%r15d, 16(%rbp)
	setne	%al
	sall	$2, %eax
.L5466:
	movb	%r12b, 8(%rsp)
	movl	$1, %r13d
	movq	%rbp, %r12
	movq	%r8, %rbp
.L5484:
	testl	%eax, %eax
	jne	.L5467
.L5470:
	cmpl	$0, 44(%rbx)
	jne	.L5485
	movl	36(%rbx), %eax
	testl	%eax, %eax
	je	.L5444
.L5485:
	movl	16(%r12), %eax
	cmpq	%r13, %rax
	jb	.L5557
	movl	%r13d, %edx
	movq	%r12, %rsi
	movq	%rbx, %rdi
	call	hrntx_filter_match
	cmpl	$-1, %eax
	je	.L5467
	testl	%eax, %eax
	je	.L5468
	movq	56(%rsp), %rdx
	leaq	-1(%r13), %rax
	leal	-1(%r13), %ecx
	shrq	$3, %rax
	andl	$7, %ecx
	movzbl	(%rdx,%rax), %r9d
	shrl	%cl, %r9d
	andl	$1, %r9d
	jne	.L5468
	cmpl	$0, 36(%rbx)
	movl	%r13d, %edx
	jne	.L5558
.L5467:
	movl	$4, %eax
	jmp	.L5472
.L5468:
	addq	$1, %r13
	jmp	.L5470
.L5558:
	leaq	80(%rsp), %r14
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movl	%r9d, 16(%rsp)
	movq	%r14, %rcx
	call	nxrecord_key
	movl	16(%rsp), %r9d
	testl	%eax, %eax
	movl	%eax, %edi
	je	.L5467
	movl	%r15d, %esi
	xorl	%eax, %eax
.L5540:
	cmpl	%esi, %eax
	jnb	.L5559
	movl	%esi, %edx
	movzwl	28(%rbx), %r11d
	movq	(%rbx), %r8
	subl	%eax, %edx
	shrl	%edx
	addl	%eax, %edx
	movl	%edx, %ecx
	movl	4(%rbp,%rcx,8), %r10d
	testq	%r11, %r11
	je	.L5495
	xorl	%ecx, %ecx
	addq	%r8, %r10
	jmp	.L5475
.L5474:
	addq	$1, %rcx
	cmpq	%r11, %rcx
	jnb	.L5495
.L5475:
	movzbl	(%r14,%rcx), %r8d
	cmpb	%r8b, (%r10,%rcx)
	je	.L5474
	movl	$-1, %ecx
	cmovnb	%edi, %ecx
.L5473:
	cmpb	$0, 8(%rsp)
	je	.L5476
	subl	$1, %ecx
	je	.L5477
.L5497:
	movl	%edx, %esi
	jmp	.L5540
.L5476:
	addl	$1, %ecx
	jne	.L5497
.L5477:
	leal	1(%rdx), %eax
	jmp	.L5540
.L5495:
	xorl	%ecx, %ecx
	jmp	.L5473
.L5559:
	cmpl	%eax, %r15d
	je	.L5467
	movl	4(%rbp,%rax,8), %edx
	movzwl	28(%rbx), %ecx
	xorl	%eax, %eax
	addq	(%rbx), %rdx
	jmp	.L5481
.L5483:
	movzbl	(%r14,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.L5498
	addq	$1, %rax
.L5481:
	cmpq	%rcx, %rax
	jb	.L5483
	jmp	.L5482
.L5557:
	xorl	%eax, %eax
	jmp	.L5444
.L5498:
	movl	$4, %r9d
.L5482:
	addq	$1, %r13
	movl	%r9d, %eax
	jmp	.L5484
	.size	hrntx_open, .-hrntx_open
	.p2align 4
	.globl	hrntx_seek
	.type	hrntx_seek, @function
hrntx_seek:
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
	jle	.L5657
	testl	%r11d, %r11d
	je	.L5564
	movq	(%rdi), %r13
	movq	16(%rdi), %r12
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.L5569:
	movl	%r11d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L5599
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.L5568
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5566:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5599
.L5568:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.L5566
	jb	.L5599
	leal	1(%rdi), %r8d
.L5565:
	cmpl	%r11d, %r8d
	jb	.L5569
	movl	24(%r10), %ecx
	cmpl	%ecx, %r8d
	jnb	.L5589
	movl	%r8d, %eax
	leaq	(%r12,%rax,8), %rax
.L5572:
	movl	4(%rax), %edi
	testq	%rdx, %rdx
	je	.L5574
	xorl	%eax, %eax
	addq	%r13, %rdi
	jmp	.L5575
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5658:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5574
.L5575:
	movzbl	(%rsi,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.L5658
.L5589:
	testl	%ebx, %ebx
	je	.L5560
	testl	%ebp, %ebp
	jne	.L5659
	movl	%r8d, %ecx
.L5560:
	popq	%rbx
	movl	%ecx, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L5599:
	movl	%edi, %r11d
	jmp	.L5565
.L5657:
	testl	%r11d, %r11d
	je	.L5660
	movq	(%rdi), %r13
	movq	16(%rdi), %r12
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.L5586:
	movl	%r11d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L5603
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.L5585
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5583:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5603
.L5585:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.L5583
	jnb	.L5603
	leal	1(%rdi), %r8d
.L5582:
	cmpl	%r11d, %r8d
	jb	.L5586
	movl	24(%r10), %ecx
	cmpl	%ecx, %r8d
	jnb	.L5589
	movl	%r8d, %eax
	leaq	(%r12,%rax,8), %rax
.L5588:
	movl	4(%rax), %edi
	testq	%rdx, %rdx
	je	.L5590
	xorl	%eax, %eax
	addq	%r13, %rdi
	jmp	.L5591
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5661:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5590
.L5591:
	movzbl	(%rsi,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.L5661
	jmp	.L5589
	.p2align 4,,10
	.p2align 3
.L5603:
	movl	%edi, %r11d
	jmp	.L5582
.L5659:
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
.L5574:
	movl	$1, (%r9)
	movl	%r8d, %ecx
	testl	%ebp, %ebp
	je	.L5560
	movl	24(%r10), %r9d
	.p2align 4
	.p2align 3
.L5651:
	cmpl	%r9d, %r8d
	jnb	.L5592
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L5577
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.L5580
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5578:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5577
.L5580:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L5578
	jnb	.L5577
	movl	%edi, %r9d
	jmp	.L5651
	.p2align 4,,10
	.p2align 3
.L5577:
	leal	1(%rdi), %r8d
	jmp	.L5651
.L5592:
	leal	-1(%r8), %ecx
	popq	%rbx
	popq	%rbp
	movl	%ecx, %eax
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L5590:
	movl	$1, (%r9)
	movl	%r8d, %ecx
	testl	%ebp, %ebp
	je	.L5560
	movl	24(%r10), %r9d
.L5652:
	cmpl	%r9d, %r8d
	jnb	.L5592
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L5593
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.L5596
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5594:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5593
.L5596:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L5594
	jb	.L5593
	movl	%edi, %r9d
	jmp	.L5652
.L5593:
	leal	1(%rdi), %r8d
	jmp	.L5652
.L5564:
	movl	24(%rdi), %ecx
	testl	%ecx, %ecx
	je	.L5560
	movq	16(%rdi), %r12
	movq	(%rdi), %r13
	xorl	%r8d, %r8d
	movq	%r12, %rax
	jmp	.L5572
.L5660:
	movl	24(%rdi), %ecx
	testl	%ecx, %ecx
	je	.L5560
	movq	16(%rdi), %r12
	movq	(%rdi), %r13
	xorl	%r8d, %r8d
	movq	%r12, %rax
	jmp	.L5588
	.size	hrntx_seek, .-hrntx_seek
	.p2align 4
	.globl	hrntx_build
	.type	hrntx_build, @function
hrntx_build:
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
	je	.L5665
	movq	%rsi, %r13
	testq	%rsi, %rsi
	je	.L5665
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.L5665
	testw	%r15w, %r15w
	je	.L5665
	movq	%r8, %r14
	testq	%r8, %r8
	je	.L5665
	movl	%eax, %r11d
	movq	%r11, %rax
	salq	$4, %rax
	cmpq	%rax, %r9
	jb	.L5665
	movl	128(%rdx), %eax
	movq	%rdi, %r12
	movq	%rdx, %rbp
	movl	%eax, 36(%rsp)
	cmpl	$8, %eax
	je	.L5703
	movzwl	%r10w, %eax
	salq	$4, %rax
	movzbl	75(%rax,%rcx), %eax
	cmpb	$64, %al
	je	.L5704
	cmpb	$84, %al
	je	.L5704
	cmpb	$78, %al
	jne	.L5705
	movl	$1, 60(%rsp)
	movl	$0, 56(%rsp)
	jmp	.L5667
	.p2align 4,,10
	.p2align 3
.L5703:
	movl	$0, 60(%rsp)
	movl	$0, 56(%rsp)
.L5667:
	testq	%r11, %r11
	je	.L5668
	cmpq	$0, 192(%rsp)
	je	.L5665
.L5668:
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
	ja	.L5665
	movq	$1, 120(%rsp)
	cmpl	$1, %esi
	ja	.L5762
	.p2align 4
	.p2align 3
.L5665:
	xorl	%ebx, %ebx
.L5662:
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
.L5704:
	movl	$0, 60(%rsp)
	movl	$1, 56(%rsp)
	jmp	.L5667
	.p2align 4,,10
	.p2align 3
.L5762:
	xorl	%r8d, %r8d
	movl	%esi, %ecx
	xorl	%edi, %edi
	xorl	%esi, %esi
	leaq	120(%rsp), %r9
	movq	%r11, %rdx
	movq	%r11, 16(%rsp)
	call	nxlayout
	testl	%eax, %eax
	je	.L5665
	movq	120(%rsp), %rax
	salq	$10, %rax
	je	.L5665
	movq	16(%rsp), %r11
	testq	%r11, %r11
	je	.L5672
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
	jmp	.L5680
	.p2align 4,,10
	.p2align 3
.L5676:
	movl	60(%rsp), %esi
	leaq	17(%r13), %rcx
	testl	%esi, %esi
	jne	.L5763
.L5675:
	movq	%rax, 8(%r10)
	addq	$1, %r14
.L5673:
	movq	16(%rsp), %rax
	addq	$1, %rbp
	movq	%rcx, %r13
	addq	%rax, %r12
	cmpq	%rbp, 24(%rsp)
	je	.L5764
.L5680:
	leal	1(%rbp), %r15d
	movq	8(%rsp), %rdi
	movq	%rbx, %rsi
	movl	%r15d, %edx
	call	hrntx_filter_match
	cmpl	$-1, %eax
	je	.L5665
	leaq	17(%r13), %rcx
	testl	%eax, %eax
	je	.L5673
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
	je	.L5765
	imulq	%rbp, %rax
	addq	%rdi, %rcx
	movl	56(%rsp), %edi
	addq	%rcx, %rax
	addq	%rsi, %rax
	testl	%edi, %edi
	je	.L5676
	movl	(%rax), %edi
	movl	4(%rax), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.L5766
	movq	%r13, %rdx
	movq	%r10, 72(%rsp)
	call	hrntx_ts_key.part.0
	movq	72(%rsp), %r10
	leaq	17(%r13), %rcx
.L5679:
	movq	%r13, %rax
	jmp	.L5675
	.p2align 4,,10
	.p2align 3
.L5705:
	movl	$0, 60(%rsp)
	movl	$0, 56(%rsp)
	jmp	.L5668
	.p2align 4,,10
	.p2align 3
.L5765:
	movq	8(%rsp), %rdi
	movq	%r12, %rcx
	movl	%r15d, %edx
	movq	%rbx, %rsi
	movq	%r10, 80(%rsp)
	movq	%r12, 72(%rsp)
	call	hrntx_key_encode
	movq	72(%rsp), %rax
	movq	80(%rsp), %r10
	leaq	17(%r13), %rcx
	jmp	.L5675
	.p2align 4,,10
	.p2align 3
.L5763:
	movq	88(%rsp), %rdi
	movq	%r12, %rdx
	movq	%rax, %rsi
	movq	%rcx, 80(%rsp)
	movq	%r10, 72(%rsp)
	call	nxnum_record
	testl	%eax, %eax
	je	.L5665
	movq	80(%rsp), %rcx
	movq	72(%rsp), %r10
	movq	%r12, %rax
	jmp	.L5675
	.p2align 4,,10
	.p2align 3
.L5766:
	movb	$48, 0(%r13)
	leaq	17(%r13), %rcx
	leaq	1(%r13), %rax
	.p2align 4
	.p2align 4
	.p2align 3
.L5678:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rax, %rcx
	jne	.L5678
	jmp	.L5679
	.p2align 4,,10
	.p2align 3
.L5764:
	movq	%r14, %rdx
	movq	96(%rsp), %r12
	movq	104(%rsp), %r13
	movq	%rdx, %rbx
	movq	8(%rsp), %rbp
	movq	40(%rsp), %r14
	shrq	%rbx
	je	.L5681
	movl	204(%rbp), %r8d
	movq	%rbx, %rbp
	movl	64(%rsp), %ebx
	movq	%rdx, %r15
	.p2align 4
	.p2align 3
.L5682:
	subq	$1, %rbp
	movl	%ebx, %ecx
	movq	%r15, %rdx
	movq	%r14, %rdi
	movq	%rbp, %rsi
	call	nxsort_sift
	testq	%rbp, %rbp
	jne	.L5682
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
.L5687:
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
	call	nxsort_sift
	cmpq	$1, %rbp
	jne	.L5687
	movq	%r14, %rbp
	movq	8(%rsp), %rdx
	movq	%r12, %r14
	movq	24(%rsp), %r12
	movl	36(%rbp), %eax
	testl	%eax, %eax
	je	.L5691
.L5690:
	salq	$4, %rdx
	movq	16(%rsp), %r10
	movq	%r14, %rcx
	movq	%rdx, %r9
	xorl	%edx, %edx
	addq	%r14, %r9
	jmp	.L5695
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L5692:
	leaq	(%r14,%rsi), %rax
	movl	(%rcx), %esi
	addq	$1, %rdx
	movl	%esi, (%rax)
	movq	8(%rcx), %rsi
	movq	%rsi, 8(%rax)
.L5694:
	addq	$16, %rcx
	cmpq	%r9, %rcx
	je	.L5691
.L5695:
	movq	%rdx, %rsi
	salq	$4, %rsi
	testq	%rdx, %rdx
	je	.L5692
	movq	8(%rcx), %r8
	movq	-8(%r14,%rsi), %rdi
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L5693:
	movzbl	(%r8,%rax), %ebx
	cmpb	%bl, (%rdi,%rax)
	jne	.L5692
	addq	$1, %rax
	cmpq	%r10, %rax
	jb	.L5693
	jmp	.L5694
	.p2align 4,,10
	.p2align 3
.L5691:
	movq	$1, 120(%rsp)
	movq	%rdx, %rax
	shrq	$32, %rax
	jne	.L5665
.L5689:
	movl	68(%rsp), %ecx
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	leaq	120(%rsp), %r9
	movq	%rdx, 8(%rsp)
	call	nxlayout
	testl	%eax, %eax
	je	.L5665
	movq	120(%rsp), %rbx
	salq	$10, %rbx
	je	.L5665
	movq	8(%rsp), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L5698:
	movzbl	0(%r13,%rax), %ecx
	movb	%cl, (%r12,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L5698
	movl	$0, 8(%r12)
	cmpq	$1024, %rbx
	je	.L5702
	movq	%r12, %rax
	leaq	-1024(%r12,%rbx), %rcx
	pxor	%xmm0, %xmm0
.L5701:
	movups	%xmm0, 1024(%rax)
	addq	$32, %rax
	movups	%xmm0, 1008(%rax)
	cmpq	%rcx, %rax
	jne	.L5701
.L5702:
	movl	64(%rsp), %r8d
	movl	68(%rsp), %ecx
	movq	%r14, %rsi
	movq	%r12, %rdi
	leaq	112(%rsp), %r9
	call	nxlayout
	testl	%eax, %eax
	je	.L5665
	movq	112(%rsp), %rdx
	salq	$10, %rdx
	cmpq	%rbx, %rdx
	jne	.L5665
	movl	%eax, %edx
	movq	%r12, %rsi
	movb	$0, 4(%r12)
	shrl	$16, %edx
	movb	%ah, 5(%rsi)
	shrl	$24, %eax
	movb	%dl, 6(%r12)
	movb	%al, 7(%r12)
	jmp	.L5662
.L5681:
	movl	36(%rbp), %ecx
	testl	%ecx, %ecx
	je	.L5685
	testq	%rdx, %rdx
	jne	.L5690
.L5684:
	movq	$1, 120(%rsp)
	xorl	%edx, %edx
	jmp	.L5689
.L5672:
	xorl	%edx, %edx
	cmpl	$0, 36(%rbp)
	jne	.L5684
.L5685:
	movq	$1, 120(%rsp)
	jmp	.L5689
	.size	hrntx_build, .-hrntx_build
	.p2align 4
	.type	hrntx_file_create, @function
hrntx_file_create:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$312, %rsp
	cmpb	$0, 40(%rdx)
	movq	%rsi, (%rsp)
	je	.L5768
	movzwl	30(%rcx), %eax
	movq	%rdx, %rbx
	movq	%rcx, %rbp
	cmpw	36(%rdx), %ax
	jnb	.L5768
	leaq	-1(%r9), %rdx
	movq	%r9, %r12
	cmpq	$254, %rdx
	ja	.L5768
	cmpq	$200, 392(%rsp)
	jbe	.L5868
	.p2align 4
	.p2align 3
.L5768:
	movl	$1, %r8d
.L5767:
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
.L5868:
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
	jbe	.L5770
	movq	%rdi, %r14
	movq	%r8, %r13
	leaq	96(%rsp), %r9
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	movzwl	%ax, %ecx
	movq	%r9, 40(%rsp)
	call	nxlayout
	testl	%eax, %eax
	je	.L5770
	movq	96(%rsp), %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	je	.L5770
	movl	16(%rbx), %eax
	cmpl	$8, 128(%rbp)
	movq	%rax, 8(%rsp)
	je	.L5862
	movzbl	%r15b, %eax
	cmpb	$64, %r15b
	je	.L5816
	cmpl	$84, %eax
	je	.L5816
	movq	$0, 24(%rsp)
	cmpl	$78, %eax
	je	.L5862
.L5775:
	movq	16(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
	movl	$9, %eax
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L5778
	testq	%r15, %r15
	je	.L5778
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 48(%rsp)
	movq	%rax, %rdi
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L5779
	testq	%rdi, %rdi
	je	.L5779
	movq	16(%rsp), %rax
	pxor	%xmm0, %xmm0
	leaq	(%rax,%r15), %rdx
	movq	%r15, %rax
.L5781:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.L5781
	movl	376(%rsp), %edi
	shrl	%edi
	andl	$1, %edi
	cmpq	$0, 392(%rsp)
	je	.L5782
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
.L5783:
	movzbl	-282(%rcx,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rsi, %rax
	jne	.L5783
.L5784:
	movzwl	36(%rsp), %eax
	movw	%ax, 12(%r15)
	movzbl	34(%rsp), %eax
	movb	%al, 14(%r15)
	xorl	%eax, %eax
	cmpl	$7, 128(%rbp)
	jne	.L5785
	movzwl	30(%rbp), %eax
	salq	$4, %rax
	movzbl	77(%rax,%rbx), %eax
.L5785:
	movzwl	38(%rsp), %ecx
	movb	%al, 16(%r15)
	movl	%ecx, %eax
	movl	%ecx, %edx
	shrw	$9, %ax
	shrw	%dx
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
.L5786:
	movzbl	0(%r13,%rax), %edx
	addq	$1, %rax
	movb	%dl, 21(%rax,%r15)
	cmpq	%r12, %rax
	jb	.L5786
	movl	368(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L5787
	movb	$1, 280(%r15)
.L5787:
	movzwl	38(%rsp), %ecx
	movzwl	36(%rsp), %esi
	leaq	1026(%r15), %rax
	leaq	4(%rcx,%rcx), %rdx
	leaq	1028(%r15,%rcx,2), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L5788:
	movb	%dl, (%rax)
	addq	$2, %rax
	movb	%dh, -1(%rax)
	addq	%rsi, %rdx
	cmpq	%rcx, %rax
	jne	.L5788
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
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L5791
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
	call	hrntx_build
	popq	%rdi
	popq	%r8
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L5791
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
	call	hrntx_open
	popq	%rcx
	popq	%rsi
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L5869
	movl	400(%rsp), %edx
	testl	%edx, %edx
	je	.L5793
	movl	$2, %eax
	movl	$524481, %esi
	movq	(%rsp), %rdi
	movl	$438, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r9
.L5794:
	xorl	%r10d, %r10d
	movl	$18, %ebx
	movq	%r9, %rdi
	testq	%r9, %r9
	js	.L5870
	.p2align 4
	.p2align 3
.L5796:
	movq	%rbp, %rdx
	leaq	(%r15,%r10), %rsi
	movq	%rbx, %rax
	subq	%r10, %rdx
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L5798
	testq	%rax, %rax
	jle	.L5871
	addq	%rax, %r10
.L5798:
	cmpq	%rbp, %r10
	jb	.L5796
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L5867
	movq	1880(%r14), %rdi
	testq	%rdi, %rdi
	je	.L5803
	movq	1896(%r14), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L5803:
	movq	1888(%r14), %rdi
	testq	%rdi, %rdi
	je	.L5804
	movq	1904(%r14), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L5804:
	movq	16(%rsp), %rsi
	leaq	4095(%rbp), %rax
	andq	$-4096, %rax
	addq	$4095, %rsi
	andq	$-4096, %rsi
	cmpq	%rsi, %rax
	jnb	.L5805
	leaq	(%r15,%rax), %rdi
	subq	%rax, %rsi
	xorl	%edx, %edx
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L5805:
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
	je	.L5810
	.p2align 5
	.p2align 4
	.p2align 3
.L5809:
	movzbl	(%rax,%rsi), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L5809
.L5810:
	movq	240(%rsp), %xmm0
	movq	232(%rsp), %rax
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %edx
	movq	%rax, 136(%r14)
	movq	%xmm0, 144(%r14)
	testl	%edx, %edx
	je	.L5767
	movq	40(%rsp), %rax
	leaq	(%rdx,%rdx,2), %rdx
	addq	$152, %r14
	leaq	(%rax,%rdx,2), %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.L5811:
	movzwl	152(%rax), %edx
	addq	$6, %rax
	addq	$6, %r14
	movw	%dx, -6(%r14)
	movzwl	148(%rax), %edx
	movw	%dx, -4(%r14)
	movzbl	150(%rax), %edx
	movb	%dl, -2(%r14)
	cmpq	%rcx, %rax
	jne	.L5811
	jmp	.L5767
	.p2align 4,,10
	.p2align 3
.L5770:
	movl	$4, %r8d
	jmp	.L5767
	.p2align 4,,10
	.p2align 3
.L5779:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rdi
	movq	16(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L5778:
	movl	$8, %r8d
	jmp	.L5767
	.p2align 4,,10
	.p2align 3
.L5862:
	movzwl	34(%rsp), %eax
	movq	8(%rsp), %rdi
	imulq	%rdi, %rax
	movq	%rax, 24(%rsp)
	jmp	.L5775
	.p2align 4,,10
	.p2align 3
.L5816:
	movq	8(%rsp), %rdi
	movq	%rdi, %rax
	salq	$4, %rax
	addq	%rdi, %rax
	movq	%rax, 24(%rsp)
	jmp	.L5775
	.p2align 4,,10
	.p2align 3
.L5791:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r15, %rdi
	movq	%r8, %rax
.L5863:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	48(%rsp), %rdi
	movq	56(%rsp), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L5768
.L5782:
	movb	$6, (%r15)
	movb	$1, 2(%r15)
	movb	%dil, 278(%r15)
	jmp	.L5784
.L5793:
	movq	(%rsp), %rsi
	movl	$438, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524865, %edx
	.p2align 4
	.p2align 3
.L5795:
	movq	%rbx, %rax
#APP
# 10 "runtime/hrntx_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L5795
	movq	%rax, %r9
	jmp	.L5794
.L5869:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r12, %rdx
	movq	%r8, %rax
	jmp	.L5863
.L5871:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L5867:
	movl	400(%rsp), %eax
	testl	%eax, %eax
	je	.L5800
	movl	$87, %eax
	movq	(%rsp), %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L5800:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r15, %rdi
	movq	%r8, %rax
.L5864:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	48(%rsp), %rdi
	movq	56(%rsp), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r8d
	jmp	.L5767
.L5870:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r10, %rdx
	movq	%r8, %rax
	jmp	.L5864
	.size	hrntx_file_create, .-hrntx_file_create
	.p2align 4
	.globl	hrcdx_directory
	.type	hrcdx_directory, @function
hrcdx_directory:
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
	ja	.L5876
	movq	%rdi, %r10
	testq	%rdi, %rdi
	je	.L5876
	movq	%rsi, %rbx
	testl	$511, %esi
	jne	.L5876
	xorl	%ecx, %ecx
	cmpw	$0, 16(%rdi)
	movq	%rdx, %rbp
	jne	.L5877
	xorl	%ecx, %ecx
	cmpw	$0, 18(%rdi)
	sete	%cl
.L5877:
	movl	$1, %edx
	movl	$224, %esi
	movq	%r10, %rdi
	call	cxheader
	testl	%eax, %eax
	jne	.L5876
	cmpw	$10, 12(%r10)
	jne	.L5876
	cmpw	$1, 510(%r10)
	jne	.L5876
	cmpb	$0, 512(%r10)
	jne	.L5876
	movl	(%r10), %r13d
	cmpl	$1023, %r13d
	jbe	.L5876
	testl	$511, %r13d
	jne	.L5876
	movl	%r13d, %eax
	leaq	-512(%rbx), %r14
	cmpq	%rax, %r14
	jb	.L5876
	leaq	(%r10,%rax), %r15
	cmpw	$3, (%r15)
	jne	.L5876
	movzwl	2(%r10,%rax), %r12d
	leal	-1(%r12), %edx
	cmpl	$7, %edx
	ja	.L5876
	cmpl	$-1, 4(%r10,%rax)
	jne	.L5876
	cmpl	$-1, 8(%r10,%rax)
	jne	.L5876
	leaq	32(%rsp), %rdx
	movl	$10, %esi
	movq	%r15, %rdi
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L5876
	xorl	%r10d, %r10d
	movq	%rbx, 8(%rsp)
	movq	%r15, %rdi
	movl	%r12d, %r15d
	movq	%r10, %rbx
.L5884:
	leaq	20(%rsp), %rax
	movl	%ebx, %edx
	movl	$10, %ecx
	movl	%ebx, %r12d
	pushq	%rax
	leaq	32(%rsp), %r9
	leaq	72(%rsp), %r8
	leaq	40(%rsp), %rsi
	call	cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.L5876
	movl	20(%rsp), %eax
	cmpl	$1023, %eax
	jbe	.L5876
	testl	$511, %eax
	jne	.L5876
	movl	%eax, %edx
	cmpq	%rdx, %r14
	jb	.L5876
	movq	8(%rsp), %rcx
	subq	$1024, %rcx
	cmpq	%rdx, %rcx
	jb	.L5876
	cmpl	%r13d, %eax
	je	.L5876
	leal	512(%rax), %r8d
	cmpl	%r13d, %r8d
	je	.L5876
	cmpb	$32, 64(%rsp)
	je	.L5876
	testq	%rbx, %rbx
	jne	.L5893
.L5878:
	movabsq	$-8646911293074243583, %r10
	movq	%rbx, %rsi
	xorl	%ecx, %ecx
	salq	$4, %rsi
	leaq	0(%rbp,%rsi), %r11
	jmp	.L5881
.L5894:
	btq	%rdx, %r10
	setnc	%dl
	movzbl	%dl, %edx
	testq	%rdx, %rdx
	jne	.L5876
	movb	%r9b, (%r11,%rcx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	je	.L5882
.L5881:
	movzbl	64(%rsp,%rcx), %r9d
	leal	-32(%r9), %edx
	cmpb	$63, %dl
	jbe	.L5894
	.p2align 4
	.p2align 3
.L5876:
	xorl	%r12d, %r12d
.L5872:
	addq	$328, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L5883:
	movq	%rdx, %rcx
	salq	$4, %rcx
	movl	12(%rbp,%rcx), %ecx
	cmpl	%ecx, %eax
	je	.L5876
	leal	512(%rcx), %r9d
	addq	$1, %rdx
	cmpl	%eax, %r9d
	je	.L5876
	cmpl	%ecx, %r8d
	je	.L5876
.L5882:
	cmpl	%r12d, %edx
	jb	.L5883
	addq	$1, %rbx
	movl	%eax, 12(%rbp,%rsi)
	cmpl	%r15d, %ebx
	jb	.L5884
	movl	48(%rsp), %eax
	movl	%r15d, %r12d
	imull	%r15d, %eax
	leal	24(%rax), %edx
	movq	24(%rsp), %rax
	subq	%rdx, %rax
	movzwl	34(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.L5876
	jmp	.L5872
.L5893:
	leal	-1(%rbx), %ecx
	xorl	%edx, %edx
	salq	$4, %rcx
	addq	%rbp, %rcx
.L5880:
	movzbl	64(%rsp,%rdx), %esi
	cmpb	%sil, (%rcx,%rdx)
	jne	.L5895
	addq	$1, %rdx
	cmpq	$10, %rdx
	jne	.L5880
	jmp	.L5876
.L5895:
	jb	.L5878
	jmp	.L5876
	.size	hrcdx_directory, .-hrcdx_directory
	.p2align 4
	.type	hrdbf_app_order_name, @function
hrdbf_app_order_name:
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
	jne	.L5897
	salq	$12, %rdi
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	leaq	123576(%rdx,%rdi), %rax
	movzbl	hrdbf_wa_tab(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %rsi
	xorl	%eax, %eax
	testb	%dl, %dl
	jne	.L5898
	jmp	.L5896
	.p2align 4,,10
	.p2align 3
.L5925:
	cmpb	$46, %dl
	movzbl	(%rsi,%rax), %edx
	cmove	%rdi, %rcx
	testb	%dl, %dl
	je	.L5924
.L5898:
	movq	%rax, %rdi
	addq	$1, %rax
	cmpb	$47, %dl
	je	.L5910
	cmpb	$92, %dl
	jne	.L5925
.L5910:
	movzbl	(%rsi,%rax), %edx
	movq	%rax, %r10
	xorl	%ecx, %ecx
	testb	%dl, %dl
	jne	.L5898
.L5924:
	testq	%rcx, %rcx
	cmovne	%rcx, %rax
	cmpq	%rax, %r10
	jnb	.L5926
	subq	%r10, %rbx
	movq	%r10, %rcx
	movq	%rbx, %r9
	.p2align 5
	.p2align 4
	.p2align 3
.L5905:
	movzbl	(%rsi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %edx
	movb	%dl, (%r9,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.L5905
	subq	%r10, %rax
.L5896:
	subq	$-128, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L5897:
	movq	36104(%rax), %rdi
	movl	%esi, %ebp
	movq	36120(%rax), %rsi
	movq	%rsp, %rdx
	call	hrcdx_directory
	movl	%eax, %edx
	xorl	%eax, %eax
	cmpl	%edx, %ebp
	jnb	.L5896
	salq	$4, %rbp
	leaq	(%rsp,%rbp), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L5901:
	movzbl	(%rcx,%rax), %edx
	cmpb	$32, %dl
	je	.L5896
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.L5901
	subq	$-128, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.L5926:
	xorl	%eax, %eax
	jmp	.L5896
	.size	hrdbf_app_order_name, .-hrdbf_app_order_name
	.p2align 4
	.type	hrcdx_open_tag.part.0, @function
hrcdx_open_tag.part.0:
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
	call	hrcdx_directory
	cmpl	%eax, 1088(%rsp)
	jnb	.L5931
	xorl	%ecx, %ecx
	cmpw	$0, 16(%rbx)
	movl	%eax, %r14d
	je	.L6054
.L5930:
	movl	1088(%rsp), %eax
	xorl	%edx, %edx
	movl	$96, %esi
	salq	$4, %rax
	movl	60(%rsp,%rax), %r15d
	leaq	(%rbx,%r15), %rax
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call	cxheader
	testl	%eax, %eax
	jne	.L5931
	movzwl	510(%rbx,%r15), %r11d
	leaq	-2(%r11), %rax
	cmpq	$254, %rax
	ja	.L5931
	leal	512(%r15), %ebp
	leaq	(%r11,%rbp), %rcx
	cmpb	$0, -1(%rbx,%rcx)
	jne	.L5931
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
	je	.L5932
	testb	%r10b, %r10b
	jne	.L5931
	testb	$8, (%rax)
	jne	.L5931
.L5932:
	testq	%rdi, %rdi
	je	.L5931
	leaq	(%r11,%rdi), %rdx
	cmpq	$512, %rdx
	ja	.L5931
	addq	%rbx, %rcx
	leaq	-1(%rdi), %rsi
	cmpb	$0, -1(%rcx,%rdi)
	jne	.L5931
	testb	$8, (%rax)
	je	.L5933
	movl	%r8d, 36(%rsp)
	cmpq	$1, %rdi
	je	.L5931
	leaq	512(%r15,%r11), %rdx
	movq	%rsi, %rcx
	movq	(%rsp), %rsi
	movq	%r12, %rdi
	addq	%rbx, %rdx
	movq	%r11, 40(%rsp)
	call	hrntx_filter_compile
	movq	40(%rsp), %r11
	movl	36(%rsp), %r8d
	testl	%eax, %eax
	je	.L5931
.L5935:
	addq	%rbx, %rbp
	leaq	-1(%rbp,%r11), %rax
	.p2align 4
	.p2align 4
	.p2align 3
.L5934:
	cmpb	$0, 0(%rbp)
	je	.L5931
	addq	$1, %rbp
	cmpq	%rax, %rbp
	jne	.L5934
	movq	(%rsp), %rbp
	leaq	-1(%r11), %rcx
	movq	%r12, %rdi
	movl	%r8d, 36(%rsp)
	leaq	512(%rbx,%r15), %rdx
	movq	%rbp, %rsi
	call	cxshape
	testl	%eax, %eax
	je	.L5931
	movzwl	28(%r12), %ecx
	cmpw	12(%rbx,%r15), %cx
	jne	.L5931
	movl	16(%rbp), %esi
	movl	$3, %eax
	cmpq	%rsi, 16(%rsp)
	jb	.L5927
	cmpq	$0, 8(%rsp)
	movl	36(%rsp), %r8d
	jne	.L5991
	testl	%esi, %esi
	jne	.L5927
.L5991:
	movq	%r13, %rax
	leaq	7(%rsi), %rdi
	shrq	$9, %rax
	shrq	$3, %rdi
	addq	$7, %rax
	shrq	$3, %rax
	cmpq	$0, 1072(%rsp)
	movq	%rax, %r11
	je	.L5982
	leaq	(%rax,%rdi), %rbp
	movl	$3, %eax
	cmpq	%rbp, 1080(%rsp)
	jb	.L5927
	movl	128(%r12), %r9d
	testl	%r9d, %r9d
	je	.L5937
	movq	1080(%rsp), %rdx
	imulq	%rsi, %rcx
	subq	%rdi, %rdx
	subq	%r11, %rdx
	cmpq	%rcx, %rdx
	jb	.L5927
.L5937:
	movq	1072(%rsp), %rax
	movq	%rbp, %rdx
	addq	%rax, %rdx
	testq	%rbp, %rbp
	je	.L5942
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.L5938
	movq	1072(%rsp), %rax
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5942
	.p2align 4
	.p2align 4
	.p2align 3
.L5938:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rax, %rdx
	jne	.L5938
.L5942:
	movq	1072(%rsp), %rax
	movzbl	(%rax), %eax
	testb	$1, %al
	jne	.L5939
	movq	1072(%rsp), %rdi
	orl	$1, %eax
	movb	%al, (%rdi)
.L5939:
	testb	$2, %al
	jne	.L5943
	movq	1072(%rsp), %rdi
	orl	$2, %eax
	movb	%al, (%rdi)
.L5943:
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
	jne	.L5944
	orl	%edx, %ecx
	movb	%cl, (%rax)
.L5944:
	movl	%r14d, %r14d
	xorl	%esi, %esi
	leaq	60(%rsp), %r10
	movl	$1, %edi
	.p2align 4
	.p2align 3
.L5947:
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
	jne	.L5945
	orl	%r9d, %r8d
	movb	%r8b, (%rdx)
.L5945:
	addl	$1, %eax
	movl	%edi, %edx
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	1072(%rsp), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.L5946
	orl	%edx, %ecx
	movb	%cl, (%rax)
.L5946:
	addq	$1, %rsi
	cmpq	%r14, %rsi
	jb	.L5947
	movq	1072(%rsp), %rcx
	movl	128(%r12), %esi
	addq	%r11, %rcx
	testl	%esi, %esi
	je	.L5949
	movq	(%rsp), %rax
	movq	1072(%rsp), %rdx
	movzwl	28(%r12), %esi
	movl	16(%rax), %eax
	addq	%rbp, %rdx
	imulq	%rsi, %rax
	movq	%rdx, %rsi
.L5950:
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
	movabsq	$-4294967296, %rax
	movq	%rdx, 480(%rsp)
	leaq	752(%rsp), %rdx
	movq	%rax, 488(%rsp)
	leaq	496(%rsp), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L5951:
	movaps	%xmm0, 256(%rax)
	addq	$16, %rax
	movaps	%xmm0, -16(%rax)
	cmpq	%rax, %rdx
	jne	.L5951
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	432(%rsp), %rdi
	movl	$1, %r13d
	movl	(%rax), %esi
	call	cxvisit
	movl	%eax, %edi
	orl	40(%r12), %edi
	jne	.L5953
	movq	%r15, 16(%rsp)
	movq	(%rsp), %r14
	movq	%rbx, 24(%rsp)
	movq	%r12, %rbx
	.p2align 4
	.p2align 3
.L5952:
	movl	16(%r14), %eax
	cmpq	%r13, %rax
	jb	.L6055
	movl	%r13d, %edx
	movq	%r14, %rsi
	movq	%rbx, %rdi
	call	hrntx_filter_match
	cmpl	$-1, %eax
	je	.L5978
	testl	%eax, %eax
	je	.L5987
	movq	472(%rsp), %rdx
	leaq	-1(%r13), %rax
	leal	-1(%r13), %ecx
	shrq	$3, %rax
	andl	$7, %ecx
	movzbl	(%rdx,%rax), %ebp
	shrl	%cl, %ebp
	andl	$1, %ebp
	jne	.L5987
	movl	36(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.L6056
.L5978:
	movq	%rbx, %r12
	movl	$4, %eax
.L5977:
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
	jmp	.L5927
	.p2align 4,,10
	.p2align 3
.L5933:
	cmpq	$1, %rdi
	je	.L5935
	.p2align 4
	.p2align 3
.L5931:
	movl	$2, %eax
.L5927:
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
.L6054:
	xorl	%ecx, %ecx
	cmpw	$0, 18(%rbx)
	sete	%cl
	jmp	.L5930
	.p2align 4,,10
	.p2align 3
.L5987:
	xorl	%ebp, %ebp
.L5955:
	addq	$1, %r13
	movl	%ebp, %eax
	orl	40(%rbx), %eax
	je	.L5952
	movq	%rbx, %r12
	movq	16(%rsp), %r15
	movq	24(%rsp), %rbx
	movl	%ebp, %eax
.L5953:
	testl	%eax, %eax
	jne	.L5977
.L5971:
	xorl	%edx, %edx
	jmp	.L5968
	.p2align 4,,10
	.p2align 3
.L6057:
	testb	%cl, %cl
	je	.L5970
.L5968:
	movl	496(%rsp,%rdx,4), %eax
	movl	$1, %ecx
	testl	%eax, %eax
	je	.L5967
	xorl	%eax, %eax
	cmpl	$-1, 752(%rsp,%rdx,4)
	setne	%al
	sete	%cl
.L5967:
	addq	$1, %rdx
	cmpq	$64, %rdx
	jne	.L6057
.L5970:
	testl	%eax, %eax
	jne	.L5977
	movl	488(%rsp), %ecx
	xorl	%edx, %edx
	movl	%ecx, 24(%r12)
	cmpw	$0, 502(%rbx,%r15)
	setne	%dl
	movl	%edx, 204(%r12)
	je	.L5927
	movl	%ecx, %edx
	shrl	%edx
	movl	%edx, %esi
	je	.L5927
	movq	16(%r12), %rdx
	subl	$1, %ecx
	leaq	(%rdx,%rcx,8), %rcx
	leaq	(%rdx,%rsi,8), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.L5976:
	movq	(%rcx), %rdi
	movq	(%rdx), %rsi
	addq	$8, %rdx
	subq	$8, %rcx
	movq	%rdi, -8(%rdx)
	movq	%rsi, 8(%rcx)
	cmpq	%r8, %rdx
	jne	.L5976
	jmp	.L5927
.L5949:
	movq	(%rsp), %rax
	xorl	%edx, %edx
	movq	(%rax), %rsi
	movq	8(%rax), %rax
	jmp	.L5950
.L6056:
	movl	488(%rsp), %r8d
	movl	%r13d, %edx
	movq	%r14, %rsi
	movq	%rbx, %rdi
	leaq	176(%rsp), %r9
	movq	%r9, %rcx
	movl	%r8d, (%rsp)
	call	cxencode
	movl	(%rsp), %r8d
	testl	%r8d, %r8d
	je	.L5978
	movzwl	28(%rbx), %eax
	movq	(%rbx), %r12
	xorl	%r10d, %r10d
	movl	%r8d, %r11d
	movq	8(%rsp), %r15
	leaq	176(%rsp), %r9
	.p2align 4
	.p2align 3
.L5962:
	movl	%r11d, %esi
	subl	%r10d, %esi
	shrl	%esi
	leal	(%rsi,%r10), %edx
	movl	4(%r15,%rdx,8), %ecx
	movq	%rdx, %rsi
	testq	%rax, %rax
	je	.L5988
	xorl	%edx, %edx
	addq	%r12, %rcx
	jmp	.L5961
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L5959:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L5988
.L5961:
	movzbl	(%r9,%rdx), %edi
	cmpb	%dil, (%rcx,%rdx)
	je	.L5959
	jnb	.L5988
	leal	1(%rsi), %r10d
.L5958:
	cmpl	%r11d, %r10d
	jb	.L5962
	cmpl	%r10d, %r8d
	je	.L5978
	movq	8(%rsp), %rdi
	movl	4(%rdi,%r10,8), %ecx
	testq	%rax, %rax
	je	.L5955
	xorl	%edx, %edx
	addq	%r12, %rcx
	jmp	.L5965
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6058:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L5955
.L5965:
	movzbl	(%r9,%rdx), %edi
	cmpb	%dil, (%rcx,%rdx)
	je	.L6058
	movl	$4, %ebp
	jmp	.L5955
	.p2align 4,,10
	.p2align 3
.L5988:
	movl	%esi, %r11d
	jmp	.L5958
.L6055:
	movq	%rbx, %r12
	movq	16(%rsp), %r15
	movq	24(%rsp), %rbx
	jmp	.L5971
.L5982:
	movl	$3, %eax
	jmp	.L5927
	.size	hrcdx_open_tag.part.0, .-hrcdx_open_tag.part.0
	.p2align 4
	.type	hrntx_file_read_cdx, @function
hrntx_file_read_cdx:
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
	call	hrcdx_directory
	movq	(%rsp), %r11
	movq	8(%rsp), %rcx
	cmpl	%eax, %r14d
	jne	.L6065
	movl	1872(%r11), %r9d
	testl	%r9d, %r9d
	je	.L6067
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
	jmp	.L6066
	.p2align 4,,10
	.p2align 3
.L6080:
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
	call	hrcdx_open_tag.part.0
	movq	48(%rsp), %r11
	addq	$32, %rsp
	addq	%r12, %r11
	testl	%eax, %eax
	jne	.L6059
	movq	(%rsp), %rdi
	addq	$1, %rbp
	addq	%r14, %r13
	movq	8(%rsp), %rcx
	addq	$208, %rdi
	cmpl	1872(%rbx), %ebp
	jnb	.L6079
.L6066:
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
	jne	.L6080
.L6065:
	movl	$1, %eax
.L6059:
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
.L6079:
	movq	%rbx, %r11
.L6067:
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
	je	.L6064
	.p2align 5
	.p2align 4
	.p2align 3
.L6070:
	movzbl	208(%rax,%rcx), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rsi, %rax
	jne	.L6070
.L6064:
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
	je	.L6069
	leaq	(%rdx,%rdx,2), %rdx
	leaq	360(%r11,%rcx), %rax
	movq	%r11, %r8
	leaq	(%r11,%rdx,2), %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.L6071:
	movzwl	(%rax), %edx
	addq	$6, %r8
	addq	$6, %rax
	movw	%dx, 146(%r8)
	movzwl	-4(%rax), %edx
	movw	%dx, 148(%r8)
	movzbl	-2(%rax), %edx
	movb	%dl, 150(%r8)
	cmpq	%r8, %rcx
	jne	.L6071
.L6069:
	xorl	%eax, %eax
	jmp	.L6059
	.size	hrntx_file_read_cdx, .-hrntx_file_read_cdx
	.p2align 4
	.type	hrntx_file_cdx_replace, @function
hrntx_file_cdx_replace:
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
	je	.L6134
	leaq	28(%r14), %r8
	movq	%r15, %rbp
	xorl	%r9d, %r9d
	movl	$67108864, %r11d
.L6088:
	movzwl	(%r8), %esi
	leal	-1(%rsi), %eax
	cmpl	$239, %eax
	ja	.L6083
	testq	%r10, %r10
	je	.L6135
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
	jbe	.L6198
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
.L6087:
	addq	%rdi, %rax
	xorl	%edx, %edx
	divq	%rbx
	addq	%rax, %rsi
	cmpq	$1, %rax
	ja	.L6087
	cmpq	$131072, %rsi
	jbe	.L6199
.L6083:
	movl	$4, %r8d
.L6081:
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
.L6135:
	movl	$512, %esi
.L6084:
	movq	%r11, %rax
	subq	%rsi, %rax
	cmpq	%rbp, %rax
	jb	.L6083
	addq	$1, %r9
	addq	%rsi, %rbp
	addq	$208, %r8
	cmpq	%r13, %r9
	jne	.L6088
.L6082:
	addq	$1, %r10
	salq	$8, %r10
	cmpq	$67108864, %rbp
	ja	.L6083
	movq	%r10, 32(%rsp)
	cmpq	$67108864, %r10
	ja	.L6083
	movl	$9, %ebx
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movq	%rbx, %rax
	movq	%rbp, %rsi
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 48(%rsp)
	movq	%rax, %rcx
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L6089
	testq	%rcx, %rcx
	je	.L6089
	movq	32(%rsp), %rsi
	movq	%rbx, %rax
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 56(%rsp)
	movq	%rax, %rcx
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.L6090
	testq	%rcx, %rcx
	je	.L6090
	movl	12(%rsp), %eax
	subl	$1, %eax
	cmpl	$7, %eax
	ja	.L6095
	cmpq	%r15, %rbp
	jb	.L6095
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
	jnb	.L6187
	testq	%rdx, %rdx
	je	.L6196
	movq	48(%rsp), %rax
	movb	$0, 1(%rax)
	movl	$2, %eax
	cmpq	%r15, %rax
	jnb	.L6187
.L6196:
	movq	48(%rsp), %rdx
.L6096:
	movb	$0, (%rdx,%rax)
	addq	$2, %rax
	movb	$0, -1(%rax,%rdx)
	cmpq	%r15, %rax
	jb	.L6096
.L6187:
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
	call	hrcdx_seed_first
	leaq	1536(%rdi), %rdx
	leaq	1024(%rdi), %rax
	popq	%rbx
	movq	%rdx, %rdi
.L6097:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.L6097
	movq	48(%rsp), %rdx
	movzbl	12(%rsp), %eax
	movq	%r14, 104(%rsp)
	movl	$3, %r10d
	movl	$1284, %r11d
	movd	.LC11(%rip), %xmm5
	movq	%r13, 96(%rsp)
	movb	%al, 1026(%rdx)
	movq	.LC187(%rip), %rax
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
.L6112:
	leaq	-1024(%rbx), %rax
	movzwl	30(%r14), %esi
	pxor	%xmm0, %xmm0
	movq	%rax, %rdi
	.p2align 4
	.p2align 4
	.p2align 3
.L6098:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rbx, %rax
	jne	.L6098
	movq	24(%rsp), %rcx
	movq	64(%rsp), %rax
	xorl	%r9d, %r9d
	movb	%ah, 1(%rcx)
	leaq	-10(%r15), %rax
	movb	$0, (%rcx)
	movw	%r9w, 2(%rcx)
	movq	%rax, 80(%rsp)
.L6099:
	movzbl	-1014(%rbp,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%r15, %rax
	jne	.L6099
	movzwl	%si, %eax
	xorl	%edx, %edx
	salq	$4, %rax
	addq	%r12, %rax
.L6100:
	cmpb	$0, 64(%rax,%rdx)
	je	.L6101
	addq	$1, %rdx
	cmpq	$11, %rdx
	jne	.L6100
.L6101:
	movzwl	28(%r14), %esi
	movzwl	.LC10(%rip), %ecx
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
	je	.L6103
	movd	%xmm5, -1008(%rbx)
.L6103:
	cmpl	$8, 128(%r14)
	je	.L6104
	xorl	%esi, %esi
	testq	%rdx, %rdx
	je	.L6106
.L6105:
	movzbl	64(%rax,%rsi), %ecx
	movb	%cl, 512(%rdi,%rsi)
	addq	$1, %rsi
	cmpq	%rdx, %rsi
	jne	.L6105
.L6106:
	movzwl	.LC6(%rip), %ecx
	leal	1(%rdx), %eax
	movq	%r14, %rsi
	movw	%ax, 504(%rdi)
	movw	%ax, -514(%rbx)
	movw	%cx, -518(%rbx)
	call	hrcdx_options.isra.0
	movzwl	28(%r14), %r9d
	leal	-1(%r9), %eax
	cmpl	$239, %eax
	ja	.L6193
	movl	16(%r12), %esi
	testq	%rsi, %rsi
	je	.L6138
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
	jbe	.L6110
	leal	8(%r9), %edi
	movl	$500, %eax
	xorl	%edx, %edx
	movq	%rsi, %rcx
	divl	%edi
	movl	%eax, %edi
	movq	%rsi, %rax
	leaq	-1(%rdi), %r9
.L6111:
	addq	%r9, %rax
	xorl	%edx, %edx
	divq	%rdi
	addq	%rax, %rcx
	cmpq	$1, %rax
	ja	.L6111
	cmpq	$131072, %rcx
	jbe	.L6200
.L6193:
	movq	%r13, %rbp
	movl	$11, %eax
	xorl	%edx, %edx
	movq	56(%rsp), %rdi
	movq	32(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6094:
	movq	48(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbp, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6083
	.p2align 4,,10
	.p2align 3
.L6090:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	48(%rsp), %rdi
	movq	%rbp, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6089:
	movl	$8, %r8d
	jmp	.L6081
.L6134:
	movl	$1536, %ebp
	jmp	.L6082
.L6198:
	salq	$9, %rax
	movq	%rax, %rsi
.L6086:
	testq	%rsi, %rsi
	jne	.L6084
	jmp	.L6083
	.p2align 4,,10
	.p2align 3
.L6095:
	movq	56(%rsp), %rdi
	movq	32(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6094
.L6104:
	movl	144(%r14), %eax
	xorl	%edx, %edx
	testq	%rax, %rax
	je	.L6106
.L6107:
	movq	136(%r14), %rcx
	movzbl	(%rcx,%rdx), %ecx
	movb	%cl, 512(%rdi,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L6107
	jmp	.L6106
.L6138:
	movl	$512, %esi
.L6109:
	movq	%r13, %rax
	subq	%r11, %rax
	cmpq	%rsi, %rax
	jb	.L6193
	subq	$8, %rsp
	movq	%r11, %rdx
	movq	%r14, %rcx
	movq	%r12, %r8
	pushq	40(%rsp)
	movq	72(%rsp), %r9
	movq	80(%rsp), %rsi
	movq	64(%rsp), %rdi
	call	hrcdx_build_tree
	popq	%rdx
	popq	%rcx
	movq	%rax, %r11
	leaq	-1(%rax), %rax
	cmpq	%r13, %rax
	jnb	.L6193
	addq	$5, 24(%rsp)
	movq	88(%rsp), %rcx
	addq	$26, %rbp
	addq	$208, %r14
	movq	24(%rsp), %rax
	addq	$1024, %rbx
	addq	$1024, 64(%rsp)
	cmpq	%rcx, %rax
	je	.L6201
	movq	80(%rsp), %r15
	jmp	.L6112
.L6201:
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
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 24(%rsp)
	cmpq	$-4095, %rax
	jnb	.L6090
	xorl	%eax, %eax
	cmpq	$0, 24(%rsp)
	movq	48(%rsp), %rcx
	je	.L6090
.L6115:
	movzbl	(%rcx,%rax), %edx
	movq	24(%rsp), %rdi
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%r15, %rax
	jb	.L6115
	movq	48(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbp, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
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
	call	hrcdx_directory
	cmpl	%eax, 12(%rsp)
	jne	.L6116
	leaq	124(%rsp), %rcx
	xorl	%eax, %eax
	xorl	%edx, %edx
.L6117:
	movl	(%rcx), %esi
	movq	24(%rsp), %rdi
	addl	$1, %edx
	addq	$16, %rcx
	movzwl	12(%rdi,%rsi), %esi
	movl	12(%rsp), %edi
	imulq	%rbx, %rsi
	addq	%rsi, %rax
	cmpl	%edi, %edx
	jb	.L6117
	addq	%rax, %rbp
.L6116:
	cmpq	$67108864, %rbp
	ja	.L6202
	xorl	%ebx, %ebx
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movl	$9, %eax
	movq	$-1, %r8
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 48(%rsp)
	movq	%rax, %rcx
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.L6119
	testq	%rcx, %rcx
	je	.L6119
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
	call	hrntx_file_read_cdx
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L6203
	leaq	200(%r14), %rbx
	xorl	%r12d, %r12d
	leaq	448(%rsp), %r14
	jmp	.L6123
.L6122:
	addq	$208, %rbx
	addq	$208, %r14
	cmpq	%r13, %r12
	jnb	.L6204
.L6123:
	movl	(%rbx), %eax
	addq	$1, %r12
	testl	%eax, %eax
	je	.L6122
	movl	$1, %esi
	movq	%r14, %rdi
	movl	%r8d, 24(%rsp)
	call	hrntx_reverse_view
	movl	24(%rsp), %r8d
	jmp	.L6122
.L6119:
	movq	24(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6089
.L6200:
	movq	%rcx, %rsi
.L6110:
	salq	$9, %rsi
	jne	.L6109
	jmp	.L6193
.L6199:
	salq	$9, %rsi
	jmp	.L6086
.L6204:
	movl	72(%rsp), %esi
	leaq	240(%rsp), %rax
	movq	%rax, %rdi
	addq	$1, %rsi
	imulq	$208, %rsi, %rsi
	addq	%rax, %rsi
	call	hrntx_index_move
	movq	16(%rsp), %rax
	movq	1880(%rax), %rdi
	testq	%rdi, %rdi
	je	.L6124
	movq	1896(%rax), %rsi
	xorl	%edx, %edx
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6124:
	movq	16(%rsp), %rax
	movq	1888(%rax), %rdi
	testq	%rdi, %rdi
	je	.L6125
	movq	1904(%rax), %rsi
	xorl	%edx, %edx
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6125:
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
.L6131:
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
	je	.L6130
.L6129:
	movzbl	(%r11,%rcx), %ebx
	movq	16(%rsp), %r14
	movb	%bl, 272(%r14,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jne	.L6129
.L6130:
	movq	-16(%rdx), %rcx
	movq	-8(%rdx), %xmm0
	movq	%rcx, -16(%rax)
	pshufd	$0xe5, %xmm0, %xmm4
	movd	%xmm4, %ecx
	movq	%xmm0, -8(%rax)
	testl	%ecx, %ecx
	je	.L6128
	leaq	(%r10,%rsi), %rdi
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rdi,%rcx,2), %rbx
	movq	%rax, %rdi
	movq	%rdx, %rcx
.L6133:
	movzwl	(%rcx), %ebp
	addq	$6, %rcx
	addq	$6, %rdi
	movw	%bp, -6(%rdi)
	movzwl	-4(%rcx), %ebp
	movw	%bp, -4(%rdi)
	movzbl	-2(%rcx), %ebp
	movb	%bpl, -2(%rdi)
	cmpq	%rbx, %rcx
	jne	.L6133
.L6128:
	addq	$1, %r9
	addq	$208, %rdx
	addq	$208, %rax
	addq	$208, %rsi
	cmpq	%r13, %r9
	jb	.L6131
	movq	16(%rsp), %rdi
	leaq	240(%rsp), %rsi
	call	hrntx_index_move
	jmp	.L6081
.L6203:
	movl	$11, %r8d
	movq	24(%rsp), %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	48(%rsp), %rdi
	movq	%r8, %rax
	movq	%rbp, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r8d
	jmp	.L6081
.L6202:
	movq	24(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6083
	.size	hrntx_file_cdx_replace, .-hrntx_file_cdx_replace
	.section	.rodata.str1.1
.LC189:
	.string	".hr-last"
	.section	.rodata.str1.8
	.align 8
.LC190:
	.string	"hbc: CDX retirement cleanup failed; backup retained\n"
	.align 8
.LC191:
	.string	"hbc: CDX retirement rollback failed; backup retained\n"
	.align 8
.LC192:
	.string	"hbc: CDX retirement rollback cleanup failed\n"
	.align 8
.LC193:
	.string	"hbc: CDX retirement header rollback failed; index restored\n"
	.align 8
.LC194:
	.string	"hbc: retired CDX snapshot close failed\n"
	.align 8
.LC195:
	.string	"hbc: index retirement cleanup failed; backup retained\n"
	.align 8
.LC196:
	.string	"hbc: retired index snapshot close failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_orddestroy_internal, @function
hrdbf_app_orddestroy_internal:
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
	jne	.L6367
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L6208
	movl	hrdbf_wa_tab+34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.L6208
	movl	hrdbf_wa_tab+156352(%rax), %r8d
	testl	%r8d, %r8d
	jne	.L6208
	movq	%rdi, %rbp
	movl	hrdbf_wa_tab+119464(%rax), %edi
	movq	%rsi, %rbx
	movq	%rdx, %rsi
	testl	%edi, %edi
	je	.L6210
	leaq	-1(%rbx), %rax
	cmpq	$9, %rax
	ja	.L6208
.L6211:
	cmpq	$4091, %rcx
	ja	.L6208
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L6212:
	cmpb	$0, 0(%rbp,%rax)
	je	.L6208
	addq	$1, %rax
	cmpq	%rbx, %rax
	jb	.L6212
	testq	%rcx, %rcx
	je	.L6298
	xorl	%eax, %eax
	jmp	.L6214
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L6369:
	leaq	1(%rax), %r14
	movb	%dl, 4288(%rsp,%rax)
	leaq	4288(%rsp), %r8
	cmpq	%r14, %rcx
	je	.L6368
	movq	%r14, %rax
.L6214:
	movzbl	(%rsi,%rax), %edx
	testb	%dl, %dl
	jne	.L6369
	.p2align 4
	.p2align 3
.L6208:
	xorl	%eax, %eax
.L6205:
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
.L6210:
	movl	4(%rsp), %eax
	testl	%eax, %eax
	je	.L6208
	leaq	-1(%rbx), %rax
	cmpq	$4094, %rax
	jbe	.L6211
	jmp	.L6208
	.p2align 4,,10
	.p2align 3
.L6368:
	movq	%r14, %r9
	xorl	%r10d, %r10d
	xorl	%edx, %edx
	jmp	.L6216
	.p2align 4,,10
	.p2align 3
.L6371:
	cmpb	$47, %cl
	je	.L6300
	cmpb	$46, %cl
	cmove	%rsi, %r9
.L6215:
	cmpq	%rsi, %rax
	je	.L6370
.L6216:
	movzbl	(%r8,%rdx), %ecx
	movq	%rdx, %rsi
	addq	$1, %rdx
	cmpb	$92, %cl
	jne	.L6371
.L6300:
	movq	%r14, %r9
	movq	%rdx, %r10
	jmp	.L6215
.L6370:
	cmpq	%r10, %r14
	je	.L6208
	cmpq	%r10, %r9
	je	.L6208
	cmpq	%r9, %r14
	je	.L6372
.L6213:
	movb	$0, 4288(%rsp,%r14)
	imulq	$160912, %r12, %r11
	movl	hrdbf_wa_tab+119220(%r11), %eax
	testl	%eax, %eax
	je	.L6208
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
	jmp	.L6230
	.p2align 4,,10
	.p2align 3
.L6221:
	movl	hrdbf_wa_tab+119220(%r11), %eax
	addl	$1, %r13d
	cmpl	%eax, %r13d
	jnb	.L6366
.L6230:
	testq	%r10, %r10
	jne	.L6373
.L6218:
	movl	%r13d, %eax
	movq	%rax, %rcx
	salq	$4, %rcx
	subq	%rax, %rcx
	salq	$7, %rcx
	movl	hrdbf_wa_tab+36140(%r11,%rcx), %r14d
	movl	%r14d, %eax
	orl	%r15d, %eax
	je	.L6221
	xorl	%ebx, %ebx
	movl	%r15d, 32(%rsp)
	movq	%r12, %r15
	movq	%r10, 24(%rsp)
	movl	%ebx, %r12d
	movq	%r11, 8(%rsp)
	movq	%rcx, 16(%rsp)
	jmp	.L6222
	.p2align 4,,10
	.p2align 3
.L6223:
	addl	$1, %r12d
.L6222:
	movl	$1, %eax
	testl	%r14d, %r14d
	je	.L6228
	movq	8(%rsp), %rax
	movq	16(%rsp), %rdi
	movl	hrdbf_wa_tab+36096(%rax,%rdi), %eax
.L6228:
	cmpl	%eax, %r12d
	jnb	.L6374
	leaq	192(%rsp), %rbx
	movl	%r12d, %esi
	movl	%r13d, %edi
	movq	%rbx, %rdx
	call	hrdbf_app_order_name
	xorl	%edx, %edx
	cmpq	%rax, %rbp
	jne	.L6223
	.p2align 5
	.p2align 4
	.p2align 3
.L6224:
	movzbl	(%r15,%rdx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %eax
	cmpb	%al, (%rbx,%rdx)
	jne	.L6225
	addq	$1, %rdx
	cmpq	%rbp, %rdx
	jb	.L6224
.L6225:
	cmpq	%rbp, %rdx
	jne	.L6223
	addl	$1, 40(%rsp)
	movl	%r12d, 44(%rsp)
	movl	%r13d, 48(%rsp)
	jmp	.L6223
	.p2align 4,,10
	.p2align 3
.L6374:
	movq	%r15, %r12
	movq	24(%rsp), %r10
	movl	32(%rsp), %r15d
	movq	8(%rsp), %r11
	jmp	.L6221
	.p2align 4,,10
	.p2align 3
.L6373:
	leaq	4288(%rsp), %rbx
.L6219:
	movq	%rbx, %rdi
	call	hrdbf_app_find_bag
	cmpl	%r13d, %eax
	je	.L6218
	movl	hrdbf_wa_tab+119220(%r11), %eax
	addl	$1, %r13d
	cmpl	%eax, %r13d
	jb	.L6219
.L6366:
	cmpl	$1, 40(%rsp)
	movl	52(%rsp), %r13d
	movq	56(%rsp), %r12
	jne	.L6208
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
	je	.L6231
	leaq	hrdbf_wa_tab(%rbx,%rcx), %rdx
	movl	36140(%rdx), %ebp
	testl	%ebp, %ebp
	je	.L6232
	cmpl	$1, 36096(%rdx)
	jne	.L6208
.L6232:
	movl	48(%rsp), %r11d
	testl	%r11d, %r11d
	jne	.L6208
	imulq	$160912, %r12, %rdx
	leaq	123576(%rbx), %rcx
	leaq	hrdbf_wa_tab+123576(%rbx), %r8
	addq	$hrdbf_wa_tab, %rdx
	movl	156344(%rdx), %esi
	testl	%esi, %esi
	je	.L6233
	subl	$1, %eax
	jne	.L6208
	subl	$1, %esi
	jne	.L6208
	movq	32960(%rdx), %rax
	movzbl	28(%rax), %ebx
	testb	$1, %bl
	je	.L6208
	cmpl	$0, 36136(%rdx)
	jne	.L6208
	movzbl	hrdbf_wa_tab(%rcx), %edx
	xorl	%eax, %eax
	testb	%dl, %dl
	je	.L6238
	leaq	8384(%rsp), %r10
	jmp	.L6240
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6375:
	cmpq	$4095, %rax
	je	.L6208
.L6240:
	movb	%dl, (%r10,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	movzbl	(%r8,%rax), %edx
	testb	%dl, %dl
	jne	.L6375
	addq	$10, %rcx
	cmpq	$4096, %rcx
	ja	.L6208
.L6238:
	movl	$.LC189, %edx
	subq	%rax, %rdx
	jmp	.L6241
.L6242:
	movb	%cl, 8384(%rsp,%rax)
	addq	$1, %rax
.L6241:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.L6242
	cmpq	$0, 1880(%r14)
	movb	$0, 8384(%rsp,%rax)
	je	.L6247
	xorl	%r10d, %r10d
	movl	$257, %ebp
	movq	$-100, %rdi
	movq	%r8, %rsi
.L6245:
	movq	%rbp, %rax
	movl	$524290, %edx
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6245
	movq	%rsi, %r8
	testq	%rax, %rax
	js	.L6208
	movl	$74, %ebp
	xorl	%edx, %edx
	movq	%rax, %rdi
.L6246:
	movq	%rbp, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6246
	movq	%rax, %r10
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	orq	%rax, %r10
	js	.L6208
.L6247:
	leaq	8384(%rsp), %r9
	xorl	%edx, %edx
	movl	$86, %eax
	movq	%r8, %rdi
	movq	%r9, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6208
	movl	$87, %r10d
	movq	%rdx, %rsi
	movq	%r10, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6376
	movl	%ebx, %ebp
	leaq	64(%rsp), %rax
	movl	$18, %r12d
	movl	$1, %edx
	andl	$-2, %ebp
	movq	%rax, 8(%rsp)
	movb	%bpl, 64(%rsp)
.L6249:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	8(%rsp), %rsi
	movl	$28, %r10d
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r12, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6249
	subq	$1, %rax
	je	.L6377
.L6253:
	movl	$86, %eax
	movq	%r9, %rdi
	movq	%r8, %rsi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6378
	xorl	%esi, %esi
	movl	$87, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6379
	movb	%bl, 64(%rsp)
	movl	$18, %r8d
	movl	$1, %edx
.L6256:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	8(%rsp), %rsi
	movl	$28, %r10d
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6256
	xorl	%edx, %edx
	subq	$1, %rax
	movl	$74, %r8d
	jne	.L6258
.L6257:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %rsi
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6257
	testq	%rax, %rax
	je	.L6208
.L6258:
	movl	$.LC193, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6231:
	leaq	hrdbf_wa_tab(%rbx,%rcx), %rax
	cmpl	$1, 36096(%rax)
	jbe	.L6208
	movl	48(%rsp), %edi
	leaq	hrdbf_wa_tab(%rbx), %r11
	cmpl	%edi, hrdbf_wa_tab+119216(%rbx)
	je	.L6380
.L6278:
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
	call	hrcdx_directory
	movq	16(%rsp), %r8
	movq	24(%rsp), %rcx
	movq	32(%rsp), %r11
	movl	%eax, %r15d
	cmpl	36096(%r8), %eax
	jne	.L6208
	movl	44(%rsp), %edi
	movl	$1, %eax
	testl	%edi, %edi
	cmovne	%edi, %eax
	cmpl	%r15d, %eax
	jnb	.L6208
	movl	36100(%r8), %edx
	xorl	%eax, %eax
	cmpl	%edi, %edx
	je	.L6281
	cmpl	%edx, %edi
	movl	%edx, %eax
	sbbl	$0, %eax
.L6281:
	movq	%r14, 16(%rsp)
	leaq	(%rbx,%rcx), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movl	%eax, 24(%rsp)
	leaq	74(%rsp), %rdi
	leaq	8384(%rsp), %r10
	movq	%rbx, 32(%rsp)
.L6292:
	cmpl	%r8d, 44(%rsp)
	je	.L6282
	cmpl	%r13d, %r8d
	jne	.L6283
	movl	%r8d, %ebx
.L6287:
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
	je	.L6285
	.p2align 5
	.p2align 4
	.p2align 3
.L6290:
	movzbl	hrdbf_wa_tab+34496(%rdx,%rax), %r14d
	movb	%r14b, 64(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L6290
.L6285:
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
	je	.L6289
	addq	%r10, %rax
	leaq	(%rsi,%rsi,2), %rsi
	leaq	hrdbf_wa_tab+34584(%rdx), %rcx
	leaq	(%rax,%rsi,2), %rsi
	.p2align 6
	.p2align 4
	.p2align 3
.L6291:
	movzwl	(%rcx), %ebx
	addq	$6, %rax
	addq	$6, %rcx
	movw	%bx, 146(%rax)
	movzwl	-4(%rcx), %ebx
	movw	%bx, 148(%rax)
	movzbl	-2(%rcx), %ebx
	movb	%bl, 150(%rax)
	cmpq	%rsi, %rax
	jne	.L6291
.L6289:
	addl	$1, %r13d
.L6282:
	leal	1(%r8), %eax
	addq	$208, %rdx
	subq	$16, %r9
	addq	$16, %rdi
	cmpl	%eax, %r15d
	je	.L6381
	movl	%eax, %r8d
	jmp	.L6292
.L6283:
	movl	%r13d, %ebx
	leaq	-10(%rdi), %rax
	movq	%rbx, %rsi
	salq	$4, %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L6286:
	movzbl	(%rax), %r14d
	leaq	(%rax,%r9), %rcx
	addq	$1, %rax
	movb	%r14b, (%rcx,%rsi)
	cmpq	%rdi, %rax
	jne	.L6286
	jmp	.L6287
.L6372:
	movb	$46, 4288(%rsp,%r14)
	leaq	2(%rax), %r8
	leaq	3(%rax), %rsi
	testl	%edi, %edi
	je	.L6302
	movl	$99, %ecx
	movl	$100, %edx
.L6217:
	movb	%cl, 4288(%rsp,%r8)
	leaq	5(%rax), %r14
	movb	%dl, 4288(%rsp,%rsi)
	movb	$120, 4292(%rsp,%rax)
	jmp	.L6213
.L6298:
	xorl	%r14d, %r14d
	jmp	.L6213
.L6302:
	movl	$110, %ecx
	movl	$116, %edx
	jmp	.L6217
.L6380:
	movl	119236(%r11), %edx
	testl	%edx, %edx
	je	.L6278
	movl	44(%rsp), %edi
	cmpl	%edi, 36100(%rax)
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 4(%rsp)
	jmp	.L6278
.L6381:
	movq	16(%rsp), %r14
	movl	24(%rsp), %eax
	movq	%r10, %rcx
	movq	%r11, %rsi
	movq	8(%rsp), %rdx
	movq	32(%rsp), %rbx
	movl	%eax, %r9d
	movq	%r14, %rdi
	call	hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.L6208
	movq	%rbp, %rax
	imulq	$160912, %r12, %rdx
	movl	44(%rsp), %r10d
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %r8
	movl	36096(%r8), %eax
	cmpl	%eax, %r10d
	jnb	.L6293
	imulq	$8704, %rbp, %rax
	movl	%r10d, %edi
	leaq	49584(%rax,%rbx), %r9
.L6295:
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
.L6294:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	cmpq	%rax, %rsi
	jne	.L6294
	movl	36096(%r8), %eax
	cmpl	%eax, %r10d
	jb	.L6295
.L6293:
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
	je	.L6296
	movq	$0, hrdbf_wa_tab+119236(%r12)
.L6297:
	movl	$1, %eax
	jmp	.L6205
.L6296:
	movl	48(%rsp), %ebx
	cmpl	%ebx, hrdbf_wa_tab+119216(%r12)
	jne	.L6297
	cmpl	$0, hrdbf_wa_tab+119236(%r12)
	je	.L6297
	movq	hrdbf_wa_tab+24(%r12), %rdi
	call	hrdbf_app_cursor_replant
	jmp	.L6297
.L6233:
	subl	$1, %eax
	jne	.L6208
	cmpl	$0, 36136(%rdx)
	jne	.L6208
	cmpq	$0, 36104(%rdx)
	je	.L6208
	movzbl	hrdbf_wa_tab(%rcx), %edx
	xorl	%eax, %eax
	testb	%dl, %dl
	je	.L6265
	leaq	8384(%rsp), %r10
	jmp	.L6267
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6382:
	cmpq	$4095, %rax
	je	.L6208
.L6267:
	movb	%dl, (%r10,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	movzbl	(%r8,%rax), %edx
	testb	%dl, %dl
	jne	.L6382
	addq	$10, %rcx
	cmpq	$4096, %rcx
	ja	.L6208
.L6265:
	movl	$.LC189, %edx
	subq	%rax, %rdx
	jmp	.L6268
.L6269:
	movb	%cl, 8384(%rsp,%rax)
	addq	$1, %rax
.L6268:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.L6269
	cmpq	$0, 1880(%r14)
	movb	$0, 8384(%rsp,%rax)
	je	.L6274
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movq	%r8, %rsi
.L6272:
	movq	%rbx, %rax
	movl	$524290, %edx
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6272
	movq	%rsi, %r8
	testq	%rax, %rax
	js	.L6208
	movl	$74, %ebx
	xorl	%edx, %edx
	movq	%rax, %rdi
.L6273:
	movq	%rbx, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6273
	movq	%rax, %r10
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	orq	%rax, %r10
	js	.L6208
.L6274:
	leaq	8384(%rsp), %r10
	xorl	%edx, %edx
	movl	$86, %eax
	movq	%r8, %rdi
	movq	%r10, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6208
	movl	$87, %r9d
	movq	%rdx, %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L6275
	movq	%r9, %rax
	movq	%r10, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L6208
	movl	$.LC195, %edi
	call	hrdbf_app_fail
.L6367:
	call	hrdbf_app_no_callback.part.0
.L6275:
	movq	%r14, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L6383
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$8, %ecx
	imulq	$160912, %rax, %rdx
.L6277:
	xorl	%esi, %esi
	addq	$1088, %rdx
	movl	%esi, hrdbf_wa_tab+48512(%rdx)
	movl	%esi, hrdbf_wa_tab+49056(%rdx)
	subl	$1, %ecx
	jne	.L6277
	imulq	$160912, %rax, %rax
	xorl	%ecx, %ecx
	movb	$0, hrdbf_wa_tab+123576(%rax)
	movq	%rcx, hrdbf_wa_tab+119216(%rax)
	movq	%rcx, hrdbf_wa_tab+119224(%rax)
	movq	%rcx, hrdbf_wa_tab+119236(%rax)
	movl	$1, %eax
	jmp	.L6205
.L6376:
	movq	%r10, %rax
	movq	%r9, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L6208
	movl	$.LC190, %edi
	call	hrdbf_app_fail
.L6379:
	movl	$.LC192, %edi
	call	hrdbf_app_fail
.L6378:
	movl	$.LC191, %edi
	call	hrdbf_app_fail
.L6377:
	movl	$74, %r10d
	xorl	%edx, %edx
.L6250:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %rsi
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r10, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6250
	testq	%rax, %rax
	jne	.L6253
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	%r14, %rdi
	imulq	$160912, %rbx, %r10
	movq	hrdbf_wa_tab+32960(%r10), %rax
	movb	%bpl, 28(%rax)
	call	hrntx_file_close
	movl	$8, %edx
	movl	%eax, %ecx
	movq	%r10, %rax
	testl	%ecx, %ecx
	jne	.L6384
.L6260:
	xorl	%r10d, %r10d
	addq	$1088, %rax
	movl	%r10d, hrdbf_wa_tab+48512(%rax)
	movl	%r10d, hrdbf_wa_tab+49056(%rax)
	subl	$1, %edx
	jne	.L6260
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
	jmp	.L6205
.L6383:
	movl	$.LC196, %edi
	call	hrdbf_app_fail
.L6384:
	movl	$.LC194, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_orddestroy_internal, .-hrdbf_app_orddestroy_internal
	.p2align 4
	.type	hrntx_file_cdx_membership, @function
hrntx_file_cdx_membership:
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
	call	hrcdx_directory
	testl	%eax, %eax
	je	.L6388
	movl	%eax, %edi
	cmpl	%eax, 1872(%rbx)
	jne	.L6388
	cmpl	%eax, %r13d
	jnb	.L6388
	cmpl	%ebp, 16(%r14)
	jb	.L6388
	leaq	144(%rsp), %rcx
	leaq	208(%rbx), %r8
	xorl	%r12d, %r12d
	.p2align 4
	.p2align 3
.L6396:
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
	je	.L6395
	.p2align 5
	.p2align 4
	.p2align 3
.L6394:
	movzbl	64(%rax,%rdx), %esi
	movb	%sil, 64(%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%r9, %rdx
	jne	.L6394
.L6395:
	movq	144(%rax), %xmm0
	movq	136(%rax), %rdx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rdx, 136(%rcx)
	movd	%xmm2, %edx
	movq	%xmm0, 144(%rcx)
	testl	%edx, %edx
	je	.L6393
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%rax,%rdx,2), %r9
	movq	%rcx, %rdx
	.p2align 6
	.p2align 4
	.p2align 3
.L6398:
	movzwl	152(%rax), %esi
	addq	$6, %rax
	addq	$6, %rdx
	movw	%si, 146(%rdx)
	movzwl	148(%rax), %esi
	movw	%si, 148(%rdx)
	movzbl	150(%rax), %esi
	movb	%sil, 150(%rdx)
	cmpq	%r9, %rax
	jne	.L6398
.L6393:
	addl	$1, %r12d
	addq	$208, %rcx
	addq	$208, %r8
	cmpl	%r12d, %edi
	jne	.L6396
	leaq	0(%r13,%r13,2), %rax
	leaq	0(%r13,%rax,4), %rax
	salq	$4, %rax
	movl	184(%rsp,%rax), %ecx
	testl	%ecx, %ecx
	je	.L6388
	movzbl	4(%rsp), %edi
	movl	168(%rsp,%rax), %edx
	andl	$1, %edi
	testl	%edx, %edx
	je	.L6399
	movq	160(%rsp,%rax), %rax
	movl	%edx, %r8d
	xorl	%edx, %edx
	leaq	(%rax,%r8,8), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L6400:
	xorl	%ecx, %ecx
	cmpl	%ebp, (%rax)
	sete	%cl
	addq	$8, %rax
	orl	%ecx, %edx
	cmpq	%rax, %rsi
	jne	.L6400
	xorl	$1, %edx
	andl	$1, %edx
	cmpb	%dil, %dl
	jne	.L6388
	leaq	8(,%r8,8), %rax
	movq	%rax, 8(%rsp)
	cmpq	$67108864, %rax
	ja	.L6388
.L6402:
	movq	8(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r11
	movq	%rax, %r8
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L6388
	testq	%r11, %r11
	je	.L6388
	leaq	0(%r13,%r13,2), %rax
	leaq	0(%r13,%rax,4), %rax
	salq	$4, %rax
	movl	168(%rsp,%rax), %edx
	testl	%edx, %edx
	je	.L6403
	movq	160(%rsp,%rax), %rax
	leaq	(%rax,%rdx,8), %rdi
	xorl	%edx, %edx
.L6405:
	movl	(%rax), %ecx
	cmpl	%ebp, %ecx
	je	.L6404
	movl	%edx, %esi
	addl	$1, %edx
	leaq	(%r8,%rsi,8), %rsi
	movl	%ecx, (%rsi)
	movl	$0, 4(%rsi)
.L6404:
	addq	$8, %rax
	cmpq	%rdi, %rax
	jne	.L6405
.L6403:
	movl	4(%rsp), %eax
	testl	%eax, %eax
	je	.L6406
	movl	%edx, %eax
	addl	$1, %edx
	leaq	(%r11,%rax,8), %rax
	movl	%ebp, (%rax)
	movl	$0, 4(%rax)
.L6406:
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
	call	hrntx_file_cdx_replace
	movq	8(%rsp), %rsi
	xorl	%edx, %edx
	movq	%rbp, %rdi
	movl	%eax, %r8d
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%eax, %eax
	testl	%r8d, %r8d
	sete	%al
	jmp	.L6385
	.p2align 4,,10
	.p2align 3
.L6388:
	xorl	%eax, %eax
.L6385:
	addq	$1816, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L6399:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.L6388
	movq	$8, 8(%rsp)
	jmp	.L6402
	.size	hrntx_file_cdx_membership, .-hrntx_file_cdx_membership
	.p2align 4
	.type	hrntx_file_open, @function
hrntx_file_open:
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
	call	hrntx_file_close
	movq	8(%rsp), %rsi
	testl	%eax, %eax
	jne	.L6430
	movl	%r12d, 1916(%rbp)
	xorl	%r10d, %r10d
	movl	$257, %r8d
	movq	$-100, %rdi
	movl	$524288, %edx
	.p2align 4
	.p2align 3
.L6429:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %rbx
	cmpq	$-4, %rax
	je	.L6429
	testq	%rax, %rax
	js	.L6430
	movl	$8, %r8d
	xorl	%esi, %esi
	movq	%rbx, %rdi
	movl	$2, %edx
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r14
	testq	%rax, %rax
	js	.L6489
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.L6482
	cmpl	$1, %r12d
	movq	%r14, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.L6482
	movq	%r8, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6439
	movq	%r14, 1896(%rbp)
	xorl	%r9d, %r9d
	movq	%r15, %rdi
	movq	%r14, %rsi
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
	jb	.L6440
	movq	$0, 1880(%rbp)
.L6441:
	movq	$0, 1896(%rbp)
.L6483:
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
	jns	.L6435
	.p2align 4
	.p2align 3
.L6432:
	movl	$7, %r10d
	jmp	.L6435
	.p2align 4,,10
	.p2align 3
.L6482:
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rsi, %rdx
.L6488:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r10d
	testq	%rax, %rax
	js	.L6432
.L6435:
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	je	.L6426
.L6430:
	movl	$7, %r10d
.L6426:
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
.L6489:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L6435
.L6439:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6432
	.p2align 4,,10
	.p2align 3
.L6440:
	movq	%rax, 1880(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L6441
	movq	1896(%rbp), %rdx
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jne	.L6442
	jmp	.L6443
	.p2align 4,,10
	.p2align 3
.L6490:
	movq	1880(%rbp), %rsi
.L6442:
	addq	%r8, %rsi
	subq	%r8, %rdx
	xorl	%eax, %eax
	movq	%rbx, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6444
	testq	%rax, %rax
	jle	.L6445
	addq	%rax, %r8
.L6444:
	movq	1896(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.L6490
.L6443:
	leaq	63(%rsp), %rsi
	.p2align 4
	.p2align 3
.L6446:
	xorl	%eax, %eax
	movq	%rbx, %rdi
	movl	$1, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r14
	cmpq	$-4, %rax
	je	.L6446
	testq	%rax, %rax
	jne	.L6491
	movq	1896(%rbp), %rsi
	testl	%r12d, %r12d
	jne	.L6492
	movl	16(%r13), %eax
	leaq	0(,%rax,8), %r14
	cmpq	$8388608, %rax
	ja	.L6487
	shrq	$10, %rsi
	addq	$7, %rax
	leaq	7(%rsi), %r15
	shrq	$3, %rax
	shrq	$3, %r15
	addq	%rax, %r15
	movq	%r15, %r10
.L6456:
	leaq	(%r10,%r14), %rsi
	movq	%rsi, 1904(%rbp)
	cmpq	$67108864, %rsi
	ja	.L6487
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movl	$9, %eax
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4095, %rax
	jb	.L6458
	movq	$0, 1888(%rbp)
.L6459:
	movq	$0, 1904(%rbp)
	jmp	.L6483
.L6491:
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6432
.L6445:
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6432
.L6487:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.L6435
	jmp	.L6432
.L6492:
	movq	1880(%rbp), %rdi
	leaq	64(%rsp), %rdx
	call	hrcdx_directory
	leaq	64(%rsp), %rdx
	testl	%eax, %eax
	movl	%eax, 1872(%rbp)
	je	.L6493
	movl	16(%r13), %r9d
	movl	%eax, %ecx
	movq	%rcx, %r14
	imulq	%r9, %r14
	salq	$3, %r14
	cmpq	$67108864, %r14
	ja	.L6487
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
	call	hrcdx_directory
	movl	44(%rsp), %r8d
	movq	16(%rsp), %r10
	cmpl	%eax, %r8d
	jne	.L6456
	movq	24(%rsp), %rcx
	leaq	76(%rsp), %rax
	movq	32(%rsp), %r9
	xorl	%esi, %esi
	movq	8(%rsp), %rdi
	salq	$4, %rcx
	addq	%rax, %rcx
.L6455:
	movl	(%rax), %edx
	addq	$16, %rax
	movzwl	12(%rdi,%rdx), %edx
	imulq	%r9, %rdx
	addq	%rdx, %rsi
	cmpq	%rax, %rcx
	jne	.L6455
	addq	%rsi, %r10
	jmp	.L6456
.L6458:
	movq	%rax, 1888(%rbp)
	testq	%rax, %rax
	je	.L6459
	testl	%r12d, %r12d
	je	.L6462
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_read_cdx
	movl	%eax, %r10d
.L6463:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	testl	%r10d, %r10d
	jne	.L6464
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L6426
	jmp	.L6432
.L6462:
	addq	%rax, %r14
	movq	1896(%rbp), %rdx
	movq	%rax, %r8
	movq	%r13, %rcx
	movq	1880(%rbp), %rsi
	movl	16(%r13), %r9d
	pushq	%r15
	movq	%rbp, %rdi
	pushq	%r14
	call	hrntx_open
	movl	%eax, %r10d
	popq	%rax
	popq	%rdx
	jmp	.L6463
.L6464:
	cmpl	$5, %r10d
	jne	.L6488
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$3, %r10d
	testq	%rax, %rax
	jns	.L6435
	jmp	.L6432
	.p2align 4,,10
	.p2align 3
.L6493:
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r14, %rdx
	jmp	.L6488
	.size	hrntx_file_open, .-hrntx_file_open
	.section	.rodata.str1.1
.LC197:
	.string	"table format not supported"
	.section	.rodata.str1.8
	.align 8
.LC198:
	.string	"hbc: DBF filename length outside supported range\n"
	.align 8
.LC199:
	.string	"hbc: DBF filename contains NUL\n"
	.align 8
.LC200:
	.string	"hbc: DBF open mode outside supported range\n"
	.align 8
.LC201:
	.string	"hbc: DBF alias longer than 63 characters\n"
	.align 8
.LC202:
	.string	"hbc: DBF alias already in use by another open workarea\n"
	.section	.rodata.str1.1
.LC203:
	.string	"hbc: DBF open rejected: "
	.section	.rodata.str1.8
	.align 8
.LC204:
	.string	"hbc: shared production CDX requires DBFCDX and a sibling path\n"
	.align 8
.LC205:
	.string	"hbc: shared production CDX snapshot lock conflict\n"
	.align 8
.LC206:
	.string	"hbc: shared production CDX DBF refresh failed\n"
	.align 8
.LC208:
	.string	"hbc: shared write with sibling NTX is not supported\n"
	.align 8
.LC209:
	.string	"hbc: shared production CDX invalid or missing\n"
	.align 8
.LC210:
	.string	"hbc: shared production CDX snapshot unlock failed\n"
	.align 8
.LC212:
	.string	"hbc: shared write with unmarked sibling CDX is not supported\n"
	.align 8
.LC213:
	.string	"hbc: DBF only 8 workareas are supported (USE NEW with all of them open)\n"
	.text
	.p2align 4
	.type	hrdbf_app_open_impl, @function
hrdbf_app_open_impl:
	pushq	%r15
	movq	%rdi, %r15
	movq	%rsi, %rdi
	pushq	%r14
	movq	%r8, %r14
	pushq	%r13
	movq	%rcx, %r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rbp
	pushq	%rbx
	subq	$4184, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$0, hrdbf_neterr(%rip)
	movq	4240(%rsp), %rsi
	movl	%eax, 12(%rsp)
	testq	%rdx, %rdx
	je	.L6495
	movl	$hrdbf_wa_tab+40, %ecx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L6497:
	cmpb	$0, (%rcx)
	je	.L6496
	addl	$1, %eax
	addq	$160912, %rcx
	cmpl	$8, %eax
	jne	.L6497
	movl	$.LC213, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6496:
	movl	%eax, hrdbf_wa_cur(%rip)
.L6495:
	leaq	-1(%rdi), %rax
	cmpq	$4094, %rax
	ja	.L6635
	xorl	%ebx, %ebx
	jmp	.L6499
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6576:
	movq	%rbp, %rbx
.L6499:
	movzbl	(%r15,%rbx), %eax
	testb	%al, %al
	je	.L6636
	leaq	1(%rbx), %rbp
	movb	%al, 80(%rsp,%rbx)
	cmpq	%rbp, %rdi
	jne	.L6576
	movq	%rsi, 4240(%rsp)
	movq	%r9, (%rsp)
	movb	$0, 80(%rsp,%rdi)
	call	hrdbf_app_clear_view
	xorl	%edi, %edi
	call	hrdbf_app_close_orders
	movl	hrdbf_wa_cur(%rip), %ecx
	xorl	%edx, %edx
	movq	(%rsp), %r9
	movq	4240(%rsp), %rsi
	imulq	$160912, %rcx, %r8
	leaq	hrdbf_wa_tab(%r8), %rax
	movq	$0, hrdbf_wa_tab+119232(%r8)
	movl	$0, 156344(%rax)
	movl	119216(%rax), %edi
	movq	$0, 119224(%rax)
	salq	$12, %rdi
	testq	%r13, %r13
	movb	$0, hrdbf_wa_tab+123576(%r8,%rdi)
	setne	%dl
	cmpq	$3, %r14
	movl	%edx, 119464(%rax)
	ja	.L6637
	xorl	%edx, %edx
	cmpq	$1, %r14
	seta	%dl
	xorl	%edi, %edi
	movl	%edx, 156352(%rax)
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L6503:
	movzbl	(%r15,%rax), %r8d
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %r8b
	cmove	%rax, %rdi
	cmpq	%rdx, %rbx
	jne	.L6503
	cmpq	%rbp, %rdi
	jnb	.L6504
	movq	%rdi, %rax
	jmp	.L6506
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6579:
	movq	%rdx, %rax
.L6506:
	cmpb	$46, (%r15,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbp
	cmpq	%rax, %rbx
	jne	.L6579
	imulq	$160912, %rcx, %rax
	movq	%rbp, hrdbf_wa_tab+123568(%rax)
	movl	$0, hrdbf_wa_tab+156348(%rax)
	testq	%rbp, %rbp
	je	.L6507
.L6574:
	imulq	$160912, %rcx, %r11
	movq	%rcx, %r10
	xorl	%eax, %eax
	salq	$12, %r10
	.p2align 6
	.p2align 4
	.p2align 3
.L6509:
	movzbl	(%r15,%rax), %edx
	leal	-97(%rdx), %ebx
	leal	-32(%rdx), %r8d
	cmpb	$26, %bl
	cmovb	%r8d, %edx
	movb	%dl, hrdbf_wa_tab+119468(%r11,%rax)
	movzbl	(%r15,%rax), %edx
	movb	%dl, hrdbf_app_data_stem(%r10,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.L6509
	movq	%rcx, %rax
	salq	$12, %rax
	movb	$0, hrdbf_app_data_stem(%rbp,%rax)
	testq	%r9, %r9
	je	.L6638
.L6511:
	xorl	%eax, %eax
	leaq	15(%rsp), %r8
	testq	%rsi, %rsi
	jne	.L6515
	jmp	.L6513
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L6517:
	cmpq	$63, %rax
	je	.L6518
.L6515:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %edi
	cmpb	$26, %r10b
	cmovb	%edi, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rax, %rsi
	jne	.L6517
.L6512:
	xorl	%edx, %edx
	xorl	%edi, %edi
	jmp	.L6525
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6521:
	addq	$1, %rdi
	addq	$160912, %rdx
	cmpq	$8, %rdi
	je	.L6639
.L6525:
	cmpq	%rcx, %rdi
	je	.L6521
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L6521
	cmpq	%rsi, hrdbf_wa_tab+156424(%rdx)
	jne	.L6521
	testq	%rsi, %rsi
	je	.L6522
	xorl	%eax, %eax
	leaq	16(%rsp), %rbx
	jmp	.L6524
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6640:
	addq	$1, %rax
	cmpq	%rax, %rsi
	je	.L6522
.L6524:
	movzbl	(%rbx,%rax), %r11d
	cmpb	%r11b, hrdbf_wa_tab+156356(%rax,%rdx)
	je	.L6640
	cmpq	%rsi, %rax
	jne	.L6521
.L6522:
	movl	$.LC202, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6639:
	testq	%rsi, %rsi
	je	.L6530
	imulq	$160912, %rcx, %rdi
	xorl	%eax, %eax
	leaq	16(%rsp), %rbx
	.p2align 5
	.p2align 4
	.p2align 3
.L6529:
	movzbl	(%rbx,%rax), %edx
	movb	%dl, hrdbf_wa_tab+156356(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L6529
.L6530:
	imulq	$160912, %rcx, %r15
	movl	%r14d, %edx
	movq	%rcx, (%rsp)
	leaq	hrdbf_wa_tab(%r15), %rbx
	movq	%rsi, 156424(%rbx)
	movq	%rbx, %rdi
	leaq	80(%rsp), %rsi
	call	hrdbf_file_open
	movq	(%rsp), %rcx
	testl	%eax, %eax
	je	.L6641
	testq	%r12, %r12
	je	.L6531
	testb	$1, 4248(%rsp)
	je	.L6531
	movl	hrdbf_open_conflict(%rip), %ebp
	testl	%ebp, %ebp
	je	.L6531
	movl	$0, 156352(%rbx)
	movl	12(%rsp), %eax
	movq	$0, 156424(%rbx)
	movl	$1, hrdbf_neterr(%rip)
	movl	%eax, hrdbf_wa_cur(%rip)
	xorl	%eax, %eax
.L6494:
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
.L6641:
	movq	%rcx, %rax
	salq	$12, %rax
	movb	$0, hrdbf_app_struct_path(%rax)
	cmpq	$1, %r14
	jbe	.L6539
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.L6540
	movl	119464(%rbx), %r11d
	testl	%r11d, %r11d
	je	.L6541
	leaq	4(%rbp), %r12
	cmpq	$4095, %r12
	jbe	.L6542
.L6541:
	cmpq	$2, %r14
	jne	.L6543
	imulq	$160912, %rcx, %rcx
	movl	$4, hrdbf_wa_tab+156344(%rcx)
.L6544:
	movl	$1, %eax
	jmp	.L6494
	.p2align 4,,10
	.p2align 3
.L6638:
	cmpq	%rbp, %rdi
	jnb	.L6513
	movq	%rbp, %rsi
	leaq	15(%rsp), %r8
	leaq	(%r15,%rdi), %r10
	xorl	%eax, %eax
	subq	%rdi, %rsi
	jmp	.L6514
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L6520:
	cmpq	$63, %rax
	je	.L6518
.L6514:
	movzbl	(%r10,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %edi
	cmpb	$26, %r9b
	cmovb	%edi, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rsi, %rax
	jne	.L6520
	jmp	.L6512
.L6540:
	cmpq	$3, %r14
	je	.L6642
.L6539:
	imulq	$160912, %rcx, %rax
	movl	hrdbf_wa_tab+119464(%rax), %esi
	testl	%esi, %esi
	je	.L6544
	leaq	4(%rbp), %rbx
	cmpq	$4095, %rbx
	ja	.L6544
	leaq	1(%rbp), %r9
.L6632:
	leaq	3(%rbp), %rax
	leaq	2(%rbp), %rdx
	movb	$46, 80(%rsp,%rbp)
	salq	$12, %rcx
	movb	$99, 80(%rsp,%r9)
	movb	$100, 80(%rsp,%rdx)
	movb	$120, 80(%rsp,%rax)
	xorl	%eax, %eax
	movb	$0, 80(%rsp,%rbx)
	.p2align 5
	.p2align 4
	.p2align 3
.L6565:
	movzbl	80(%rsp,%rax), %edx
	movb	%dl, hrdbf_app_struct_path(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rbx, %rdx
	jne	.L6565
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524288, %edx
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.L6566:
	movq	%r9, %rax
	leaq	80(%rsp), %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L6566
	cmpq	$-2, %rax
	je	.L6544
	cmpq	$-20, %rax
	je	.L6544
	testq	%rax, %rax
	js	.L6567
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6567:
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+156352(%r12), %ecx
	leaq	hrdbf_wa_tab(%r12), %rbp
	testl	%ecx, %ecx
	je	.L6568
	movl	$4, 156344(%rbp)
	jmp	.L6544
	.p2align 4,,10
	.p2align 3
.L6518:
	movl	$.LC201, %edi
	call	hrdbf_app_fail
.L6504:
	imulq	$160912, %rcx, %rax
	movq	%rbp, hrdbf_wa_tab+123568(%rax)
	movl	$0, hrdbf_wa_tab+156348(%rax)
	jmp	.L6574
.L6507:
	movq	%rcx, %rax
	salq	$12, %rax
	movb	$0, hrdbf_app_data_stem(%rax)
	testq	%r9, %r9
	jne	.L6511
.L6513:
	xorl	%esi, %esi
	jmp	.L6512
.L6642:
	leaq	4(%rbp), %rbx
	cmpq	$4095, %rbx
	ja	.L6544
	movl	$2020896302, 80(%rsp,%rbp)
	leaq	1(%rbp), %r9
	xorl	%r10d, %r10d
	movl	$257, %r12d
	movb	$0, 80(%rsp,%rbx)
	movq	$-100, %rdi
	movl	$524288, %edx
.L6558:
	movq	%r12, %rax
	leaq	80(%rsp), %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L6558
	cmpq	$-2, %rax
	je	.L6559
	cmpq	$-20, %rax
	je	.L6559
.L6634:
	testq	%r8, %r8
	js	.L6552
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6552:
	movl	$.LC208, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6542:
	pxor	%xmm0, %xmm0
	movdqa	.LC118(%rip), %xmm1
	movl	$37, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, 16(%rsp)
	leaq	16(%rsp), %rbx
	movl	$72, %r8d
	movaps	%xmm0, 32(%rsp)
	movups	%xmm1, 24(%rsp)
	.p2align 4
	.p2align 3
.L6545:
	movq	%r8, %rax
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6545
	testq	%rax, %rax
	js	.L6643
	movl	hrdbf_wa_cur(%rip), %r13d
	imulq	$160912, %r13, %rdx
	leaq	hrdbf_wa_tab(%rdx), %r15
	movq	%rdx, (%rsp)
	movq	%r15, %rdi
	call	hrdbf_file_refresh_locked
	movq	(%rsp), %rdx
	testl	%eax, %eax
	jne	.L6644
	movl	$2020896302, 80(%rsp,%rbp)
	leaq	1(%rbp), %r9
	movb	$0, 80(%rsp,%r12)
	cmpq	$3, %r14
	je	.L6645
	movl	$25699, %eax
	leaq	80(%rsp), %rsi
	movw	%ax, 81(%rsp,%rbp)
	movl	119216(%r15), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	movl	$1, %ecx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	movq	%r15, %rdx
	call	hrntx_file_open
	testl	%eax, %eax
	je	.L6572
	pxor	%xmm0, %xmm0
	movl	$37, %esi
	movl	$2, %r10d
	movdqa	.LC118(%rip), %xmm2
	movaps	%xmm0, 16(%rsp)
	movq	34032(%r15), %rdi
	movl	$72, %r8d
	movl	$4, 156344(%r15)
	movw	%r10w, 16(%rsp)
	movaps	%xmm0, 32(%rsp)
	movups	%xmm2, 24(%rsp)
.L6554:
	movq	%r8, %rax
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6554
.L6631:
	testq	%rax, %rax
	jns	.L6544
	movl	$.LC210, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6572:
	imulq	$160912, %r13, %rax
	movq	%r13, %rsi
	addq	$5, %rbp
	salq	$12, %rsi
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	salq	$12, %rcx
	addq	%rax, %rcx
	xorl	%eax, %eax
.L6553:
	movzbl	80(%rsp,%rax), %edx
	movb	%dl, hrdbf_app_struct_path(%rsi,%rax)
	movb	%dl, hrdbf_wa_tab+123576(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rbp, %rax
	jne	.L6553
	imulq	$160912, %r13, %rax
	pxor	%xmm0, %xmm0
	movl	$2, %r9d
	movdqa	.LC118(%rip), %xmm3
	movaps	%xmm0, 16(%rsp)
	movq	34032(%r15), %rdi
	movl	$37, %esi
	movl	$72, %r8d
	movw	%r9w, 16(%rsp)
	movl	$1, hrdbf_wa_tab+156344(%rax)
	movl	$1, hrdbf_wa_tab+119220(%rax)
	movaps	%xmm0, 32(%rsp)
	movups	%xmm3, 24(%rsp)
.L6556:
	movq	%r8, %rax
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6556
	jmp	.L6631
.L6559:
	movl	$25699, %r8d
	xorl	%r10d, %r10d
	movl	$257, %r12d
	movq	$-100, %rdi
	movw	%r8w, 80(%rsp,%r9)
	movl	$524288, %edx
.L6561:
	movq	%r12, %rax
	leaq	80(%rsp), %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L6561
	cmpq	$-2, %rax
	je	.L6562
	cmpq	$-20, %rax
	je	.L6562
	testq	%rax, %rax
	js	.L6563
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6563:
	movl	$.LC212, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6562:
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$160912, %rcx, %rax
	movl	hrdbf_wa_tab+119464(%rax), %edi
	testl	%edi, %edi
	je	.L6544
	jmp	.L6632
.L6568:
	movl	119216(%rbp), %edx
	movl	$1, %ecx
	leaq	80(%rsp), %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	movq	%rbp, %rdx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%r12,%rax), %rdi
	call	hrntx_file_open
	testl	%eax, %eax
	jne	.L6569
	movl	119216(%rbp), %edx
	xorl	%eax, %eax
	movl	$1, 156344(%rbp)
	movl	$1, 119220(%rbp)
	salq	$12, %rdx
	addq	%r12, %rdx
.L6570:
	movzbl	80(%rsp,%rax), %ecx
	movb	%cl, hrdbf_wa_tab+123576(%rdx,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	cmpq	%rbx, %rcx
	jne	.L6570
	jmp	.L6544
.L6645:
	xorl	%r10d, %r10d
	movl	$257, %r12d
	movl	$524288, %edx
	movq	$-100, %rdi
.L6549:
	movq	%r12, %rax
	leaq	80(%rsp), %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L6549
	cmpq	$-2, %rax
	je	.L6550
	cmpq	$-20, %rax
	jne	.L6634
.L6550:
	movl	hrdbf_wa_cur(%rip), %r13d
	movl	$25699, %edx
	leaq	80(%rsp), %rsi
	movw	%dx, 80(%rsp,%r9)
	imulq	$160912, %r13, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %ecx
	leaq	hrdbf_wa_tab(%rdx), %r15
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	movl	$1, %ecx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	movq	%r15, %rdx
	call	hrntx_file_open
	testl	%eax, %eax
	je	.L6572
	movl	$.LC209, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6636:
	movl	$.LC199, %edi
	call	hrdbf_app_fail
.L6569:
	movl	$3, 156344(%rbp)
	jmp	.L6544
.L6637:
	movl	$.LC200, %edi
	call	hrdbf_app_fail
.L6531:
	imulq	$160912, %rcx, %rcx
	leaq	hrdbf_wa_tab+32800(%r15), %r8
	cmpb	$0, hrdbf_wa_tab+34057(%rcx)
	je	.L6534
	leaq	hrdbf_wa_tab+34057(%r15), %r8
.L6534:
	cmpb	$0, (%r8)
	jne	.L6535
	subl	$2, %eax
	movl	$.LC197, %r8d
	cmpl	$6, %eax
	ja	.L6535
	movq	CSWTCH.2122(,%rax,8), %r8
.L6535:
	xorl	%edx, %edx
.L6536:
	addq	$1, %rdx
	cmpb	$0, .LC203(%rdx)
	jne	.L6536
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC203, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.L6537
.L6538:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.L6538
.L6537:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC144, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	call	hrdbf_app_exit
.L6644:
	movl	$.LC206, %edi
	call	hrdbf_app_fail
.L6635:
	movl	$.LC198, %edi
	call	hrdbf_app_fail
.L6543:
	movl	$.LC204, %edi
	call	hrdbf_app_fail
.L6643:
	movl	$.LC205, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_open_impl, .-hrdbf_app_open_impl
	.section	.rodata.str1.8
	.align 8
.LC214:
	.string	"hbc: shared CDX reload with unpublished changes\n"
	.align 8
.LC215:
	.string	"hbc: shared production CDX reload failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_reload_production, @function
hrdbf_app_reload_production:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movl	hrdbf_wa_cur(%rip), %r12d
	pushq	%rbp
	imulq	$160912, %r12, %rbp
	pushq	%rbx
	cmpl	$1, hrdbf_wa_tab+156344(%rbp)
	jne	.L6646
	leaq	hrdbf_wa_tab(%rbp), %rbx
	movl	119216(%rbx), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rbp,%rax), %rcx
	movl	36136(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.L6670
	salq	$12, %rdx
	movl	36100(%rcx), %r13d
	movl	36096(%rcx), %r14d
	leaq	hrdbf_wa_tab+34224(%rbp,%rax), %rdi
	leaq	hrdbf_wa_tab+123576(%rbp,%rdx), %rsi
	movl	$1, %ecx
	movq	%rbx, %rdx
	call	hrntx_file_open
	testl	%eax, %eax
	jne	.L6650
	movl	119216(%rbx), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	(%rax,%rbp), %rdi
	leaq	hrdbf_wa_tab(%rdi), %rdx
	movl	36096(%rdx), %esi
	cmpl	%r14d, %esi
	jne	.L6650
	cmpl	%r14d, %r13d
	jnb	.L6650
	movl	36140(%rdx), %r8d
	testl	%r8d, %r8d
	je	.L6653
	cmpl	$1, %esi
	jne	.L6671
.L6653:
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+119236(%r12), %edx
	leaq	hrdbf_wa_tab(%r12), %rax
	testl	%edx, %edx
	jne	.L6672
.L6646:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L6672:
	movq	24(%rax), %rdi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L6671:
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
	je	.L6658
	.p2align 5
	.p2align 4
	.p2align 3
.L6657:
	movzbl	34496(%rax,%rsi), %edx
	addq	$1, %rax
	movb	%dl, 34287(%rax)
	cmpq	%rdi, %rax
	jne	.L6657
.L6658:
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
	je	.L6656
	leaq	34584(%rbp,%rax), %rdi
	leaq	(%rsi,%rsi,2), %rsi
	addq	%rbx, %rax
	leaq	hrdbf_wa_tab(%rdx,%rdi), %rdx
	leaq	(%rax,%rsi,2), %rdi
	.p2align 6
	.p2align 4
	.p2align 3
.L6659:
	movzwl	(%rdx), %esi
	addq	$6, %rax
	addq	$6, %rdx
	movw	%si, 34370(%rax)
	movzwl	-4(%rdx), %esi
	movw	%si, 34372(%rax)
	movzbl	-2(%rdx), %esi
	movb	%sil, 34374(%rax)
	cmpq	%rdi, %rax
	jne	.L6659
.L6656:
	movq	%rcx, %rax
	imulq	$160912, %r12, %rdx
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	movl	%r13d, hrdbf_wa_tab+36100(%rax,%rdx)
	jmp	.L6653
.L6670:
	movl	$.LC214, %edi
	call	hrdbf_app_fail
.L6650:
	movl	$.LC215, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_reload_production, .-hrdbf_app_reload_production
	.p2align 4
	.globl	hrcdx_open_tag
	.type	hrcdx_open_tag, @function
hrcdx_open_tag:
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
	je	.L6673
	cmpb	$0, 40(%rcx)
	jne	.L6678
.L6673:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L6678:
	movl	%r11d, 24(%rsp)
	movq	%r10, 16(%rsp)
	movq	%rax, 8(%rsp)
	jmp	hrcdx_open_tag.part.0
	.size	hrcdx_open_tag, .-hrcdx_open_tag
	.p2align 4
	.globl	hrcdx_open
	.type	hrcdx_open, @function
hrcdx_open:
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
	je	.L6681
	cmpb	$0, 40(%rcx)
	jne	.L6687
	ret
	.p2align 4,,10
	.p2align 3
.L6687:
	subq	$16, %rsp
	pushq	$0
	pushq	40(%rsp)
	pushq	40(%rsp)
	call	hrcdx_open_tag.part.0
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L6681:
	ret
	.size	hrcdx_open, .-hrcdx_open
	.p2align 4
	.globl	hrcdx_build
	.type	hrcdx_build, @function
hrcdx_build:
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
	call	hrcdx_directory
	cmpl	$1, %eax
	jne	.L6689
	movl	12(%rsp), %esi
	xorl	%edx, %edx
	leaq	1024(%rsi), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L6690:
	movzbl	(%r14,%rdx), %eax
	movb	%al, (%r15,%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L6690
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
	jmp	hrcdx_build_tree
	.p2align 4,,10
	.p2align 3
.L6689:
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
	movq	(%rdi), %rax
	testq	%rax, %rax
	je	.L6747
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
	jne	.L6796
	movzwl	18(%rax), %ecx
	movq	$1, 288(%rsp)
	cmpl	$1, %ecx
	jbe	.L6718
	leaq	288(%rsp), %r13
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	movq	%r13, %r9
	movq	%r12, %rdx
	call	nxlayout
	testl	%eax, %eax
	je	.L6718
	movq	288(%rsp), %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	je	.L6718
	cmpl	$8, 128(%rbx)
	movl	16(%rbp), %r15d
	je	.L6793
	movzwl	30(%rbx), %eax
	salq	$4, %rax
	movzbl	75(%rax,%rbp), %eax
	cmpb	$64, %al
	je	.L6751
	cmpb	$84, %al
	je	.L6751
	movq	$0, 24(%rsp)
	cmpb	$78, %al
	jne	.L6721
.L6793:
	movzwl	28(%rbx), %eax
	imulq	%r15, %rax
	movq	%rax, 24(%rsp)
.L6721:
	movq	16(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
	movl	$9, %eax
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L6709
	testq	%r12, %r12
	je	.L6709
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L6724
	testq	%r15, %r15
	je	.L6724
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
	je	.L6730
	.p2align 5
	.p2align 4
	.p2align 3
.L6729:
	movzbl	(%rbx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L6729
.L6730:
	movq	144(%rbx), %xmm0
	movq	136(%rbx), %rax
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %ecx
	movq	%rax, 424(%rsp)
	movq	%xmm0, 432(%rsp)
	testl	%ecx, %ecx
	je	.L6728
	leaq	(%rcx,%rcx,2), %rcx
	movq	%rbx, %rax
	leaq	440(%rsp), %rdx
	leaq	(%rbx,%rcx,2), %r9
	.p2align 6
	.p2align 4
	.p2align 3
.L6733:
	movzwl	152(%rax), %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%cx, -6(%rdx)
	movzwl	148(%rax), %ecx
	movw	%cx, -4(%rdx)
	movzbl	150(%rax), %ecx
	movb	%cl, -2(%rdx)
	cmpq	%r9, %rax
	jne	.L6733
.L6728:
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
	call	hrntx_build
	popq	%rsi
	popq	%rdi
	movq	%rax, %r10
	testq	%rax, %rax
	jne	.L6797
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r12, %rdi
	movq	%r10, %rdx
	movq	%r8, %rax
.L6795:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%r8, %rax
	movq	%r15, %rdi
	movq	40(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
	.p2align 4
	.p2align 3
#NO_APP
.L6707:
	movl	$1, %eax
.L6693:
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
.L6796:
	cmpl	$1, 1872(%rbx)
	movq	1896(%rdi), %r15
	movq	1880(%rdi), %rdi
	ja	.L6696
	movl	128(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.L6696
	movl	36(%rbx), %r9d
	testl	%r9d, %r9d
	jne	.L6696
	movl	44(%rbx), %r8d
	testl	%r8d, %r8d
	jne	.L6696
	movl	200(%rbx), %esi
	testl	%esi, %esi
	jne	.L6696
	movq	$512, 72(%rsp)
	cmpq	$2047, %r15
	jbe	.L6707
	testl	$511, %r15d
	jne	.L6707
	movl	(%rdi), %eax
	cmpl	$1023, %eax
	jbe	.L6707
	testl	$511, %eax
	jne	.L6707
	leaq	-512(%r15), %rdx
	cmpq	%rax, %rdx
	jb	.L6707
	leaq	80(%rsp), %r13
	addq	%rax, %rdi
	movl	$10, %esi
	movq	%r13, %rdx
	movq	%rdi, 16(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L6707
	subq	$8, %rsp
	movl	$10, %ecx
	xorl	%edx, %edx
	movq	%r13, %rsi
	leaq	76(%rsp), %rax
	pushq	%rax
	movq	32(%rsp), %rdi
	leaq	88(%rsp), %r9
	leaq	304(%rsp), %r8
	call	cxkey
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	jne	.L6707
	movl	68(%rsp), %edi
	movq	%rdi, %rax
	cmpl	$1023, %edi
	jbe	.L6707
	testl	$511, %eax
	jne	.L6707
	subq	$1024, %r15
	cmpq	%rdi, %r15
	jb	.L6707
	movzwl	28(%rbx), %r8d
	leal	-1(%r8), %eax
	cmpl	$239, %eax
	ja	.L6718
	testq	%r12, %r12
	je	.L6749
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
	jbe	.L6704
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
.L6705:
	addq	%r9, %rax
	xorl	%edx, %edx
	divq	%r8
	addq	%rax, %rsi
	cmpq	$1, %rax
	ja	.L6705
	cmpq	$131072, %rsi
	ja	.L6718
.L6704:
	salq	$9, %rsi
	je	.L6718
.L6703:
	movl	$67107840, %eax
	subq	%rdi, %rax
	cmpq	%rsi, %rax
	jb	.L6718
	leaq	1024(%rdi,%rsi), %rsi
	movl	$9, %r15d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	%rsi, 24(%rsp)
	movl	$34, %r10d
	movq	%r15, %rax
	movl	$3, %edx
	movq	$-1, %r8
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 16(%rsp)
	cmpq	$-4095, %rax
	jnb	.L6709
	testq	%rax, %rax
	je	.L6709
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L6711
	testq	%r15, %r15
	je	.L6711
	movq	1896(%rbx), %rdx
	movq	1880(%rbx), %rsi
	pushq	%r9
	movq	%rbp, %r8
	pushq	16(%rsp)
	movq	32(%rsp), %rdi
	movq	%r15, %r9
	movq	%rbx, %rcx
	call	hrcdx_build
	popq	%r11
	movq	%rax, %r10
	popq	%rax
	testq	%r10, %r10
	jne	.L6713
	movl	$11, %r8d
	movq	16(%rsp), %rdi
	movq	24(%rsp), %rsi
	movq	%r10, %rdx
	movq	%r8, %rax
.L6794:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%r8, %rax
	movq	%r15, %rdi
	movq	%r12, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6707
	.p2align 4,,10
	.p2align 3
.L6696:
	leaq	288(%rsp), %r13
	movq	%r15, %rsi
	movq	%r13, %rdx
	call	hrcdx_directory
	movl	%eax, %r8d
	movl	$1, %eax
	cmpl	1872(%rbx), %r8d
	jne	.L6693
	leaq	208(%rbx), %rcx
	movq	%r13, %rdx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	cmpl	$1, %r8d
	movl	1876(%rbx), %r9d
	cmove	%rbx, %rcx
	call	hrntx_file_cdx_replace
	jmp	.L6693
	.p2align 4,,10
	.p2align 3
.L6718:
	movl	$4, %eax
	jmp	.L6693
	.p2align 4,,10
	.p2align 3
.L6747:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L6724:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	16(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6709:
	movl	$8, %eax
	jmp	.L6693
	.p2align 4,,10
	.p2align 3
.L6751:
	movq	%r15, %rax
	salq	$4, %rax
	addq	%r15, %rax
	movq	%rax, 24(%rsp)
	jmp	.L6721
.L6797:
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
	call	hrntx_open
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	movq	8(%rsp), %r10
	jne	.L6798
	movq	1880(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L6736
	movq	1896(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6736:
	movq	1888(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L6737
	movq	1904(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6737:
	movq	16(%rsp), %rsi
	leaq	4095(%r10), %rax
	andq	$-4096, %rax
	addq	$4095, %rsi
	andq	$-4096, %rsi
	cmpq	%rsi, %rax
	jnb	.L6738
	leaq	(%r12,%rax), %rdi
	subq	%rax, %rsi
	xorl	%edx, %edx
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6738:
	movl	200(%rbx), %eax
	testl	%eax, %eax
	jne	.L6799
.L6739:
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
	je	.L6744
	.p2align 5
	.p2align 4
	.p2align 3
.L6743:
	movzbl	(%rax,%r13), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L6743
.L6744:
	movq	224(%rsp), %xmm0
	movq	216(%rsp), %rax
	pshufd	$0xe5, %xmm0, %xmm4
	movd	%xmm4, %edx
	movq	%rax, 136(%rbx)
	movq	%xmm0, 144(%rbx)
	testl	%edx, %edx
	je	.L6745
	leaq	(%rdx,%rdx,2), %rdx
	leaq	152(%rbx), %rax
	leaq	0(%r13,%rdx,2), %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.L6746:
	movzwl	152(%r13), %edx
	addq	$6, %r13
	addq	$6, %rax
	movw	%dx, -6(%rax)
	movzwl	148(%r13), %edx
	movw	%dx, -4(%rax)
	movzbl	150(%r13), %edx
	movb	%dl, -2(%rax)
	cmpq	%rcx, %r13
	jne	.L6746
.L6745:
	movl	$1, 1912(%rbx)
	xorl	%eax, %eax
	jmp	.L6693
.L6798:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r12, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L6795
.L6799:
	xorl	%esi, %esi
	movq	%r13, %rdi
	movq	%r10, 8(%rsp)
	call	hrntx_reverse_view
	movq	8(%rsp), %r10
	jmp	.L6739
.L6749:
	movl	$512, %esi
	jmp	.L6703
.L6711:
	movq	16(%rsp), %rdi
	movq	24(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6709
.L6713:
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
	call	hrcdx_open_tag
	addq	$32, %rsp
	movq	8(%rsp), %r10
	testl	%eax, %eax
	je	.L6714
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L6794
.L6714:
	movq	1880(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L6715
	movq	1896(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6715:
	movq	1888(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L6716
	movq	1904(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L6716:
	movq	16(%rsp), %rax
	movq	%r13, %rsi
	movq	%rbx, %rdi
	movq	%r10, 1896(%rbx)
	movq	%r15, 1888(%rbx)
	movq	%rax, 1880(%rbx)
	movq	%r12, 1904(%rbx)
	call	hrntx_index_move
	jmp	.L6745
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata.str1.8
	.align 8
.LC216:
	.string	"hbc: DBF index rebuild failed\n"
	.align 8
.LC217:
	.string	"hbc: shared DBF index flush failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_rebuild_index, @function
hrdbf_app_rebuild_index:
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
	je	.L6807
	leaq	hrdbf_wa_tab(%r13), %r14
	leaq	hrdbf_wa_tab+34224(%r13), %rbx
	xorl	%ebp, %ebp
	leaq	hrdbf_wa_tab+123576(%r13), %r12
	jmp	.L6806
	.p2align 4,,10
	.p2align 3
.L6805:
	addl	$1, %ebp
	addq	$1920, %rbx
	addq	$4096, %r12
	cmpl	hrdbf_wa_tab+119220(%r13), %ebp
	jnb	.L6807
.L6806:
	movq	%r14, %rsi
	movq	%rbx, %rdi
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L6815
	cmpl	$3, hrdbf_wa_tab+34020(%r13)
	jne	.L6805
	movq	%r12, %rsi
	movq	%rbx, %rdi
	call	hrntx_file_flush
	testl	%eax, %eax
	je	.L6805
	movl	$.LC217, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L6807:
	imulq	$160912, %r15, %r15
	movl	hrdbf_wa_tab+119236(%r15), %edx
	leaq	hrdbf_wa_tab(%r15), %rax
	testl	%edx, %edx
	jne	.L6816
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
.L6816:
	movq	24(%rax), %rdi
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp	hrdbf_app_cursor_replant
.L6815:
	movl	$.LC216, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata.str1.8
	.align 8
.LC218:
	.string	"hbc: DBF maintenance index rebuild failed before DBF write\n"
	.align 8
.LC219:
	.string	"hbc: DBF maintenance index not writable\n"
	.text
	.p2align 4
	.type	hrdbf_app_maintenance_rebuild, @function
hrdbf_app_maintenance_rebuild:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movl	hrdbf_wa_cur(%rip), %ebp
	pushq	%rbx
	imulq	$160912, %rbp, %r13
	movl	hrdbf_wa_tab+119220(%r13), %eax
	testl	%eax, %eax
	je	.L6817
	movq	%rdi, %r14
	leaq	hrdbf_wa_tab+34224(%r13), %r12
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L6820:
	movq	%r14, %rsi
	movq	%r12, %rdi
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L6835
	movl	hrdbf_wa_tab+119220(%r13), %eax
	addl	$1, %ebx
	addq	$1920, %r12
	cmpl	%eax, %ebx
	jb	.L6820
	testl	%eax, %eax
	je	.L6817
	xorl	%r12d, %r12d
	movl	$257, %ebx
	movq	$-100, %r9
	movl	$3, %r13d
	.p2align 4
	.p2align 3
.L6825:
	imulq	$160912, %rbp, %rbp
	movq	%r12, %rax
	xorl	%r10d, %r10d
	salq	$12, %rax
	leaq	hrdbf_wa_tab+123576(%rbp,%rax), %rsi
	.p2align 4
	.p2align 3
.L6822:
	movq	%rbx, %rax
	movq	%r9, %rdi
	movl	$524290, %edx
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L6822
	testq	%rax, %rax
	js	.L6824
	xorl	%edx, %edx
	movq	%r13, %rax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6824
	movl	hrdbf_wa_cur(%rip), %ebp
	addq	$1, %r12
	imulq	$160912, %rbp, %rax
	cmpl	%r12d, hrdbf_wa_tab+119220(%rax)
	ja	.L6825
.L6817:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L6824:
	movl	$.LC219, %edi
	call	hrdbf_app_fail
.L6835:
	movl	$.LC218, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_maintenance_rebuild, .-hrdbf_app_maintenance_rebuild
	.section	.rodata.str1.8
	.align 8
.LC220:
	.string	"hbc: DBF import memo file handle invalid\n"
	.align 8
.LC221:
	.string	"hbc: DBF import memo publication failed; restore backup\n"
	.text
	.p2align 4
	.type	hrdbf_app_append_from_impl, @function
hrdbf_app_append_from_impl:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7073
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
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.L7074
.L6839:
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+34028(%rax), %r12d
	leaq	hrdbf_wa_tab(%rax), %rdx
	testl	%r12d, %r12d
	je	.L6840
	movl	hrdbf_wa_tab+34020(%rax), %r8d
	cmpl	$1, %r8d
	jne	.L6840
	movl	hrdbf_wa_tab+156344(%rax), %eax
	cmpl	$1, %eax
	ja	.L6840
	movq	32960(%rdx), %rdx
	testb	$1, 28(%rdx)
	je	.L6976
	testb	$1, %al
	je	.L6840
.L6976:
	imulq	$160912, %rbx, %rax
	movl	%r8d, 8(%rsp)
	movl	hrdbf_wa_tab+156348(%rax), %r11d
	testl	%r11d, %r11d
	jne	.L6840
	movq	hrdbf_wa_tab+156800(%rax), %r12
	testq	%r12, %r12
	jne	.L6840
	movl	hrdbf_wa_tab+156476(%rax), %r10d
	testl	%r10d, %r10d
	jne	.L6840
	call	hrdbf_app_has_unopened_sibling
	movl	%eax, 68(%rsp)
	testl	%eax, %eax
	jne	.L6840
	leaq	0(,%rbx,4), %rcx
	movl	8(%rsp), %r8d
	movq	%rbp, %rsi
	movq	%rbp, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.L6842:
	movl	156640(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L6840
	movl	156640(%rax), %edi
	testl	%edi, %edi
	jne	.L6840
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.L6842
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+119220(%rax), %r9d
	testl	%r9d, %r9d
	je	.L6843
	xorl	%edi, %edi
	.p2align 4
	.p2align 3
.L6847:
	movl	36140(%rsi), %eax
	testl	%eax, %eax
	je	.L6844
	movl	36096(%rsi), %ecx
	cmpl	$1, %ecx
	je	.L6845
	movq	%rsi, %rax
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jne	.L6846
	jmp	.L6844
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L7075:
	addl	$1, %edx
	addq	$208, %rax
	cmpl	%edx, %ecx
	je	.L6844
.L6846:
	movl	34472(%rax), %r10d
	testl	%r10d, %r10d
	je	.L7075
	.p2align 4
	.p2align 3
.L6840:
	xorl	%eax, %eax
.L6836:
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
.L7073:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L7074:
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	jne	.L6839
	jmp	.L6840
.L6845:
	movl	34264(%rsi), %r11d
	testl	%r11d, %r11d
	jne	.L6840
	.p2align 4
	.p2align 3
.L6844:
	addq	$1, %rdi
	addq	$1920, %rsi
	cmpq	%r9, %rdi
	jne	.L6847
.L6843:
	leaq	-1(%r13), %rax
	cmpq	$4094, %rax
	ja	.L6840
	movq	%r13, %rcx
	xorl	%edx, %edx
	jmp	.L6849
	.p2align 4,,10
	.p2align 3
.L7077:
	cmpb	$46, %al
	leaq	1(%rdx), %rax
	cmove	%rdx, %rcx
	cmpq	%rax, %r13
	je	.L7076
.L6959:
	movq	%rax, %rdx
.L6849:
	movzbl	(%r15,%rdx), %eax
	testb	%al, %al
	je	.L6840
	movb	%al, 432(%rsp,%rdx)
	cmpb	$47, %al
	je	.L6958
	cmpb	$92, %al
	jne	.L7077
.L6958:
	leaq	1(%rdx), %rax
	movq	%r13, %rcx
	cmpq	%rax, %r13
	jne	.L6959
.L7076:
	movzbl	-1(%r15,%r13), %eax
	cmpb	$47, %al
	je	.L6840
	cmpb	$92, %al
	je	.L6840
	cmpq	%r13, %rcx
	je	.L7078
	movq	%r13, %rax
	subq	%rcx, %rax
	cmpq	$4, %rax
	jne	.L6840
	movzbl	1(%r15,%rcx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %edx
	cmpb	$26, %sil
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.L6840
	movzbl	2(%r15,%rcx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %edx
	cmpb	$26, %sil
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.L6840
	movzbl	3(%r15,%rcx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.L6840
	movq	%r13, %r15
.L6851:
	xorl	%edx, %edx
	movl	$hrdbf_import_source, %edi
	movl	%r8d, 8(%rsp)
	leaq	432(%rsp), %rsi
	movb	$0, 432(%rsp,%r15)
	call	hrdbf_file_open
	movl	%eax, 64(%rsp)
	testl	%eax, %eax
	jne	.L6855
	movl	$1, %esi
	movl	$hrdbf_import_source, %edi
	call	hrdbf_transfer_plain_profile
	movl	8(%rsp), %r8d
	testl	%eax, %eax
	je	.L7079
.L6856:
	imulq	$160912, %rbx, %rax
	movq	hrdbf_wa_tab+32960(%rax), %rdi
	movq	hrdbf_import_source+32960(%rip), %rax
	movzbl	(%rax), %esi
	cmpb	%sil, (%rdi)
	jne	.L6855
	movabsq	$281474976645120, %rcx
	movq	32(%rbp), %rdx
	xorq	hrdbf_import_source+32(%rip), %rdx
	testq	%rcx, %rdx
	jne	.L6855
	movzbl	29(%rax), %eax
	cmpb	%al, 29(%rdi)
	jne	.L6855
	movzwl	36(%rbp), %esi
	testw	%si, %si
	je	.L6858
	xorl	%ecx, %ecx
	movl	$75, %edx
.L6860:
	movzbl	hrdbf_import_source(%rdx), %eax
	cmpb	%al, 0(%rbp,%rdx)
	jne	.L6857
	movl	%ecx, %eax
	addq	$4, %rax
	salq	$4, %rax
	movzwl	hrdbf_import_source+12(%rax), %r11d
	cmpw	%r11w, 12(%rbp,%rax)
	jne	.L6857
	movzwl	hrdbf_import_source+3(%rdx), %eax
	cmpw	%ax, 3(%rbp,%rdx)
	jne	.L6857
	leaq	-11(%rdx), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L6859:
	movzbl	hrdbf_import_source(%rax), %r11d
	cmpb	%r11b, 0(%rbp,%rax)
	jne	.L6857
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L6859
	addl	$1, %ecx
	addq	$16, %rdx
	cmpl	%ecx, %esi
	jne	.L6860
.L6858:
	movq	hrdbf_import_source+48(%rip), %r13
	testq	%r13, %r13
	je	.L6960
	leaq	-4(%r15), %rcx
	cmpq	$4, %r15
	je	.L6961
	xorl	%eax, %eax
	leaq	4528(%rsp), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L6863:
	movzbl	432(%rsp,%rax), %edx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L6863
.L6862:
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
	je	.L6855
	xorl	%r10d, %r10d
	leaq	4528(%rsp), %rsi
	movl	$257, %r13d
	movq	$-100, %rdi
	movl	$524288, %edx
.L6867:
	movq	%r13, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6867
	movq	%rax, %r9
	testq	%rax, %rax
	js	.L6855
	movl	$5, %r10d
	leaq	144(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r9, %rdi
	movq	%r10, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6870
	imulq	$160912, %rbx, %rax
	leaq	288(%rsp), %r12
	movq	%r12, %rsi
	movq	hrdbf_wa_tab+34048(%rax), %rdi
	movq	%r10, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6870
	movq	288(%rsp), %rax
	cmpq	%rax, 144(%rsp)
	je	.L7080
	movl	$3, %eax
	movq	%r9, %rdi
	movq	%rdx, %rsi
.L7072:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6857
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
	call	hrdbf_csv_reserve
	movq	8(%rsp), %rcx
	movl	16(%rsp), %r8d
	movq	304(%rsp), %rsi
	testl	%eax, %eax
	movq	288(%rsp), %r13
	movq	%rsi, 24(%rsp)
	je	.L7081
	movq	296(%rsp), %r12
	testq	%r15, %r15
	je	.L6861
	xorl	%eax, %eax
	leaq	0(%r13,%r12), %rsi
.L6878:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	%rax, %r15
	jne	.L6878
	addq	%r15, %r12
.L6861:
	movl	hrdbf_import_source+16(%rip), %ecx
	testl	%ecx, %ecx
	je	.L6965
	movl	hrdbf_app_set_del(%rip), %edi
	movzwl	hrdbf_import_source+32(%rip), %edx
	xorl	%r15d, %r15d
	xorl	%eax, %eax
	movzwl	hrdbf_import_source+34(%rip), %esi
	addq	hrdbf_import_source+32960(%rip), %rdx
	testl	%edi, %edi
	jne	.L6880
.L6879:
	addl	$1, %eax
	addl	$1, %r15d
	cmpl	%ecx, %eax
	jne	.L6879
.L6883:
	testl	%r15d, %r15d
	je	.L6966
	imulq	$160912, %rbx, %rax
	leaq	hrdbf_wa_tab(%rax), %rdi
	movl	hrdbf_wa_tab+16(%rax), %eax
	movq	%rdi, 32(%rsp)
	movl	%eax, %edx
	addl	%r15d, %edx
	movl	%edx, 104(%rsp)
	jc	.L6968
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
	ja	.L6968
	imulq	%rsi, %rax
	movq	32(%rsp), %rdi
	addq	%rcx, %rax
	movq	%rax, 56(%rsp)
	cmpq	%rax, 32968(%rdi)
	jb	.L6888
	movq	8(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 72(%rsp)
	movq	%rax, %rdi
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.L6888
	testq	%rdi, %rdi
	je	.L6888
	xorl	%eax, %eax
	cmpq	$0, 56(%rsp)
	movq	%rdi, 16(%rsp)
	movq	32(%rsp), %rcx
	je	.L6893
.L6890:
	movq	32960(%rcx), %rdx
	movq	72(%rsp), %rdi
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, 56(%rsp)
	jne	.L6890
.L6893:
	cmpl	$0, hrdbf_import_source+16(%rip)
	je	.L6892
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
.L6921:
	movzwl	hrdbf_import_source+34(%rip), %r8d
	movzwl	hrdbf_import_source+32(%rip), %edi
	imulq	%rax, %r8
	addq	%rdi, %r8
	addq	hrdbf_import_source+32960(%rip), %r8
	testl	%edx, %edx
	je	.L6894
	cmpb	$42, (%r8)
	leaq	1(%rax), %r12
	je	.L6895
.L6894:
	xorl	%edi, %edi
	cmpw	$0, hrdbf_wa_tab+34(%rbp)
	leaq	hrdbf_wa_tab(%rbp), %r12
	je	.L6899
	movq	56(%rsp), %r11
	movq	72(%rsp), %rbx
.L6896:
	movzbl	(%r8,%rdi), %r10d
	leaq	(%r11,%rdi), %r9
	addq	$1, %rdi
	movb	%r10b, (%r9,%rbx)
	movzwl	34(%r12), %r9d
	cmpq	%r9, %rdi
	jb	.L6896
.L6899:
	cmpq	$0, hrdbf_import_source+48(%rip)
	leaq	1(%rax), %r12
	jne	.L6897
.L6920:
	movzwl	hrdbf_wa_tab+34(%rbp), %eax
	addq	%rax, 56(%rsp)
.L6895:
	cmpl	hrdbf_import_source+16(%rip), %r12d
	movq	%r12, %rax
	jb	.L6921
	movq	%r15, %r12
	movl	32(%rsp), %r15d
	movq	%rcx, %rbp
	movq	%rsi, %rbx
.L6892:
	movq	72(%rsp), %rax
	movq	56(%rsp), %rsi
	movb	$26, (%rax,%rsi)
	imulq	$160912, %rbx, %rax
	leaq	hrdbf_wa_tab(%rax), %r14
	cmpq	%r12, hrdbf_wa_tab+32984(%rax)
	jnb	.L6922
	movl	$34, %r10d
	orq	$-1, %r8
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$9, %eax
	movl	$3, %edx
	movq	%r12, %rsi
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 32(%rsp)
	movq	%rax, %rdi
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.L6972
	testq	%rdi, %rdi
	je	.L6972
	movq	%rdi, %r14
	xorl	%eax, %eax
.L6923:
	movzbl	0(%r13,%rax), %edx
	movq	32(%rsp), %rdi
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%r12, %rax
	jne	.L6923
	movq	56(%rsp), %rsi
	cmpq	%rsi, 80(%rsp)
	je	.L6924
	movl	$hrdbf_import_source, %edi
	call	hrdbf_file_close
	jmp	.L7054
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6881:
	addl	$1, %eax
	addl	$1, %r15d
	addq	%rsi, %rdx
	cmpl	%eax, %ecx
	je	.L6883
.L6880:
	cmpb	$32, (%rdx)
	je	.L6881
	addl	$1, %eax
	addq	%rsi, %rdx
	cmpl	%ecx, %eax
	jne	.L6880
	jmp	.L6883
	.p2align 4,,10
	.p2align 3
.L7078:
	leaq	5(%rdx), %r15
	cmpq	$4095, %r15
	ja	.L6840
	movl	$1717724206, 432(%rsp,%rcx)
	jmp	.L6851
.L6855:
	movl	$hrdbf_import_source, %edi
	call	hrdbf_file_close
	testl	%eax, %eax
	je	.L6953
	movq	$0, 8(%rsp)
	xorl	%r14d, %r14d
	movq	$0, 16(%rsp)
.L6929:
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
	je	.L6935
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6936
.L6935:
	testq	%r14, %r14
	je	.L6938
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6936
.L6938:
	movslq	68(%rsp), %rax
	jmp	.L6836
.L7079:
	call	hrdbf_transfer_memo_profile
	movl	8(%rsp), %r8d
	testl	%eax, %eax
	jne	.L6856
.L6857:
	movl	$hrdbf_import_source, %edi
	call	hrdbf_file_close
.L6953:
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	jmp	.L6938
.L6960:
	movq	$0, 24(%rsp)
	xorl	%r12d, %r12d
	jmp	.L6861
.L6870:
	movl	$3, %eax
	movq	%r9, %rdi
	movq	%rdx, %rsi
.L7071:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L6857
.L6966:
	movl	$0, 64(%rsp)
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	movq	$0, 8(%rsp)
	movq	$0, 16(%rsp)
.L6875:
	movl	$hrdbf_import_source, %edi
	movl	%r8d, 32(%rsp)
	call	hrdbf_file_close
	movl	32(%rsp), %r8d
	testl	%eax, %eax
	je	.L6928
	testq	%r13, %r13
	je	.L6929
.L7054:
	movq	24(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L6929
.L6936:
	call	hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.L6928:
	testq	%r13, %r13
	je	.L6932
	movq	24(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6936
.L6932:
	testl	%r15d, %r15d
	movl	%r8d, %edx
	sete	%al
	xorl	$1, %edx
	andl	$1, %edx
	orl	%edx, %eax
	testb	%al, %al
	jne	.L7082
	movl	hrdbf_wa_cur(%rip), %r13d
	imulq	$160912, %r13, %rax
	movl	hrdbf_wa_tab+119220(%rax), %esi
	testl	%esi, %esi
	jne	.L7083
.L6940:
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	testq	%r14, %r14
	je	.L6941
	imulq	$160912, %rbx, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpb	$0, 34056(%rax)
	movq	32984(%rax), %r10
	je	.L7084
	movq	%r12, %r8
	movl	$2, %r15d
	cmpq	%r12, %r10
	jnb	.L7085
.L6948:
	imulq	$160912, %rbx, %r9
	movl	$18, %r13d
	addq	$hrdbf_wa_tab, %r9
	.p2align 4
	.p2align 3
.L6946:
	movq	%r8, %rdx
	movq	34048(%r9), %rdi
	leaq	(%r14,%r10), %rsi
	movq	%r13, %rax
	subq	%r10, %rdx
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L6943
	testq	%rax, %rax
	jle	.L6944
	cmpq	%rax, %rdx
	jb	.L6944
	addq	%rax, %r10
.L6943:
	cmpq	%r8, %r10
	jb	.L6946
	subl	$1, %r15d
	jne	.L6949
	imulq	$160912, %rbx, %r8
	movl	$11, %eax
	xorl	%edx, %edx
	addq	$hrdbf_wa_tab, %r8
	movq	32976(%r8), %rdi
	movq	32984(%r8), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L6936
	movq	%r14, 32976(%r8)
	movl	hrdbf_wa_cur(%rip), %r13d
	movq	%r12, 32984(%r8)
	movq	%r14, 48(%r8)
	movq	%r12, 56(%r8)
.L6941:
	imulq	$160912, %r13, %r13
	movl	64(%rsp), %ecx
	movq	8(%rsp), %rdx
	movq	%rbp, %rdi
	movq	16(%rsp), %rsi
	call	hrdbf_transfer_publish.isra.0
	movl	hrdbf_wa_tab+119220(%r13), %ecx
	testl	%ecx, %ecx
	jne	.L6950
.L6952:
	movl	$1, %eax
	jmp	.L6836
.L7085:
	movl	$1, %r15d
.L6949:
	xorl	%r10d, %r10d
	movl	$4, %r8d
	jmp	.L6948
.L7083:
	movl	$hrdbf_maintenance_view, %edi
	call	hrdbf_app_maintenance_rebuild
	jmp	.L6940
.L6950:
	call	hrdbf_app_maintenance_publish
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
	je	.L6952
	call	hrdbf_app_cursor_replant
	jmp	.L6952
.L6897:
	cmpw	$0, hrdbf_wa_tab+36(%rbp)
	movq	%r12, hrdbf_import_source+24(%rip)
	je	.L6920
	movq	%r12, 112(%rsp)
	movq	96(%rsp), %rbx
	movq	%r15, %r12
	xorl	%r14d, %r14d
	movl	%edx, 108(%rsp)
	movq	%rbp, %r15
	movq	%rcx, 40(%rsp)
	movq	%rsi, 48(%rsp)
	jmp	.L6919
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L6900:
	movzwl	hrdbf_wa_tab+36(%r15), %eax
	addq	$1, %r14
	addq	$16, %rbx
	cmpq	%rax, %r14
	jnb	.L7086
.L6919:
	cmpb	$77, 11(%rbx)
	jne	.L6900
	leaq	4528(%rsp), %rdx
	leal	1(%r14), %esi
	movl	$hrdbf_import_source, %edi
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L7064
	movq	4592(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L6903
	movq	4536(%rsp), %rax
	movq	%rax, 88(%rsp)
	movq	hrdbf_wa_tab+32960(%r15), %rax
	cmpb	$-11, (%rax)
	je	.L7087
	movl	0(%r13), %ecx
	leal	-1(%rcx), %eax
	movl	%ecx, 128(%rsp)
	cmpl	$2097151, %eax
	ja	.L7064
	movl	%ecx, %eax
	salq	$9, %rax
	movq	%rax, 136(%rsp)
	cmpq	%r12, %rax
	jb	.L7064
	cmpq	$1073741822, %rax
	ja	.L7064
	movl	$1073741822, %esi
	subq	%rax, %rsi
	cmpq	%rdx, %rsi
	jb	.L7064
	leaq	2(%rdx,%rax), %rax
	movq	%rax, 144(%rsp)
	leaq	513(%rdx), %rax
	shrq	$9, %rax
	addl	%eax, %ecx
	movl	%ecx, 132(%rsp)
.L6905:
	movq	144(%rsp), %rbp
	movq	24(%rsp), %rax
	leaq	288(%rsp), %rdi
	movq	%r13, 288(%rsp)
	movq	%rdx, 120(%rsp)
	movq	%rbp, %rsi
	movq	%r12, 296(%rsp)
	subq	%r12, %rsi
	movq	%rax, 304(%rsp)
	call	hrdbf_csv_reserve
	movq	304(%rsp), %rdi
	movq	288(%rsp), %r13
	movq	%rdi, 24(%rsp)
	testl	%eax, %eax
	je	.L7064
	movq	296(%rsp), %rsi
	movq	120(%rsp), %rdx
	leaq	0(%r13,%rbp), %rcx
	cmpq	%rbp, %rsi
	leaq	0(%r13,%rsi), %rax
	jnb	.L6916
	movq	%rcx, %rsi
	subq	%rax, %rsi
	andb	$1, %sil
	je	.L6915
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.L6916
.L6915:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rcx, %rax
	jne	.L6915
.L6916:
	movq	hrdbf_wa_tab+32960(%r15), %rax
	movl	132(%rsp), %r8d
	movq	136(%rsp), %rsi
	cmpb	$-11, (%rax)
	movl	%r8d, %ecx
	je	.L6913
	movq	88(%rsp), %r8
	xorl	%eax, %eax
	addq	%r13, %rsi
.L6914:
	movzbl	(%r8,%rax), %edi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L6914
	movw	$6682, -2(%r13,%rbp)
	movl	%ecx, 0(%r13)
.L6917:
	movl	128(%rsp), %eax
	movq	%rbp, %r12
.L6903:
	movq	72(%rsp), %rsi
	movq	56(%rsp), %rdi
	movl	%eax, %edx
	addq	%rsi, %rdi
	movq	%rbx, %rsi
	call	hrdbf_write_memo_ptr
	testl	%eax, %eax
	je	.L6900
.L7064:
	movl	32(%rsp), %r15d
	movq	40(%rsp), %rbp
	movq	48(%rsp), %rbx
.L6954:
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	jmp	.L6875
.L6968:
	movq	$0, 8(%rsp)
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	movq	$0, 16(%rsp)
	jmp	.L6875
.L7081:
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 8(%rsp)
	movq	$0, 16(%rsp)
	jmp	.L6875
.L6965:
	xorl	%edi, %edi
	xorl	%r9d, %r9d
	xorl	%r10d, %r10d
	xorl	%r12d, %r12d
	movl	%edi, 64(%rsp)
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	%r9, 8(%rsp)
	movq	%r10, 16(%rsp)
	jmp	.L6875
.L6888:
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	movq	%rcx, 16(%rsp)
	jmp	.L6875
.L6961:
	xorl	%ecx, %ecx
	jmp	.L6862
.L7087:
	leaq	128(%rsp), %rcx
	pushq	%r11
	movq	%r12, %rsi
	movq	%r13, %rdi
	leaq	152(%rsp), %rax
	pushq	%rax
	leaq	152(%rsp), %r9
	leaq	148(%rsp), %r8
	movq	%rdx, 136(%rsp)
	call	fpt_plan
	popq	%rbp
	popq	%rdx
	testl	%eax, %eax
	movq	120(%rsp), %rdx
	je	.L6905
	jmp	.L7064
.L7086:
	movq	%r15, %rbp
	movl	108(%rsp), %edx
	movq	%r12, %r15
	movq	40(%rsp), %rcx
	movq	48(%rsp), %rsi
	movq	112(%rsp), %r12
	jmp	.L6920
.L6944:
	movl	$.LC221, %edi
	call	hrdbf_app_fail
.L7080:
	movq	296(%rsp), %rax
	movq	%r9, %rdi
	movq	%rdx, %rsi
	cmpq	%rax, 152(%rsp)
	movl	$3, %eax
	jne	.L7072
	jmp	.L7071
.L6913:
	movq	88(%rsp), %rcx
	movq	%r13, %rdi
	call	fpt_fill
	jmp	.L6917
.L6924:
	movl	104(%rsp), %esi
	movq	72(%rsp), %rdi
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.L6975
	movq	32(%rsp), %r9
	movq	%r12, %r8
.L6956:
	movq	8(%rsp), %rdx
	movq	72(%rsp), %rsi
	movq	%r14, %rcx
	movl	$hrdbf_maintenance_view, %edi
	movq	%r9, 32(%rsp)
	call	hrdbf_open_memo
	xorl	%r8d, %r8d
	movq	32(%rsp), %r14
	testl	%eax, %eax
	sete	%r8b
	jmp	.L6875
.L7084:
	movl	$.LC220, %edi
	call	hrdbf_app_fail
.L6972:
	xorl	%r8d, %r8d
	xorl	%r14d, %r14d
	jmp	.L6875
.L6922:
	movq	56(%rsp), %rdi
	cmpq	%rdi, 80(%rsp)
	jne	.L6954
	movl	104(%rsp), %esi
	movq	72(%rsp), %rdi
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.L6954
	movq	32984(%r14), %r8
	xorl	%r12d, %r12d
	movq	32976(%r14), %r14
	xorl	%r9d, %r9d
	jmp	.L6956
.L7082:
	movl	%r8d, 68(%rsp)
	jmp	.L6929
.L6975:
	xorl	%r8d, %r8d
	jmp	.L6875
	.size	hrdbf_app_append_from_impl, .-hrdbf_app_append_from_impl
	.section	.rodata.str1.8
	.align 8
.LC222:
	.string	"hbc: DBF maintenance image too large\n"
	.align 8
.LC223:
	.string	"hbc: DBF maintenance allocation failed\n"
	.align 8
.LC224:
	.string	"hbc: DBF maintenance prospective image invalid\n"
	.align 8
.LC225:
	.string	"hbc: DBF maintenance write failed; restore backup\n"
	.align 8
.LC226:
	.string	"hbc: DBF maintenance snapshot release failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_compact, @function
hrdbf_app_compact:
	pushq	%r15
	movl	%edi, %r15d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %r12d
	call	hrdbf_app_maintenance_guard
	imulq	$160912, %r12, %rax
	movzwl	hrdbf_wa_tab+32(%rax), %r14d
	testl	%r15d, %r15d
	jne	.L7126
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	16(%rdx), %esi
	testl	%esi, %esi
	je	.L7126
	movq	32960(%rdx), %rax
	movzwl	34(%rdx), %edi
	xorl	%ebp, %ebp
	addq	%r14, %rax
	movq	%rax, %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L7094:
	xorl	%ecx, %ecx
	cmpb	$32, (%rdx)
	sete	%cl
	addl	$1, %eax
	addq	%rdi, %rdx
	addl	%ecx, %ebp
	cmpl	%esi, %eax
	jne	.L7094
	movl	%ebp, %eax
	imulq	%rdi, %rax
	addq	%rax, %r14
	leaq	1(%r14), %r13
	cmpq	$1073741824, %r13
	jbe	.L7092
	movl	$.LC222, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7126:
	leaq	1(%r14), %r13
	xorl	%ebp, %ebp
.L7092:
	movl	$9, %ebx
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
	movq	%rbx, %rax
	movq	%r13, %rsi
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %rbx
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L7096
	testq	%rbx, %rbx
	je	.L7096
	imulq	$160912, %r12, %rcx
	xorl	%eax, %eax
	xorl	%esi, %esi
	cmpw	$0, hrdbf_wa_tab+32(%rcx)
	leaq	hrdbf_wa_tab(%rcx), %rdx
	je	.L7098
	.p2align 5
	.p2align 4
	.p2align 3
.L7097:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	movzwl	32(%rdx), %esi
	addq	$1, %rax
	cmpq	%rsi, %rax
	jb	.L7097
.L7098:
	testl	%r15d, %r15d
	jne	.L7099
	imulq	$160912, %r12, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+16(%rax), %eax
	testl	%eax, %eax
	je	.L7099
	xorl	%r9d, %r9d
	.p2align 4
	.p2align 3
.L7104:
	movzwl	34(%rdx), %ecx
	movzwl	32(%rdx), %r8d
	movq	%rcx, %rax
	imulq	%r9, %rax
	addq	%rax, %r8
	movq	32960(%rdx), %rax
	movzbl	(%rax,%r8), %eax
	cmpb	$42, %al
	je	.L7100
	testq	%rcx, %rcx
	je	.L7101
	movb	%al, (%rbx,%rsi)
	movzwl	34(%rdx), %ecx
	movl	$1, %eax
	cmpq	$1, %rcx
	jbe	.L7101
	.p2align 6
	.p2align 4
	.p2align 3
.L7102:
	movq	32960(%rdx), %rcx
	addq	%r8, %rcx
	movzbl	(%rcx,%rax), %edi
	leaq	(%rsi,%rax), %rcx
	addq	$1, %rax
	movb	%dil, (%rcx,%rbx)
	movzwl	34(%rdx), %ecx
	cmpq	%rcx, %rax
	jb	.L7102
.L7101:
	addq	%rcx, %rsi
.L7100:
	addq	$1, %r9
	cmpl	16(%rdx), %r9d
	jb	.L7104
.L7099:
	movb	$26, (%rbx,%rsi)
	cmpq	%r14, %rsi
	jne	.L7106
	movl	%ebp, %esi
	movq	%rbx, %rdi
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.L7106
	imulq	$160912, %r12, %r12
	movq	%r13, %rdx
	movq	%rbx, %rsi
	movl	$hrdbf_maintenance_view, %edi
	leaq	hrdbf_wa_tab(%r12), %r14
	movq	32976(%r14), %rcx
	movq	32984(%r14), %r8
	call	hrdbf_open_memo
	testl	%eax, %eax
	jne	.L7106
	movl	$hrdbf_maintenance_view, %edi
	call	hrdbf_app_maintenance_rebuild
	movq	%r13, %rdx
	movq	%rbx, %rsi
	movq	%r14, %rdi
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.L7129
	movq	32960(%r14), %rdi
	movq	32968(%r14), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L7130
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
	jmp	hrdbf_app_maintenance_publish
	.p2align 4,,10
	.p2align 3
.L7096:
	movl	$.LC223, %edi
	call	hrdbf_app_fail
.L7106:
	movl	$.LC224, %edi
	call	hrdbf_app_fail
.L7129:
	movl	$.LC225, %edi
	call	hrdbf_app_fail
.L7130:
	movl	$.LC226, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_compact, .-hrdbf_app_compact
	.section	.rodata.str1.8
	.align 8
.LC227:
	.string	"hbc: DBF memo creation path is invalid\n"
	.align 8
.LC228:
	.string	"hbc: DBF memo creation path contains NUL\n"
	.align 8
.LC230:
	.string	"hbc: DBF and memo paths must differ\n"
	.align 8
.LC231:
	.string	"hbc: DBF memo auxiliary creation failed and its incomplete file could not be removed\n"
	.align 8
.LC232:
	.string	"hbc: DBF memo auxiliary creation failed (new files only)\n"
	.align 8
.LC233:
	.string	"hbc: DBF memo table creation failed and rollback could not remove all new files\n"
	.align 8
.LC234:
	.string	"hbc: DBF memo table creation failed (new files only)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_creatememo
	.type	hrdbf_app_creatememo, @function
hrdbf_app_creatememo:
	pushq	%r12
	leaq	-1(%rsi), %rax
	pushq	%rbp
	pushq	%rbx
	subq	$8192, %rsp
	cmpq	$4090, %rax
	ja	.L7132
	cmpb	$47, -1(%rdi,%rsi)
	je	.L7132
	movq	%rdx, %rbx
	movq	%rcx, %rbp
	xorl	%eax, %eax
	jmp	.L7133
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L7152:
	movq	%rdx, %rax
.L7133:
	movzbl	(%rdi,%rax), %edx
	testb	%dl, %dl
	je	.L7159
	movb	%dl, (%rsp,%rax)
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rsi
	jne	.L7152
	movb	$0, (%rsp,%rdx)
	movq	%rdx, %rcx
	.p2align 4
	.p2align 3
.L7139:
	movq	%rcx, %rdi
	subq	$1, %rcx
	movzbl	(%rsp,%rcx), %esi
	cmpb	$47, %sil
	je	.L7135
	cmpb	$46, %sil
	je	.L7160
	testq	%rcx, %rcx
	jne	.L7139
.L7135:
	leaq	2(%rax), %rdi
	addq	$3, %rax
.L7142:
	xorl	%ecx, %ecx
	leaq	4096(%rsp), %r12
	.p2align 5
	.p2align 4
	.p2align 3
.L7145:
	movzbl	(%rsp,%rcx), %esi
	movb	%sil, (%r12,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rdx
	jne	.L7145
.L7146:
	movl	$29794, %ecx
	movb	$46, 4096(%rsp,%rdx)
	movl	$hrdbf_app_empty_memo, %esi
	movb	$100, 4096(%rsp,%rdi)
	movq	%r12, %rdi
	movw	%cx, 4096(%rsp,%rax)
	movb	$0, 4100(%rsp,%rdx)
	movl	$512, %edx
	call	hrdbf_app_create_new
	cmpl	$-1, %eax
	je	.L7161
	testl	%eax, %eax
	je	.L7162
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	%rsp, %rdi
	call	hrdbf_app_create_new
	movl	%eax, %r8d
	cmpl	$1, %eax
	je	.L7148
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpl	$-1, %r8d
	je	.L7154
	testq	%rax, %rax
	js	.L7154
	movl	$.LC234, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7154:
	movl	$.LC233, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7148:
	addq	$8192, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L7160:
	subq	%rcx, %rdx
	leaq	1(%rdi), %rax
	cmpq	$4, %rdx
	jne	.L7138
	cmpb	$100, (%rsp,%rdi)
	je	.L7163
.L7138:
	movq	%rcx, %rdx
	testq	%rcx, %rcx
	jne	.L7142
	leaq	4096(%rsp), %r12
	jmp	.L7146
.L7163:
	cmpb	$98, (%rsp,%rax)
	jne	.L7138
	cmpb	$116, 2(%rsp,%rdi)
	jne	.L7138
	movl	$.LC230, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7159:
	movl	$.LC228, %edi
	call	hrdbf_app_fail
.L7132:
	movl	$.LC227, %edi
	call	hrdbf_app_fail
.L7162:
	movl	$.LC232, %edi
	call	hrdbf_app_fail
.L7161:
	movl	$.LC231, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_creatememo, .-hrdbf_app_creatememo
	.section	.rodata.str1.1
.LC235:
	.string	"hbc: DBF/NTX close failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_close
	.type	hrdbf_app_close, @function
hrdbf_app_close:
	movl	hrdbf_callback_mode(%rip), %eax
	pushq	%rbx
	testl	%eax, %eax
	jne	.L7168
	call	hrdbf_app_clear_view
	xorl	%edi, %edi
	call	hrdbf_app_close_orders
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rbx
	leaq	hrdbf_wa_tab(%rbx), %r10
	movq	%r10, %rdi
	call	hrdbf_file_close
	movq	$0, hrdbf_wa_tab+119232(%rbx)
	movq	$0, hrdbf_wa_tab+119224(%rbx)
	movl	%eax, %edx
	movl	hrdbf_wa_tab+119216(%rbx), %eax
	movl	$0, hrdbf_wa_tab+156344(%rbx)
	movl	$0, hrdbf_wa_tab+156352(%rbx)
	salq	$12, %rax
	movb	$0, hrdbf_wa_tab+123576(%rbx,%rax)
	movq	$0, hrdbf_wa_tab+156424(%rbx)
	testl	%edx, %edx
	jne	.L7169
	popq	%rbx
	ret
.L7168:
	call	hrdbf_app_no_callback.part.0
.L7169:
	movl	$.LC235, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_close, .-hrdbf_app_close
	.p2align 4
	.globl	hrdbf_app_close_all
	.type	hrdbf_app_close_all, @function
hrdbf_app_close_all:
	pushq	%rbx
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.L7177
	.p2align 4
	.p2align 3
.L7171:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbf_app_close
	cmpl	$8, %ebx
	jne	.L7171
	movl	$0, hrdbf_wa_cur(%rip)
	popq	%rbx
	ret
.L7177:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_close_all, .-hrdbf_app_close_all
	.p2align 4
	.globl	hrdbf_app_neterr
	.type	hrdbf_app_neterr, @function
hrdbf_app_neterr:
	movl	hrdbf_neterr(%rip), %eax
	testq	%rdi, %rdi
	js	.L7179
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7181
	xorl	%edx, %edx
	testq	%rdi, %rdi
	setne	%dl
	movl	%edx, hrdbf_neterr(%rip)
.L7179:
	ret
.L7181:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_neterr, .-hrdbf_app_neterr
	.p2align 4
	.globl	hrdbf_app_alias_stage
	.type	hrdbf_app_alias_stage, @function
hrdbf_app_alias_stage:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7190
	cmpq	$63, %rsi
	ja	.L7184
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L7186
	.p2align 5
	.p2align 4
	.p2align 3
.L7185:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.L7185
.L7186:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.L7190:
	call	hrdbf_app_no_callback.part.0
.L7184:
	movl	$.LC201, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_alias_stage, .-hrdbf_app_alias_stage
	.section	.rodata.str1.8
	.align 8
.LC236:
	.string	"hbc: DBF driver must be DBFNTX or DBFCDX\n"
	.text
	.p2align 4
	.globl	hrdbf_app_driver_mode
	.type	hrdbf_app_driver_mode, @function
hrdbf_app_driver_mode:
	call	hrdbf_driver_mode
	cmpl	$-1, %eax
	je	.L7193
	cltq
	ret
.L7193:
	movl	$.LC236, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_driver_mode, .-hrdbf_app_driver_mode
	.section	.rodata.str1.8
	.align 8
.LC237:
	.string	"hbc: RddSetDefault allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_rdddefault
	.type	hrdbf_app_rdddefault, @function
hrdbf_app_rdddefault:
	pushq	%rbx
	movq	%rdx, %r10
	call	hrdbf_driver_mode
	movl	%eax, %ebx
	cmpl	$1, %eax
	jbe	.L7201
.L7195:
	movl	hrdbf_default_cdx(%rip), %eax
	movl	$.LC12, %edi
	movl	$6, %esi
	testl	%eax, %eax
	movl	$.LC13, %eax
	cmovne	%rax, %rdi
	call	*%r10
	testq	%rax, %rax
	je	.L7202
	cmpl	$1, %ebx
	jbe	.L7203
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L7203:
	movl	%ebx, hrdbf_default_cdx(%rip)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L7201:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	je	.L7195
	call	hrdbf_app_no_callback.part.0
.L7202:
	movl	$.LC237, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rdddefault, .-hrdbf_app_rdddefault
	.section	.rodata.str1.8
	.align 8
.LC238:
	.string	"hbc: DBF driver mode outside supported range\n"
	.text
	.p2align 4
	.globl	hrdbf_app_open
	.type	hrdbf_app_open, @function
hrdbf_app_open:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	testl	%r9d, %r9d
	jne	.L7212
	movl	hrdbf_app_stage_set(%rip), %eax
	xorl	%r9d, %r9d
	movl	$0, hrdbf_app_stage_set(%rip)
	testl	%eax, %eax
	movl	$hrdbf_app_stage, %eax
	cmovne	%rax, %r9
	movq	hrdbf_app_stage_len(%rip), %rax
	movq	$0, hrdbf_app_stage_len(%rip)
	cmpq	$2, %rcx
	ja	.L7213
	xorl	%r10d, %r10d
	testq	%rax, %rax
	pushq	$0
	cmove	%r10, %r9
	movl	hrdbf_default_cdx(%rip), %r10d
	cmpq	$2, %rcx
	pushq	%rax
	cmove	%r10, %rcx
	call	hrdbf_app_open_impl
	addq	$24, %rsp
	ret
.L7212:
	call	hrdbf_app_no_callback.part.0
.L7213:
	movl	$.LC238, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_open, .-hrdbf_app_open
	.section	.rodata.str1.8
	.align 8
.LC239:
	.string	"hbc: HrDbTryUseArea requires NEW\n"
	.text
	.p2align 4
	.globl	hrdbf_app_try_open
	.type	hrdbf_app_try_open, @function
hrdbf_app_try_open:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	testl	%r9d, %r9d
	jne	.L7223
	movl	hrdbf_app_stage_set(%rip), %eax
	xorl	%r9d, %r9d
	movl	$0, hrdbf_app_stage_set(%rip)
	testl	%eax, %eax
	movl	$hrdbf_app_stage, %eax
	cmovne	%rax, %r9
	movq	hrdbf_app_stage_len(%rip), %rax
	movq	$0, hrdbf_app_stage_len(%rip)
	cmpq	$2, %rcx
	ja	.L7224
	testq	%rdx, %rdx
	je	.L7225
	xorl	%r10d, %r10d
	testq	%rax, %rax
	pushq	$1
	cmove	%r10, %r9
	movl	hrdbf_default_cdx(%rip), %r10d
	cmpq	$2, %rcx
	pushq	%rax
	cmove	%r10, %rcx
	call	hrdbf_app_open_impl
	addq	$24, %rsp
	ret
.L7223:
	call	hrdbf_app_no_callback.part.0
.L7225:
	movl	$.LC239, %edi
	call	hrdbf_app_fail
.L7224:
	movl	$.LC238, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_try_open, .-hrdbf_app_try_open
	.section	.rodata.str1.8
	.align 8
.LC240:
	.string	"hbc: DBF SELECT outside the 8 supported workareas\n"
	.align 8
.LC241:
	.string	"hbc: DBF SELECT 0 with all 8 supported workareas open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7236
	testq	%rdi, %rdi
	jne	.L7228
	movl	$hrdbf_wa_tab+40, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.L7230:
	cmpb	$0, (%rdx)
	je	.L7229
	addl	$1, %eax
	addq	$160912, %rdx
	cmpl	$8, %eax
	jne	.L7230
	movl	$.LC241, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7228:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.L7237
	leal	-1(%rdi), %eax
.L7229:
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.L7236:
	call	hrdbf_app_no_callback.part.0
.L7237:
	movl	$.LC240, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select, .-hrdbf_app_select
	.p2align 4
	.globl	hrdbf_app_alias_area
	.type	hrdbf_app_alias_area, @function
hrdbf_app_alias_area:
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	jmp	.L7245
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L7239:
	addl	$1, %r10d
	addq	$160912, %rcx
	cmpl	$8, %r10d
	je	.L7251
.L7245:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L7239
	cmpq	%rsi, hrdbf_wa_tab+156424(%rcx)
	jne	.L7239
	testq	%rsi, %rsi
	je	.L7240
	xorl	%edx, %edx
	jmp	.L7243
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L7252:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.L7240
.L7243:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+156356(%rdx,%rcx)
	je	.L7252
	cmpq	%rdx, %rsi
	jne	.L7239
.L7240:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.L7251:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata.str1.8
	.align 8
.LC242:
	.string	"hbc: DBF SELECT: alias is not open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.type	hrdbf_app_select_alias, @function
hrdbf_app_select_alias:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7256
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L7257
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.L7256:
	call	hrdbf_app_no_callback.part.0
.L7257:
	movl	$.LC242, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select_alias, .-hrdbf_app_select_alias
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.type	hrdbf_app_alias_enter, @function
hrdbf_app_alias_enter:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7264
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L7258
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L7258:
	ret
.L7264:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_alias_enter, .-hrdbf_app_alias_enter
	.p2align 4
	.globl	hrdbf_app_selected
	.type	hrdbf_app_selected, @function
hrdbf_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.size	hrdbf_app_selected, .-hrdbf_app_selected
	.p2align 4
	.globl	hrdbf_app_used
	.type	hrdbf_app_used, @function
hrdbf_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata.str1.1
.LC243:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC244:
	.string	"hbc: DBF alias string allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_alias
	.type	hrdbf_app_alias, @function
hrdbf_app_alias:
	subq	$8, %rsp
	movq	%rsi, %rax
	testq	%rdi, %rdi
	jne	.L7268
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.L7275
.L7273:
	xorl	%esi, %esi
	movl	$.LC243, %edi
.L7270:
	call	*%rax
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L7276
	movl	$4, %esi
	addq	$8, %rsp
	movq	%rsi, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L7268:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.L7273
	imulq	$160912, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.L7273
.L7275:
	movq	156424(%rdi), %rsi
	addq	$156356, %rdi
	jmp	.L7270
.L7276:
	movl	$.LC244, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.L7277
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7280
	xorl	%edx, %edx
	testq	%rdi, %rdi
	setne	%dl
	movl	%edx, hrdbf_app_set_del(%rip)
.L7277:
	ret
.L7280:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata.str1.8
	.align 8
.LC245:
	.string	"hbc: unsupported DBF filter expression\n"
	.text
	.p2align 4
	.globl	hrdbf_app_filter
	.type	hrdbf_app_filter, @function
hrdbf_app_filter:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7292
	movl	hrdbf_wa_cur(%rip), %r13d
	movq	%rsi, %rbx
	imulq	$160912, %r13, %r12
	cmpb	$0, hrdbf_wa_tab+40(%r12)
	leaq	hrdbf_wa_tab(%r12), %rsi
	je	.L7293
	movq	%rdi, %rbp
	movq	%rbx, %rcx
	leaq	hrdbf_wa_tab+156432(%r12), %rdi
	movq	%rbp, %rdx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7284
	xorl	%eax, %eax
	testq	%rbx, %rbx
	je	.L7286
	.p2align 5
	.p2align 4
	.p2align 3
.L7285:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+156808(%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L7285
.L7286:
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
.L7292:
	call	hrdbf_app_no_callback.part.0
.L7284:
	movl	$.LC245, %edi
	call	hrdbf_app_fail
.L7293:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_filter, .-hrdbf_app_filter
	.section	.rodata.str1.8
	.align 8
.LC246:
	.string	"hbc: DBF filter requires a non-null code pointer\n"
	.align 8
.LC247:
	.string	"hbc: DBF filter text exceeds storage limit\n"
	.text
	.p2align 4
	.globl	hrdbf_app_filter_block_text
	.type	hrdbf_app_filter_block_text, @function
hrdbf_app_filter_block_text:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7308
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L7309
	testq	%rdi, %rdi
	je	.L7310
	cmpq	$4096, %rdx
	ja	.L7298
	testq	%rsi, %rsi
	jne	.L7303
	testq	%rdx, %rdx
	jne	.L7298
.L7301:
	imulq	$160912, %r8, %rax
	movq	%rdx, hrdbf_wa_tab+160904(%rax)
	movl	$0, hrdbf_wa_tab+156476(%rax)
	movq	%rdi, hrdbf_wa_tab+156800(%rax)
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L7303:
	testq	%rdx, %rdx
	je	.L7301
	imulq	$160912, %r8, %r9
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L7302:
	movzbl	(%rsi,%rax), %ecx
	movb	%cl, hrdbf_wa_tab+156808(%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L7302
	jmp	.L7301
.L7298:
	movl	$.LC247, %edi
	call	hrdbf_app_fail
.L7310:
	movl	$.LC246, %edi
	call	hrdbf_app_fail
.L7309:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L7308:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_filter_block_text, .-hrdbf_app_filter_block_text
	.p2align 4
	.globl	hrdbf_app_filter_block
	.type	hrdbf_app_filter_block, @function
hrdbf_app_filter_block:
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	hrdbf_app_filter_block_text
	movl	$1, %eax
	ret
	.size	hrdbf_app_filter_block, .-hrdbf_app_filter_block
	.p2align 4
	.globl	hrdbf_app_ordcondset
	.type	hrdbf_app_ordcondset, @function
hrdbf_app_ordcondset:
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
	jne	.L7335
	movl	hrdbf_wa_cur(%rip), %r12d
	movq	%rdx, %r14
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L7318
	movq	%rsi, %rbx
	cmpq	$200, %rsi
	ja	.L7318
	movq	%rsp, %r8
	testq	%r13, %r13
	je	.L7317
	movl	119464(%rdx), %r9d
	testl	%r9d, %r9d
	je	.L7318
	testq	%rsi, %rsi
	jne	.L7318
	movl	34028(%rdx), %edi
	testl	%edi, %edi
	je	.L7318
	movl	156352(%rdx), %esi
	testl	%esi, %esi
	jne	.L7318
.L7319:
	imulq	$160912, %r12, %rsi
	xorl	%ecx, %ecx
	movq	%rbp, %rdx
	movq	%r8, %rdi
	addq	$hrdbf_wa_tab, %rsi
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7318
	.p2align 4
	.p2align 3
.L7322:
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
	jmp	.L7312
	.p2align 4,,10
	.p2align 3
.L7317:
	movl	34028(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.L7336
	.p2align 4
	.p2align 3
.L7318:
	xorl	%eax, %eax
.L7312:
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
.L7336:
	movl	156352(%rdx), %eax
	testl	%eax, %eax
	jne	.L7318
	testq	%rsi, %rsi
	je	.L7319
	movq	%rbp, %rax
	leaq	(%rsi,%rbp), %rdx
	jmp	.L7320
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L7338:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L7337
.L7320:
	cmpb	$0, (%rax)
	jne	.L7338
	jmp	.L7318
	.p2align 4,,10
	.p2align 3
.L7337:
	imulq	$160912, %r12, %r15
	movq	%rbx, %rcx
	movq	%rbp, %rdx
	movq	%r8, %rdi
	leaq	hrdbf_wa_tab(%r15), %rsi
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7318
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L7321:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+119264(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L7321
	jmp	.L7322
.L7335:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordcondset, .-hrdbf_app_ordcondset
	.p2align 4
	.globl	hrdbf_app_order_clear
	.type	hrdbf_app_order_clear, @function
hrdbf_app_order_clear:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7342
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L7343
	xorl	%edi, %edi
	cmpl	$1, 156344(%rdx)
	sete	%dil
	jmp	hrdbf_app_close_orders
.L7342:
	call	hrdbf_app_no_callback.part.0
.L7343:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7347
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L7348
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 119232(%rdx)
	ret
.L7347:
	call	hrdbf_app_no_callback.part.0
.L7348:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L7351
	movl	119232(%rdx), %eax
	ret
.L7351:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L7354
	movq	24(%rdx), %rax
	ret
.L7354:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_valtype_pos
	.type	hrdbf_app_valtype_pos, @function
hrdbf_app_valtype_pos:
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	-1(%rdi), %r8
	imulq	$10057, %rcx, %rax
	leaq	3(%rax,%rdi), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
	leal	-66(%rax), %edx
	cmpb	$7, %dl
	ja	.L7356
	movl	$145, %esi
	movl	$hrdbf_app_vt_n, %eax
	btq	%rdx, %rsi
	jnc	.L7358
.L7357:
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.L7356:
	cmpb	$64, %al
	jne	.L7361
.L7360:
	movl	$hrdbf_app_vt_t, %eax
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.L7361:
	cmpb	$61, %al
	je	.L7360
.L7358:
	imulq	$10057, %rcx, %rax
	addq	%r8, %rax
	salq	$4, %rax
	addq	$hrdbf_wa_tab+75, %rax
	jmp	.L7357
	.size	hrdbf_app_valtype_pos, .-hrdbf_app_valtype_pos
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L7364
	movl	16(%rdx), %eax
	ret
.L7364:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_reccount
	.type	hrdbf_app_reccount, @function
hrdbf_app_reccount:
	movl	hrdbf_wa_cur(%rip), %eax
	xorl	%edx, %edx
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L7365
	movl	hrdbf_wa_tab+16(%rax), %edx
.L7365:
	movq	%rdx, %rax
	ret
	.size	hrdbf_app_reccount, .-hrdbf_app_reccount
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L7370
	movzwl	36(%rdx), %eax
	ret
.L7370:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7379
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpb	$0, 40(%rax)
	movl	119216(%rax), %ecx
	je	.L7380
	movl	$0, 119232(%rax)
	movl	16(%rax), %esi
	testq	%rdi, %rdi
	jle	.L7374
	xorl	%eax, %eax
	cmpq	%rdi, %rsi
	jb	.L7374
.L7375:
	imulq	$160912, %rdx, %rdx
	movb	%al, hrdbf_wa_tab+39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdx)
	movq	%rcx, %rax
	salq	$4, %rax
	movq	%rdi, hrdbf_wa_tab+24(%rdx)
	subq	%rcx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rdx,%rax)
	je	.L7376
	movl	hrdbf_wa_tab+119236(%rdx), %eax
	testl	%eax, %eax
	jne	.L7381
.L7376:
	addq	$8, %rsp
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.L7374:
	leaq	1(%rsi), %rdi
	movl	$1, %eax
	jmp	.L7375
	.p2align 4,,10
	.p2align 3
.L7381:
	call	hrdbf_app_cursor_replant
	addq	$8, %rsp
	jmp	hrdbf_app_sync_relation
.L7380:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L7379:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.section	.rodata.str1.8
	.align 8
.LC248:
	.string	"hbc: DBF relation child order changed or unsupported\n"
	.align 8
.LC249:
	.string	"hbc: invalid numeric relation key\n"
	.text
	.p2align 4
	.type	hrdbf_app_sync_relation, @function
hrdbf_app_sync_relation:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7407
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
.L7394:
	movl	hrdbf_wa_tab+156640(%rbp,%rbx,4), %r9d
	movq	$0, 40(%rsp)
	testl	%r9d, %r9d
	je	.L7384
	cmpb	$0, 40(%r15)
	je	.L7385
	movq	%r15, %rdx
	movl	%r9d, %esi
	movq	%r13, %rdi
	call	hrdbf_app_relation_shape
	testl	%eax, %eax
	je	.L7385
	movq	hrdbf_wa_tab+24(%rbp), %rax
	movl	%ebx, %ecx
	testq	%rax, %rax
	je	.L7387
	movl	hrdbf_wa_tab+16(%rbp), %esi
	cmpq	%rax, %rsi
	jb	.L7387
	cmpb	$0, hrdbf_wa_tab+39(%rbp)
	jne	.L7387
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
	je	.L7387
	cmpb	$78, 11(%rsi)
	je	.L7410
	movzbl	12(%rsi), %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	%ebx, hrdbf_wa_cur(%rip)
	call	hrdbf_app_seek
	jmp	.L7390
	.p2align 4,,10
	.p2align 3
.L7387:
	xorl	%edi, %edi
	movl	%ecx, hrdbf_wa_cur(%rip)
	call	hrdbf_app_goto
.L7390:
	movl	%r12d, hrdbf_wa_cur(%rip)
.L7384:
	addq	$1, %rbx
	addq	$160912, %r15
	cmpq	$8, %rbx
	jne	.L7394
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
.L7407:
	ret
	.p2align 4,,10
	.p2align 3
.L7410:
	movq	8(%rsp), %rax
	leaq	40(%rsp), %rdx
	movq	%r9, 16(%rsp)
	movl	%ebx, 28(%rsp)
	leaq	4(%rax,%r9), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	call	hrdbf_number
	movq	16(%rsp), %r9
	movl	28(%rsp), %ecx
	testl	%eax, %eax
	jne	.L7411
	movl	119236(%r15), %eax
	movq	40(%rsp), %rsi
	movl	%ebx, hrdbf_wa_cur(%rip)
	testl	%eax, %eax
	je	.L7392
	movl	119216(%r15), %edx
	imulq	$160912, %rcx, %rcx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rcx)
	je	.L7392
	imulq	$10057, %r14, %rax
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	leaq	4(%rax,%r9), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+13(%rax), %edi
	salq	$8, %rdi
	orq	$12, %rdi
	call	hrdbf_app_seek_dyn
	jmp	.L7390
	.p2align 4,,10
	.p2align 3
.L7392:
	movq	%rsi, %rdi
	call	hrdbf_app_goto
	jmp	.L7390
.L7385:
	movl	$.LC248, %edi
	call	hrdbf_app_fail
.L7411:
	movl	$.LC249, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_sync_relation, .-hrdbf_app_sync_relation
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7415
	call	hrdbf_app_raw_top
	addq	$8, %rsp
	jmp	hrdbf_app_sync_relation
.L7415:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_top, .-hrdbf_app_top
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L7430
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rbp
	leaq	hrdbf_wa_tab(%rbp), %r10
	cmpb	$0, 40(%r10)
	movl	119216(%r10), %r11d
	je	.L7431
	movl	$0, 119232(%r10)
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.L7432
	movl	hrdbf_app_set_del(%rip), %edi
	testl	%edi, %edi
	jne	.L7433
	movl	%r11d, %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rbp,%rax), %r9
	cmpq	$0, 34224(%r9)
	je	.L7424
	movl	119236(%r10), %edx
	testl	%edx, %edx
	je	.L7424
	movl	34248(%r9), %edx
	testl	%edx, %edx
	leal	-1(%rdx), %eax
	movl	$0, %edx
	cmove	%rdx, %rax
	movq	%rax, 119224(%r10)
	call	hrdbf_app_order_sync
	movl	34248(%r9), %eax
	testl	%eax, %eax
	sete	38(%r10)
.L7420:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.L7424:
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
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.L7432:
	movl	$1, %edi
	call	hrdbf_app_view_edge
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.L7433:
	movl	16(%r10), %edi
	movq	%rdi, %rdx
	jmp	.L7423
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L7435:
	movzwl	34(%r10), %eax
	movzwl	32(%r10), %esi
	leaq	-1(%rdx), %rcx
	imulq	%rcx, %rax
	addq	(%r10), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.L7434
	movq	%rcx, %rdx
.L7423:
	testq	%rdx, %rdx
	jne	.L7435
	imulq	$160912, %rbx, %rbx
	addq	$1, %rdi
	movl	$257, %ecx
	movq	%rdi, hrdbf_wa_tab+24(%rbx)
	movw	%cx, hrdbf_wa_tab+38(%rbx)
	jmp	.L7420
	.p2align 4,,10
	.p2align 3
.L7434:
	xorl	%esi, %esi
	movq	%rdx, 24(%r10)
	movw	%si, hrdbf_wa_tab+38(%rbp)
	jmp	.L7420
.L7430:
	call	hrdbf_app_no_callback.part.0
.L7431:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_bottom, .-hrdbf_app_bottom
	.p2align 4
	.globl	hrdbf_app_ordskipunique
	.type	hrdbf_app_ordskipunique, @function
hrdbf_app_ordskipunique:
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
	jne	.L7496
	movl	%r12d, %r14d
	imulq	$160912, %r14, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rsi
	je	.L7438
	movl	119236(%rsi), %r8d
	testl	%r8d, %r8d
	je	.L7438
	movl	119216(%rsi), %r12d
	movq	%r12, %rdx
	salq	$4, %rdx
	subq	%r12, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rcx
	movq	34224(%rcx), %rbx
	testq	%rbx, %rbx
	je	.L7438
	movq	%rdi, %r13
	testq	%rdi, %rdi
	je	.L7438
	movl	34248(%rcx), %r15d
	movq	119224(%rsi), %r8
	cmpq	%r8, %r15
	movq	%r8, %rbp
	cmovbe	%r15, %rbp
	cmpb	$0, 39(%rsi)
	je	.L7497
.L7439:
	xorl	%ebx, %ebx
.L7442:
	imulq	$160912, %r14, %rax
	addq	$hrdbf_wa_tab, %rax
	movl	$0, 119232(%rax)
	testq	%r13, %r13
	jle	.L7446
	cmpq	%r15, %r8
	jnb	.L7445
	movl	119240(%rax), %eax
	testl	%eax, %eax
	je	.L7447
.L7445:
	cmpq	%r15, %rbp
	jnb	.L7460
	movq	%r12, %r13
	imulq	$160912, %r14, %r14
	salq	$4, %r13
	subq	%r12, %r13
	salq	$7, %r13
	.p2align 4
	.p2align 3
.L7451:
	testq	%rbx, %rbx
	je	.L7452
	leaq	hrdbf_wa_tab(%r13,%r14), %rsi
.L7453:
	movq	34240(%rsi), %rax
	movzwl	34252(%rsi), %edx
	movq	34224(%rsi), %rdi
	movl	4(%rax,%rbp,8), %ecx
	testq	%rdx, %rdx
	je	.L7489
	xorl	%eax, %eax
	addq	%rdi, %rcx
	jmp	.L7455
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L7498:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L7489
.L7455:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rbx,%rax)
	je	.L7498
.L7452:
	movq	%rbp, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.L7494
	addq	$1, %rbp
	cmpq	%rbp, %r15
	jne	.L7451
.L7460:
	xorl	%esi, %esi
	movq	%r15, %rdi
	call	hrdbf_app_view_place
.L7450:
	call	hrdbf_app_sync_relation
	.p2align 4
	.p2align 3
.L7438:
	xorl	%eax, %eax
.L7436:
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
.L7497:
	movl	119240(%rsi), %edi
	testl	%edi, %edi
	je	.L7440
	movl	36140(%rcx), %ecx
	leaq	16(%rsp), %rbx
	movq	%r8, 8(%rsp)
	leaq	hrdbf_wa_tab+34224(%rax,%rdx), %rdi
	movl	24(%rsi), %edx
	testl	%ecx, %ecx
	movq	%rbx, %rcx
	je	.L7441
	call	cxencode
	movq	8(%rsp), %r8
	jmp	.L7442
	.p2align 4,,10
	.p2align 3
.L7489:
	addq	$1, %rbp
	cmpq	%rbp, %r15
	jne	.L7453
	jmp	.L7460
.L7440:
	cmpq	%r15, %r8
	jb	.L7444
	movl	$0, 119232(%rsi)
	xorl	%ebx, %ebx
	testq	%r13, %r13
	jg	.L7445
	.p2align 4
	.p2align 3
.L7446:
	testq	%rbp, %rbp
	je	.L7468
	movq	%r12, %r13
	salq	$4, %r13
	subq	%r12, %r13
	imulq	$160912, %r14, %r12
	salq	$7, %r13
	.p2align 4
	.p2align 3
.L7449:
	subq	$1, %rbp
	testq	%rbx, %rbx
	je	.L7461
	leaq	hrdbf_wa_tab(%r13,%r12), %rsi
.L7462:
	movq	34240(%rsi), %rax
	movzwl	34252(%rsi), %edx
	movq	34224(%rsi), %rdi
	movl	4(%rax,%rbp,8), %ecx
	testq	%rdx, %rdx
	je	.L7463
	xorl	%eax, %eax
	addq	%rdi, %rcx
	jmp	.L7464
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L7499:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L7463
.L7464:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rbx,%rax)
	je	.L7499
.L7461:
	movq	%rbp, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.L7494
	testq	%rbp, %rbp
	jne	.L7449
.L7468:
	imulq	$160912, %r14, %r12
	xorl	%edi, %edi
	call	hrdbf_app_view_edge
	movb	$1, hrdbf_wa_tab+38(%r12)
	jmp	.L7450
	.p2align 4,,10
	.p2align 3
.L7463:
	testq	%rbp, %rbp
	je	.L7468
	subq	$1, %rbp
	jmp	.L7462
	.p2align 4,,10
	.p2align 3
.L7494:
	xorl	%esi, %esi
	movq	%rbp, %rdi
	call	hrdbf_app_view_place
	call	hrdbf_app_sync_relation
	movl	$1, %eax
	jmp	.L7436
.L7444:
	movq	34240(%rcx), %rax
	movl	4(%rax,%rbp,8), %eax
	movl	$0, 119232(%rsi)
	addq	%rax, %rbx
	testq	%r13, %r13
	jle	.L7446
.L7447:
	addq	$1, %rbp
	jmp	.L7445
.L7441:
	call	nxrecord_key
	movq	8(%rsp), %r8
	testl	%eax, %eax
	jne	.L7442
	jmp	.L7439
.L7496:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordskipunique, .-hrdbf_app_ordskipunique
	.p2align 4
	.type	hrdbf_app_seek_miss_end, @function
hrdbf_app_seek_miss_end:
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %r9d
	movl	24(%rdi), %edx
	movq	%rdi, %r10
	imulq	$160912, %r9, %rax
	leaq	hrdbf_wa_tab(%rax), %r11
	movq	%rdx, hrdbf_wa_tab+119224(%rax)
	movl	$0, hrdbf_wa_tab+119232(%rax)
	call	hrdbf_app_order_sync
	movl	119464(%r11), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L7501
	movl	24(%r10), %eax
	testl	%eax, %eax
	sete	%al
.L7501:
	imulq	$160912, %r9, %r9
	movb	%al, hrdbf_wa_tab+38(%r9)
	addq	$8, %rsp
	jmp	hrdbf_app_sync_relation
	.size	hrdbf_app_seek_miss_end, .-hrdbf_app_seek_miss_end
	.section	.rodata.str1.8
	.align 8
.LC251:
	.string	"hbc: DBF index seek requires an open index\n"
	.text
	.p2align 4
	.type	hrdbf_app_seek_encoded, @function
hrdbf_app_seek_encoded:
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
	je	.L7539
	leaq	hrdbf_wa_tab(%rdx,%rax), %rbp
	cmpq	$0, 34224(%rbp)
	je	.L7507
	leaq	hrdbf_wa_tab(%rdx), %r11
	movl	119236(%r11), %r8d
	testl	%r8d, %r8d
	je	.L7507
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
	call	hrntx_seek
	movq	8(%rsp), %r11
	movl	%eax, %r14d
	movq	%r14, 119224(%r11)
	call	hrdbf_app_view_active
	testl	%eax, %eax
	je	.L7540
	movzwl	34252(%rbp), %edx
	movl	34248(%rbp), %edi
	cmpq	%r15, %rdx
	cmovbe	%rdx, %r15
	cmpq	%rdi, %r14
	jnb	.L7527
	.p2align 4
	.p2align 3
.L7522:
	movq	34240(%rbp), %rax
	movq	34224(%rbp), %r8
	movl	4(%rax,%r14,8), %ecx
	testq	%r15, %r15
	je	.L7512
	xorl	%eax, %eax
	addq	%r8, %rcx
	jmp	.L7514
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L7541:
	addq	$1, %rax
	cmpq	%rax, %r15
	je	.L7512
.L7514:
	movzbl	(%rbx,%rax), %esi
	cmpb	%sil, (%rcx,%rax)
	je	.L7541
	testq	%r13, %r13
	je	.L7542
.L7512:
	movq	%r14, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.L7543
	testq	%r12, %r12
	je	.L7519
	testq	%r14, %r14
	je	.L7544
	subq	$1, %r14
.L7521:
	movl	34248(%rbp), %edi
	cmpq	%rdi, %r14
	jb	.L7522
	movl	hrdbf_wa_cur(%rip), %r9d
.L7511:
	imulq	$160912, %r9, %rax
	xorl	%ebx, %ebx
	movq	%r14, hrdbf_wa_tab+119224(%rax)
	xorl	%eax, %eax
	jmp	.L7510
	.p2align 4,,10
	.p2align 3
.L7540:
	movslq	44(%rsp), %rbx
	movq	(%rsp), %r9
	movq	%rbx, %rax
.L7510:
	imulq	$160912, %r9, %r10
	movl	%eax, hrdbf_wa_tab+119232(%r10)
	addq	$hrdbf_wa_tab, %r10
	call	hrdbf_app_order_sync
	movl	119464(%r10), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L7524
	movq	16(%rsp), %rdx
	imulq	$160912, (%rsp), %r15
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34248(%rax,%r15), %eax
	testl	%eax, %eax
	sete	%al
.L7524:
	imulq	$160912, %r9, %r9
	movb	%al, hrdbf_wa_tab+38(%r9)
	call	hrdbf_app_sync_relation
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
.L7519:
	addq	$1, %r14
	jmp	.L7521
.L7543:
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
	jnb	.L7529
	movq	34224(%rax), %r8
	movq	34240(%rax), %rax
	movl	4(%rax,%r14,8), %ecx
	testq	%r15, %r15
	je	.L7528
.L7525:
	xorl	%eax, %eax
	addq	%r8, %rcx
	jmp	.L7523
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L7545:
	addq	$1, %rax
	cmpq	%rax, %r15
	je	.L7528
.L7523:
	movzbl	(%rbx,%rax), %edx
	cmpb	%dl, (%rcx,%rax)
	je	.L7545
.L7529:
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	jmp	.L7510
.L7542:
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
	jnb	.L7529
	movq	34224(%rax), %r8
	movq	34240(%rax), %rax
	movl	4(%rax,%rdi,8), %ecx
	jmp	.L7525
.L7528:
	movl	$1, %ebx
	movl	$1, %eax
	jmp	.L7510
.L7544:
	movq	16(%rsp), %rdx
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	imulq	$160912, (%rsp), %rdx
	salq	$7, %rax
	movl	hrdbf_wa_tab+34248(%rax,%rdx), %r14d
	jmp	.L7511
.L7527:
	movl	28(%rsp), %r9d
	jmp	.L7511
.L7507:
	movl	$.LC251, %edi
	call	hrdbf_app_fail
.L7539:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek_encoded, .-hrdbf_app_seek_encoded
	.p2align 4
	.globl	hrdbf_app_seek
	.type	hrdbf_app_seek, @function
hrdbf_app_seek:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	testl	%r11d, %r11d
	jne	.L7553
	movq	%rsi, %r9
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rsi
	movl	hrdbf_wa_tab+119216(%rsi), %r8d
	movq	%r8, %rax
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rsi,%rax), %r8
	cmpq	$0, 34224(%r8)
	je	.L7548
	movl	hrdbf_wa_tab+119236(%rsi), %r10d
	testl	%r10d, %r10d
	je	.L7548
	cmpl	$7, 34352(%r8)
	je	.L7551
.L7548:
	movq	%r9, %rsi
	addq	$8, %rsp
	jmp	hrdbf_app_seek_encoded
	.p2align 4,,10
	.p2align 3
.L7551:
	leaq	hrdbf_wa_tab+34224(%rsi,%rax), %rdi
	call	hrdbf_app_seek_miss_end
	xorl	%eax, %eax
	addq	$8, %rsp
	ret
.L7553:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata.str1.8
	.align 8
.LC252:
	.string	"hbc: DBF index seek expects a character key value\n"
	.align 8
.LC253:
	.string	"hbc: DBF date seek on a descending timestamp index is unmeasured\n"
	.text
	.p2align 4
	.globl	hrdbf_app_seek_dyn
	.type	hrdbf_app_seek_dyn, @function
hrdbf_app_seek_dyn:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$344, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L7680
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
	je	.L7681
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	cmpq	$0, 34224(%rax)
	je	.L7557
	movl	119236(%rsi), %esi
	testl	%esi, %esi
	je	.L7557
	movl	34352(%rax), %edx
	cmpl	$7, %edx
	je	.L7682
	leal	-2(%rdx), %eax
	cmpl	$1, %eax
	jbe	.L7683
	leal	-2(%rcx), %eax
	andl	$-3, %eax
	je	.L7684
	testl	%ecx, %ecx
	je	.L7602
	cmpl	$9, %ecx
	je	.L7602
	cmpl	$5, %ecx
	je	.L7685
	cmpl	$12, %ecx
	je	.L7686
	cmpl	$17, %ecx
	je	.L7632
	cmpl	$11, %ecx
	je	.L7632
	.p2align 4
	.p2align 3
.L7605:
	movq	%r15, %rdi
	call	hrdbf_app_seek_miss_end
	xorl	%eax, %eax
.L7554:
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
.L7683:
	cmpl	$3, %edx
	je	.L7687
	testl	%ecx, %ecx
	je	.L7627
	cmpl	$9, %ecx
	je	.L7627
	cmpl	$12, %ecx
	je	.L7688
	cmpl	$5, %ecx
	jne	.L7605
	testq	%r8, %r8
	jns	.L7583
	movq	(%rdi), %rdi
.L7583:
	movq	%rdi, %xmm0
	jmp	.L7577
	.p2align 4,,10
	.p2align 3
.L7682:
	movzwl	34254(%rax), %edx
	imulq	$10057, %r13, %rax
	leaq	4(%rdx,%rax), %rax
	xorl	%edx, %edx
	salq	$4, %rax
	movdqa	hrdbf_wa_tab(%rax), %xmm0
	movaps	%xmm0, 16(%rsp)
	movw	%dx, 30(%rsp)
	testl	%ecx, %ecx
	je	.L7626
	cmpl	$9, %ecx
	je	.L7626
	cmpl	$12, %ecx
	je	.L7689
	cmpl	$5, %ecx
	jne	.L7605
	testq	%r8, %r8
	jns	.L7565
	movq	(%rdi), %rdi
.L7565:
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
	call	hrdbf_write_number_double
	movq	8(%rsp), %r10
.L7562:
	testl	%eax, %eax
	jne	.L7605
	leaq	48(%rsp), %r15
	movq	%r10, %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	imulq	$160912, %r13, %r13
	call	nxnum_record
	movl	%eax, %edx
	movq	%r12, %rax
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34252(%rax,%r13), %esi
	testl	%edx, %edx
	jne	.L7570
	movzwl	%si, %edx
	testw	%si, %si
	je	.L7570
	movzbl	(%rsp), %r14d
	leal	-1(%rdx), %ecx
	movq	%r15, %rax
	leaq	49(%rsp,%rcx), %rdx
	subl	$1, %r14d
	andl	$1, %ecx
	jne	.L7571
	leaq	49(%rsp), %rax
	movb	%r14b, (%r15)
	cmpq	%rax, %rdx
	je	.L7570
	.p2align 4
	.p2align 4
	.p2align 3
.L7571:
	movb	%r14b, (%rax)
	addq	$2, %rax
	movb	%r14b, -1(%rax)
	cmpq	%rax, %rdx
	jne	.L7571
.L7570:
	movzwl	%si, %esi
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movq	%r15, %rdi
	call	hrdbf_app_seek_encoded
	jmp	.L7554
	.p2align 4,,10
	.p2align 3
.L7684:
	testq	%rdi, %rdi
	je	.L7690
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
	jmp	hrdbf_app_seek
	.p2align 4,,10
	.p2align 3
.L7687:
	cmpl	$11, %ecx
	jne	.L7605
	call	cxjulian
	pxor	%xmm0, %xmm0
	cvtsi2sdl	%eax, %xmm0
	jmp	.L7577
	.p2align 4,,10
	.p2align 3
.L7626:
	movq	%rdi, %rax
	leaq	16(%rsp), %r14
	leaq	32(%rsp), %r10
	xorl	%ecx, %ecx
	shrq	$63, %rax
	movq	%rax, (%rsp)
.L7673:
	movq	%rdi, %rdx
	movq	%r14, %rsi
	movq	%r10, %rdi
	movq	%r10, 8(%rsp)
	call	hrdbf_write_number_scaled
	movq	8(%rsp), %r10
	jmp	.L7562
	.p2align 4,,10
	.p2align 3
.L7686:
	movl	%r8d, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %eax
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.L7600
	movsd	.LC0(%rip), %xmm1
	testb	$1, %al
	je	.L7601
	divsd	%xmm1, %xmm0
	leal	-2(%rax), %edx
	cmpl	$1, %eax
	je	.L7600
	.p2align 4
	.p2align 4
	.p2align 3
.L7601:
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.L7601
.L7600:
	comisd	.LC33(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	jbe	.L7679
	.p2align 4
	.p2align 3
.L7602:
	movq	%r12, %rax
	imulq	$160912, %r13, %r13
	leaq	48(%rsp), %r14
	salq	$4, %rax
	movq	%r14, %rdx
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34252(%rax,%r13), %esi
	call	hrdbf_app_pad_ll
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	call	hrdbf_app_seek
	jmp	.L7554
	.p2align 4,,10
	.p2align 3
.L7627:
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
.L7577:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.L7628
	movabsq	$-9223372036854775808, %rsi
	je	.L7588
.L7628:
	movq	%xmm0, %rdi
	movq	%rdi, %rsi
	notq	%rsi
	testq	%rdi, %rdi
	jns	.L7691
.L7588:
	leaq	48(%rsp), %r15
	movl	$56, %ecx
	movq	%r15, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L7589:
	movq	%rsi, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.L7589
.L7609:
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movl	$8, %esi
	movq	%r15, %rdi
	call	hrdbf_app_seek
	jmp	.L7554
	.p2align 4,,10
	.p2align 3
.L7689:
	movq	%rdi, %rax
	leaq	16(%rsp), %r14
	leaq	32(%rsp), %r10
	shrq	$63, %rax
	movq	%rax, (%rsp)
	movl	%r8d, %eax
	movzbl	%ah, %ecx
	jmp	.L7673
	.p2align 4,,10
	.p2align 3
.L7632:
	testq	%rdi, %rdi
	jne	.L7607
	cmpl	$11, %ecx
	jne	.L7605
	movq	%r12, %rax
	imulq	$160912, %r13, %rdx
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34254(%rax,%rdx), %eax
	cmpw	$2045, %ax
	ja	.L7605
	imulq	$10057, %r13, %r13
	leaq	4(%rax,%r13), %rax
	salq	$4, %rax
	cmpb	$68, hrdbf_wa_tab+11(%rax)
	jne	.L7605
	movq	.LC96(%rip), %rax
	leaq	48(%rsp), %r15
	movq	%rax, 48(%rsp)
	jmp	.L7609
	.p2align 4,,10
	.p2align 3
.L7685:
	testq	%r8, %r8
	jns	.L7595
	movq	(%rdi), %rdi
.L7595:
	movq	%rdi, %xmm0
	comisd	.LC33(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	ja	.L7602
.L7679:
	movsd	.LC34(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	ja	.L7602
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L7692
	addsd	.LC35(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L7602
	.p2align 4,,10
	.p2align 3
.L7688:
	movl	%r8d, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %eax
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.L7577
	movsd	.LC0(%rip), %xmm1
	testb	$1, %al
	je	.L7581
	divsd	%xmm1, %xmm0
	leal	-2(%rax), %edx
	cmpl	$1, %eax
	je	.L7577
	.p2align 4
	.p2align 4
	.p2align 3
.L7581:
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.L7581
	jmp	.L7577
	.p2align 4,,10
	.p2align 3
.L7607:
	cmpl	$17, %ecx
	je	.L7693
	movq	%r12, %rax
	imulq	$160912, %r13, %rdx
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34254(%rax,%rdx), %eax
	cmpw	$2045, %ax
	ja	.L7605
	imulq	$10057, %r13, %rdx
	leaq	4(%rax,%rdx), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
	cmpb	$64, %al
	je	.L7633
	cmpb	$84, %al
	jne	.L7615
.L7633:
	movq	%r12, %rax
	imulq	$160912, %r13, %r13
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34428(%rax,%r13), %eax
	testl	%eax, %eax
	jg	.L7694
	leaq	48(%rsp), %r15
	leaq	55(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.L7618:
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
	jne	.L7618
	jmp	.L7609
.L7691:
	btcq	$63, %rdi
	movq	%rdi, %rsi
	jmp	.L7588
.L7692:
	subsd	.LC35(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L7602
.L7615:
	cmpb	$68, %al
	jne	.L7605
	leaq	48(%rsp), %r15
	leaq	55(%rsp), %rcx
	movl	$3435973837, %esi
.L7619:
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
	jne	.L7619
	jmp	.L7609
.L7693:
	movq	%rdi, %rax
	movl	%edi, %esi
	leaq	48(%rsp), %r15
	shrq	$32, %rax
	movl	%eax, %ecx
	orl	%edi, %eax
	je	.L7695
	movq	%r15, %rdx
	movl	%ecx, %edi
	call	hrntx_ts_key.part.0
.L7614:
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movl	$17, %esi
	movq	%r15, %rdi
	call	hrdbf_app_seek
	jmp	.L7554
.L7695:
	movb	$48, (%r15)
	leaq	65(%rsp), %rdx
	leaq	49(%rsp), %rax
.L7613:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L7613
	jmp	.L7614
.L7557:
	movl	$.LC251, %edi
	call	hrdbf_app_fail
.L7681:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L7680:
	call	hrdbf_app_no_callback.part.0
.L7690:
	movl	$.LC252, %edi
	call	hrdbf_app_fail
.L7694:
	movl	$.LC253, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.section	.rodata.str1.8
	.align 8
.LC254:
	.string	"hbc: shared DBF append requires FLock\n"
	.align 8
.LC255:
	.string	"hbc: NTX append exceeds capacity\n"
	.align 8
.LC256:
	.string	"hbc: CDX append exceeds capacity\n"
	.section	.rodata.str1.1
.LC257:
	.string	"hbc: DBF append failed\n"
	.section	.rodata.str1.8
	.align 8
.LC258:
	.string	"hbc: DBF append blank commit failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_append_impl, @function
hrdbf_app_append_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.L7753
	movl	$0, hrdbf_neterr(%rip)
	movl	hrdbf_wa_cur(%rip), %r13d
	testl	%edi, %edi
	je	.L7698
	imulq	$160912, %r13, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L7698
	movl	hrdbf_wa_tab+34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.L7698
	cmpl	$3, hrdbf_wa_tab+34020(%rax)
	je	.L7754
.L7699:
	call	hrdbf_app_require_writable
	.p2align 4
	.p2align 3
.L7702:
	imulq	$160912, %r13, %r15
	movl	hrdbf_wa_tab+16(%r15), %r12d
	movl	hrdbf_wa_tab+119220(%r15), %esi
	leaq	1(%r12), %rbx
	movq	%rbx, 8(%rsp)
	testl	%esi, %esi
	je	.L7727
	movabsq	$4294967296, %rax
	cmpq	%rax, %rbx
	leaq	hrdbf_wa_tab+34460(%r15), %rbx
	sete	7(%rsp)
	xorl	%ebp, %ebp
.L7709:
	movl	1680(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.L7704
	movq	1644(%rbx), %rax
	movzwl	18(%rax), %ecx
	movq	$1, 24(%rsp)
	cmpl	$1, %ecx
	jbe	.L7707
	cmpb	$0, 7(%rsp)
	jne	.L7707
	movq	8(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	leaq	24(%rsp), %r9
	call	nxlayout
	testl	%eax, %eax
	je	.L7707
	movq	24(%rsp), %rax
	salq	$10, %rax
	je	.L7707
.L7711:
	movl	hrdbf_wa_tab+119220(%r15), %eax
	addl	$1, %ebp
	addq	$1920, %rbx
	cmpl	%eax, %ebp
	jb	.L7709
	testl	%eax, %eax
	setne	%cl
.L7703:
	imulq	$160912, %r13, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rax
	movl	hrdbf_wa_tab+34028(%rdx), %edx
	testl	%edx, %edx
	je	.L7720
	cmpb	$0, 34040(%rax)
	je	.L7720
	cmpb	$0, 40(%rax)
	je	.L7720
	cmpl	$3, 34020(%rax)
	je	.L7755
.L7721:
	imulq	$160912, %r13, %rbx
	xorl	%edx, %edx
	leaq	24(%rsp), %rsi
	cmpl	$1, hrdbf_wa_tab+156344(%rbx)
	leaq	hrdbf_wa_tab(%rbx), %rbp
	sete	%dl
	movq	%rbp, %rdi
	andl	%ecx, %edx
	call	hrdbf_file_append_ex.part.0
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.L7720
	movl	24(%rsp), %r10d
	movzwl	34(%rbp), %eax
	addq	$hrdbf_wa_tab+64, %rbx
	leal	-1(%r10), %edi
	imulq	%rax, %rdi
	movzwl	32(%rbp), %eax
	addq	%rax, %rdi
	addq	32960(%rbp), %rdi
	cmpw	$0, 36(%rbp)
	je	.L7726
	.p2align 4
	.p2align 3
.L7725:
	movq	%rbx, %rsi
	addl	$1, %r9d
	addq	$16, %rbx
	call	hrdbf_write_blank
	movzwl	36(%rbp), %eax
	cmpl	%eax, %r9d
	jb	.L7725
.L7726:
	movl	%r10d, %ebx
	movq	%rbp, %rdi
	movq	%rbx, %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L7756
	imulq	$160912, %r13, %r13
	movl	$0, hrdbf_wa_tab+119232(%r13)
	call	hrdbf_app_rebuild_index
	call	hrdbf_app_sync_relation
.L7696:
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
.L7698:
	call	hrdbf_app_require_writable
	imulq	$160912, %r13, %rax
	cmpl	$3, hrdbf_wa_tab+34020(%rax)
	jne	.L7702
	movl	hrdbf_wa_tab+34024(%rax), %edi
	testl	%edi, %edi
	jne	.L7702
	movl	$.LC254, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7704:
	movl	1636(%rbx), %r14d
	movl	%r14d, %r11d
	sall	$10, %r11d
	addl	$1536, %r11d
	testl	%r14d, %r14d
	je	.L7711
	movq	%rbx, %r9
	xorl	%r8d, %r8d
	movl	$67108864, %r10d
.L7718:
	cmpl	$1, %r14d
	je	.L7757
	movzwl	(%r9), %ecx
.L7713:
	leal	-1(%rcx), %eax
	cmpl	$239, %eax
	ja	.L7714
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
	jbe	.L7715
	leaq	-1(%rcx), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L7716:
	addq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rcx
	addq	%rax, %rdi
	cmpq	$1, %rax
	ja	.L7716
	cmpq	$131072, %rdi
	jbe	.L7715
.L7714:
	movl	$.LC256, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7757:
	movzwl	-208(%rbx), %ecx
	jmp	.L7713
	.p2align 4,,10
	.p2align 3
.L7715:
	salq	$9, %rdi
	je	.L7714
	movq	%r10, %rax
	subq	%rdi, %rax
	cmpq	%r11, %rax
	jb	.L7714
	addl	$1, %r8d
	addq	%rdi, %r11
	addq	$208, %r9
	cmpl	%r8d, %r14d
	jne	.L7718
	jmp	.L7711
.L7754:
	movl	hrdbf_wa_tab+34024(%rax), %r8d
	testl	%r8d, %r8d
	jne	.L7699
	movl	$1, hrdbf_neterr(%rip)
	xorl	%ebx, %ebx
	jmp	.L7696
.L7707:
	movl	$.LC255, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7755:
	movl	34024(%rax), %eax
	testl	%eax, %eax
	jne	.L7721
.L7720:
	movl	$.LC257, %edi
	call	hrdbf_app_fail
.L7727:
	xorl	%ecx, %ecx
	jmp	.L7703
.L7753:
	call	hrdbf_app_no_callback.part.0
.L7756:
	movl	$.LC258, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_append_impl, .-hrdbf_app_append_impl
	.section	.rodata.str1.8
	.align 8
.LC259:
	.string	"hbc: DBF relation requires a direct matching C/N index or integer N record number\n"
	.align 8
.LC260:
	.string	"hbc: DBF child already has another parent\n"
	.section	.rodata.str1.1
.LC261:
	.string	"hbc: cyclic DBF relation\n"
	.text
	.p2align 4
	.type	hrdbf_app_relation_set.isra.0, @function
hrdbf_app_relation_set.isra.0:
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
	jne	.L7788
	movl	hrdbf_wa_cur(%rip), %r14d
	imulq	$160912, %r14, %rax
	movq	%r14, %r13
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L7789
	movq	%rsi, %rbp
	movq	%rcx, %rsi
	movq	%rdi, %r12
	movq	%rdx, %rdi
	movq	%rbp, %rcx
	orq	%rsi, %rcx
	jne	.L7761
	testb	$1, 12(%rsp)
	je	.L7790
.L7761:
	call	hrdbf_app_alias_area
	imulq	$160912, %r14, %r15
	movq	%rbp, %rdx
	movq	%r12, %rsi
	movq	%rax, 24(%rsp)
	leaq	hrdbf_wa_tab(%r15), %rdi
	movq	%rdi, 16(%rsp)
	call	hrntx_find_field
	movq	24(%rsp), %rcx
	testq	%rcx, %rcx
	je	.L7763
	leal	1(%r13), %edx
	cmpq	%rdx, %rcx
	je	.L7763
	movq	16(%rsp), %rdi
	movzwl	36(%rdi), %edx
	cmpl	%edx, %eax
	jnb	.L7763
	leaq	-1(%rcx), %r10
	leal	1(%rax), %r9d
	movq	%rcx, 16(%rsp)
	imulq	$160912, %r10, %rdx
	movl	%r9d, %esi
	addq	$hrdbf_wa_tab, %rdx
	call	hrdbf_app_relation_shape
	movq	16(%rsp), %rcx
	testl	%eax, %eax
	je	.L7763
	leaq	0(,%r10,4), %r11
	xorl	%eax, %eax
	leaq	hrdbf_wa_tab(%r11), %rdx
	.p2align 4
	.p2align 3
.L7766:
	cmpl	%eax, %r13d
	je	.L7765
	movl	156640(%rdx), %esi
	testl	%esi, %esi
	jne	.L7791
.L7765:
	addl	$1, %eax
	addq	$160912, %rdx
	cmpl	$8, %eax
	jne	.L7766
	xorl	%edx, %edx
	leal	-1(%rcx), %edi
	movl	%r13d, %esi
	call	hrdbf_app_relation_reaches
	testl	%eax, %eax
	jne	.L7792
	cmpl	$1, 12(%rsp)
	je	.L7771
	movq	$0, hrdbf_wa_tab+156640(%r15)
	movq	$0, hrdbf_wa_tab+156648(%r15)
	movq	$0, hrdbf_wa_tab+156656(%r15)
	movq	$0, hrdbf_wa_tab+156664(%r15)
	movq	$0, hrdbf_wa_tab+156672(%r15)
	movq	$0, hrdbf_wa_tab+156680(%r15)
	movq	$0, hrdbf_wa_tab+156688(%r15)
	movq	$0, hrdbf_wa_tab+156696(%r15)
	movq	$0, hrdbf_wa_tab+156704(%r15)
.L7771:
	imulq	$40228, %r14, %rax
	leaq	39168(%r10,%rax), %rdx
	movl	hrdbf_wa_tab(,%rdx,4), %eax
	testl	%eax, %eax
	je	.L7769
.L7770:
	imulq	$160912, %r14, %rax
	movb	%bpl, hrdbf_wa_tab+156704(%r10,%rax)
	testq	%rbp, %rbp
	je	.L7774
	addq	%r10, %r11
	leaq	(%r10,%r11,2), %rax
	leaq	156712(%r15,%rax), %rcx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L7773:
	leaq	(%rcx,%rax), %rdx
	movzbl	(%r12,%rax), %eax
	movb	%al, hrdbf_wa_tab(%rdx)
	leal	1(%rbx), %eax
	movq	%rax, %rbx
	cmpq	%rbp, %rax
	jb	.L7773
.L7774:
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
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.L7769:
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
	jmp	.L7770
	.p2align 4,,10
	.p2align 3
.L7790:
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
.L7791:
	movl	$.LC260, %edi
	call	hrdbf_app_fail
.L7763:
	movl	$.LC259, %edi
	call	hrdbf_app_fail
.L7789:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L7788:
	call	hrdbf_app_no_callback.part.0
.L7792:
	movl	$.LC261, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_relation_set.isra.0, .-hrdbf_app_relation_set.isra.0
	.section	.rodata.str1.8
	.align 8
.LC263:
	.string	"hbc: DBF NTX exceeds capacity\n"
	.align 8
.LC264:
	.string	"hbc: DBF index creation failed (format or I/O)\n"
	.align 8
.LC265:
	.string	"hbc: DBF index filename length outside supported range\n"
	.align 8
.LC266:
	.string	"hbc: DBF index filename contains NUL\n"
	.align 8
.LC267:
	.string	"hbc: DBF index key field not found or unsupported fixed-width expression\n"
	.align 8
.LC268:
	.string	"hbc: DBF index creation on a shared=.T. open is outside this increment (index lock protocol)\n"
	.section	.rodata.str1.1
.LC269:
	.string	"hbc: DBF index already open\n"
	.text
	.p2align 4
	.type	hrdbf_app_indexon_internal.isra.0, @function
hrdbf_app_indexon_internal.isra.0:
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
	je	.L7823
	leaq	-1(%rsi), %rax
	cmpq	$4090, %rax
	ja	.L7824
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	jmp	.L7795
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L7814:
	movq	%r13, %rcx
.L7795:
	movzbl	(%rdx,%rcx), %edi
	testb	%dil, %dil
	je	.L7825
	leaq	1(%rcx), %r13
	cmpb	$47, %dil
	movb	%dil, 256(%rsp,%rcx)
	cmove	%r13, %rax
	cmpq	%r13, %rsi
	jne	.L7814
	cmpq	%r13, %rax
	jnb	.L7798
	addq	%rdx, %rax
	xorl	%esi, %esi
	addq	%r13, %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L7799:
	xorl	%edi, %edi
	cmpb	$46, (%rax)
	sete	%dil
	addq	$1, %rax
	orq	%rdi, %rsi
	cmpq	%rax, %rdx
	jne	.L7799
	testq	%rsi, %rsi
	je	.L7798
.L7800:
	imulq	$160912, %rbp, %r15
	movq	8(%rsp), %rdx
	movq	%r14, %rcx
	movq	%r12, %rdi
	movb	$0, 256(%rsp,%r13)
	leaq	hrdbf_wa_tab(%r15), %rbx
	movq	%rbx, %rsi
	call	nxshape
	testl	%eax, %eax
	je	.L7826
	movl	156352(%rbx), %edx
	testl	%edx, %edx
	jne	.L7827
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
	ja	.L7828
.L7822:
	movl	$.LC263, %edi
.L7809:
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7798:
	movl	$2020896302, 256(%rsp,%r13)
	leaq	5(%rcx), %r13
	jmp	.L7800
	.p2align 4,,10
	.p2align 3
.L7828:
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	leaq	40(%rsp), %r9
	xorl	%edi, %edi
	call	nxlayout
	testl	%eax, %eax
	je	.L7822
	movq	40(%rsp), %rax
	salq	$10, %rax
	je	.L7822
	leaq	256(%rsp), %rdi
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L7829
	call	hrdbf_app_new_order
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
	call	hrntx_file_create
	addq	$48, %rsp
	testl	%eax, %eax
	jne	.L7830
	movl	119216(%rbx), %ecx
	xorl	%eax, %eax
	salq	$12, %rcx
	addq	%r15, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L7810:
	movzbl	256(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+123576(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %r13
	jne	.L7810
	imulq	$160912, %rbp, %rbp
	movl	hrdbf_callback_mode(%rip), %eax
	movl	$1, hrdbf_wa_tab+119236(%rbp)
	testl	%eax, %eax
	jne	.L7831
	call	hrdbf_app_raw_top
	call	hrdbf_app_sync_relation
	addq	$4360, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L7825:
	movl	$.LC266, %edi
	call	hrdbf_app_fail
.L7824:
	movl	$.LC265, %edi
	call	hrdbf_app_fail
.L7823:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L7827:
	movl	$.LC268, %edi
	call	hrdbf_app_fail
.L7826:
	movl	$.LC267, %edi
	call	hrdbf_app_fail
.L7829:
	movl	$.LC269, %edi
	call	hrdbf_app_fail
.L7830:
	movl	$.LC264, %edi
	cmpl	$4, %eax
	jne	.L7809
	jmp	.L7822
.L7831:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indexon_internal.isra.0, .-hrdbf_app_indexon_internal.isra.0
	.section	.rodata.str1.8
	.align 8
.LC270:
	.string	"hbc: NTX index options require a DBFNTX work area\n"
	.align 8
.LC271:
	.string	"hbc: NTX FOR requires a logical field or supported boolean expression\n"
	.text
	.p2align 4
	.globl	hrdbf_app_indexon_opts
	.type	hrdbf_app_indexon_opts, @function
hrdbf_app_indexon_opts:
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
	jne	.L7842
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
	je	.L7843
	movl	119464(%rsi), %eax
	testl	%eax, %eax
	jne	.L7844
	testq	%r9, %r9
	je	.L7837
	movzbl	(%r15), %eax
	subl	$48, %eax
	cmpb	$3, %al
	ja	.L7837
	leaq	-1(%r9), %rbx
	leaq	1(%r15), %rbp
	movq	%rdx, %r13
	movq	%r8, %rdi
	movq	%rbx, %rcx
	movq	%rbp, %rdx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7837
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
	call	hrdbf_app_indexon_internal.isra.0
	addq	$264, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L7837:
	movl	$.LC271, %edi
	call	hrdbf_app_fail
.L7844:
	movl	$.LC270, %edi
	call	hrdbf_app_fail
.L7843:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L7842:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indexon_opts, .-hrdbf_app_indexon_opts
	.p2align 4
	.globl	hrdbf_app_indexon
	.type	hrdbf_app_indexon, @function
hrdbf_app_indexon:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7848
	subq	$8, %rsp
	xorl	%r9d, %r9d
	pushq	$0
	pushq	$0
	pushq	$0
	call	hrdbf_app_indexon_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.L7848:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indexon, .-hrdbf_app_indexon
	.section	.rodata.str1.8
	.align 8
.LC272:
	.string	"hbc: CDX field and tag names must be 1 to 10 characters\n"
	.align 8
.LC273:
	.string	"hbc: CDX tag requires an ordinary identifier\n"
	.align 8
.LC274:
	.string	"hbc: native CDX creation requires a character field or supported fixed-width expression, numeric N <=16 or date field\n"
	.align 8
.LC275:
	.string	"hbc: custom tag requires structural CDX without FOR or UNIQUE\n"
	.align 8
.LC276:
	.string	"hbc: CDX FOR requires a logical field or supported boolean expression\n"
	.align 8
.LC277:
	.string	"hbc: CDX replacement requires an existing non-custom tag\n"
	.align 8
.LC278:
	.string	"hbc: CDX duplicate tag or unsupported bag capacity\n"
	.align 8
.LC279:
	.string	"hbc: CDX replacement requires an open existing bag\n"
	.align 8
.LC280:
	.string	"hbc: CDX creation requires no existing open order\n"
	.section	.rodata.str1.1
.LC281:
	.string	"hbc: CDX index already open\n"
	.section	.rodata.str1.8
	.align 8
.LC282:
	.string	"hbc: DBF already declares a structural index\n"
	.align 8
.LC283:
	.string	"hbc: CDX creation exceeds capacity\n"
	.align 8
.LC284:
	.string	"hbc: CDX creation allocation failed\n"
	.align 8
.LC285:
	.string	"hbc: CDX creation image validation failed\n"
	.align 8
.LC286:
	.string	"hbc: CDX creation failed and the incomplete file could not be removed\n"
	.align 8
.LC287:
	.string	"hbc: CDX exclusive creation failed; existing files are not replaced\n"
	.align 8
.LC288:
	.string	"hbc: CDX reopen failed and the new file could not be removed\n"
	.align 8
.LC289:
	.string	"hbc: CDX creation could not reopen the new index\n"
	.align 8
.LC290:
	.string	"hbc: CDX header write and rollback failed; new index retained\n"
	.align 8
.LC291:
	.string	"hbc: CDX header write failed; index close failed\n"
	.align 8
.LC292:
	.string	"hbc: CDX header write failed; new index could not be removed\n"
	.align 8
.LC293:
	.string	"hbc: CDX creation could not mark the DBF header\n"
	.text
	.p2align 4
	.type	hrdbf_app_create_cdx_file, @function
hrdbf_app_create_cdx_file:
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
	je	.L7850
	leaq	-1(%rdx), %rax
	movq	%rdx, %r13
	cmpq	$9, %rax
	ja	.L7850
	leaq	-1(%r8), %rax
	cmpq	$199, %rax
	ja	.L7850
	movq	%rsi, %r14
	movq	%rsi, %rax
	leaq	(%rdx,%rsi), %rdx
	movabsq	$-149533581247488, %rsi
	.p2align 4
	.p2align 3
.L7854:
	movzbl	(%rax), %ebx
	leal	-48(%rbx), %ecx
	cmpb	$47, %cl
	jbe	.L8042
.L7852:
	movl	$.LC273, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8042:
	movq	%rsi, %rbx
	sarq	%cl, %rbx
	andl	$1, %ebx
	jne	.L7852
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L7854
	movq	16(%rsp), %rcx
	movq	8(%rsp), %rdx
	movq	%r15, %rsi
	leaq	224(%rsp), %rdi
	call	cxshape
	testl	%eax, %eax
	je	.L8043
	movl	2376(%rsp), %edi
	movl	2408(%rsp), %r8d
	testl	%edi, %edi
	setne	%al
	setne	55(%rsp)
	movzbl	%al, %eax
	movl	%eax, 428(%rsp)
	movl	2384(%rsp), %eax
	shrl	%eax
	movl	%eax, %edx
	andl	$1, %eax
	movl	%eax, 260(%rsp)
	andl	$1, %edx
	xorl	%eax, %eax
	testl	%r8d, %r8d
	setne	%al
	movl	%eax, 264(%rsp)
	je	.L7856
	movl	(%rsp), %eax
	xorl	$1, %eax
	andl	$1, %eax
	cmpq	$0, 2400(%rsp)
	setne	%cl
	orb	%cl, %al
	jne	.L7975
	testb	%dl, %dl
	jne	.L7975
.L7856:
	movq	2400(%rsp), %rcx
	movq	2392(%rsp), %rdx
	movq	%r15, %rsi
	leaq	224(%rsp), %rdi
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L8044
	movl	(%rsp), %esi
	testl	%esi, %esi
	je	.L7859
	imulq	$160912, %r12, %rax
	addq	$hrdbf_wa_tab, %rax
	movl	156344(%rax), %edx
	cmpl	$1, %edx
	je	.L8045
	movl	2416(%rsp), %r11d
	testl	%r11d, %r11d
	jne	.L7932
	orl	119220(%rax), %edx
	jne	.L8046
	movq	%rbp, %rdi
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L8047
	testb	$1, 48(%rsp)
	jne	.L8048
.L7936:
	movzwl	252(%rsp), %edi
	leal	-1(%rdi), %eax
	movl	%edi, 40(%rsp)
	cmpl	$239, %eax
	ja	.L7937
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+16(%rax), %r8d
	testq	%r8, %r8
	jne	.L8049
	movq	$512, 64(%rsp)
.L7938:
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	$0, 24(%rsp)
	leaq	4095(%rax), %rdx
	cmpq	$4094, %rdx
	jbe	.L7942
	movq	%rax, 24(%rsp)
	movq	%rax, %rbx
.L7942:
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 32(%rsp)
	movq	%rax, %rdi
	addq	$4095, %rax
	cmpq	$4094, %rax
	ja	.L8050
.L7943:
	movl	$.LC284, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8045:
	movq	24(%rsp), %rdx
	xorl	%ebp, %ebp
	xorl	%eax, %eax
.L7860:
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
	je	.L7863
	leaq	96(%rsp), %rbx
	movq	%rbx, %rdx
	call	hrcdx_directory
	testl	%eax, %eax
	je	.L7865
	movq	(%rsp), %rcx
	cmpl	36096(%rcx), %eax
	je	.L8051
.L7865:
	movl	$.LC277, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7859:
	movq	%rbp, %rdi
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	js	.L7862
	movslq	%eax, %rdx
	movq	24(%rsp), %rdi
	movq	%rdx, %rbp
	salq	$4, %rbp
	subq	%rdx, %rbp
	salq	$7, %rbp
	leaq	(%rdi,%rbp), %rdx
	jmp	.L7860
.L7863:
	leaq	96(%rsp), %rbx
	movq	%r8, (%rsp)
	movq	%rbx, %rdx
	call	hrcdx_directory
	leal	-1(%rax), %r9d
	cmpl	$6, %r9d
	ja	.L7890
	movzwl	254(%rsp), %edi
	movq	(%rsp), %r8
	movw	%di, 16(%rsp)
	cmpw	36(%r8), %di
	jnb	.L7890
	xorl	%ecx, %ecx
	leaq	80(%rsp), %rdx
.L7893:
	movl	$32, %esi
	cmpq	%r13, %rcx
	jnb	.L7892
	movzbl	(%r14,%rcx), %esi
	leal	-97(%rsi), %r8d
	leal	-32(%rsi), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %esi
.L7892:
	movb	%sil, (%rdx,%rcx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.L7893
	movq	%rbx, %rsi
	xorl	%edi, %edi
.L7897:
	xorl	%ecx, %ecx
.L7899:
	movzbl	(%rdx,%rcx), %r14d
	cmpb	%r14b, (%rsi,%rcx)
	jne	.L8052
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.L7899
.L7890:
	movl	$.LC278, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8049:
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
	jbe	.L8053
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
.L7941:
	addq	%r9, %rax
	xorl	%edx, %edx
	divq	%rsi
	addq	%rax, %rdi
	cmpq	$1, %rax
	ja	.L7941
	cmpq	$131072, %rdi
	jbe	.L8054
.L7937:
	movl	$.LC283, %edi
	call	hrdbf_app_fail
.L7862:
	movl	2416(%rsp), %eax
	testl	%eax, %eax
	jne	.L7932
	imulq	$160912, %r12, %rax
	cmpl	$8, hrdbf_wa_tab+119220(%rax)
	jne	.L7936
	movl	$.LC106, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8050:
	testq	%rbx, %rbx
	je	.L7943
	testq	%rdi, %rdi
	je	.L7943
	movq	24(%rsp), %rdi
	movq	64(%rsp), %rdx
	pxor	%xmm0, %xmm0
	movq	%rdi, %rax
	leaq	2560(%rdi,%rdx), %rdx
.L7946:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.L7946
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
	call	hrcdx_seed_first
	movzbl	71(%rsp), %eax
	movb	$0, 2039(%r14)
	leaq	240(%rsp), %rsi
	movq	%r8, %rdx
	leaq	1536(%r14), %rdi
	movb	%al, 2038(%r14)
	call	hrcdx_options.isra.0
	popq	%rdi
	pushq	80(%rsp)
	movq	%r15, %r8
	movq	48(%rsp), %r9
	movl	$3072, %edx
	movq	%r14, %rdi
	movq	%r14, %rsi
	leaq	240(%rsp), %rcx
	call	hrcdx_build
	popq	%r8
	popq	%r10
	movq	%rax, %r13
	imulq	$160912, %r12, %rax
	movq	56(%rsp), %rdi
	leaq	-1(%r13), %rdx
	addq	$hrdbf_wa_tab, %rax
	movl	16(%rax), %r9d
	cmpq	%rdi, %rdx
	jnb	.L7948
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
	je	.L7948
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
	call	hrcdx_open_tag.part.0
	addq	$32, %rsp
	testl	%eax, %eax
	jne	.L7948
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
	call	hrdbf_app_create_new
	movq	56(%rsp), %rsi
	movq	%rbx, %rdi
	movq	%r13, %rdx
	movl	$11, %r8d
	movl	%eax, %r9d
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	32(%rsp), %rdi
	movq	%r8, %rax
	movq	%r14, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpl	$-1, %r9d
	je	.L8055
	testl	%r9d, %r9d
	je	.L8056
	call	hrdbf_app_new_order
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
	call	hrntx_file_open
	testl	%eax, %eax
	je	.L7951
	movl	$87, %eax
	movq	%rbp, %rdi
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L8057
	movl	$.LC289, %edi
	call	hrdbf_app_fail
.L7948:
	movl	$.LC285, %edi
	call	hrdbf_app_fail
.L7951:
	movl	(%rsp), %edx
	testl	%edx, %edx
	je	.L7953
	movzbl	48(%rsp), %r9d
	movl	$18, %r8d
	movl	$1, %edx
	leaq	640(%rsp), %rsi
	orl	$1, %r9d
	movb	%r9b, 640(%rsp)
.L7954:
	imulq	$160912, %rbx, %rax
	movl	$28, %r10d
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	hrdbf_wa_cur(%rip), %ebx
	cmpq	$-4, %rax
	je	.L7954
	cmpq	$1, %rax
	je	.L7955
	movzbl	48(%rsp), %eax
	movl	$18, %r8d
	movl	$1, %edx
	movb	%al, 640(%rsp)
.L7956:
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$28, %r10d
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L7956
	cmpq	$1, %rax
	jne	.L8058
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L8059
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%rbp, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L8060
	movl	$.LC293, %edi
	call	hrdbf_app_fail
.L7955:
	imulq	$160912, %r12, %r12
	movq	hrdbf_wa_tab+32960(%r12), %rax
	movb	%r9b, 28(%rax)
	imulq	$160912, %rbx, %rax
	movl	$1, hrdbf_wa_tab+156344(%rax)
.L7953:
	imulq	$160912, %rbx, %rax
	movzbl	0(%rbp), %edx
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	salq	$12, %rcx
	addq	%rax, %rcx
	xorl	%eax, %eax
	movb	%dl, hrdbf_wa_tab+123576(%rcx)
	testb	%dl, %dl
	je	.L7962
.L7963:
	addq	$1, %rax
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+123576(%rcx,%rax)
	testb	%dl, %dl
	jne	.L7963
.L7962:
	imulq	$160912, %rbx, %rbx
	movl	hrdbf_callback_mode(%rip), %eax
	movl	$1, hrdbf_wa_tab+119236(%rbx)
	testl	%eax, %eax
	jne	.L7961
.L7931:
	call	hrdbf_app_raw_top
	call	hrdbf_app_sync_relation
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L8057:
	movl	$.LC288, %edi
	call	hrdbf_app_fail
.L8052:
	jb	.L7895
.L8040:
	movl	%edi, (%rsp)
	movq	24(%rsp), %rdi
	leaq	640(%rsp), %rsi
	leaq	hrdbf_wa_tab+34432(%rdi,%rbp), %r13
	movq	%rsi, %rdi
	xorl	%ebp, %ebp
.L7896:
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
	je	.L7906
.L7905:
	movzbl	64(%rcx,%r8), %r10d
	movb	%r10b, 64(%rdi,%r8)
	addq	$1, %r8
	cmpq	%r11, %r8
	jne	.L7905
.L7906:
	movq	144(%rcx), %xmm0
	movq	136(%rcx), %r8
	pshufd	$0xe5, %xmm0, %xmm6
	movq	%r8, 136(%rdi)
	movd	%xmm6, %r8d
	movq	%xmm0, 144(%rdi)
	testl	%r8d, %r8d
	je	.L7904
	leaq	(%r8,%r8,2), %r8
	leaq	(%rcx,%r8,2), %r11
	movq	%rdi, %r8
.L7908:
	movzwl	152(%rcx), %r10d
	addq	$6, %rcx
	addq	$6, %r8
	movw	%r10w, 146(%r8)
	movzwl	148(%rcx), %r10d
	movw	%r10w, 148(%r8)
	movzbl	150(%rcx), %r10d
	movb	%r10b, 150(%r8)
	cmpq	%r11, %rcx
	jne	.L7908
.L7904:
	leal	1(%rbp), %r11d
	addq	$208, %rdi
	addq	$208, %r13
	cmpl	%r11d, %eax
	je	.L8061
	movl	%r11d, %ebp
	jmp	.L7896
.L7895:
	addl	$1, %edi
	addq	$16, %rsi
	cmpl	%edi, %eax
	jne	.L7897
	jmp	.L8040
.L8060:
	movl	$.LC292, %edi
	call	hrdbf_app_fail
.L8051:
	movl	264(%rsp), %r8d
	testl	%r8d, %r8d
	jne	.L7865
	xorl	%ecx, %ecx
	leaq	80(%rsp), %rdx
.L7868:
	movl	$32, %esi
	cmpq	%r13, %rcx
	jnb	.L7867
	movzbl	(%r14,%rcx), %esi
	leal	-97(%rsi), %r9d
	leal	-32(%rsi), %edi
	cmpb	$26, %r9b
	cmovb	%edi, %esi
.L7867:
	movb	%sil, (%rdx,%rcx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.L7868
	movq	%rbx, %rsi
	xorl	%r9d, %r9d
.L7870:
	xorl	%ecx, %ecx
.L7871:
	movzbl	(%rdx,%rcx), %edi
	cmpb	%dil, (%rsi,%rcx)
	jne	.L8062
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.L7871
	cmpl	%r9d, %eax
	je	.L7865
	movq	24(%rsp), %rdi
	leaq	640(%rsp), %rsi
	leaq	hrdbf_wa_tab+34432(%rdi,%rbp), %r10
	movq	%rsi, %rdi
.L7878:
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
	je	.L7877
.L7876:
	movzbl	64(%rdx,%rcx), %r11d
	movb	%r11b, 64(%rdi,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rbp
	jne	.L7876
.L7877:
	movq	144(%rdx), %xmm0
	movq	136(%rdx), %rcx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rcx, 136(%rdi)
	movd	%xmm2, %ecx
	movq	%xmm0, 144(%rdi)
	testl	%ecx, %ecx
	je	.L7875
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rdx,%rcx,2), %rbp
	movq	%rdi, %rcx
.L7880:
	movzwl	152(%rdx), %r11d
	addq	$6, %rdx
	addq	$6, %rcx
	movw	%r11w, 146(%rcx)
	movzwl	148(%rdx), %r11d
	movw	%r11w, 148(%rcx)
	movzbl	150(%rdx), %r11d
	movb	%r11b, 150(%rcx)
	cmpq	%rbp, %rdx
	jne	.L7880
.L7875:
	addl	$1, %r8d
	addq	$208, %rdi
	addq	$208, %r10
	cmpl	%r8d, %eax
	jne	.L7878
	movl	%r9d, %ecx
	leaq	(%rcx,%rcx,2), %rax
	leaq	(%rcx,%rax,4), %rax
	salq	$4, %rax
	movl	680(%rsp,%rax), %edx
	testl	%edx, %edx
	jne	.L7865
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
	je	.L7885
	movl	%edx, %r10d
	addq	%rsi, %rax
	leaq	288(%rsp), %rdx
	xorl	%edi, %edi
.L7884:
	movzbl	(%rdx,%rdi), %r11d
	movb	%r11b, 64(%rax,%rdi)
	addq	$1, %rdi
	cmpq	%rdi, %r10
	jne	.L7884
.L7885:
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
	je	.L7883
	leaq	224(%rsp), %rcx
	leaq	(%rdx,%rdx,2), %rdx
	addq	%rsi, %rax
	leaq	(%rcx,%rdx,2), %rdx
.L7887:
	movzwl	152(%rcx), %edi
	addq	$6, %rcx
	addq	$6, %rax
	movw	%di, 146(%rax)
	movzwl	148(%rcx), %edi
	movw	%di, 148(%rax)
	movzbl	150(%rcx), %edi
	movb	%dil, 150(%rax)
	cmpq	%rdx, %rcx
	jne	.L7887
.L7883:
	movq	8(%rsp), %rdi
	movq	%rsi, %rcx
	movq	%rbx, %rdx
	movq	%r15, %rsi
	call	hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.L7865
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
.L8041:
	addq	%rcx, %rdx
	imulq	$160912, %r12, %r12
	salq	$9, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	$0, 49600(%rax)
	movl	$0, 50144(%rax)
	movl	hrdbf_callback_mode(%rip), %eax
	movl	$1, hrdbf_wa_tab+119236(%r12)
	testl	%eax, %eax
	je	.L7931
.L7961:
	call	hrdbf_app_no_callback.part.0
	.p2align 4,,10
	.p2align 3
.L8062:
	addl	$1, %r9d
	addq	$16, %rsi
	cmpl	%r9d, %eax
	jne	.L7870
	jmp	.L7865
.L8061:
	cmpl	%r11d, (%rsp)
	jnb	.L7910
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
.L7917:
	subl	$1, %r11d
	leaq	-10(%r14), %rax
.L7911:
	leaq	(%rax,%r13), %rbp
	addq	$1, %rax
	movzbl	0(%rbp,%r10), %ebp
	movb	%bpl, -1(%rax)
	cmpq	%r14, %rax
	jne	.L7911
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
	je	.L7916
.L7915:
	leaq	(%rax,%r9), %r15
	addq	$1, %rax
	movzbl	(%r15,%r8), %r15d
	movb	%r15b, -1(%rax)
	cmpq	%rbp, %rax
	jne	.L7915
.L7916:
	movq	144(%rdi), %xmm0
	movq	136(%rdi), %rax
	pshufd	$0xe5, %xmm0, %xmm1
	movq	%rax, 136(%rcx)
	movd	%xmm1, %eax
	movq	%xmm0, 144(%rcx)
	testl	%eax, %eax
	je	.L7914
	movq	%rsi, %rbp
	movq	%rdx, 40(%rsp)
	leaq	(%rax,%rax,2), %rax
	subq	%r9, %rbp
	leaq	0(%rbp,%rax,2), %r15
	movq	%rcx, %rax
.L7918:
	leaq	(%rax,%r9), %rbp
	addq	$6, %rax
	movzwl	152(%rbp,%r8), %edx
	movw	%dx, 146(%rax)
	movzwl	154(%rbp,%r8), %edx
	movw	%dx, 148(%rax)
	movzbl	156(%rbp,%r8), %ebp
	movb	%bpl, 150(%rax)
	cmpq	%r15, %rax
	jne	.L7918
	movq	40(%rsp), %rdx
.L7914:
	subq	$208, %rdi
	addq	$16, %r13
	subq	$16, %r10
	subq	$208, %rcx
	addq	$208, %r9
	subq	$208, %r8
	subq	$16, %r14
	cmpl	%r11d, (%rsp)
	jne	.L7917
	movq	32(%rsp), %r15
	movl	48(%rsp), %ebp
.L7910:
	movl	(%rsp), %ecx
	xorl	%eax, %eax
	movq	%rcx, %rdi
	salq	$4, %rdi
	addq	%rbx, %rdi
.L7919:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.L7919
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
	je	.L7924
	movl	%edx, %r8d
	addq	%rsi, %rax
	leaq	288(%rsp), %rdx
	xorl	%edi, %edi
.L7923:
	movzbl	(%rdx,%rdi), %r9d
	movb	%r9b, 64(%rax,%rdi)
	addq	$1, %rdi
	cmpq	%r8, %rdi
	jne	.L7923
.L7924:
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
	je	.L7922
	leaq	224(%rsp), %rcx
	leaq	(%rdx,%rdx,2), %rdx
	addq	%rsi, %rax
	leaq	(%rcx,%rdx,2), %rdx
.L7926:
	movzwl	152(%rcx), %edi
	addq	$6, %rcx
	addq	$6, %rax
	movw	%di, 146(%rax)
	movzwl	148(%rcx), %edi
	movw	%di, 148(%rax)
	movzbl	150(%rcx), %edi
	movb	%dil, 150(%rax)
	cmpq	%rdx, %rcx
	jne	.L7926
.L7922:
	movl	(%rsp), %r9d
	movq	8(%rsp), %rdi
	movq	%rsi, %rcx
	leal	2(%rbp), %r8d
	movq	%rbx, %rdx
	movq	%r15, %rsi
	call	hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.L7890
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
	jnb	.L7930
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
.L7929:
	movq	%rdi, %r11
	subq	$1088, %rdi
	subl	$1, %r8d
	leaq	(%r10,%r11), %rcx
	movq	%rdi, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L7928:
	movzbl	(%rax), %esi
	addq	$1, %rax
	addq	$1, %rcx
	movb	%sil, -1(%rcx)
	cmpq	%r11, %rax
	jne	.L7928
	cmpl	%r8d, %r9d
	jne	.L7929
.L7930:
	movq	%r9, %rax
	imulq	$160912, %r12, %rcx
	salq	$4, %rax
	addq	%r9, %rax
	salq	$6, %rax
	addq	%rcx, %rax
	movq	%rdx, %rcx
	salq	$4, %rcx
	jmp	.L8041
.L8058:
	movl	$.LC290, %edi
	call	hrdbf_app_fail
.L8056:
	movl	$.LC287, %edi
	call	hrdbf_app_fail
.L8055:
	movl	$.LC286, %edi
	call	hrdbf_app_fail
.L8054:
	salq	$9, %rdi
	movq	%rdi, 64(%rsp)
	leaq	-1(%rdi), %rax
.L7940:
	cmpq	$67106303, %rax
	jbe	.L7938
	jmp	.L7937
	.p2align 4,,10
	.p2align 3
.L8053:
	salq	$9, %rax
	movq	%rax, 64(%rsp)
	subq	$1, %rax
	jmp	.L7940
.L7975:
	movl	$.LC275, %edi
	call	hrdbf_app_fail
.L8043:
	movl	$.LC274, %edi
	call	hrdbf_app_fail
.L8059:
	movl	$.LC291, %edi
	call	hrdbf_app_fail
.L8044:
	movl	$.LC276, %edi
	call	hrdbf_app_fail
.L8048:
	movl	$.LC282, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L7850:
	movl	$.LC272, %edi
	call	hrdbf_app_fail
.L7932:
	movl	$.LC279, %edi
	call	hrdbf_app_fail
.L8046:
	movl	$.LC280, %edi
	call	hrdbf_app_fail
.L8047:
	movl	$.LC281, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_create_cdx_file, .-hrdbf_app_create_cdx_file
	.section	.rodata.str1.8
	.align 8
.LC294:
	.string	"hbc: CDX filename stem must be 1 to 10 identifier characters\n"
	.align 8
.LC295:
	.string	"hbc: independent CDX must have a different stem from the DBF\n"
	.text
	.p2align 4
	.type	hrdbf_app_create_cdx, @function
hrdbf_app_create_cdx:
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
	ja	.L8097
	movq	%r8, %rbx
	movq	%r9, %rbp
	leaq	hrdbf_app_struct_path(%r15), %r12
	xorl	%edx, %edx
	leaq	(%rdi,%rax), %r14
	movq	%rsp, %r11
	.p2align 6
	.p2align 4
	.p2align 3
.L8064:
	movzbl	(%r14,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	movb	%al, (%r11,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r10
	jne	.L8064
	imulq	$160912, %r13, %rax
	cmpb	$0, hrdbf_app_struct_path(%r15)
	movq	hrdbf_wa_tab+123568(%rax), %r14
	jne	.L8098
.L8066:
	testq	%r14, %r14
	je	.L8071
.L8070:
	imulq	$160912, %r13, %r8
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L8075:
	movzbl	hrdbf_wa_tab+119468(%r8,%rax), %r9d
	addq	$1, %rax
	cmpb	$47, %r9b
	cmove	%rax, %rdx
	cmpq	%r14, %rax
	jne	.L8075
	subq	%rdx, %rax
	cmpq	%r10, %rax
	je	.L8099
.L8071:
	xorl	%eax, %eax
	leaq	16(%rsp), %r12
	testq	%rsi, %rsi
	je	.L8082
	.p2align 5
	.p2align 4
	.p2align 3
.L8079:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L8079
.L8082:
	cmpq	%rsi, %rcx
	jne	.L8081
	movl	$2019844910, 16(%rsp,%rsi)
	addq	$4, %rsi
.L8081:
	movq	%r12, %rdi
	movb	$0, 16(%rsp,%rsi)
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L8100
	subq	$8, %rsp
	xorl	%r9d, %r9d
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$1
.L8096:
	movq	%rbp, %r8
	movq	%rbx, %rcx
	movq	%r12, %rdi
	movq	%r10, %rdx
	movq	%r11, %rsi
	call	hrdbf_app_create_cdx_file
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
.L8098:
	cmpq	%r14, %rcx
	jne	.L8066
	testq	%rcx, %rcx
	je	.L8067
	xorl	%eax, %eax
	jmp	.L8069
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L8101:
	addq	$1, %rax
	cmpq	%rax, %r14
	je	.L8067
.L8069:
	movzbl	(%r12,%rax), %edx
	cmpb	%dl, (%rdi,%rax)
	je	.L8101
	cmpq	%rax, %r14
	jne	.L8070
.L8067:
	imulq	$160912, %r13, %r8
	cmpl	$1, hrdbf_wa_tab+156344(%r8)
	je	.L8102
	subq	$8, %rsp
	movl	$1, %r9d
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$1
	jmp	.L8096
	.p2align 4,,10
	.p2align 3
.L8099:
	addq	%r8, %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L8076:
	movzbl	hrdbf_wa_tab+119468(%rax,%rdx), %r15d
	cmpb	%r15b, (%r11,%rax)
	jne	.L8103
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.L8076
.L8077:
	movl	$.LC295, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8103:
	cmpq	%rax, %r10
	jne	.L8071
	jmp	.L8077
.L8102:
	movl	$.LC280, %edi
	call	hrdbf_app_fail
.L8100:
	movl	$.LC281, %edi
	call	hrdbf_app_fail
.L8097:
	movl	$.LC294, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_create_cdx, .-hrdbf_app_create_cdx
	.section	.rodata.str1.8
	.align 8
.LC297:
	.string	"hbc: dbCreateIndex requires a CDX filename\n"
	.align 8
.LC298:
	.string	"hbc: dbCreateIndex requires an NTX filename\n"
	.align 8
.LC299:
	.string	"hbc: dbCreateIndex requires a writable exclusive area\n"
	.align 8
.LC300:
	.string	"hbc: dbCreateIndex expects an index path and a single field name\n"
	.align 8
.LC301:
	.string	"hbc: dbCreateIndex path contains NUL\n"
	.align 8
.LC302:
	.string	"hbc: native dbCreateIndex requires a single field name\n"
	.text
	.p2align 4
	.globl	hrdbf_app_createindex
	.type	hrdbf_app_createindex, @function
hrdbf_app_createindex:
	movl	hrdbf_callback_mode(%rip), %r9d
	pushq	%rbx
	testl	%r9d, %r9d
	jne	.L8165
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %r10
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L8166
	movl	34028(%rdx), %r8d
	testl	%r8d, %r8d
	je	.L8107
	movl	156352(%rdx), %eax
	testl	%eax, %eax
	jne	.L8107
	leaq	-1(%rsi), %rax
	cmpq	$4090, %rax
	ja	.L8109
	movq	%rcx, %r11
	testq	%rcx, %rcx
	je	.L8109
	movl	119464(%rdx), %r8d
	cmpl	$1, %r8d
	sbbq	%rax, %rax
	andq	$-13, %rax
	addq	$23, %rax
	cmpq	%rcx, %rax
	jb	.L8109
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L8111:
	movzbl	(%rdi,%rax), %edx
	testb	%dl, %dl
	je	.L8167
	addq	$1, %rax
	cmpb	$47, %dl
	cmove	%rax, %rbx
	cmpq	%rsi, %rax
	jb	.L8111
	cmpq	%rsi, %rbx
	jnb	.L8114
	movq	%rsi, %rcx
	movq	%rbx, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L8116:
	cmpb	$46, (%rdi,%rax)
	cmove	%rax, %rcx
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L8116
	cmpq	%rbx, %rcx
	je	.L8117
	cmpq	%rax, %rcx
	je	.L8118
	subq	%rcx, %rax
	cmpq	$4, %rax
	jne	.L8117
	movzbl	1(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	testl	%r8d, %r8d
	jne	.L8168
	cmpb	$78, %al
	jne	.L8142
	movzbl	2(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$84, %al
	jne	.L8142
.L8124:
	movzbl	3(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$88, %al
	jne	.L8117
.L8118:
	xorl	%eax, %eax
	testl	%r8d, %r8d
	jne	.L8169
	.p2align 4
	.p2align 3
.L8126:
	movzbl	(%r10,%rax), %ecx
	movl	%ecx, %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.L8128
	cmpb	$95, %cl
	je	.L8128
	subl	$48, %ecx
	cmpb	$9, %cl
	ja	.L8146
	testq	%rax, %rax
	je	.L8146
.L8128:
	addq	$1, %rax
	cmpq	%r11, %rax
	jb	.L8126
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
	call	hrdbf_app_indexon_internal.isra.0
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L8168:
	cmpb	$67, %al
	jne	.L8143
	movzbl	2(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$68, %al
	je	.L8124
.L8143:
	movl	$.LC297, %edi
	jmp	.L8164
	.p2align 4,,10
	.p2align 3
.L8169:
	movq	%rbx, %rdx
	movq	%r11, %r9
	movq	%r10, %r8
	popq	%rbx
	jmp	hrdbf_app_create_cdx
.L8114:
	je	.L8117
	movq	%rsi, %rcx
	jmp	.L8118
.L8146:
	movl	$.LC302, %edi
.L8164:
	call	hrdbf_app_fail
.L8167:
	movl	$.LC301, %edi
	call	hrdbf_app_fail
.L8109:
	movl	$.LC300, %edi
	call	hrdbf_app_fail
.L8117:
	movl	$.LC297, %edi
	testl	%r8d, %r8d
	jne	.L8164
.L8142:
	movl	$.LC298, %edi
	jmp	.L8164
.L8107:
	movl	$.LC299, %edi
	call	hrdbf_app_fail
.L8165:
	call	hrdbf_app_no_callback.part.0
.L8166:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_createindex, .-hrdbf_app_createindex
	.section	.rodata.str1.8
	.align 8
.LC303:
	.string	"hbc: INDEX ON TAG requires a DBFCDX workarea\n"
	.align 8
.LC304:
	.string	"hbc: INDEX ON TAG requires a writable exclusive DBFCDX workarea\n"
	.text
	.p2align 4
	.type	hrdbf_app_indextag_internal.isra.0, @function
hrdbf_app_indextag_internal.isra.0:
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%rbx
	movq	%rax, %rbx
	imulq	$160912, %rax, %rax
	salq	$12, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8176
	movq	%rsi, %r10
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	leaq	hrdbf_wa_tab(%rax), %rcx
	movl	119464(%rcx), %eax
	testl	%eax, %eax
	je	.L8177
	movl	34028(%rcx), %r11d
	testl	%r11d, %r11d
	je	.L8173
	movl	156352(%rcx), %eax
	testl	%eax, %eax
	jne	.L8173
	cmpb	$0, hrdbf_app_struct_path(%rbx)
	je	.L8173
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
	call	hrdbf_app_create_cdx_file
	addq	$64, %rsp
	popq	%rbx
	ret
.L8173:
	movl	$.LC304, %edi
	call	hrdbf_app_fail
.L8177:
	movl	$.LC303, %edi
	call	hrdbf_app_fail
.L8176:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_indextag_internal.isra.0, .-hrdbf_app_indextag_internal.isra.0
	.section	.rodata.str1.1
.LC305:
	.string	"hbc: invalid CDX tag options\n"
	.text
	.p2align 4
	.globl	hrdbf_app_indextag_opts
	.type	hrdbf_app_indextag_opts, @function
hrdbf_app_indextag_opts:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L8186
	testq	%r9, %r9
	je	.L8180
	movq	%r8, %rax
	movzbl	(%r8), %r8d
	leal	-48(%r8), %r10d
	cmpb	$3, %r10b
	ja	.L8180
	addq	$1, %rax
	subq	$1, %r9
	pushq	$0
	pushq	$0
	pushq	%r9
	movl	%r8d, %r9d
	andl	$1, %r8d
	pushq	%rax
	andl	$2, %r9d
	call	hrdbf_app_indextag_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.L8180:
	movl	$.LC305, %edi
	call	hrdbf_app_fail
.L8186:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indextag_opts, .-hrdbf_app_indextag_opts
	.p2align 4
	.globl	hrdbf_app_indextag_ex
	.type	hrdbf_app_indextag_ex, @function
hrdbf_app_indextag_ex:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L8190
	pushq	$0
	testq	%r8, %r8
	movl	$0, %r9d
	pushq	$0
	setne	%r8b
	pushq	$0
	movzbl	%r8b, %r8d
	pushq	$0
	call	hrdbf_app_indextag_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.L8190:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indextag_ex, .-hrdbf_app_indextag_ex
	.p2align 4
	.globl	hrdbf_app_indextag
	.type	hrdbf_app_indextag, @function
hrdbf_app_indextag:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L8194
	pushq	$0
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	pushq	$0
	pushq	$0
	pushq	$0
	call	hrdbf_app_indextag_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.L8194:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indextag, .-hrdbf_app_indextag
	.section	.rodata.str1.8
	.align 8
.LC306:
	.string	"hbc: CDX direct character key field width must be <=240\n"
	.align 8
.LC307:
	.string	"hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\n"
	.align 8
.LC310:
	.string	"hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC311:
	.string	"hbc: custom tags require structural CDX\n"
	.text
	.p2align 4
	.globl	hrdbf_app_order_add
	.type	hrdbf_app_order_add, @function
hrdbf_app_order_add:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4104, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.L8276
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8277
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.L8278
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L8198:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.L8279
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.L8198
	cmpq	%rbx, %rdx
	jnb	.L8201
	movq	%rbx, %rcx
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L8203:
	cmpb	$46, (%rdi,%rdx)
	jne	.L8202
	movq	%rdx, %rcx
	movl	$1, %esi
.L8202:
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.L8203
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+119464(%rax), %r8d
	leaq	hrdbf_wa_tab(%rax), %rdx
	testl	%r8d, %r8d
	jne	.L8280
	movl	156352(%rdx), %ebp
	testl	%ebp, %ebp
	jne	.L8207
	testl	%esi, %esi
	je	.L8209
.L8229:
	movq	%rsp, %rdi
	movb	$0, (%rsp,%rbx)
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L8281
.L8231:
	call	hrdbf_app_new_order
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
	call	hrntx_file_open
	testl	%eax, %eax
	jne	.L8282
	movl	119216(%rbp), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%r13,%rdx), %rdi
	movl	36140(%rdi), %r9d
	testl	%r9d, %r9d
	je	.L8234
	movl	36096(%rdi), %esi
	cmpl	$1, %esi
	je	.L8235
	addq	%rbp, %rdx
	testl	%esi, %esi
	jne	.L8238
	jmp	.L8234
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L8283:
	addl	$1, %eax
	addq	$208, %rdx
	cmpl	%eax, %esi
	je	.L8234
.L8238:
	movl	34472(%rdx), %edi
	testl	%edi, %edi
	je	.L8283
.L8237:
	movl	$.LC311, %edi
.L8275:
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8280:
	cmpq	%rcx, 123568(%rdx)
	je	.L8284
	movl	156352(%rdx), %eax
	testl	%eax, %eax
	jne	.L8207
.L8272:
	testl	%esi, %esi
	jne	.L8229
.L8208:
	movl	$25390, %r13d
	leaq	2(%rbx), %rdx
	movl	$100, %ecx
	movw	%r13w, (%rsp,%rbx)
.L8230:
	leaq	3(%rbx), %rax
	movq	%rsp, %rdi
	addq	$4, %rbx
	movb	%cl, (%rsp,%rdx)
	movb	$120, (%rsp,%rax)
	movb	$0, (%rsp,%rbx)
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	js	.L8231
.L8281:
	imulq	$160912, %r12, %r12
	movl	%eax, hrdbf_wa_tab+119216(%r12)
	movl	$1, hrdbf_wa_tab+119236(%r12)
	call	hrdbf_app_raw_top
	call	hrdbf_app_sync_relation
	jmp	.L8224
.L8235:
	movl	34264(%rdi), %r8d
	testl	%r8d, %r8d
	jne	.L8237
	.p2align 4
	.p2align 3
.L8234:
	salq	$12, %rcx
	xorl	%eax, %eax
	addq	%r13, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L8239:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+123576(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.L8239
.L8274:
	imulq	$160912, %r12, %r12
	movl	$1, hrdbf_wa_tab+119236(%r12)
	call	hrdbf_app_raw_top
	call	hrdbf_app_sync_relation
.L8224:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.L8205:
	movl	156352(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L8207
.L8209:
	movl	$28206, %r11d
	leaq	2(%rbx), %rdx
	movl	$116, %ecx
	movw	%r11w, (%rsp,%rbx)
	jmp	.L8230
.L8284:
	testq	%rcx, %rcx
	je	.L8212
.L8206:
	imulq	$160912, %r12, %r11
	movl	$1, %r8d
	xorl	%edx, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.L8214:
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
	jne	.L8214
	testl	%r8d, %r8d
	jne	.L8212
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+156352(%rax), %eax
	testl	%eax, %eax
	je	.L8272
	jmp	.L8207
	.p2align 4,,10
	.p2align 3
.L8201:
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+119464(%rax), %r11d
	leaq	hrdbf_wa_tab(%rax), %rdx
	testl	%r11d, %r11d
	je	.L8205
	cmpq	123568(%rdx), %rbx
	je	.L8243
	movl	156352(%rdx), %r10d
	testl	%r10d, %r10d
	je	.L8208
.L8207:
	movl	$.LC310, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8212:
	imulq	$160912, %r12, %rcx
	leaq	hrdbf_wa_tab(%rcx), %rax
	movl	156344(%rax), %edx
	cmpl	$1, %edx
	je	.L8285
	cmpl	$2, %edx
	je	.L8286
	cmpl	$3, %edx
	je	.L8287
	cmpl	$4, %edx
	je	.L8288
	movl	156352(%rax), %r10d
	testl	%r10d, %r10d
	je	.L8272
	jmp	.L8207
	.p2align 4,,10
	.p2align 3
.L8243:
	movq	%rbx, %rcx
	xorl	%esi, %esi
	jmp	.L8206
.L8285:
	movl	$0, 119216(%rax)
	movl	36140(%rax), %edx
	testl	%edx, %edx
	je	.L8274
	cmpl	$1, 36096(%rax)
	jbe	.L8274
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
	je	.L8222
.L8221:
	movzbl	hrdbf_wa_tab+34496(%rcx), %edx
	addq	$1, %rcx
	movb	%dl, hrdbf_wa_tab+34287(%rcx)
	cmpq	%rcx, %rax
	jne	.L8221
.L8222:
	imulq	$160912, %r12, %rcx
	movq	hrdbf_wa_tab+34576(%rcx), %xmm0
	leaq	hrdbf_wa_tab(%rcx), %rax
	movq	34568(%rax), %rdx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rdx, 34360(%rax)
	movd	%xmm2, %edx
	movq	%xmm0, hrdbf_wa_tab+34368(%rcx)
	testl	%edx, %edx
	je	.L8220
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%rax,%rdx,2), %rdx
.L8223:
	movzwl	34584(%rax), %ecx
	addq	$6, %rax
	movw	%cx, 34370(%rax)
	movzwl	34580(%rax), %ecx
	movw	%cx, 34372(%rax)
	movzbl	34582(%rax), %ecx
	movb	%cl, 34374(%rax)
	cmpq	%rdx, %rax
	jne	.L8223
.L8220:
	imulq	$160912, %r12, %rax
	movl	$0, hrdbf_wa_tab+36100(%rax)
	jmp	.L8274
.L8279:
	movl	$.LC266, %edi
	call	hrdbf_app_fail
.L8278:
	movl	$.LC265, %edi
	call	hrdbf_app_fail
.L8282:
	cmpl	$0, 119464(%rbp)
	je	.L8244
	movl	$.LC306, %edi
	cmpl	$3, %eax
	je	.L8275
.L8244:
	movl	$.LC307, %edi
	jmp	.L8275
.L8286:
	movl	$.LC129, %edi
	call	hrdbf_app_fail
.L8277:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L8276:
	call	hrdbf_app_no_callback.part.0
.L8288:
	movl	$.LC131, %edi
	call	hrdbf_app_fail
.L8287:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_order_add, .-hrdbf_app_order_add
	.section	.rodata.str1.8
	.align 8
.LC312:
	.string	"hbc: NTX replacement requires an open bag\n"
	.align 8
.LC313:
	.string	"hbc: NTX replacement requires a clean NTX bag\n"
	.align 8
.LC314:
	.string	"hbc: NTX replacement invalid key\n"
	.align 8
.LC315:
	.string	"hbc: NTX replacement path too long\n"
	.section	.rodata.str1.1
.LC316:
	.string	".hr-new"
	.section	.rodata.str1.8
	.align 8
.LC317:
	.string	"hbc: NTX replacement backup or staging exists\n"
	.align 8
.LC318:
	.string	"hbc: NTX replacement allocation failed\n"
	.align 8
.LC319:
	.string	"hbc: NTX replacement staging failed\n"
	.align 8
.LC320:
	.string	"hbc: NTX replacement cleanup failed; backup retained\n"
	.align 8
.LC321:
	.string	"hbc: NTX replacement old snapshot close failed\n"
	.align 8
.LC322:
	.string	"hbc: NTX replacement failed; original retained\n"
	.text
	.p2align 4
	.type	hrdbf_app_replace_ntx, @function
hrdbf_app_replace_ntx:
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
	call	hrdbf_app_find_bag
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
	js	.L8367
	movslq	40(%rsp), %r15
	movq	8(%rsp), %rbx
	movq	%r15, %rax
	salq	$4, %rax
	subq	%r15, %rax
	salq	$7, %rax
	addq	%rbx, %rax
	cmpq	$0, hrdbf_wa_tab+36136(%rax)
	jne	.L8291
	cmpq	$0, hrdbf_wa_tab+36104(%rax)
	je	.L8291
	movq	24(%rsp), %rcx
	movq	16(%rsp), %rdx
	movq	%r14, %rdi
	movq	32(%rsp), %rsi
	call	nxshape
	testl	%eax, %eax
	je	.L8293
	movzbl	0(%rbp), %edx
	xorl	%eax, %eax
	leaq	288(%rsp), %rbx
	testb	%dl, %dl
	jne	.L8294
	jmp	.L8295
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L8368:
	cmpq	$4095, %rax
	je	.L8297
.L8294:
	movb	%dl, 4384(%rsp,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	movb	%dl, -1(%rax,%rbx)
	movzbl	0(%rbp,%rax), %edx
	testb	%dl, %dl
	jne	.L8368
	addq	$10, %rcx
	cmpq	$4096, %rcx
	ja	.L8297
.L8295:
	xorl	%edx, %edx
	movl	$46, %ecx
	leaq	(%rbx,%rax), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L8298:
	movb	%cl, (%rsi,%rdx)
	movzbl	.LC316+1(%rdx), %ecx
	addq	$1, %rdx
	testb	%cl, %cl
	jne	.L8298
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
.L8299:
	movb	%cl, (%rsi,%rdx)
	movzbl	.LC189+1(%rdx), %ecx
	addq	$1, %rdx
	testb	%cl, %cl
	jne	.L8299
	leaq	8480(%rdx), %rdi
	xorl	%r10d, %r10d
	movl	$257, %r9d
	leaq	(%rsp,%rdi), %rdx
	movq	$-100, %rdi
	movb	$0, -4096(%rax,%rdx)
	movl	$524288, %edx
	.p2align 4
	.p2align 3
.L8300:
	movq	%r9, %rax
	leaq	4384(%rsp), %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L8300
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.L8335
	cmpq	$-20, %rax
	je	.L8335
.L8366:
	testq	%r8, %r8
	js	.L8305
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L8305:
	movl	$.LC317, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8335:
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524288, %edx
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.L8303:
	movq	%r9, %rax
	movq	%rbx, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L8303
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.L8306
	cmpq	$-20, %rax
	jne	.L8366
.L8306:
	movl	$9, %r12d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$1920, %esi
	movl	$34, %r10d
	movq	$-1, %r8
	movl	$3, %edx
	movq	%r12, %rax
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	movq	%rax, %r13
	cmpq	$-4095, %rax
	jnb	.L8308
	testq	%rax, %rax
	je	.L8308
	leaq	1920(%rax), %rdx
	pxor	%xmm0, %xmm0
	.p2align 4
	.p2align 4
	.p2align 3
.L8310:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.L8310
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
	call	hrntx_file_create
	addq	$48, %rsp
	testl	%eax, %eax
	jne	.L8369
	cmpq	$0, 1880(%r12)
	je	.L8318
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524290, %edx
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.L8315:
	movq	%r9, %rax
	movq	%rbx, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L8315
	testq	%rax, %rax
	js	.L8320
	movl	$74, %r10d
	xorl	%edx, %edx
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.L8317:
	movq	%r10, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L8317
	movq	%rax, %r9
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	orq	%r9, %rax
	js	.L8320
.L8318:
	movq	%r15, %r14
	movq	8(%rsp), %rax
	salq	$4, %r14
	subq	%r15, %r14
	salq	$7, %r14
	leaq	hrdbf_wa_tab+34224(%rax,%r14), %rax
	cmpq	$0, 1880(%rax)
	movq	%rax, 16(%rsp)
	je	.L8313
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524290, %edx
	movq	%rbp, %rsi
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.L8321:
	movq	%r9, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L8321
	movq	%rsi, %rbp
	movl	$74, %r10d
	xorl	%edx, %edx
	testq	%rax, %rax
	js	.L8320
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.L8322:
	movq	%r10, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L8322
	movq	%rax, %r9
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	orq	%r9, %rax
	js	.L8320
.L8313:
	movl	$86, %eax
	movq	%rbp, %rdi
	leaq	4384(%rsp), %rsi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L8320
	movl	$82, %eax
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L8324
	movl	$87, %eax
	leaq	4384(%rsp), %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L8370
.L8320:
	movq	%r12, %rdi
	call	hrntx_file_close
	movl	$11, %eax
	movq	%r12, %rdi
	xorl	%edx, %edx
	movl	$1920, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$87, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC322, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8308:
	movl	$.LC318, %edi
	call	hrdbf_app_fail
.L8324:
	movq	16(%rsp), %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L8371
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
	je	.L8331
	.p2align 5
	.p2align 4
	.p2align 3
.L8330:
	movzbl	64(%r12,%rax), %ecx
	movb	%cl, hrdbf_wa_tab+34288(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L8330
.L8331:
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
	je	.L8329
	movq	32(%rsp), %rax
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%r12,%rdx,2), %rcx
	addq	%r14, %rax
	.p2align 4
	.p2align 3
.L8333:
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
	jne	.L8333
.L8329:
	movl	$11, %eax
	movl	$1920, %esi
	movq	%r12, %rdi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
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
.L8332:
	movl	$0, hrdbf_wa_tab+49600(%rax)
	addq	$1088, %rax
	movl	$0, hrdbf_wa_tab+49056(%rax)
	cmpq	%rdx, %rax
	jne	.L8332
	imulq	$160912, %rcx, %rcx
	movq	72(%rsp), %rdi
	movl	$1, hrdbf_wa_tab+119236(%rcx)
	call	hrdbf_app_goto
	addq	$8488, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L8370:
	movl	$.LC320, %edi
	call	hrdbf_app_fail
.L8369:
	movl	$11, %eax
	movl	$1920, %esi
	movq	%r12, %rdi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC319, %edi
	call	hrdbf_app_fail
.L8297:
	movl	$.LC315, %edi
	call	hrdbf_app_fail
.L8293:
	movl	$.LC314, %edi
	call	hrdbf_app_fail
.L8291:
	movl	$.LC313, %edi
	call	hrdbf_app_fail
.L8367:
	movl	$.LC312, %edi
	call	hrdbf_app_fail
.L8371:
	movl	$.LC321, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_replace_ntx, .-hrdbf_app_replace_ntx
	.section	.rodata.str1.8
	.align 8
.LC323:
	.string	"hbc: OrdCreate requires a writable exclusive area\n"
	.align 8
.LC324:
	.string	"hbc: OrdCreate invalid bag, tag or key length\n"
	.align 8
.LC325:
	.string	"hbc: OrdCreate key contains NUL\n"
	.align 8
.LC326:
	.string	"hbc: OrdCreate bag contains NUL\n"
	.align 8
.LC327:
	.string	"hbc: OrdCreate bag extension does not match RDD\n"
	.align 8
.LC328:
	.string	"hbc: OrdCreate CUSTOM requires CDX\n"
	.align 8
.LC329:
	.string	"hbc: OrdCreate NTX requires a bag filename\n"
	.align 8
.LC330:
	.string	"hbc: OrdCreate NTX tag must match bag stem or be empty\n"
	.align 8
.LC331:
	.string	"hbc: OrdCreate CDX requires a tag name\n"
	.align 8
.LC332:
	.string	"hbc: OrdCreate independent CDX must differ from DBF stem\n"
	.text
	.p2align 4
	.type	hrdbf_app_ordcreate_internal, @function
hrdbf_app_ordcreate_internal:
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
	jne	.L8472
	cmpb	$0, 40(%rdx)
	je	.L8473
	movq	$0, hrdbf_wa_tab+119244(%r9)
	movl	34028(%rdx), %ebp
	movq	$0, 119256(%rdx)
	testl	%ebp, %ebp
	je	.L8375
	movl	156352(%rdx), %ebx
	testl	%ebx, %ebx
	jne	.L8375
	leaq	-1(%r11), %rdx
	cmpq	$199, %rdx
	ja	.L8377
	cmpq	$4091, %rdi
	ja	.L8377
	movq	%rcx, %rbp
	cmpq	$10, %rcx
	ja	.L8377
	movq	%r8, %rbx
	xorl	%edx, %edx
	leaq	hrdbf_wa_tab+119264(%r9), %r8
	.p2align 4
	.p2align 4
	.p2align 3
.L8378:
	cmpb	$0, (%rbx,%rdx)
	je	.L8474
	addq	$1, %rdx
	cmpq	%r11, %rdx
	jb	.L8378
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L8428
	xorl	%esi, %esi
	jmp	.L8383
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L8430:
	movq	%rcx, %rsi
.L8383:
	movzbl	(%rax,%rsi), %r10d
	testb	%r10b, %r10b
	je	.L8475
	leaq	1(%rsi), %rcx
	cmpb	$47, %r10b
	movb	%r10b, 48(%rsp,%rsi)
	cmove	%rcx, %rdx
	cmpq	%rcx, %rdi
	jne	.L8430
	cmpq	%rdi, %rdx
	jnb	.L8384
	movq	%rdx, %r10
	jmp	.L8386
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L8432:
	movq	%r14, %r10
.L8386:
	cmpb	$46, (%rax,%r10)
	leaq	1(%r10), %r14
	cmove	%r10, %rdi
	cmpq	%r10, %rsi
	jne	.L8432
	cmpq	%rdx, %rdi
	je	.L8387
	cmpq	%rcx, %rdi
	je	.L8388
	movq	%rcx, %rsi
	subq	%rdi, %rsi
	cmpq	$4, %rsi
	jne	.L8387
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
	jne	.L8387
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
	jne	.L8387
	movzbl	3(%rax,%rdi), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %esi
	cmpb	$26, %r10b
	cmovb	%esi, %eax
	cmpb	$88, %al
	jne	.L8387
.L8380:
	movb	$0, 48(%rsp,%rcx)
	testq	%rbp, %rbp
	je	.L8395
.L8479:
	movq	%rcx, 24(%rsp)
	xorl	%r10d, %r10d
	leaq	32(%rsp), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L8397:
	movzbl	(%r12,%r10), %eax
	leal	-97(%rax), %r14d
	leal	-32(%rax), %ecx
	cmpb	$26, %r14b
	cmovb	%ecx, %eax
	movb	%al, (%rsi,%r10)
	addq	$1, %r10
	cmpq	%rbp, %r10
	jne	.L8397
	imulq	$160912, %r13, %rax
	movq	24(%rsp), %rcx
	movl	hrdbf_wa_tab+119464(%rax), %eax
	testl	%eax, %eax
	jne	.L8404
	testl	%r15d, %r15d
	jne	.L8405
	testq	%rcx, %rcx
	je	.L8401
	subq	%rdx, %rdi
	cmpq	%rbp, %rdi
	jne	.L8408
	leaq	48(%rsp), %rdi
	xorl	%r9d, %r9d
	addq	%rdi, %rdx
	.p2align 6
	.p2align 4
	.p2align 3
.L8406:
	movzbl	(%rdx,%r9), %eax
	leal	-97(%rax), %r12d
	leal	-32(%rax), %r10d
	cmpb	$26, %r12b
	cmovb	%r10d, %eax
	cmpb	%al, (%rsi,%r9)
	jne	.L8408
	addq	$1, %r9
	cmpq	%r9, %rbp
	jne	.L8406
.L8409:
	movl	4208(%rsp), %edx
	testl	%edx, %edx
	je	.L8476
	movq	8(%rsp), %r9
	movl	20(%rsp), %ecx
	movq	%r11, %rdx
	movq	%rbx, %rsi
	call	hrdbf_app_replace_ntx
.L8372:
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
.L8404:
	testq	%rcx, %rcx
	je	.L8411
	movq	%r13, %r14
	salq	$12, %r14
	cmpb	$0, hrdbf_app_struct_path(%r14)
	leaq	hrdbf_app_struct_path(%r14), %r12
	je	.L8412
	movzbl	48(%rsp), %ecx
	xorl	%eax, %eax
	testb	%cl, %cl
	jne	.L8413
	jmp	.L8412
	.p2align 4,,10
	.p2align 3
.L8477:
	cmpb	%cl, %r10b
	jne	.L8412
	addq	$1, %rax
	movzbl	48(%rsp,%rax), %ecx
	testb	%cl, %cl
	je	.L8414
.L8413:
	movzbl	(%r12,%rax), %r10d
	testb	%r10b, %r10b
	jne	.L8477
	.p2align 4
	.p2align 3
.L8412:
	imulq	$160912, %r13, %r13
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	movq	hrdbf_wa_tab+123568(%r13), %r10
	testq	%r10, %r10
	je	.L8478
	.p2align 5
	.p2align 4
	.p2align 3
.L8417:
	movzbl	hrdbf_wa_tab+119468(%r9,%rax), %r12d
	addq	$1, %rax
	cmpb	$47, %r12b
	cmove	%rax, %rcx
	cmpq	%rax, %r10
	jne	.L8417
	subq	%rdx, %rdi
	subq	%rcx, %r10
	movq	%rdi, %r13
	cmpq	%rdi, %r10
	jne	.L8471
	testq	%rdi, %rdi
	je	.L8421
	leaq	48(%rsp), %rdi
	addq	%rcx, %r9
	xorl	%r10d, %r10d
	addq	%rdi, %rdx
	jmp	.L8422
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L8425:
	addq	$1, %r10
	cmpq	%r10, %r13
	je	.L8421
.L8422:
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
	je	.L8425
	cmpq	%r10, %r13
	jne	.L8420
	jmp	.L8421
	.p2align 4,,10
	.p2align 3
.L8384:
	cmpq	%rcx, %rdx
	je	.L8387
.L8388:
	imulq	$160912, %r13, %r10
	movb	$46, 48(%rsp,%rcx)
	leaq	2(%rsi), %rdi
	leaq	3(%rsi), %rax
	movl	hrdbf_wa_tab+119464(%r10), %r10d
	testl	%r10d, %r10d
	je	.L8435
	movl	$99, %r14d
	movl	$100, %r10d
.L8394:
	movb	%r14b, 48(%rsp,%rdi)
	movq	%rcx, %rdi
	leaq	5(%rsi), %rcx
	movb	%r10b, 48(%rsp,%rax)
	movb	$120, 52(%rsp,%rsi)
	movb	$0, 48(%rsp,%rcx)
	testq	%rbp, %rbp
	jne	.L8479
.L8395:
	imulq	$160912, %r13, %r13
	movl	hrdbf_wa_tab+119464(%r13), %esi
	testl	%esi, %esi
	je	.L8480
	movl	$.LC331, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8476:
	subq	$8, %rsp
	movq	%rdi, %rdx
	xorl	%r9d, %r9d
	movq	%r11, %rsi
	pushq	$1
	movq	%rbx, %rdi
	pushq	24(%rsp)
	pushq	%r8
	movl	52(%rsp), %r8d
	call	hrdbf_app_indexon_internal.isra.0
	addq	$32, %rsp
	jmp	.L8372
	.p2align 4,,10
	.p2align 3
.L8435:
	movl	$110, %r14d
	movl	$116, %r10d
	jmp	.L8394
.L8471:
	leaq	48(%rsp), %rdi
.L8420:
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
	call	hrdbf_app_create_cdx_file
	addq	$64, %rsp
	jmp	.L8372
.L8414:
	cmpb	$0, hrdbf_app_struct_path(%rax,%r14)
	jne	.L8412
.L8411:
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
	call	hrdbf_app_indextag_internal.isra.0
	addq	$32, %rsp
	jmp	.L8372
.L8480:
	testl	%r15d, %r15d
	jne	.L8405
	testq	%rcx, %rcx
	je	.L8401
	leaq	48(%rsp), %rdi
	jmp	.L8409
.L8428:
	xorl	%ecx, %ecx
	jmp	.L8380
.L8478:
	cmpq	%rdi, %rdx
	jne	.L8471
.L8421:
	movl	$.LC332, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8474:
	movl	$.LC325, %edi
	call	hrdbf_app_fail
.L8475:
	movl	$.LC326, %edi
	call	hrdbf_app_fail
.L8408:
	movl	$.LC330, %edi
	call	hrdbf_app_fail
.L8401:
	movl	$.LC329, %edi
	call	hrdbf_app_fail
.L8375:
	movl	$.LC323, %edi
	call	hrdbf_app_fail
.L8473:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L8472:
	call	hrdbf_app_no_callback.part.0
.L8387:
	movl	$.LC327, %edi
	call	hrdbf_app_fail
.L8377:
	movl	$.LC324, %edi
	call	hrdbf_app_fail
.L8405:
	movl	$.LC328, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_ordcreate_internal, .-hrdbf_app_ordcreate_internal
	.p2align 4
	.globl	hrdbf_app_ordcreate
	.type	hrdbf_app_ordcreate, @function
hrdbf_app_ordcreate:
	subq	$16, %rsp
	pushq	$0
	call	hrdbf_app_ordcreate_internal
	addq	$24, %rsp
	ret
	.size	hrdbf_app_ordcreate, .-hrdbf_app_ordcreate
	.p2align 4
	.globl	hrdbf_app_ordcreate_replace
	.type	hrdbf_app_ordcreate_replace, @function
hrdbf_app_ordcreate_replace:
	subq	$16, %rsp
	pushq	$1
	call	hrdbf_app_ordcreate_internal
	addq	$24, %rsp
	ret
	.size	hrdbf_app_ordcreate_replace, .-hrdbf_app_ordcreate_replace
	.p2align 4
	.globl	hrdbf_app_relation
	.type	hrdbf_app_relation, @function
hrdbf_app_relation:
	subq	$8, %rsp
	xorl	%r8d, %r8d
	call	hrdbf_app_relation_set.isra.0
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.size	hrdbf_app_relation, .-hrdbf_app_relation
	.p2align 4
	.globl	hrdbf_app_relation_add
	.type	hrdbf_app_relation_add, @function
hrdbf_app_relation_add:
	subq	$8, %rsp
	movl	$1, %r8d
	call	hrdbf_app_relation_set.isra.0
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.size	hrdbf_app_relation_add, .-hrdbf_app_relation_add
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.L8523
	movl	hrdbf_wa_cur(%rip), %r9d
	imulq	$160912, %r9, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %r8
	je	.L8524
	movq	%rdi, %rdx
	testq	%rdi, %rdi
	jle	.L8499
	movl	119216(%r8), %edi
	movq	%rdi, %rcx
	salq	$4, %rcx
	subq	%rdi, %rcx
	salq	$7, %rcx
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rcx)
	je	.L8525
.L8494:
	imulq	$160912, %r9, %r11
	addq	$hrdbf_wa_tab, %r11
	movl	119220(%r11), %r10d
	movq	%r11, %rcx
	testl	%r10d, %r10d
	jne	.L8511
	jmp	.L8499
	.p2align 4,,10
	.p2align 3
.L8527:
	movl	36096(%rcx), %r8d
	movq	%r8, %rax
	cmpq	%rdx, %r8
	jnb	.L8526
.L8501:
	addl	$1, %esi
	subq	%rax, %rdx
	addq	$1920, %rcx
	cmpl	%r10d, %esi
	je	.L8499
.L8511:
	movl	36140(%rcx), %edi
	testl	%edi, %edi
	jne	.L8527
	movl	$1, %r8d
	movl	$1, %eax
	cmpq	%rdx, %r8
	jb	.L8501
.L8526:
	imulq	$160912, %r9, %rcx
	movl	%esi, hrdbf_wa_tab+119216(%rcx)
	testl	%edi, %edi
	je	.L8502
	movl	%esi, %r8d
	movq	%r8, %rax
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	leaq	(%rax,%rcx), %r13
	cmpl	$1, hrdbf_wa_tab+36096(%r13)
	leaq	hrdbf_wa_tab(%r13), %rdi
	jbe	.L8502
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
	je	.L8509
	.p2align 5
	.p2align 4
	.p2align 3
.L8508:
	movzbl	34496(%rax,%r12), %ecx
	addq	$1, %rax
	movb	%cl, 34287(%rax)
	cmpq	%rdi, %rax
	jne	.L8508
.L8509:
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
	je	.L8507
	addq	%r11, %rax
	leaq	(%rdi,%rdi,2), %rdi
	leaq	(%rax,%rdi,2), %r11
	.p2align 6
	.p2align 4
	.p2align 3
.L8510:
	movzwl	34584(%rax,%rcx), %edi
	addq	$6, %rax
	movw	%di, 34370(%rax)
	movzwl	34580(%rax,%rcx), %edi
	movw	%di, 34372(%rax)
	movzbl	34582(%rax,%rcx), %edi
	movb	%dil, 34374(%rax)
	cmpq	%r11, %rax
	jne	.L8510
.L8507:
	movq	%r8, %rax
	imulq	$160912, %r9, %rcx
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	movl	%ebx, hrdbf_wa_tab+36100(%rax,%rcx)
.L8502:
	cmpl	%r10d, %esi
	je	.L8499
	testq	%rdx, %rdx
	je	.L8499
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
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L8499:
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
.L8525:
	movl	156344(%r8), %eax
	cmpl	$2, %eax
	je	.L8528
	cmpl	$3, %eax
	je	.L8529
	cmpl	$4, %eax
	jne	.L8494
	movl	$.LC131, %edi
	call	hrdbf_app_fail
.L8523:
	call	hrdbf_app_no_callback.part.0
.L8524:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L8528:
	movl	$.LC129, %edi
	call	hrdbf_app_fail
.L8529:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_orddestroy
	.type	hrdbf_app_orddestroy, @function
hrdbf_app_orddestroy:
	xorl	%r8d, %r8d
	jmp	hrdbf_app_orddestroy_internal
	.size	hrdbf_app_orddestroy, .-hrdbf_app_orddestroy
	.p2align 4
	.globl	hrdbf_app_orddestroy_last
	.type	hrdbf_app_orddestroy_last, @function
hrdbf_app_orddestroy_last:
	movl	$1, %r8d
	jmp	hrdbf_app_orddestroy_internal
	.size	hrdbf_app_orddestroy_last, .-hrdbf_app_orddestroy_last
	.p2align 4
	.globl	hrdbf_app_orddescend_set
	.type	hrdbf_app_orddescend_set, @function
hrdbf_app_orddescend_set:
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
	jne	.L8556
	imulq	$160912, %rbx, %rax
	xorl	%ecx, %ecx
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rsi
	je	.L8532
	movl	hrdbf_wa_tab+119236(%rax), %ebp
	testl	%ebp, %ebp
	je	.L8532
	movl	hrdbf_wa_tab+119216(%rax), %ebp
	movq	%rbp, %r8
	salq	$4, %r8
	subq	%rbp, %r8
	salq	$7, %r8
	leaq	hrdbf_wa_tab(%rax,%r8), %rax
	movq	34224(%rax), %r12
	testq	%r12, %r12
	je	.L8532
	movl	156352(%rsi), %r11d
	testl	%r11d, %r11d
	jne	.L8535
	movl	36140(%rax), %r8d
	testl	%r8d, %r8d
	je	.L8536
	movl	36100(%rax), %edx
.L8536:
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
	je	.L8557
.L8535:
	movq	%rbp, %rax
	imulq	$160912, %rbx, %rbx
	xorl	%ecx, %ecx
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34428(%rax,%rbx), %esi
	testl	%esi, %esi
	setne	%cl
.L8532:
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
.L8557:
	movl	50144(%rax), %r9d
	testl	%r9d, %r9d
	jne	.L8535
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
	je	.L8538
	leaq	hrdbf_wa_tab+34224(%r13,%rsi), %rdi
	movl	%r8d, %esi
	call	hrntx_reverse_view
	movq	8(%rsp), %rax
	cmpl	$1, 36096(%rax)
	ja	.L8539
.L8542:
	imulq	$160912, %rbx, %rbx
	movq	hrdbf_wa_tab+24(%rbx), %rdi
	call	hrdbf_app_cursor_replant
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34428(%rbx,%rax), %eax
	testl	%eax, %eax
	setne	%cl
.L8538:
	movzbl	%cl, %ecx
	jmp	.L8532
	.p2align 4,,10
	.p2align 3
.L8539:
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
	je	.L8544
	.p2align 5
	.p2align 4
	.p2align 3
.L8543:
	movzbl	34288(%rax), %edx
	addq	$1, %rax
	movb	%dl, 34495(%rax,%rcx)
	cmpq	%rsi, %rax
	jne	.L8543
.L8544:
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
	je	.L8542
	leaq	hrdbf_wa_tab(%r13,%r14), %rax
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rax,%rcx,2), %rsi
	.p2align 6
	.p2align 4
	.p2align 3
.L8545:
	movzwl	34376(%rax), %ecx
	addq	$6, %rax
	movw	%cx, 34578(%rax,%rdx)
	movzwl	34372(%rax), %ecx
	movw	%cx, 34580(%rax,%rdx)
	movzbl	34374(%rax), %ecx
	movb	%cl, 34582(%rax,%rdx)
	cmpq	%rsi, %rax
	jne	.L8545
	jmp	.L8542
.L8556:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_orddescend_set, .-hrdbf_app_orddescend_set
	.section	.rodata.str1.8
	.align 8
.LC333:
	.string	"hbc: DBF order name allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_ordsetfocus
	.type	hrdbf_app_ordsetfocus, @function
hrdbf_app_ordsetfocus:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8232, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L8578
	movq	%rdx, %rbx
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L8579
	movq	%rdi, %r15
	movl	119236(%rax), %edi
	movq	%rsi, %r13
	leaq	32(%rsp), %rbp
	xorl	%esi, %esi
	testl	%edi, %edi
	jne	.L8580
.L8561:
	movq	%rbp, %rdi
	call	*%rbx
	movq	%rax, 24(%rsp)
	testq	%rax, %rax
	je	.L8581
	testq	%r13, %r13
	je	.L8563
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119220(%rax), %ecx
	leaq	hrdbf_wa_tab(%rax), %rbp
	testl	%ecx, %ecx
	je	.L8566
	movq	%rbp, 16(%rsp)
	xorl	%ebx, %ebx
	leaq	4128(%rsp), %r14
	movl	$0, 12(%rsp)
.L8565:
	xorl	%r12d, %r12d
	jmp	.L8573
	.p2align 4,,10
	.p2align 3
.L8567:
	addl	$1, %r12d
.L8573:
	movl	36140(%rbp), %edx
	movl	$1, %eax
	testl	%edx, %edx
	je	.L8571
	movl	36096(%rbp), %eax
.L8571:
	cmpl	%eax, %r12d
	jnb	.L8582
	movl	12(%rsp), %edi
	movq	%r14, %rdx
	movl	%r12d, %esi
	addl	$1, %ebx
	call	hrdbf_app_order_name
	cmpq	%rax, %r13
	jne	.L8567
	xorl	%ecx, %ecx
	jmp	.L8570
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L8583:
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jnb	.L8569
.L8570:
	movzbl	(%r15,%rcx), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %edi
	cmpb	$26, %r10b
	cmovb	%edi, %edx
	cmpb	%dl, (%r14,%rcx)
	je	.L8583
.L8569:
	cmpq	%rcx, %rax
	jne	.L8567
	movl	%ebx, %edi
	call	hrdbf_app_ordselect
.L8566:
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
.L8582:
	movq	16(%rsp), %rsi
	addl	$1, 12(%rsp)
	addq	$1920, %rbp
	movl	12(%rsp), %eax
	cmpl	119220(%rsi), %eax
	jb	.L8565
	jmp	.L8566
.L8580:
	movl	119216(%rax), %ecx
	movq	%rcx, %rax
	movq	%rcx, %rdi
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+36100(%rdx,%rax), %esi
	movq	%rbp, %rdx
	call	hrdbf_app_order_name
	movq	%rax, %rsi
	jmp	.L8561
.L8563:
	xorl	%edi, %edi
	call	hrdbf_app_ordselect
	jmp	.L8566
.L8581:
	movl	$.LC333, %edi
	call	hrdbf_app_fail
.L8579:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L8578:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordsetfocus, .-hrdbf_app_ordsetfocus
	.section	.rodata.str1.8
	.align 8
.LC334:
	.string	"hbc: OrdScope expects 0 (top), 1 (bottom), or 2 with bound/NIL (both)\n"
	.align 8
.LC335:
	.string	"hbc: OrdScope allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_ordscope
	.type	hrdbf_app_ordscope, @function
hrdbf_app_ordscope:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$584, %rsp
	cmpq	$2, %rdi
	ja	.L8585
	movq	%rsi, %r14
	cmpq	$1, %rsi
	ja	.L8585
	movq	%rdi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpq	$2, %rdi
	jne	.L8586
	testb	$1, %sil
	je	.L8585
.L8586:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L8618
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$160912, %rbp, %rax
	movl	hrdbf_wa_tab+119236(%rax), %edi
	testl	%edi, %edi
	je	.L8588
	movl	hrdbf_wa_tab+119216(%rax), %r15d
	movq	%r15, %rcx
	salq	$4, %rcx
	subq	%r15, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rax,%rcx), %rax
	cmpq	$0, 34224(%rax)
	je	.L8588
	movl	36140(%rax), %ecx
	cmpq	$2, %rbx
	je	.L8619
	xorl	%r9d, %r9d
	xorl	%edx, %edx
	testl	%ecx, %ecx
	je	.L8595
	movl	36100(%rax), %edx
	movq	%rdx, %r9
	salq	$4, %r9
	addq	%rdx, %r9
	salq	$6, %r9
.L8595:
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
	je	.L8601
	movq	49584(%rax), %r9
	cmpq	$4, %r9
	je	.L8597
	movq	49592(%rax), %rax
	jmp	.L8596
	.p2align 4,,10
	.p2align 3
.L8619:
	testl	%ecx, %ecx
	je	.L8592
	movl	36100(%rax), %edx
.L8592:
	cmpb	$1, %r12b
	jne	.L8593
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
.L8588:
	movl	$1, %r9d
	xorl	%eax, %eax
.L8591:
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
.L8601:
	xorl	%eax, %eax
	movl	$1, %r9d
.L8596:
	testq	%r14, %r14
	je	.L8591
	cmpb	$1, %r12b
	jne	.L8599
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
	jmp	.L8591
	.p2align 4,,10
	.p2align 3
.L8599:
	leaq	hrdbf_wa_tab+49584(%rcx), %rdi
	movq	%r13, %rdx
	movq	%r12, %rsi
	movq	%r9, 16(%rsp)
	movq	%rax, 8(%rsp)
	call	hrdbf_app_scope_encode
	movq	16(%rsp), %r9
	movq	8(%rsp), %rax
	jmp	.L8591
	.p2align 4,,10
	.p2align 3
.L8597:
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
	jne	.L8596
	movl	$.LC335, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L8593:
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
	call	hrdbf_app_scope_encode
	leaq	hrdbf_wa_tab+49584(%rbx), %r14
	xorl	%eax, %eax
	addq	$hrdbf_wa_tab+50128, %rbx
	.p2align 5
	.p2align 4
	.p2align 3
.L8594:
	leaq	0(%rbp,%rax), %rdx
	leaq	(%r14,%rax), %rcx
	movzbl	(%rdx), %edx
	movb	%dl, (%rcx)
	leaq	(%rbx,%rax), %rcx
	addq	$1, %rax
	movb	%dl, (%rcx)
	cmpq	$544, %rax
	jne	.L8594
	jmp	.L8588
.L8585:
	movl	$.LC334, %edi
	call	hrdbf_app_fail
.L8618:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordscope, .-hrdbf_app_ordscope
	.p2align 4
	.globl	hrdbf_app_ordkeycount
	.type	hrdbf_app_ordkeycount, @function
hrdbf_app_ordkeycount:
	movl	hrdbf_callback_mode(%rip), %esi
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	testl	%esi, %esi
	jne	.L8635
	movl	hrdbf_wa_cur(%rip), %edx
	xorl	%ebp, %ebp
	imulq	$160912, %rdx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8620
	movl	hrdbf_wa_tab+119236(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L8636
.L8623:
	imulq	$160912, %rdx, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %r12d
.L8624:
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	movq	%r12, %rbp
	je	.L8620
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	testq	%r12, %r12
	je	.L8620
	.p2align 4
	.p2align 3
.L8626:
	movq	%rbx, %rdi
	addq	$1, %rbx
	call	hrdbf_app_view_visible
	cltq
	addq	%rax, %rbp
	cmpq	%r12, %rbx
	jne	.L8626
.L8620:
	movq	%rbp, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L8636:
	movl	hrdbf_wa_tab+119216(%rax), %esi
	movq	%rsi, %rcx
	salq	$4, %rcx
	subq	%rsi, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rax,%rcx), %rax
	cmpq	$0, 34224(%rax)
	je	.L8623
	movl	34248(%rax), %r12d
	jmp	.L8624
.L8635:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeycount, .-hrdbf_app_ordkeycount
	.p2align 4
	.globl	hrdbf_app_ordkeyno
	.type	hrdbf_app_ordkeyno, @function
hrdbf_app_ordkeyno:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %edi
	testl	%edi, %edi
	jne	.L8656
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$160912, %r10, %r10
	cmpb	$0, hrdbf_wa_tab+40(%r10)
	leaq	hrdbf_wa_tab(%r10), %r11
	je	.L8639
	cmpb	$0, 39(%r11)
	jne	.L8639
	call	hrdbf_app_view_count
	movq	24(%r11), %r13
	movq	%rax, %r12
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.L8657
	movl	119236(%r11), %esi
	movq	%r13, %rbp
	testl	%esi, %esi
	je	.L8637
	movl	119216(%r11), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%r10,%rax)
	je	.L8637
	movl	119240(%r11), %ecx
	testl	%ecx, %ecx
	jne	.L8639
	movq	119224(%r11), %rsi
	cmpq	%r12, %rsi
	jnb	.L8639
	movq	%rsi, %rdi
	call	hrdbf_app_view_rec
	cmpq	%r13, %rax
	jne	.L8639
	leaq	1(%rsi), %rbp
	jmp	.L8637
	.p2align 4,,10
	.p2align 3
.L8639:
	xorl	%ebp, %ebp
.L8637:
	addq	$8, %rsp
	movq	%rbp, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L8657:
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	testq	%r12, %r12
	jne	.L8641
	jmp	.L8639
	.p2align 4,,10
	.p2align 3
.L8658:
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.L8644
	movq	34240(%rax), %rax
	movl	(%rax,%rbx,8), %eax
.L8646:
	cmpq	%rax, %r13
	je	.L8637
.L8643:
	addq	$1, %rbx
	cmpq	%rbx, %r12
	je	.L8639
.L8641:
	movq	%rbx, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L8643
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rbp
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %edx
	testl	%edx, %edx
	jne	.L8658
.L8644:
	leaq	1(%rbx), %rax
	jmp	.L8646
.L8656:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeyno, .-hrdbf_app_ordkeyno
	.p2align 4
	.globl	hrdbf_app_ordkeygoto
	.type	hrdbf_app_ordkeygoto, @function
hrdbf_app_ordkeygoto:
	movl	hrdbf_callback_mode(%rip), %eax
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	testl	%eax, %eax
	jne	.L8677
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$160912, %r11, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8666
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	jle	.L8666
	call	hrdbf_app_view_count
	movq	%rdi, %rbp
	movq	%rax, %r12
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.L8678
	cmpq	%rbx, %r12
	jb	.L8666
	subq	$1, %rbx
	jmp	.L8667
	.p2align 4,,10
	.p2align 3
.L8678:
	xorl	%ebx, %ebx
	testq	%r12, %r12
	je	.L8666
	.p2align 4
	.p2align 3
.L8665:
	movq	%rbx, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L8668
	subq	$1, %rbp
	je	.L8669
.L8668:
	addq	$1, %rbx
	cmpq	%rbx, %r12
	jne	.L8665
.L8666:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L8669:
	cmpq	%rbx, %r12
	je	.L8666
	movl	hrdbf_wa_cur(%rip), %r11d
.L8667:
	imulq	$160912, %r11, %r11
	movq	%rbx, %rdi
	xorl	%esi, %esi
	call	hrdbf_app_view_place
	movl	$0, hrdbf_wa_tab+119232(%r11)
	call	hrdbf_app_sync_relation
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
.L8677:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeygoto, .-hrdbf_app_ordkeygoto
	.p2align 4
	.globl	hrdbf_app_ordnumber
	.type	hrdbf_app_ordnumber, @function
hrdbf_app_ordnumber:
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
	je	.L8680
	leaq	hrdbf_wa_tab(%r12), %r13
	movl	119220(%r13), %r8d
	testl	%r8d, %r8d
	je	.L8680
	movl	$0, 12(%rsp)
	movq	%rdi, %rbp
	movq	%rsi, %r15
	xorl	%r14d, %r14d
	jmp	.L8681
	.p2align 4,,10
	.p2align 3
.L8698:
	addl	$1, 12(%rsp)
	addq	$1920, %r13
	movl	12(%rsp), %eax
	cmpl	hrdbf_wa_tab+119220(%r12), %eax
	jnb	.L8680
.L8681:
	movl	36140(%r13), %eax
	xorl	%ebx, %ebx
	testl	%eax, %eax
	jne	.L8691
	movl	$1, %eax
	.p2align 4
	.p2align 3
.L8700:
	cmpl	%eax, %ebx
	jnb	.L8698
	addq	$1, %r14
	testq	%r15, %r15
	jne	.L8682
	movl	hrdbf_wa_tab+119236(%r12), %esi
	testl	%esi, %esi
	je	.L8683
	movl	hrdbf_wa_tab+119216(%r12), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%r12,%rax), %rax
	cmpq	$0, 34224(%rax)
	je	.L8683
	cmpl	%ecx, 12(%rsp)
	je	.L8711
.L8683:
	movl	36140(%r13), %edx
	testl	%edx, %edx
	je	.L8698
	addl	$1, %ebx
.L8691:
	movl	36096(%r13), %eax
	jmp	.L8700
	.p2align 4,,10
	.p2align 3
.L8682:
	leaq	16(%rsp), %r9
	movl	12(%rsp), %edi
	movl	%ebx, %esi
	movq	%r9, %rdx
	call	hrdbf_app_order_name
	leaq	16(%rsp), %r9
	cmpq	%rax, %r15
	jne	.L8683
	xorl	%ecx, %ecx
	jmp	.L8689
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L8694:
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jnb	.L8692
.L8689:
	movzbl	0(%rbp,%rcx), %edx
	leal	-97(%rdx), %edi
	leal	-32(%rdx), %esi
	cmpb	$26, %dil
	cmovb	%esi, %edx
	cmpb	%dl, (%r9,%rcx)
	je	.L8694
.L8692:
	cmpq	%rcx, %rax
	jne	.L8683
.L8679:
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
.L8711:
	movl	36140(%rax), %ecx
	xorl	%edx, %edx
	testl	%ecx, %ecx
	je	.L8686
	movl	36100(%rax), %edx
.L8686:
	cmpl	%ebx, %edx
	jne	.L8683
	jmp	.L8679
.L8680:
	xorl	%r14d, %r14d
	jmp	.L8679
	.size	hrdbf_app_ordnumber, .-hrdbf_app_ordnumber
	.section	.rodata.str1.8
	.align 8
.LC336:
	.string	"hbc: order selector must be integer or string\n"
	.text
	.p2align 4
	.type	hrdbf_app_meta_order, @function
hrdbf_app_meta_order:
	pushq	%rbp
	movq	%rdi, %rax
	movq	%rcx, %rbp
	movq	%rsi, %rdi
	pushq	%rbx
	movzbl	%al, %eax
	movq	%rdx, %rbx
	subq	$8, %rsp
	cmpl	$2, %eax
	je	.L8713
	ja	.L8714
	testl	%eax, %eax
	je	.L8715
.L8716:
	movl	hrdbf_wa_cur(%rip), %eax
	xorl	%ecx, %ecx
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %esi
	testl	%esi, %esi
	je	.L8712
	movl	hrdbf_wa_tab+119216(%rax), %edi
	movq	%rdi, %rdx
	salq	$4, %rdx
	subq	%rdi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.L8712
	movl	%edi, (%rbx)
	movl	36140(%rax), %edx
	xorl	%edi, %edi
	testl	%edx, %edx
	jne	.L8747
.L8721:
	movl	%edi, 0(%rbp)
	movl	$1, %ecx
.L8712:
	addq	$8, %rsp
	movl	%ecx, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L8714:
	cmpl	$4, %eax
	je	.L8713
	cmpl	$9, %eax
	jne	.L8717
.L8715:
	testq	%rdi, %rdi
	je	.L8716
	jmp	.L8718
	.p2align 4,,10
	.p2align 3
.L8713:
	movq	-8(%rdi), %rsi
	call	hrdbf_app_ordnumber
	xorl	%ecx, %ecx
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.L8712
.L8718:
	xorl	%ecx, %ecx
	testq	%rdi, %rdi
	js	.L8712
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movl	119220(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.L8724
	jmp	.L8712
	.p2align 4,,10
	.p2align 3
.L8750:
	movl	36096(%rdx), %esi
	movq	%rsi, %rax
	cmpq	%rdi, %rsi
	jnb	.L8748
.L8723:
	addl	$1, %ecx
	subq	%rax, %rdi
	addq	$1920, %rdx
	cmpl	%ecx, %r8d
	je	.L8749
.L8724:
	movl	36140(%rdx), %eax
	testl	%eax, %eax
	jne	.L8750
	movl	$1, %esi
	movl	$1, %eax
	cmpq	%rdi, %rsi
	jb	.L8723
.L8748:
	movl	%ecx, (%rbx)
	subl	$1, %edi
	jmp	.L8721
	.p2align 4,,10
	.p2align 3
.L8747:
	movl	36100(%rax), %edi
	jmp	.L8721
	.p2align 4,,10
	.p2align 3
.L8749:
	addq	$8, %rsp
	xorl	%ecx, %ecx
	movl	%ecx, %eax
	popq	%rbx
	popq	%rbp
	ret
.L8717:
	movl	$.LC336, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_meta_order, .-hrdbf_app_meta_order
	.p2align 4
	.type	hrdbf_app_meta_keypos, @function
hrdbf_app_meta_keypos:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movl	hrdbf_callback_mode(%rip), %ebp
	testl	%ebp, %ebp
	jne	.L8799
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8753
	movq	%rdi, %r12
	movzbl	%sil, %eax
	movq	%rsi, %rdi
	cmpb	$1, %sil
	je	.L8798
	movq	%rdx, %rsi
	testl	%eax, %eax
	je	.L8777
	cmpl	$9, %eax
	jne	.L8757
.L8777:
	testq	%rsi, %rsi
	je	.L8798
.L8757:
	leaq	12(%rsp), %rcx
	leaq	8(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.L8753
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+119236(%rax), %r10d
	testl	%r10d, %r10d
	je	.L8760
	movl	hrdbf_wa_tab+119216(%rax), %esi
	movq	%rsi, %rdx
	salq	$4, %rdx
	subq	%rsi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.L8760
	cmpl	%esi, 8(%rsp)
	je	.L8800
.L8760:
	cmpq	$-11, %r12
	je	.L8801
	movl	8(%rsp), %eax
	imulq	$160912, %rbx, %rcx
	movq	%rax, %rdx
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	movl	hrdbf_wa_tab+36140(%rdx,%rcx), %ecx
	testl	%ecx, %ecx
	je	.L8767
.L8764:
	movq	%rax, %rdx
	imulq	$160912, %rbx, %rcx
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	cmpl	$1, hrdbf_wa_tab+36096(%rdx,%rcx)
	jbe	.L8767
	movl	12(%rsp), %esi
	leaq	1(%rsi), %rdi
	leaq	(%rdi,%rdi,2), %r8
	leaq	(%rdi,%r8,4), %rdi
	salq	$4, %rdi
	leaq	34224(%rcx,%rdi), %rdi
	leaq	hrdbf_wa_tab(%rdx,%rdi), %rbp
.L8768:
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
	je	.L8769
.L8772:
	testl	%r14d, %r14d
	je	.L8753
.L8770:
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L8776
	.p2align 4,,10
	.p2align 3
.L8775:
	movl	24(%rbp), %eax
	addq	$1, %rbx
	cmpq	%rax, %rbx
	jnb	.L8802
.L8776:
	movq	%rbx, %rdx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	hrdbf_app_scope_match
	testl	%eax, %eax
	je	.L8775
	movq	16(%rbp), %rax
	movl	(%rax,%rbx,8), %edi
	call	hrdbf_app_visible
	testl	%eax, %eax
	je	.L8775
	addq	$1, %r14
	cmpq	$-11, %r12
	jne	.L8775
	movq	16(%rbp), %rax
	movl	(%rax,%rbx,8), %eax
	cmpq	%r15, %rax
	je	.L8751
	movl	24(%rbp), %eax
	addq	$1, %rbx
	cmpq	%rax, %rbx
	jb	.L8776
	.p2align 4
	.p2align 3
.L8802:
	cmpq	$-10, %r12
	je	.L8751
.L8753:
	xorl	%r14d, %r14d
.L8751:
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
.L8800:
	movl	36140(%rax), %r9d
	testl	%r9d, %r9d
	je	.L8761
	movl	36100(%rax), %ebp
.L8761:
	cmpl	%ebp, 12(%rsp)
	jne	.L8760
	.p2align 4
	.p2align 3
.L8798:
	cmpq	$-10, %r12
	je	.L8803
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp	hrdbf_app_ordkeyno
	.p2align 4,,10
	.p2align 3
.L8803:
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp	hrdbf_app_ordkeycount
	.p2align 4,,10
	.p2align 3
.L8801:
	imulq	$160912, %rbx, %rdx
	cmpb	$0, hrdbf_wa_tab+39(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rsi
	jne	.L8753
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
	jne	.L8764
	movl	34248(%rdi), %edi
	addq	$hrdbf_wa_tab+34224, %rbp
	testl	%edi, %edi
	je	.L8753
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
	jmp	.L8770
	.p2align 4,,10
	.p2align 3
.L8767:
	movq	%rax, %rdx
	imulq	$160912, %rbx, %rcx
	movl	12(%rsp), %esi
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab+34224(%rcx,%rdx), %rbp
	jmp	.L8768
	.p2align 4,,10
	.p2align 3
.L8769:
	addq	%rbx, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	49600(%rax), %edx
	testl	%edx, %edx
	jne	.L8772
	movl	hrdbf_app_set_del(%rip), %edx
	orl	50144(%rax), %edx
	jne	.L8772
	cmpq	$0, 156800(%rcx)
	jne	.L8772
	movl	156476(%rcx), %eax
	testl	%eax, %eax
	jne	.L8772
	jmp	.L8751
.L8799:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_meta_keypos, .-hrdbf_app_meta_keypos
	.section	.rodata.str1.8
	.align 8
.LC337:
	.string	"hbc: OrdName allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_ordname
	.type	hrdbf_app_ordname, @function
hrdbf_app_ordname:
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$4104, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L8817
	leaq	hrdbf_wa_tab(%rdx), %rax
	testq	%rdi, %rdi
	jne	.L8806
	movl	119236(%rax), %esi
	testl	%esi, %esi
	je	.L8817
	movl	119216(%rax), %ecx
	movq	%rcx, %rax
	movq	%rcx, %rdi
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	cmpq	$0, 34224(%rax)
	je	.L8817
	movl	36140(%rax), %ecx
	xorl	%esi, %esi
	testl	%ecx, %ecx
	je	.L8807
	movl	36100(%rax), %esi
.L8807:
	movq	%rsp, %rdx
	movq	%rsp, %rbp
	call	hrdbf_app_order_name
	movq	%rax, %rsi
	jmp	.L8805
	.p2align 4,,10
	.p2align 3
.L8806:
	jg	.L8821
	.p2align 4
	.p2align 3
.L8817:
	xorl	%esi, %esi
	movq	%rsp, %rbp
.L8805:
	movq	%rbp, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L8822
	addq	$4104, %rsp
	movl	$4, %esi
	movq	%rsi, %rax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L8821:
	movl	119220(%rax), %r8d
	testl	%r8d, %r8d
	je	.L8817
	xorl	%ecx, %ecx
	jmp	.L8810
	.p2align 4,,10
	.p2align 3
.L8824:
	movl	36096(%rax), %esi
	movq	%rsi, %rdx
.L8808:
	cmpq	%rdi, %rsi
	jnb	.L8823
	addl	$1, %ecx
	subq	%rdx, %rdi
	addq	$1920, %rax
	cmpl	%r8d, %ecx
	je	.L8817
.L8810:
	movl	36140(%rax), %edx
	testl	%edx, %edx
	jne	.L8824
	movl	$1, %esi
	movl	$1, %edx
	jmp	.L8808
	.p2align 4,,10
	.p2align 3
.L8823:
	leal	-1(%rdi), %esi
	movq	%rsp, %rdx
	movl	%ecx, %edi
	movq	%rsp, %rbp
	call	hrdbf_app_order_name
	movq	%rax, %rsi
	jmp	.L8805
.L8822:
	movl	$.LC337, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_ordname, .-hrdbf_app_ordname
	.p2align 4
	.globl	hrdbf_app_ordkeychange
	.type	hrdbf_app_ordkeychange, @function
hrdbf_app_ordkeychange:
	pushq	%r12
	xchgq	%rdi, %rsi
	pushq	%rbp
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%r9d, %r9d
	jne	.L8842
	imulq	$160912, %rbx, %rax
	movq	%rdx, %rbp
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L8829
	movl	34028(%rdx), %r8d
	testl	%r8d, %r8d
	je	.L8829
	movl	156352(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.L8829
	cmpl	$1, 156344(%rdx)
	jne	.L8829
	cmpb	$0, 39(%rdx)
	jne	.L8829
	movq	24(%rdx), %r12
	testq	%r12, %r12
	je	.L8829
	movl	16(%rdx), %eax
	cmpq	%r12, %rax
	jnb	.L8843
	.p2align 4
	.p2align 3
.L8829:
	xorl	%eax, %eax
.L8828:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L8843:
	movq	%rsi, %rax
	leaq	12(%rsp), %rcx
	leaq	8(%rsp), %rdx
	movq	%rdi, %rsi
	movq	%rax, %rdi
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.L8829
	movl	8(%rsp), %edx
	testl	%edx, %edx
	jne	.L8829
	imulq	$160912, %rbx, %rbx
	xorl	%r8d, %r8d
	movl	12(%rsp), %edx
	testq	%rbp, %rbp
	setne	%r8b
	movl	%r12d, %ecx
	leaq	hrdbf_wa_tab(%rbx), %rbp
	leaq	hrdbf_wa_tab+34224(%rbx), %rdi
	movq	%rbp, %rsi
	call	hrntx_file_cdx_membership
	testl	%eax, %eax
	je	.L8829
	movl	119236(%rbp), %eax
	testl	%eax, %eax
	je	.L8830
	movl	119216(%rbp), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rbx,%rax)
	je	.L8830
	testl	%ecx, %ecx
	je	.L8844
.L8830:
	movl	$1, %eax
	jmp	.L8828
.L8844:
	movq	24(%rbp), %rdi
	call	hrdbf_app_cursor_replant
	jmp	.L8830
.L8842:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeychange, .-hrdbf_app_ordkeychange
	.p2align 4
	.globl	hrdbf_app_ordkeycount_raw
	.type	hrdbf_app_ordkeycount_raw, @function
hrdbf_app_ordkeycount_raw:
	testq	%rdx, %rdx
	je	.L8868
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	testl	%r9d, %r9d
	jne	.L8869
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8854
	movzbl	%dil, %eax
	cmpb	$1, %dil
	je	.L8850
	testl	%eax, %eax
	je	.L8856
	cmpl	$9, %eax
	jne	.L8851
.L8856:
	testq	%rsi, %rsi
	je	.L8850
.L8851:
	leaq	12(%rsp), %rcx
	leaq	8(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.L8854
	movl	8(%rsp), %edx
	imulq	$160912, %rbx, %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rsi), %rcx
	movl	36140(%rcx), %edi
	testl	%edi, %edi
	je	.L8855
	cmpl	$1, 36096(%rcx)
	jbe	.L8855
	movl	12(%rsp), %edx
	leaq	(%rdx,%rdx,2), %rcx
	leaq	(%rdx,%rcx,4), %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	movl	hrdbf_wa_tab+34456(%rax,%rdx), %eax
	jmp	.L8845
	.p2align 4,,10
	.p2align 3
.L8850:
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+119236(%rax), %r8d
	testl	%r8d, %r8d
	je	.L8853
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rdx)
	jne	.L8851
.L8853:
	imulq	$160912, %rbx, %rbx
	movl	hrdbf_wa_tab+16(%rbx), %eax
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L8854:
	xorl	%eax, %eax
.L8845:
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L8868:
	movq	%rsi, %r9
	movq	%rdi, %rsi
	movq	$-10, %rdi
	movq	%r9, %rdx
	jmp	hrdbf_app_meta_keypos
	.p2align 4,,10
	.p2align 3
.L8855:
	movq	%rdx, %rax
	imulq	$160912, %rbx, %rbx
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34248(%rax,%rbx), %eax
	addq	$16, %rsp
	popq	%rbx
	ret
.L8869:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeycount_raw, .-hrdbf_app_ordkeycount_raw
	.section	.rodata.str1.1
.LC338:
	.string	".cdx"
.LC339:
	.string	".ntx"
	.section	.rodata.str1.8
	.align 8
.LC340:
	.string	"hbc: DbOrderInfo unsupported read-only selector\n"
	.align 8
.LC341:
	.string	"hbc: DBCMD/2001 ORDKEY: Workarea not in use\n"
	.align 8
.LC342:
	.string	"hbc: order metadata allocation failed\n"
	.align 8
.LC343:
	.string	"hbc: OrdCount expects bag name\n"
	.align 8
.LC344:
	.string	"hbc: invalid CDX metadata directory\n"
	.align 8
.LC345:
	.string	"hbc: invalid NTX key expression\n"
	.text
	.p2align 4
	.globl	hrdbf_app_ordmeta
	.type	hrdbf_app_ordmeta, @function
hrdbf_app_ordmeta:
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
	jg	.L8871
	movq	%rcx, %r12
	testq	%rdi, %rdi
	jle	.L8872
	movabsq	$1649384897518, %rax
	btq	%rdi, %rax
	jnc	.L8874
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8878
.L8881:
	cmpq	$-2, %rbp
	je	.L8972
	cmpq	$8, %rbp
	je	.L8972
	cmpq	$9, %rbp
	je	.L8959
	cmpq	$-3, %rbp
	je	.L8959
	cmpq	$3, %rbp
	je	.L9063
	cmpq	$26, %rbp
	je	.L9064
	leaq	-39(%rbp), %rdi
	cmpq	$1, %rdi
	jbe	.L9065
	leaq	24(%rsp), %r8
	movq	%rsi, %rdi
	leaq	28(%rsp), %rcx
	movq	%rdx, %rsi
	movq	%r8, %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	jne	.L8924
	cmpq	$-9, %rbp
	je	.L8878
	leaq	8(%rbp), %rax
	cmpq	$1, %rax
	jbe	.L8925
	testq	%rbp, %rbp
	js	.L9048
	cmpq	$1, %rbp
	je	.L9048
	cmpq	$25, %rbp
	je	.L8927
	movl	$1, %eax
	movl	%ebp, %ecx
	salq	%cl, %rax
	testl	$16777380, %eax
	jne	.L9048
	movl	$3, %r14d
	xorl	%r15d, %r15d
	testb	$56, %ah
	jne	.L9013
.L8927:
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	jmp	.L9013
	.p2align 4,,10
	.p2align 3
.L8872:
	leaq	11(%rdi), %rax
	cmpq	$10, %rax
	ja	.L8874
	cmpq	$1, %rax
	jbe	.L9066
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	jne	.L8881
	cmpq	$-4, %rdi
	je	.L9067
	cmpq	$-3, %rdi
	je	.L8927
	cmpq	$-9, %rdi
	jne	.L8885
.L8878:
	movl	$1, %r14d
	xorl	%r15d, %r15d
.L9013:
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
.L8871:
	cmpq	$52, %rdi
	je	.L8875
	cmpq	$111, %rdi
	je	.L9068
.L8874:
	movl	$.LC340, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9068:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L8878
	movl	119220(%rdx), %eax
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.L9013
	.p2align 4,,10
	.p2align 3
.L8959:
	movzbl	%sil, %esi
	leal	-2(%rsi), %eax
	andl	$-3, %eax
	je	.L9069
	cmpl	$1, %esi
	jne	.L9070
	xorl	%ebp, %ebp
	xorl	%r9d, %r9d
.L8892:
	imulq	$160912, %rbx, %r12
	movl	hrdbf_wa_tab+119220(%r12), %r15d
	testl	%r15d, %r15d
	je	.L8963
	leaq	hrdbf_wa_tab+123576(%r12), %rcx
	xorl	%r13d, %r13d
	xorl	%r11d, %r11d
	movq	%rbx, %r14
	.p2align 4
	.p2align 3
.L8920:
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	je	.L8894
	xorl	%edx, %edx
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	jmp	.L8896
	.p2align 4,,10
	.p2align 3
.L9072:
	cmpb	$46, %sil
	movzbl	(%rcx,%rax), %esi
	cmove	%rdi, %rdx
	testb	%sil, %sil
	je	.L9071
.L8896:
	movq	%rax, %rdi
	addq	$1, %rax
	cmpb	$92, %sil
	je	.L8964
	cmpb	$47, %sil
	jne	.L9072
.L8964:
	movzbl	(%rcx,%rax), %esi
	movq	%rax, %r10
	xorl	%edx, %edx
	testb	%sil, %sil
	jne	.L8896
.L9071:
	testq	%rdx, %rdx
	cmove	%rax, %rdx
	testq	%rbp, %rbp
	je	.L8898
	cmpq	%rax, %rbp
	jne	.L8901
	movq	%rbp, 8(%rsp)
	xorl	%r8d, %r8d
	.p2align 6
	.p2align 4
	.p2align 3
.L8904:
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
	jne	.L9050
	addq	$1, %r8
	cmpq	%rax, %r8
	jb	.L8904
.L9053:
	movq	%r11, %rax
	imulq	$160912, %r14, %rbx
	salq	$4, %rax
	subq	%r11, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rbx), %rax
	movl	36140(%rax), %r9d
	testl	%r9d, %r9d
	jne	.L8918
	addq	$1, %r13
.L8893:
	xorl	%r14d, %r14d
	movq	%r13, %r15
	jmp	.L9013
	.p2align 4,,10
	.p2align 3
.L8894:
	testq	%rbp, %rbp
	jne	.L8899
	.p2align 4
	.p2align 3
.L8898:
	movl	hrdbf_wa_tab+36140(%r12), %r8d
	testl	%r8d, %r8d
	jne	.L8919
	addq	$1, %r13
.L8899:
	addl	$1, %r11d
	addq	$4096, %rcx
	addq	$1920, %r12
	cmpl	%r15d, %r11d
	jne	.L8920
	jmp	.L8893
	.p2align 4,,10
	.p2align 3
.L8919:
	movl	hrdbf_wa_tab+36096(%r12), %eax
	addq	%rax, %r13
	jmp	.L8899
	.p2align 4,,10
	.p2align 3
.L9050:
	movq	8(%rsp), %rbp
.L8901:
	subq	%r10, %rax
	leaq	(%rcx,%r10), %rbx
	cmpq	%rbp, %rax
	jne	.L8906
	movq	%r12, 8(%rsp)
	xorl	%edi, %edi
	.p2align 6
	.p2align 4
	.p2align 3
.L8911:
	movzbl	(%r9,%rdi), %eax
	leal	-97(%rax), %r8d
	leal	-32(%rax), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %eax
	movzbl	(%rbx,%rdi), %esi
	leal	-97(%rsi), %r12d
	leal	-32(%rsi), %r8d
	cmpb	$26, %r12b
	cmovb	%r8d, %esi
	cmpb	%al, %sil
	jne	.L9073
	addq	$1, %rdi
	cmpq	%rdi, %rbp
	jne	.L8911
	jmp	.L9053
	.p2align 4,,10
	.p2align 3
.L8918:
	movl	36096(%rax), %eax
	addq	%rax, %r13
	jmp	.L8893
	.p2align 4,,10
	.p2align 3
.L9066:
	call	hrdbf_app_meta_keypos
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.L9013
	.p2align 4,,10
	.p2align 3
.L8972:
	imulq	$160912, %rbx, %rbx
	movl	$.LC339, %edi
	movl	hrdbf_wa_tab+119464(%rbx), %r10d
	testl	%r10d, %r10d
	je	.L8889
	movl	$.LC338, %edi
.L8889:
	movl	$4, %esi
	call	*%r12
	testq	%rax, %rax
	je	.L8890
.L9058:
	movl	$4, %r14d
	movq	%rax, %r15
	jmp	.L9013
	.p2align 4,,10
	.p2align 3
.L8906:
	subq	%r10, %rdx
.L8910:
	cmpq	%rdx, %rbp
	jne	.L8899
	xorl	%esi, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.L8915:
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
	jne	.L8899
	addq	$1, %rsi
	cmpq	%rbp, %rsi
	jb	.L8915
	jmp	.L9053
.L9073:
	movq	8(%rsp), %r12
	subq	%r10, %rdx
	jmp	.L8910
.L8875:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L8878
	call	hrdbf_app_view_count
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.L9013
.L9069:
	movq	-8(%rdx), %rbp
	movq	%rdx, %r9
	jmp	.L8892
.L8885:
	addq	$8, %rbp
	cmpq	$1, %rbp
	jbe	.L8925
.L9048:
	xorl	%esi, %esi
	movl	$.LC243, %edi
.L9062:
	call	*%r12
	testq	%rax, %rax
	jne	.L9058
.L8890:
	movl	$.LC342, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9065:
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
	jmp	hrdbf_app_ordscope
.L8925:
	movl	$3, %r14d
	xorl	%r15d, %r15d
	jmp	.L9013
.L8924:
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
	je	.L8929
	cmpl	$1, 36096(%rsi)
	jbe	.L8929
	movl	28(%rsp), %esi
	addq	$1, %rsi
	leaq	(%rsi,%rsi,2), %r9
	leaq	(%rsi,%r9,4), %rsi
	salq	$4, %rsi
	leaq	34224(%rdx,%rsi), %rdx
	leaq	hrdbf_wa_tab(%rcx,%rdx), %r13
.L8930:
	cmpq	$5, %rbp
	je	.L8931
	jle	.L9074
	cmpq	$12, %rbp
	je	.L8935
	jg	.L8940
	cmpq	$7, %rbp
	je	.L8939
	cmpq	$11, %rbp
	je	.L9075
	xorl	%esi, %esi
	xorl	%edi, %edi
	xorl	%r14d, %r14d
	call	hrdbf_app_ordnumber
	movq	%rax, %r15
	jmp	.L9013
.L8929:
	leaq	hrdbf_wa_tab+34224(%rdx,%rcx), %r13
	jmp	.L8930
.L9063:
	call	hrdbf_app_ordkeyno
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.L9013
.L9064:
	call	hrdbf_app_ordkeycount
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.L9013
.L9074:
	cmpq	$-6, %rbp
	je	.L8933
	cmpq	$-5, %rbp
	jge	.L8934
	cmpq	$-8, %rbp
	je	.L8935
	cmpq	$-7, %rbp
	je	.L8936
	imulq	$160912, %rbx, %rbx
	cmpb	$0, hrdbf_wa_tab+39(%rbx)
	jne	.L8878
	movq	hrdbf_wa_tab+24(%rbx), %rax
	testq	%rax, %rax
	je	.L8878
	movl	hrdbf_wa_tab+16(%rbx), %edx
	cmpq	%rax, %rdx
	jb	.L8878
	cmpl	$8, 128(%r13)
	je	.L9076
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
	jmp	hrdbf_app_get_ord
	.p2align 4,,10
	.p2align 3
.L8963:
	xorl	%r13d, %r13d
	jmp	.L8893
.L8940:
	cmpq	$24, %rbp
	je	.L8943
	cmpq	$25, %rbp
	jne	.L8936
	movzwl	28(%r13), %eax
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.L9013
.L8934:
	cmpq	$1, %rbp
	je	.L8933
	jg	.L8938
	cmpq	$-3, %rbp
	jge	.L8939
.L8938:
	movq	%rax, %rdx
	imulq	$160912, %rbx, %rbx
	xorl	%esi, %esi
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	movq	hrdbf_wa_tab+36104(%rdx,%rbx), %rbp
	leaq	22(%rbp), %rdx
	testl	%edi, %edi
	je	.L8952
	jmp	.L9077
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L8954:
	addq	$1, %rsi
	cmpq	$256, %rsi
	je	.L8953
.L8952:
	cmpb	$0, 22(%rbp,%rsi)
	jne	.L8954
.L8951:
	movq	%rdx, %rdi
	call	*%r12
	testq	%rax, %rax
	jne	.L9058
	jmp	.L8890
	.p2align 4,,10
	.p2align 3
.L9075:
	movl	44(%r13), %esi
	xorl	%eax, %eax
	movl	$3, %r14d
	testl	%esi, %esi
	setne	%al
	movq	%rax, %r15
	jmp	.L9013
.L8939:
	salq	$12, %rax
	leaq	123576(%rcx,%rax), %rax
	movzbl	hrdbf_wa_tab(%rax), %ecx
	leaq	hrdbf_wa_tab(%rax), %rdi
	testb	%cl, %cl
	je	.L8967
	xorl	%eax, %eax
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	jmp	.L8947
.L9079:
	cmpb	$47, %cl
	je	.L8968
	cmpb	$46, %cl
	cmove	%rsi, %rax
.L8946:
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L9078
.L8947:
	movq	%rdx, %rsi
	addq	$1, %rdx
	cmpb	$92, %cl
	jne	.L9079
.L8968:
	movq	%rdx, %r8
	xorl	%eax, %eax
	jmp	.L8946
.L9078:
	testq	%rax, %rax
	je	.L8945
.L8948:
	subq	%r8, %rax
	addq	%r8, %rdi
	movq	%rax, %rsi
	call	*%r12
	testq	%rax, %rax
	jne	.L9058
	jmp	.L8890
	.p2align 4,,10
	.p2align 3
.L8935:
	movl	204(%r13), %ecx
	xorl	%eax, %eax
	movl	$3, %r14d
	testl	%ecx, %ecx
	setne	%al
	movq	%rax, %r15
	jmp	.L9013
.L8936:
	movl	36(%r13), %edx
	xorl	%eax, %eax
	movl	$3, %r14d
	testl	%edx, %edx
	setne	%al
	movq	%rax, %r15
	jmp	.L9013
.L8933:
	movl	44(%r13), %edi
	testl	%edi, %edi
	je	.L9048
	movl	56(%r13), %esi
	movq	48(%r13), %rdi
	jmp	.L9062
.L8943:
	cmpl	$8, 128(%r13)
	movl	$67, %eax
	je	.L8957
	imulq	$10057, %rbx, %rbx
	movzwl	30(%r13), %eax
	leaq	4(%rax,%rbx), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
.L8957:
	movb	%al, 23(%rsp)
	leaq	23(%rsp), %rdi
	movl	$1, %esi
	jmp	.L9062
.L8931:
	movl	28(%rsp), %esi
	leaq	288(%rsp), %rbx
	movl	%r8d, %edi
	movq	%rbx, %rdx
	call	hrdbf_app_order_name
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	*%r12
	testq	%rax, %rax
	jne	.L9058
	jmp	.L8890
.L8967:
	xorl	%r8d, %r8d
	xorl	%edx, %edx
.L8945:
	movq	%rdx, %rax
	jmp	.L8948
.L9077:
	imulq	$1920, %rax, %rax
	leaq	288(%rsp), %rdx
	movq	%rbp, %rdi
	movq	hrdbf_wa_tab+36120(%rbx,%rax), %rsi
	call	hrcdx_directory
	movl	%eax, %edx
	movl	28(%rsp), %eax
	cmpl	%edx, %eax
	jnb	.L9080
	salq	$4, %rax
	movl	300(%rsp,%rax), %eax
	movzwl	510(%rbp,%rax), %esi
	leaq	512(%rbp,%rax), %rdx
	subl	$1, %esi
	movslq	%esi, %rsi
	jmp	.L8951
.L8953:
	movl	$.LC345, %edi
	call	hrdbf_app_fail
.L9080:
	movl	$.LC344, %edi
	call	hrdbf_app_fail
.L9070:
	movl	$.LC343, %edi
	call	hrdbf_app_fail
.L9067:
	movl	$.LC341, %edi
	call	hrdbf_app_fail
.L9076:
	leaq	32(%rsp), %rbx
	leaq	hrdbf_wa_tab(%rcx), %rsi
	movq	%r13, %rdi
	movl	%eax, %edx
	movq	%rbx, %rcx
	call	hrntx_key_encode
	movzwl	28(%r13), %esi
	movq	%rbx, %rdi
	call	*%r12
	testq	%rax, %rax
	jne	.L9058
	jmp	.L8890
	.size	hrdbf_app_ordmeta, .-hrdbf_app_ordmeta
	.section	.rodata.str1.8
	.align 8
.LC346:
	.string	"hbc: DbStruct allocation failed\n"
	.align 8
.LC347:
	.string	"hbc: DbStruct row allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_dbstruct
	.type	hrdbf_app_dbstruct, @function
hrdbf_app_dbstruct:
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
	je	.L9082
	movzwl	hrdbf_wa_tab+36(%r14), %r12d
	movq	%rdi, %rdx
	movq	%r12, %rdi
	salq	$4, %rdi
	addq	$8, %rdi
	call	*%rdx
	testq	%rax, %rax
	je	.L9092
	leaq	8(%rax), %rcx
	movq	%r12, (%rax)
	movq	%rcx, 40(%rsp)
	testl	%r12d, %r12d
	je	.L9081
	leal	-1(%r12), %edx
	movq	40(%rsp), %rbp
	leaq	hrdbf_wa_tab+75(%r14), %rbx
	salq	$4, %rdx
	leaq	24(%rax,%rdx), %rax
	movq	%rax, 32(%rsp)
	.p2align 4
	.p2align 3
.L9089:
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L9091:
	cmpb	$0, hrdbf_wa_tab+64(%r14,%rsi)
	je	.L9086
	addq	$1, %rsi
	cmpq	$11, %rsi
	jne	.L9091
.L9086:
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
	je	.L9088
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
	je	.L9088
	movq	$4, 24(%r15)
	movq	16(%rsp), %rax
	movl	$1, %esi
	movq	%rbx, %rdi
	call	*%rax
	movq	%rax, 32(%r15)
	testq	%rax, %rax
	je	.L9088
	addq	$16, %rbp
	movq	%r13, 48(%r15)
	addq	$16, %rbx
	addq	$16, %r14
	movq	32(%rsp), %rax
	movq	$9, 40(%r15)
	movq	$9, 56(%r15)
	movq	%r12, 64(%r15)
	cmpq	%rax, %rbp
	jne	.L9089
.L9081:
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
.L9088:
	movl	$.LC347, %edi
	call	hrdbf_app_fail
.L9082:
	movq	24(%rsp), %rax
	movl	$8, %edi
	call	*%rax
	testq	%rax, %rax
	jne	.L9112
.L9092:
	movl	$.LC346, %edi
	call	hrdbf_app_fail
.L9112:
	movq	$0, (%rax)
	addq	$8, %rax
	movq	%rax, 40(%rsp)
	jmp	.L9081
	.size	hrdbf_app_dbstruct, .-hrdbf_app_dbstruct
	.section	.rodata.str1.8
	.align 8
.LC348:
	.string	"hbc: RddList expects RDT_FULL or RDT_TRANSFER\n"
	.align 8
.LC349:
	.string	"hbc: RddList allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_rddlist
	.type	hrdbf_app_rddlist, @function
hrdbf_app_rddlist:
	pushq	%r13
	leaq	1(%rdi), %rax
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	cmpq	$3, %rax
	ja	.L9128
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
	je	.L9117
	movq	%r13, (%rax)
	leaq	8(%rax), %r13
	cmpq	$2, %r12
	je	.L9113
	movq	$2, 8(%rax)
	movl	$6, %esi
	movl	$.LC12, %edi
	call	*%rbp
	movq	%rax, 16(%rbx)
	testq	%rax, %rax
	je	.L9117
	movq	$2, 24(%rbx)
	movl	$6, %esi
	movl	$.LC13, %edi
	call	*%rbp
	movq	%rax, 32(%rbx)
	testq	%rax, %rax
	je	.L9117
.L9113:
	addq	$8, %rsp
	movq	%r13, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L9117:
	movl	$.LC349, %edi
	call	hrdbf_app_fail
.L9128:
	movl	$.LC348, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rddlist, .-hrdbf_app_rddlist
	.section	.rodata.str1.8
	.align 8
.LC350:
	.string	"hbc: invalid relation metadata operation\n"
	.text
	.p2align 4
	.globl	hrdbf_app_relmeta
	.type	hrdbf_app_relmeta, @function
hrdbf_app_relmeta:
	subq	$8, %rsp
	cmpq	$1, %rdi
	ja	.L9144
	leaq	-1(%rsi), %rax
	movq	%rdx, %rcx
	cmpq	$7, %rax
	ja	.L9131
	movl	hrdbf_wa_cur(%rip), %r9d
	imulq	$160912, %r9, %r8
	cmpb	$0, hrdbf_wa_tab+40(%r8)
	leaq	hrdbf_wa_tab(%r8), %rax
	je	.L9131
	xorl	%edx, %edx
	jmp	.L9135
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L9132:
	addl	$1, %edx
	addq	$4, %rax
	cmpl	$8, %edx
	je	.L9131
.L9135:
	cmpl	%esi, 156672(%rax)
	jne	.L9132
	movl	156640(%rax), %r10d
	testl	%r10d, %r10d
	je	.L9132
	cmpq	$1, %rdi
	jne	.L9133
	leal	1(%rdx), %eax
	xorl	%edx, %edx
	jmp	.L9134
	.p2align 4,,10
	.p2align 3
.L9131:
	cmpq	$1, %rdi
	je	.L9138
	xorl	%esi, %esi
	movl	$.LC243, %edi
	call	*%rcx
	testq	%rax, %rax
	je	.L9136
.L9137:
	movl	$4, %edx
.L9134:
	xchgq	%rdx, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9138:
	xorl	%edx, %edx
	xorl	%eax, %eax
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
.L9133:
	imulq	$160912, %r9, %r9
	leaq	(%rdx,%rdx,4), %rax
	leaq	(%rdx,%rax,2), %rax
	leaq	hrdbf_wa_tab+156712(%r8,%rax), %rdi
	movzbl	hrdbf_wa_tab+156704(%rdx,%r9), %esi
	call	*%rcx
	testq	%rax, %rax
	jne	.L9137
.L9136:
	movl	$.LC342, %edi
	call	hrdbf_app_fail
.L9144:
	movl	$.LC350, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_relmeta, .-hrdbf_app_relmeta
	.section	.rodata.str1.8
	.align 8
.LC351:
	.string	"hbc: invalid RddInfo driver mode\n"
	.section	.rodata.str1.1
.LC352:
	.string	".dbf"
	.section	.rodata.str1.8
	.align 8
.LC353:
	.string	"hbc: RddInfo unsupported read-only selector\n"
	.text
	.p2align 4
	.globl	hrdbf_app_rddinfo
	.type	hrdbf_app_rddinfo, @function
hrdbf_app_rddinfo:
	subq	$8, %rsp
	cmpq	$2, %rsi
	ja	.L9164
	movl	hrdbf_default_cdx(%rip), %eax
	cmove	%rax, %rsi
	cmpq	$7, %rdi
	je	.L9148
	jle	.L9165
	movq	%rdi, %rax
	andq	$-5, %rax
	cmpq	$11, %rax
	je	.L9156
	cmpq	$10, %rdi
	jne	.L9152
.L9157:
	movl	$3, %edx
	movl	$1, %eax
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L9165:
	cmpq	$1, %rdi
	je	.L9157
	cmpq	$5, %rdi
	jne	.L9152
	movl	$4, %esi
	movl	$.LC352, %edi
	call	*%rdx
	testq	%rax, %rax
	je	.L9154
.L9158:
	movl	$4, %edx
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L9148:
	testq	%rsi, %rsi
	movl	$.LC339, %edi
	movl	$.LC338, %eax
	movl	$4, %esi
	cmovne	%rax, %rdi
	call	*%rdx
	testq	%rax, %rax
	jne	.L9158
.L9154:
	movl	$.LC342, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9156:
	movl	$3, %edx
	xorl	%eax, %eax
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
.L9152:
	movl	$.LC353, %edi
	call	hrdbf_app_fail
.L9164:
	movl	$.LC351, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rddinfo, .-hrdbf_app_rddinfo
	.section	.rodata.str1.8
	.align 8
.LC354:
	.string	"hbc: DbFieldInfo unsupported read-only selector\n"
	.text
	.p2align 4
	.globl	hrdbf_app_fieldinfo
	.type	hrdbf_app_fieldinfo, @function
hrdbf_app_fieldinfo:
	leaq	-1(%rdi), %rax
	subq	$8, %rsp
	movq	%rdi, %r9
	cmpq	$3, %rax
	ja	.L9174
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %r10
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L9170
	movq	%rsi, %rdi
	testq	%rsi, %rsi
	jle	.L9170
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	cmpq	%rsi, %rax
	jl	.L9170
	leal	-1(%r9), %esi
	call	hrdbf_app_fieldmeta
	xorl	%ecx, %ecx
	movq	%rax, %rdi
	cmpq	$2, %r9
	jg	.L9168
	movq	%rdx, %rsi
	call	*%r10
	testq	%rax, %rax
	je	.L9175
	movl	$4, %ecx
	jmp	.L9168
	.p2align 4,,10
	.p2align 3
.L9170:
	movl	$1, %ecx
	xorl	%eax, %eax
.L9168:
	movq	%rax, %rdx
	addq	$8, %rsp
	movq	%rcx, %rax
	ret
.L9174:
	movl	$.LC354, %edi
	call	hrdbf_app_fail
.L9175:
	movl	$.LC342, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fieldinfo, .-hrdbf_app_fieldinfo
	.section	.rodata.str1.8
	.align 8
.LC355:
	.string	"hbc: DbRecordInfo unsupported read-only selector\n"
	.text
	.p2align 4
	.globl	hrdbf_app_recordinfo
	.type	hrdbf_app_recordinfo, @function
hrdbf_app_recordinfo:
	movq	%rsi, %rax
	leaq	-1(%rdi), %rsi
	subq	$8, %rsp
	movq	%rdx, %r9
	movl	hrdbf_wa_cur(%rip), %edx
	cmpq	$6, %rsi
	ja	.L9218
	imulq	$160912, %rdx, %rsi
	movq	%rdi, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	leaq	hrdbf_wa_tab(%rsi), %rdi
	je	.L9194
	testq	%rax, %rax
	js	.L9194
	jne	.L9179
	cmpq	$3, %rcx
	je	.L9180
	movq	24(%rdi), %rax
	cmpq	$4, %rcx
	je	.L9182
	testq	%rax, %rax
	jne	.L9183
	xorl	%edx, %edx
	jmp	.L9185
	.p2align 4,,10
	.p2align 3
.L9179:
	cmpq	$3, %rcx
	je	.L9180
	cmpq	$4, %rcx
	je	.L9182
.L9183:
	imulq	$160912, %rdx, %r8
	movl	hrdbf_wa_tab+16(%r8), %edi
	leaq	hrdbf_wa_tab(%r8), %rsi
	cmpq	%rax, %rdi
	jnb	.L9186
	movq	24(%rsi), %rdx
.L9185:
	cmpq	$1, %rcx
	jne	.L9194
	cmpq	%rdx, %rax
	je	.L9197
	.p2align 4
	.p2align 3
.L9194:
	movl	$1, %edx
	xorl	%eax, %eax
.L9178:
	xchgq	%rdx, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9180:
	imulq	$160912, %rdx, %rdx
	movzwl	hrdbf_wa_tab+34(%rdx), %eax
	xorl	%edx, %edx
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L9186:
	cmpq	$7, %rcx
	je	.L9188
	cmpq	$4, %rcx
	jle	.L9219
.L9197:
	movl	$3, %edx
	xorl	%eax, %eax
	jmp	.L9178
	.p2align 4,,10
	.p2align 3
.L9182:
	xorl	%edx, %edx
	jmp	.L9178
	.p2align 4,,10
	.p2align 3
.L9219:
	cmpq	$1, %rcx
	je	.L9189
	cmpq	$2, %rcx
	jne	.L9194
	movl	156352(%rsi), %ecx
	testl	%ecx, %ecx
	je	.L9198
	movl	32992(%rsi), %ecx
	testl	%ecx, %ecx
	je	.L9199
	imulq	$40228, %rdx, %rdx
	addq	%rcx, %rdx
	leaq	hrdbf_wa_tab(,%rdx,4), %rcx
	jmp	.L9193
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L9220:
	addq	$4, %rsi
	cmpq	%rsi, %rcx
	je	.L9199
.L9193:
	movl	32996(%rsi), %edx
	cmpq	%rax, %rdx
	jne	.L9220
.L9198:
	movl	$1, %eax
.L9191:
	movl	$3, %edx
	jmp	.L9178
	.p2align 4,,10
	.p2align 3
.L9189:
	movzwl	34(%rsi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rsi), %edx
	addq	hrdbf_wa_tab(%r8), %rax
	cmpb	$42, (%rax,%rdx)
	movl	$3, %edx
	sete	%al
	movzbl	%al, %eax
	jmp	.L9178
	.p2align 4,,10
	.p2align 3
.L9188:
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
	je	.L9221
	movl	$4, %edx
	jmp	.L9178
.L9199:
	xorl	%eax, %eax
	jmp	.L9191
.L9218:
	movl	$.LC355, %edi
	call	hrdbf_app_fail
.L9221:
	movl	$.LC342, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_recordinfo, .-hrdbf_app_recordinfo
	.section	.rodata.str1.8
	.align 8
.LC356:
	.string	"hbc: DbInfo unsupported read-only selector\n"
	.text
	.p2align 4
	.globl	hrdbf_app_dbinfo
	.type	hrdbf_app_dbinfo, @function
hrdbf_app_dbinfo:
	subq	$8, %rsp
	movq	%rsi, %rax
	movl	hrdbf_wa_cur(%rip), %edx
	cmpq	$-1, %rdi
	je	.L9281
	cmpq	$-2, %rdi
	je	.L9282
	cmpq	$36, %rdi
	jg	.L9230
	testq	%rdi, %rdi
	jle	.L9231
	movabsq	$81542513306, %rcx
	btq	%rdi, %rcx
	jnc	.L9231
	imulq	$160912, %rdx, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	leaq	hrdbf_wa_tab(%rcx), %rsi
	je	.L9245
	cmpq	$27, %rdi
	je	.L9237
	jg	.L9238
	cmpq	$9, %rdi
	je	.L9239
	jg	.L9240
	cmpq	$4, %rdi
	je	.L9241
	jg	.L9242
	movl	$3, %r8d
	movl	$1, %r9d
	cmpq	$1, %rdi
	je	.L9226
	cmpq	$3, %rdi
	jne	.L9245
	imulq	$160912, %rdx, %rdx
	xorl	%r8d, %r8d
	movzwl	hrdbf_wa_tab+32(%rdx), %eax
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9230:
	cmpq	$129, %rdi
	je	.L9233
.L9231:
	movl	$.LC356, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9245:
	movl	$1, %r8d
.L9276:
	xorl	%r9d, %r9d
.L9226:
	movq	%r8, %rax
	movq	%r9, %rdx
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9281:
	imulq	$160912, %rdx, %rcx
	xorl	%esi, %esi
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	jne	.L9283
.L9224:
	imulq	$160912, %rdx, %rdi
	addq	$hrdbf_wa_tab+156808, %rdi
.L9280:
	call	*%rax
	testq	%rax, %rax
	je	.L9229
.L9278:
	movq	%rax, %r9
	movl	$4, %r8d
	addq	$8, %rsp
	movq	%r8, %rax
	movq	%r9, %rdx
	ret
	.p2align 4,,10
	.p2align 3
.L9283:
	movq	hrdbf_wa_tab+160904(%rcx), %rsi
	jmp	.L9224
	.p2align 4,,10
	.p2align 3
.L9282:
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L9259
	movl	hrdbf_wa_tab+119464(%rdx), %edi
	movl	$6, %esi
	testl	%edi, %edi
	je	.L9260
	movl	$.LC13, %edi
	jmp	.L9280
	.p2align 4,,10
	.p2align 3
.L9238:
	cmpq	$31, %rdi
	je	.L9250
	jg	.L9251
	cmpq	$29, %rdi
	je	.L9252
	cmpq	$30, %rdi
	je	.L9284
	imulq	$160912, %rdx, %rdx
	movq	hrdbf_wa_tab+160904(%rdx), %rsi
	leaq	hrdbf_wa_tab+156808(%rdx), %rdi
	call	*%rax
	testq	%rax, %rax
	jne	.L9278
.L9229:
	movl	$.LC342, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9259:
	xorl	%esi, %esi
	movl	$.LC243, %edi
	jmp	.L9280
	.p2align 4,,10
	.p2align 3
.L9240:
	cmpq	$22, %rdi
	je	.L9247
	cmpq	$26, %rdi
	je	.L9248
	cmpq	$20, %rdi
	jne	.L9245
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	$3, %r8d
	movl	hrdbf_wa_tab+34024(%rdx), %esi
	testl	%esi, %esi
	setne	%al
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9251:
	cmpq	$36, %rdi
	je	.L9255
	cmpq	$33, %rdi
	jne	.L9245
	imulq	$160912, %rdx, %rdx
	movq	hrdbf_wa_tab+156424(%rdx), %rsi
	leaq	hrdbf_wa_tab+156356(%rdx), %rdi
	jmp	.L9280
	.p2align 4,,10
	.p2align 3
.L9260:
	movl	$.LC12, %edi
	jmp	.L9280
	.p2align 4,,10
	.p2align 3
.L9233:
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L9245
	movl	34028(%rax), %eax
	movl	$3, %r8d
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9248:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	$3, %r8d
	cmpb	$0, hrdbf_wa_tab+38(%rdx)
	setne	%al
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9239:
	movl	$4, %esi
	movl	$.LC352, %edi
	call	*%rax
	testq	%rax, %rax
	jne	.L9278
	jmp	.L9229
	.p2align 4,,10
	.p2align 3
.L9284:
	imulq	$160912, %rdx, %rdx
	xorl	%r8d, %r8d
	movzwl	hrdbf_wa_tab+36(%rdx), %eax
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9255:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	$3, %r8d
	movl	hrdbf_wa_tab+156352(%rdx), %edx
	testl	%edx, %edx
	setne	%al
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9242:
	cmpq	$7, %rdi
	jne	.L9245
	imulq	$160912, %rdx, %rdx
	xorl	%r8d, %r8d
	movzwl	hrdbf_wa_tab+34(%rdx), %eax
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9247:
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
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9241:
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
	call	hrv_validate
	movl	$11, %r8d
	testl	%eax, %eax
	je	.L9226
	jmp	.L9276
	.p2align 4,,10
	.p2align 3
.L9237:
	xorl	%eax, %eax
	cmpb	$0, 39(%rsi)
	movl	$3, %r8d
	setne	%al
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9252:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	$3, %r8d
	movl	hrdbf_wa_tab+119232(%rdx), %ecx
	testl	%ecx, %ecx
	setne	%al
	movq	%rax, %r9
	jmp	.L9226
	.p2align 4,,10
	.p2align 3
.L9250:
	movl	32992(%rsi), %eax
	xorl	%r8d, %r8d
	movq	%rax, %r9
	jmp	.L9226
	.size	hrdbf_app_dbinfo, .-hrdbf_app_dbinfo
	.section	.rodata.str1.8
	.align 8
.LC357:
	.string	"hbc: IndexKey() requires an active NTX order, not CDX\n"
	.align 8
.LC358:
	.string	"hbc: IndexKey() encountered an invalid NTX expression\n"
	.text
	.p2align 4
	.globl	hrdbf_app_indexkey
	.type	hrdbf_app_indexkey, @function
hrdbf_app_indexkey:
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L9296
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	119236(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L9293
	movl	119216(%rdx), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movq	34224(%rax), %rdx
	testq	%rdx, %rdx
	je	.L9293
	movl	36140(%rax), %eax
	testl	%eax, %eax
	jne	.L9297
	leaq	22(%rdx), %rcx
	xorl	%eax, %eax
	jmp	.L9289
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L9291:
	addq	$1, %rax
	cmpq	$256, %rax
	je	.L9290
.L9289:
	cmpb	$0, 22(%rdx,%rax)
	jne	.L9291
	movq	%rax, %rdx
	addq	$8, %rsp
	movq	%rcx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L9293:
	xorl	%eax, %eax
	movl	$.LC243, %ecx
	addq	$8, %rsp
	movq	%rax, %rdx
	movq	%rcx, %rax
	ret
.L9296:
	movl	$.LC341, %edi
	call	hrdbf_app_fail
.L9290:
	movl	$.LC358, %edi
	call	hrdbf_app_fail
.L9297:
	movl	$.LC357, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_indexkey, .-hrdbf_app_indexkey
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L9300
	movzbl	38(%rdx), %eax
	ret
.L9300:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L9303
	movzbl	39(%rdx), %eax
	ret
.L9303:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.L9308
	movq	24(%rcx), %rdx
	movl	16(%rcx), %edi
	xorl	%esi, %esi
	cmpq	%rdx, %rdi
	jb	.L9304
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	xorl	%esi, %esi
	cmpb	$42, (%rdx,%rcx)
	sete	%sil
.L9304:
	movq	%rsi, %rax
	ret
.L9308:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_deleted, .-hrdbf_app_deleted
	.p2align 4
	.globl	hrdbf_app_get
	.type	hrdbf_app_get, @function
hrdbf_app_get:
	jmp	hrdbf_app_get_ord
	.size	hrdbf_app_get, .-hrdbf_app_get
	.p2align 4
	.globl	hrdbf_app_get_name
	.type	hrdbf_app_get_name, @function
hrdbf_app_get_name:
	pushq	%rbp
	movq	%rsi, %r9
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.L9311
	movzwl	hrdbf_wa_tab+36(%rsi), %ebp
	movq	%rdi, %r10
	testw	%bp, %bp
	je	.L9313
	movq	%rdx, %rbx
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.L9323:
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L9314:
	cmpb	$0, (%rsi,%rax)
	je	.L9332
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L9314
	cmpq	$11, %r9
	je	.L9331
.L9315:
	addl	$1, %r11d
	addq	$16, %rsi
	cmpl	%ebp, %r11d
	jne	.L9323
.L9313:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L9332:
	cmpq	%rax, %r9
	jne	.L9315
	testq	%r9, %r9
	je	.L9318
.L9331:
	xorl	%ecx, %ecx
	jmp	.L9322
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L9333:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L9318
.L9322:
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
	je	.L9333
	cmpq	%rcx, %r9
	jne	.L9315
.L9318:
	addq	$8, %rsp
	movq	%rbx, %rsi
	leal	1(%r11), %edi
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_get_ord
.L9311:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata.str1.8
	.align 8
.LC359:
	.string	"hbc: DBF refresh unlock failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_refresh
	.type	hrdbf_app_refresh, @function
hrdbf_app_refresh:
	pushq	%rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.L9351
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L9338
	cmpl	$1, 34020(%rdx)
	jle	.L9345
	movl	34024(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.L9345
	cmpl	$4, 156344(%rdx)
	je	.L9338
	pxor	%xmm0, %xmm0
	movl	$72, %r9d
	movl	$37, %esi
	movq	34032(%rdx), %rdi
	movaps	%xmm0, (%rsp)
	movq	%rsp, %rdx
	movaps	%xmm0, 16(%rsp)
	movdqa	.LC118(%rip), %xmm0
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.L9339:
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L9339
	testq	%rax, %rax
	js	.L9338
	imulq	$160912, %r8, %r8
	leaq	hrdbf_wa_tab(%r8), %rbx
	movq	%rbx, %rdi
	call	hrdbf_file_refresh_locked
	movdqa	.LC118(%rip), %xmm0
	movq	%rsp, %rdx
	testl	%eax, %eax
	movl	%eax, %ebp
	je	.L9352
.L9340:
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
.L9341:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L9341
	testq	%rax, %rax
	js	.L9353
	testl	%ebp, %ebp
	je	.L9354
.L9343:
	xorl	%eax, %eax
	testl	%ebp, %ebp
	sete	%al
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L9338:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L9345:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L9352:
	call	hrdbf_app_reload_production
	movdqa	.LC118(%rip), %xmm0
	movq	%rsp, %rdx
	jmp	.L9340
	.p2align 4,,10
	.p2align 3
.L9354:
	call	hrdbf_app_sync_relation
	jmp	.L9343
.L9351:
	call	hrdbf_app_no_callback.part.0
.L9353:
	movl	$.LC359, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_refresh, .-hrdbf_app_refresh
	.p2align 4
	.type	hrdbf_app_raw_skip, @function
hrdbf_app_raw_skip:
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
	je	.L9419
	movl	$0, 119232(%r10)
	movq	%rdi, %r11
	testq	%rdi, %rdi
	jne	.L9357
	movl	156352(%r10), %r13d
	testl	%r13d, %r13d
	jne	.L9420
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.L9355
	movl	hrdbf_app_set_del(%rip), %r9d
	testl	%r9d, %r9d
	jne	.L9355
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%r12,%rax)
	je	.L9386
	movl	119236(%r10), %ecx
	testl	%ecx, %ecx
	je	.L9386
.L9355:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L9357:
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.L9361
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L9421
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%r12,%rax)
	je	.L9386
	movl	119236(%r10), %edx
	testl	%edx, %edx
	je	.L9386
	movb	$0, 38(%r10)
	movq	119224(%r10), %rdx
	movq	%r11, %rax
	testq	%r11, %r11
	jle	.L9388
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
.L9391:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L9386:
	imulq	$160912, %rbx, %rdi
	addq	$8, %rsp
	movq	%r11, %rsi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	addq	$hrdbf_wa_tab, %rdi
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.L9420:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_refresh
	.p2align 4,,10
	.p2align 3
.L9361:
	movl	119236(%r10), %eax
	testl	%eax, %eax
	jne	.L9393
	call	hrdbf_app_view_count
	movq	%rax, %rbp
.L9394:
	imulq	$160912, %rbx, %rax
	movq	hrdbf_wa_tab+24(%rax), %r13
	testq	%r13, %r13
	jne	.L9365
	movq	%r11, %r12
	movl	$1, %eax
	negq	%r12
	cmovs	%r11, %r12
	testq	%r11, %r11
	jg	.L9368
.L9370:
	imulq	$160912, %rbx, %rbx
	xorl	%edi, %edi
	call	hrdbf_app_view_edge
	movb	$1, hrdbf_wa_tab+38(%rbx)
	jmp	.L9355
	.p2align 4,,10
	.p2align 3
.L9388:
	negq	%rax
	cmpq	%rax, %rdx
	jnb	.L9392
	movq	$0, 119224(%r10)
	movb	$1, 38(%r10)
	jmp	.L9391
	.p2align 4,,10
	.p2align 3
.L9421:
	movl	16(%r10), %esi
	movq	24(%r10), %rdx
	movb	$0, 38(%r10)
	movq	%r11, %rdi
	testq	%r11, %r11
	jle	.L9375
	.p2align 4
	.p2align 3
.L9379:
	cmpq	%rdx, %rsi
	jnb	.L9376
	jmp	.L9422
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L9424:
	movzwl	34(%r10), %eax
	imulq	%rcx, %rax
	movzwl	32(%r10), %ecx
	addq	(%r10), %rax
	cmpb	$42, (%rax,%rcx)
	jne	.L9423
.L9376:
	movq	%rdx, %rcx
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	jnb	.L9424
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
.L9423:
	movq	%rdx, 24(%r10)
	subq	$1, %rdi
	jne	.L9379
.L9417:
	movb	$0, 39(%r10)
	jmp	.L9355
	.p2align 4,,10
	.p2align 3
.L9393:
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	movq	hrdbf_wa_tab+34224(%r12,%rax), %rdi
	call	hrdbf_app_view_count
	movq	%rax, %rbp
	testq	%rdi, %rdi
	je	.L9394
	movl	119240(%r10), %edi
	xorl	%eax, %eax
	movq	119224(%r10), %r13
	testl	%edi, %edi
	setne	%al
.L9364:
	cmpq	%rbp, %r13
	movq	%r11, %r12
	cmova	%rbp, %r13
	negq	%r12
	cmovs	%r11, %r12
	testq	%r11, %r11
	jle	.L9374
	xorl	$1, %eax
.L9368:
	xorl	%ebx, %ebx
	cmpq	%rbp, %r13
	setb	%bl
	andq	%rax, %rbx
	addq	%r13, %rbx
	cmpq	%rbp, %rbx
	jnb	.L9373
	.p2align 4
	.p2align 3
.L9371:
	movq	%rbx, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L9372
	subq	$1, %r12
	je	.L9425
.L9372:
	addq	$1, %rbx
	cmpq	%rbp, %rbx
	jne	.L9371
.L9373:
	xorl	%esi, %esi
	movq	%rbp, %rdi
.L9418:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_view_place
	.p2align 4,,10
	.p2align 3
.L9374:
	testq	%r13, %r13
	je	.L9370
	subq	$1, %r13
	movq	%r13, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L9374
	subq	$1, %r12
	jne	.L9374
	xorl	%esi, %esi
	movq	%r13, %rdi
	jmp	.L9418
.L9392:
	addq	%r11, %rdx
	movq	%rdx, 119224(%r10)
	jmp	.L9391
.L9365:
	subq	$1, %r13
	xorl	%eax, %eax
	jmp	.L9364
.L9375:
	negq	%r11
	leal	1(%rsi), %edi
.L9385:
	cmpq	%rdi, %rdx
	cmova	%rdi, %rdx
	jmp	.L9384
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L9380:
	movzwl	34(%r10), %ecx
	subq	$2, %rax
	imulq	%rcx, %rax
	movzwl	32(%r10), %ecx
	addq	(%r10), %rax
	cmpb	$42, (%rax,%rcx)
	jne	.L9426
.L9384:
	movq	%rdx, %rax
	subq	$1, %rdx
	jne	.L9380
	movl	%esi, %edi
	testl	%esi, %esi
	je	.L9396
	imulq	$160912, %rbx, %rdx
	movzwl	hrdbf_wa_tab+32(%rdx), %eax
	movzwl	hrdbf_wa_tab+34(%rdx), %ecx
	addq	hrdbf_wa_tab(%rdx), %rax
	movl	$1, %edx
	jmp	.L9382
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L9383:
	addq	$1, %rdx
	addq	%rcx, %rax
	cmpq	%rdx, %rdi
	jb	.L9381
.L9382:
	cmpb	$42, (%rax)
	je	.L9383
.L9381:
	imulq	$160912, %rbx, %rbx
	movl	$1, %esi
	movq	%rdx, hrdbf_wa_tab+24(%rbx)
	movw	%si, hrdbf_wa_tab+38(%rbx)
	jmp	.L9355
.L9426:
	movq	%rdx, 24(%r10)
	subq	$1, %r11
	jne	.L9385
	jmp	.L9417
.L9425:
	xorl	%esi, %esi
	movq	%rbx, %rdi
	jmp	.L9418
.L9422:
	imulq	$160912, %rbx, %rbx
	movb	$1, hrdbf_wa_tab+39(%rbx)
	jmp	.L9355
.L9396:
	movl	$1, %edx
	jmp	.L9381
.L9419:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_raw_skip, .-hrdbf_app_raw_skip
	.p2align 4
	.globl	hrdbf_app_skip
	.type	hrdbf_app_skip, @function
hrdbf_app_skip:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9430
	call	hrdbf_app_raw_skip
	addq	$8, %rsp
	jmp	hrdbf_app_sync_relation
.L9430:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata.str1.1
.LC360:
	.string	"hbc: invalid DBEval scope\n"
	.text
	.p2align 4
	.globl	hrdbf_app_eval
	.type	hrdbf_app_eval, @function
hrdbf_app_eval:
	movl	hrdbf_callback_mode(%rip), %r10d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	testl	%r10d, %r10d
	jne	.L9469
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %r13
	imulq	$160912, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L9470
	cmpq	$-1, %rcx
	movq	%rcx, %rbx
	movq	%r8, %rbp
	setl	%dl
	cmpq	$-1, %r8
	setl	%cl
	orb	%cl, %dl
	jne	.L9434
	movq	%rdi, %r14
	testq	%rdi, %rdi
	je	.L9434
	cmpq	$-1, %rbx
	setne	%cl
	cmpq	$-1, %r8
	setne	%dl
	testb	%dl, %cl
	jne	.L9434
	testq	%r8, %r8
	je	.L9434
	testq	%rbx, %rbx
	je	.L9431
	movq	%rsi, %r12
	cmpq	$-1, %r8
	jne	.L9471
	cmpq	$-1, %rbx
	jne	.L9439
	testq	%r9, %r9
	jne	.L9439
	testq	%r13, %r13
	jne	.L9439
	call	hrdbf_app_raw_top
	jmp	.L9468
	.p2align 4,,10
	.p2align 3
.L9444:
	testq	%r12, %r12
	je	.L9442
	movl	$1, %esi
	movq	%r12, %rdi
	call	hrdbf_app_call_block
	testq	%rax, %rax
	je	.L9445
.L9442:
	movl	$2, %esi
	movq	%r14, %rdi
	call	hrdbf_app_call_block
	call	hrdbf_app_sync_relation
.L9445:
	cmpq	$-1, %rbp
	jne	.L9431
	testq	%rbx, %rbx
	jle	.L9446
	subq	$1, %rbx
	je	.L9431
.L9446:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9472
	movl	$1, %edi
	call	hrdbf_app_raw_skip
.L9468:
	call	hrdbf_app_sync_relation
	movl	hrdbf_wa_cur(%rip), %eax
.L9439:
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+39(%rax)
	jne	.L9431
	testq	%r13, %r13
	je	.L9444
	movl	$1, %esi
	movq	%r13, %rdi
	call	hrdbf_app_call_block
	testq	%rax, %rax
	jne	.L9444
.L9431:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L9471:
	movq	%r8, %rdi
	call	hrdbf_app_goto
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.L9439
.L9472:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
.L9434:
	movl	$.LC360, %edi
	call	hrdbf_app_fail
.L9470:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L9469:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_eval, .-hrdbf_app_eval
	.p2align 4
	.globl	hrdbf_app_flock
	.type	hrdbf_app_flock, @function
hrdbf_app_flock:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9487
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.L9488
	movq	%rbx, %rdi
	movl	34024(%rbx), %ebp
	call	hrdbf_file_lock
	movl	%eax, %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L9473
	cmpl	$3, 34020(%rbx)
	jne	.L9477
	testl	%ebp, %ebp
	je	.L9489
.L9477:
	movl	$1, %eax
.L9473:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L9489:
	call	hrdbf_app_reload_production
	jmp	.L9477
.L9487:
	call	hrdbf_app_no_callback.part.0
.L9488:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_flock, .-hrdbf_app_flock
	.p2align 4
	.globl	hrdbf_app_rlock
	.type	hrdbf_app_rlock, @function
hrdbf_app_rlock:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.L9503
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.L9504
	cmpl	$3, 34020(%rcx)
	jne	.L9493
	cmpl	$1, 156344(%rcx)
	je	.L9505
.L9493:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	cmpb	$0, hrdbf_wa_tab+39(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	jne	.L9490
	movq	24(%rdi), %rax
	testq	%rax, %rax
	je	.L9490
	movl	16(%rdi), %edx
	cmpq	%rax, %rdx
	jb	.L9498
	movq	%rax, %rsi
	call	hrdbf_file_rlock_at
	cltq
.L9490:
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9498:
	xorl	%eax, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9505:
	movl	34024(%rcx), %ecx
	xorl	%eax, %eax
	testl	%ecx, %ecx
	jne	.L9493
	jmp	.L9490
.L9503:
	call	hrdbf_app_no_callback.part.0
.L9504:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rlock, .-hrdbf_app_rlock
	.p2align 4
	.globl	hrdbf_app_rlock_at
	.type	hrdbf_app_rlock_at, @function
hrdbf_app_rlock_at:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.L9514
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.L9515
	cmpl	$3, 34020(%rcx)
	movq	%rdi, %rsi
	je	.L9516
.L9509:
	xorl	%eax, %eax
	testq	%rsi, %rsi
	jle	.L9506
	imulq	$160912, %rdx, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rdi
	call	hrdbf_file_rlock_at
	cltq
.L9506:
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9516:
	cmpl	$1, 156344(%rcx)
	jne	.L9509
	movl	34024(%rcx), %ecx
	xorl	%eax, %eax
	testl	%ecx, %ecx
	jne	.L9509
	jmp	.L9506
.L9514:
	call	hrdbf_app_no_callback.part.0
.L9515:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rlock_at, .-hrdbf_app_rlock_at
	.section	.rodata.str1.8
	.align 8
.LC361:
	.string	"hbc: DBF record unlock failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_runlock_at
	.type	hrdbf_app_runlock_at, @function
hrdbf_app_runlock_at:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9525
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdi, %rsi
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.L9526
	testq	%rsi, %rsi
	jg	.L9527
.L9517:
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9527:
	call	hrdbf_file_runlock_at
	testl	%eax, %eax
	je	.L9517
	movl	$.LC361, %edi
	call	hrdbf_app_fail
.L9526:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L9525:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_runlock_at, .-hrdbf_app_runlock_at
	.section	.rodata.str1.8
	.align 8
.LC362:
	.string	"hbc: DBF lock list allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_rlock_list
	.type	hrdbf_app_rlock_list, @function
hrdbf_app_rlock_list:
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
	je	.L9537
	movq	%r12, (%rax)
	testl	%r12d, %r12d
	je	.L9530
	movl	hrdbf_wa_cur(%rip), %ecx
	movq	%rax, %rdx
	leaq	(%rbx,%rax), %rsi
	imulq	$160912, %rcx, %rcx
	addq	$hrdbf_wa_tab+32996, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L9531:
	movl	(%rcx), %ebx
	movq	$9, 8(%rdx)
	addq	$16, %rdx
	addq	$4, %rcx
	movq	%rbx, (%rdx)
	cmpq	%rsi, %rdx
	jne	.L9531
.L9530:
	popq	%rbx
	addq	$8, %rax
	popq	%rbp
	popq	%r12
	ret
.L9537:
	movl	$.LC362, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rlock_list, .-hrdbf_app_rlock_list
	.section	.rodata.str1.1
.LC363:
	.string	"hbc: DBF unlock failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_unlock
	.type	hrdbf_app_unlock, @function
hrdbf_app_unlock:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9543
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.L9544
	call	hrdbf_file_unlock
	testl	%eax, %eax
	jne	.L9545
	addq	$8, %rsp
	ret
.L9543:
	call	hrdbf_app_no_callback.part.0
.L9545:
	movl	$.LC363, %edi
	call	hrdbf_app_fail
.L9544:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_unlock, .-hrdbf_app_unlock
	.p2align 4
	.globl	hrdbf_app_unlock_all
	.type	hrdbf_app_unlock_all, @function
hrdbf_app_unlock_all:
	movl	hrdbf_callback_mode(%rip), %eax
	pushq	%rbx
	testl	%eax, %eax
	jne	.L9552
	movl	$hrdbf_wa_tab, %ebx
	.p2align 4
	.p2align 3
.L9549:
	movq	%rbx, %rdi
	call	hrdbf_file_unlock
	testl	%eax, %eax
	jne	.L9553
	addq	$160912, %rbx
	cmpq	$hrdbf_wa_tab+1287296, %rbx
	jne	.L9549
	popq	%rbx
	ret
.L9553:
	movl	$.LC363, %edi
	call	hrdbf_app_fail
.L9552:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_unlock_all, .-hrdbf_app_unlock_all
	.section	.rodata.str1.8
	.align 8
.LC364:
	.string	"hbc: DBF field write requires a positioned record\n"
	.align 8
.LC365:
	.string	"hbc: DBF field ordinal outside the open area\n"
	.align 8
.LC366:
	.string	"hbc: DBF memo write requires a writable memo table open\n"
	.align 8
.LC367:
	.string	"hbc: DBF memo write commit failed\n"
	.align 8
.LC368:
	.string	"hbc: indexed or shared numeric field update exceeds stored precision\n"
	.align 8
.LC369:
	.string	"hbc: DBF numeric NTX key cannot represent field update\n"
	.align 8
.LC370:
	.string	"hbc: DBF field write type mismatch\n"
	.align 8
.LC371:
	.string	"hbc: DBF field write encoding rejected\n"
	.align 8
.LC372:
	.string	"hbc: DBF field write commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_fieldput
	.type	hrdbf_app_fieldput, @function
hrdbf_app_fieldput:
	pushq	%r15
	movq	%rdi, %r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$56, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	movq	%rsi, 16(%rsp)
	imulq	$160912, %rbp, %r12
	movq	%rdx, 8(%rsp)
	call	hrdbf_app_require_writable
	leaq	hrdbf_wa_tab(%r12), %rbx
	cmpb	$0, 39(%rbx)
	jne	.L9555
	movq	24(%rbx), %rax
	testq	%rax, %rax
	je	.L9555
	movl	16(%rbx), %edx
	movq	8(%rsp), %rsi
	movq	16(%rsp), %rcx
	cmpq	%rax, %rdx
	jb	.L9555
	testq	%r15, %r15
	jle	.L9557
	movzwl	36(%rbx), %edx
	cmpq	%r15, %rdx
	jl	.L9557
	imulq	$10057, %rbp, %rdx
	leaq	-1(%rax), %r13
	movzwl	34(%rbx), %eax
	leaq	-1(%r15), %rdi
	imulq	%rax, %r13
	movzwl	32(%rbx), %eax
	movq	%rdi, 8(%rsp)
	movzbl	%cl, %edi
	leaq	3(%r15,%rdx), %r14
	salq	$4, %r14
	addq	$hrdbf_wa_tab, %r14
	addq	%rax, %r13
	addq	32960(%rbx), %r13
	movzbl	11(%r14), %edx
	cmpb	$73, %dl
	je	.L9559
	ja	.L9560
	cmpb	$67, %dl
	je	.L9561
	jbe	.L9730
	cmpb	$68, %dl
	jne	.L9731
	cmpl	$11, %edi
	je	.L9732
.L9590:
	cmpl	$1, %edi
	je	.L9733
.L9565:
	movl	$.LC370, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9560:
	cmpb	$77, %dl
	je	.L9568
	jbe	.L9734
	cmpb	$78, %dl
	je	.L9567
	cmpb	$84, %dl
	jne	.L9565
.L9563:
	movq	%rsi, %rdx
	cmpl	$17, %edi
	je	.L9587
	cmpl	$11, %edi
	jne	.L9565
	movl	%esi, %r9d
	xorl	%edx, %edx
	testl	%esi, %esi
	je	.L9587
	movl	%esi, %esi
	movl	$3518437209, %ecx
	imulq	%rsi, %rcx
	imulq	$1374389535, %rsi, %rsi
	shrq	$45, %rcx
	shrq	$37, %rsi
	movl	%esi, %eax
	movq	%rsi, %rdx
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %esi
	movl	%edx, %eax
	subl	%esi, %eax
	movl	%eax, %edx
	leaq	(%rdx,%rdx,8), %rsi
	movq	%rsi, %rdx
	salq	$4, %rdx
	addq	%rdx, %rsi
	cmpl	$2, %eax
	ja	.L9588
	movabsq	$737869762948382065, %rax
	subq	$1, %rcx
	movq	%rcx, %rdi
	shrq	$4, %rdi
	mulq	%rdi
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	movabsq	$-3689348814741910323, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	leaq	1379(%rsi), %rax
	mulq	%rdx
	movq	%rdx, %rax
	shrq	$2, %rax
.L9589:
	movl	%r9d, %edx
	imulq	$146097, %rdi, %rdi
	imulq	$1374389535, %rdx, %rdx
	shrq	$37, %rdx
	imull	$100, %edx, %edx
	subl	%edx, %r9d
	leal	1721119(%r9), %esi
	addq	%rax, %rsi
	leaq	(%rcx,%rcx,8), %rax
	leaq	(%rcx,%rax,8), %rax
	shrq	$2, %rcx
	leaq	(%rax,%rax,4), %rax
	addq	%rax, %rsi
	movabsq	$2951479051793528259, %rax
	mulq	%rcx
	addq	%rcx, %rsi
	addq	%rdi, %rsi
	movq	%rdx, %rcx
	shrq	$2, %rcx
	subq	%rcx, %rsi
	movq	%rsi, %rdx
	salq	$32, %rdx
.L9587:
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_ts
	testl	%eax, %eax
	jne	.L9565
.L9575:
	imulq	$10057, %rbp, %rax
	movq	8(%rsp), %rsi
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %ecx
	movl	%ecx, %eax
	andl	$-9, %eax
	cmpb	$70, %al
	jne	.L9621
	imulq	$160912, %rbp, %rax
	cmpl	$3, hrdbf_wa_tab+34020(%rax)
	je	.L9617
	movl	hrdbf_wa_tab+119220(%rax), %edx
	testl	%edx, %edx
	jne	.L9617
.L9621:
	imulq	$160912, %rbp, %rbp
	movq	%rbx, %rdi
	movq	hrdbf_wa_tab+24(%rbp), %rsi
	addq	$hrdbf_wa_tab, %rbp
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L9626
	movl	119220(%rbp), %eax
	testl	%eax, %eax
	je	.L9628
	movq	%rax, %r11
	leal	-1(%r15), %r10d
	salq	$4, %r11
	subq	%rax, %r11
	salq	$7, %r11
	addq	%rbx, %r11
	.p2align 4
	.p2align 3
.L9634:
	cmpl	$1, 36096(%rbx)
	ja	.L9629
	leaq	34224(%rbx), %rdi
	movl	%r15d, %esi
	call	hrntx_filter_uses
	testl	%eax, %eax
	jne	.L9629
	cmpl	$8, 34352(%rbx)
	jne	.L9630
	movl	34372(%rbx), %eax
	testl	%eax, %eax
	je	.L9632
	leaq	(%rax,%rax,2), %rax
	leaq	(%rbx,%rax,2), %rcx
	movq	%rbx, %rax
	jmp	.L9633
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L9735:
	addq	$6, %rax
	cmpq	%rcx, %rax
	je	.L9632
.L9633:
	movzwl	34376(%rax), %edx
	cmpl	%edx, %r10d
	jne	.L9735
.L9629:
	call	hrdbf_app_rebuild_index
.L9628:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L9636:
	cmpl	%r15d, hrdbf_wa_tab+156640(%r12,%rax,4)
	je	.L9736
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9636
	addq	$56, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L9730:
	cmpb	$64, %dl
	je	.L9563
	cmpb	$66, %dl
	jne	.L9565
	cmpl	$12, %edi
	je	.L9737
	testl	%edi, %edi
	je	.L9640
	cmpl	$9, %edi
	je	.L9640
	cmpl	$5, %edi
	jne	.L9565
	testq	%rcx, %rcx
	jns	.L9600
	movq	(%rsi), %rsi
.L9600:
	imulq	$10057, %rbp, %rax
	leaq	-1(%r15), %rdi
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	cmpb	$8, hrdbf_wa_tab+12(%rax)
	jne	.L9565
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	xorl	%eax, %eax
	addq	%r13, %rdx
.L9601:
	leal	0(,%rax,8), %ecx
	movq	%rsi, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rdx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9601
	jmp	.L9575
	.p2align 4,,10
	.p2align 3
.L9734:
	cmpb	$76, %dl
	jne	.L9565
	cmpl	$3, %edi
	jne	.L9590
	imulq	$10057, %rbp, %rax
	leaq	-1(%r15), %rdi
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	cmpq	$1, %rsi
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 0(%r13,%rdx)
	jmp	.L9575
.L9731:
	cmpb	$70, %dl
	jne	.L9565
.L9567:
	cmpl	$12, %edi
	je	.L9738
	testl	%edi, %edi
	je	.L9639
	cmpl	$9, %edi
	je	.L9639
	cmpl	$5, %edi
	jne	.L9590
	testq	%rcx, %rcx
	jns	.L9584
	movq	(%rsi), %rsi
.L9584:
	movq	%rsi, %xmm0
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	hrdbf_write_number_double
	jmp	.L9580
.L9561:
	leal	-2(%rdi), %edx
	andl	$-3, %edx
	jne	.L9590
	movzbl	12(%r14), %edx
	movq	-8(%rsi), %rax
	movzwl	14(%r14), %ecx
	addq	%r13, %rcx
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.L9572
	movq	%rcx, %rdi
	leaq	(%rsi,%rax), %r9
	subq	%rsi, %rdi
.L9573:
	movzbl	(%rsi), %edx
	movb	%dl, (%rdi,%rsi)
	addq	$1, %rsi
	cmpq	%r9, %rsi
	jne	.L9573
	imulq	$10057, %rbp, %rdx
	movq	8(%rsp), %rsi
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
.L9572:
	cmpq	%rdx, %rax
	jnb	.L9575
	imulq	$10057, %rbp, %rdx
	movq	8(%rsp), %rsi
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	addq	$hrdbf_wa_tab, %rdx
.L9574:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rdx), %esi
	addq	$1, %rax
	cmpq	%rsi, %rax
	jb	.L9574
	jmp	.L9575
.L9559:
	cmpb	$8, 12(%r14)
	je	.L9739
	cmpl	$12, %edi
	je	.L9740
	testl	%edi, %edi
	je	.L9642
	cmpl	$9, %edi
	je	.L9642
	cmpl	$5, %edi
	jne	.L9565
	testq	%rcx, %rcx
	jns	.L9610
	movq	(%rsi), %rsi
.L9610:
	movq	%rsi, %xmm0
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	hrdbf_write_int32_double
.L9580:
	testl	%eax, %eax
	je	.L9575
	cmpl	$3, %eax
	je	.L9565
	movl	$.LC371, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9568:
	leal	-2(%rdi), %eax
	andl	$-3, %eax
	jne	.L9611
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.L9726
	leaq	32(%rsp), %rcx
	movq	%rbx, %rdi
	call	hrdbf_file_write_memo
	cmpl	$6, %eax
	je	.L9741
	testl	%eax, %eax
	jne	.L9742
	movl	32(%rsp), %edx
.L9726:
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_memo_ptr
	testl	%eax, %eax
	jne	.L9565
	jmp	.L9575
.L9617:
	imulq	$10057, %rbp, %rax
	movq	8(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movb	%cl, 16(%rsp)
	leaq	4(%rsi,%rax), %rax
	movq	%r14, %rsi
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %edi
	movq	%rax, 8(%rsp)
	addq	%r13, %rdi
	call	hrdbf_number
	movzbl	16(%rsp), %ecx
	testl	%eax, %eax
	movl	%eax, %r9d
	jne	.L9743
	cmpb	$78, %cl
	jne	.L9621
	imulq	$160912, %rbp, %rax
	movl	hrdbf_wa_tab+119220(%rax), %eax
	testl	%eax, %eax
	je	.L9621
	movq	%rbx, %rcx
	jmp	.L9623
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L9622:
	imulq	$160912, %rbp, %rax
	addl	$1, %r9d
	addq	$1920, %rcx
	cmpl	hrdbf_wa_tab+119220(%rax), %r9d
	jnb	.L9621
.L9623:
	cmpl	$7, 34352(%rcx)
	jne	.L9622
	movzwl	34254(%rcx), %edx
	leal	-1(%r15), %eax
	cmpl	%eax, %edx
	jne	.L9622
	movq	8(%rsp), %rax
	leaq	32(%rsp), %rdx
	movq	%r14, %rdi
	movq	%rcx, 24(%rsp)
	movl	%r9d, 16(%rsp)
	movzwl	hrdbf_wa_tab+14(%rax), %esi
	addq	%r13, %rsi
	call	nxnum_record
	movl	16(%rsp), %r9d
	movq	24(%rsp), %rcx
	testl	%eax, %eax
	jne	.L9622
	movl	$.LC369, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9630:
	movzwl	34254(%rbx), %eax
	cmpl	%eax, %r10d
	je	.L9629
.L9632:
	addq	$1920, %rbx
	cmpq	%r11, %rbx
	jne	.L9634
	jmp	.L9628
.L9736:
	addq	$56, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp	hrdbf_app_sync_relation
.L9611:
	cmpl	$1, %edi
	jne	.L9565
	xorl	%edx, %edx
	jmp	.L9726
.L9733:
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_blank
	testl	%eax, %eax
	jne	.L9565
	jmp	.L9575
.L9640:
	imulq	$10057, %rbp, %rax
	leaq	-1(%r15), %rdi
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	cmpb	$8, hrdbf_wa_tab+12(%rax)
	jne	.L9565
	pxor	%xmm2, %xmm2
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	xorl	%eax, %eax
	cvtsi2sdq	%rsi, %xmm2
	leaq	0(%r13,%rdx), %rsi
	movq	%xmm2, %rdi
.L9599:
	leal	0(,%rax,8), %ecx
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9599
	jmp	.L9575
.L9642:
	movq	%rsi, %rdx
	xorl	%ecx, %ecx
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_int32_scaled
	jmp	.L9580
.L9739:
	cmpl	$12, %edi
	je	.L9744
	testl	%edi, %edi
	je	.L9641
	cmpl	$9, %edi
	je	.L9641
	cmpl	$5, %edi
	jne	.L9565
	testq	%rcx, %rcx
	jns	.L9606
	movq	(%rsi), %rsi
.L9606:
	movq	%rsi, %xmm0
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	hrdbf_write_int64_double
	jmp	.L9580
.L9737:
	pxor	%xmm0, %xmm0
	movzbl	%ch, %ecx
	cvtsi2sdq	%rsi, %xmm0
	leal	-1(%rcx), %eax
	testl	%ecx, %ecx
	je	.L9593
	movsd	.LC0(%rip), %xmm1
	testb	$1, %cl
	je	.L9594
	divsd	%xmm1, %xmm0
	leal	-2(%rcx), %eax
	cmpl	$1, %ecx
	je	.L9593
.L9594:
	subl	$2, %eax
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %eax
	jne	.L9594
.L9593:
	imulq	$10057, %rbp, %rax
	movq	8(%rsp), %rsi
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	cmpb	$8, hrdbf_wa_tab+12(%rax)
	jne	.L9565
	movzwl	hrdbf_wa_tab+14(%rax), %ecx
	xorl	%edx, %edx
	movq	%xmm0, %rax
	leaq	0(%r13,%rcx), %rsi
.L9595:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rdx)
	addq	$1, %rdx
	cmpq	$8, %rdx
	jne	.L9595
	jmp	.L9575
.L9639:
	movq	%rsi, %rdx
	xorl	%ecx, %ecx
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L9580
.L9738:
	movq	%rsi, %rdx
	movzbl	%ch, %ecx
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L9580
.L9732:
	movl	%esi, %edx
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	hrdbf_write_date
	jmp	.L9580
.L9740:
	movq	%rsi, %rdx
	movzbl	%ch, %ecx
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_int32_scaled
	jmp	.L9580
.L9744:
	movq	%rsi, %rdx
	movzbl	%ch, %ecx
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_int64_scaled
	jmp	.L9580
.L9641:
	movq	%rsi, %rdx
	xorl	%ecx, %ecx
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_write_int64_scaled
	jmp	.L9580
.L9588:
	movabsq	$737869762948382065, %rax
	movq	%rcx, %rdi
	shrq	$4, %rdi
	mulq	%rdi
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	movabsq	$-3689348814741910323, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	leaq	-457(%rsi), %rax
	mulq	%rdx
	movq	%rdx, %rax
	shrq	$2, %rax
	jmp	.L9589
.L9626:
	movl	$.LC372, %edi
	call	hrdbf_app_fail
.L9555:
	movl	$.LC364, %edi
	call	hrdbf_app_fail
.L9557:
	movl	$.LC365, %edi
	call	hrdbf_app_fail
.L9742:
	movl	$.LC367, %edi
	call	hrdbf_app_fail
.L9741:
	movl	$.LC366, %edi
	call	hrdbf_app_fail
.L9743:
	movl	$.LC368, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata.str1.8
	.align 8
.LC373:
	.string	"hbc: DBF delete commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	call	hrdbf_app_require_flag_writable
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rbx
	movq	hrdbf_wa_tab+24(%rbx), %rbp
	movl	hrdbf_wa_tab+16(%rbx), %eax
	addq	$hrdbf_wa_tab, %rbx
	cmpq	%rbp, %rax
	jnb	.L9754
.L9745:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L9754:
	call	hrdbf_app_guard_record_layout
	movzwl	34(%rbx), %eax
	subq	$1, %rbp
	movq	%rbx, %rdi
	imulq	%rax, %rbp
	movzwl	32(%rbx), %eax
	addq	32960(%rbx), %rbp
	movb	$42, 0(%rbp,%rax)
	movq	24(%rbx), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L9755
	call	hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.L9745
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_rebuild_index
.L9755:
	movl	$.LC373, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata.str1.8
	.align 8
.LC374:
	.string	"hbc: DBF recall commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	call	hrdbf_app_require_flag_writable
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rbx
	movq	hrdbf_wa_tab+24(%rbx), %rbp
	movl	hrdbf_wa_tab+16(%rbx), %eax
	addq	$hrdbf_wa_tab, %rbx
	cmpq	%rbp, %rax
	jnb	.L9765
.L9756:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L9765:
	call	hrdbf_app_guard_record_layout
	movzwl	34(%rbx), %eax
	subq	$1, %rbp
	movq	%rbx, %rdi
	imulq	%rax, %rbp
	movzwl	32(%rbx), %eax
	addq	32960(%rbx), %rbp
	movb	$32, 0(%rbp,%rax)
	movq	24(%rbx), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L9766
	call	hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.L9756
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_rebuild_index
.L9766:
	movl	$.LC374, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_recall, .-hrdbf_app_recall
	.p2align 4
	.globl	hrdbf_app_commit
	.type	hrdbf_app_commit, @function
hrdbf_app_commit:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L9772
	movl	$1, %edi
	jmp	hrdbf_app_commit_current
.L9772:
	pushq	%rax
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_commit, .-hrdbf_app_commit
	.p2align 4
	.globl	hrdbf_app_commit_all
	.type	hrdbf_app_commit_all, @function
hrdbf_app_commit_all:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	movl	hrdbf_wa_cur(%rip), %ebp
	testl	%ebx, %ebx
	jne	.L9780
	.p2align 4
	.p2align 3
.L9774:
	movl	%ebx, hrdbf_wa_cur(%rip)
	xorl	%edi, %edi
	addl	$1, %ebx
	call	hrdbf_app_commit_current
	cmpl	$8, %ebx
	jne	.L9774
	movl	%ebp, hrdbf_wa_cur(%rip)
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L9780:
	call	hrdbf_app_no_callback.part.0
	.size	hrdbf_app_commit_all, .-hrdbf_app_commit_all
	.section	.rodata.str1.8
	.align 8
.LC375:
	.string	"hbc: DBF export failed and the incomplete new path could not be removed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_copy_snapshot
	.type	hrdbf_app_copy_snapshot, @function
hrdbf_app_copy_snapshot:
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L9835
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
	je	.L9784
	movq	32960(%r12), %rax
	testq	%rax, %rax
	je	.L9784
	movl	156352(%r12), %ecx
	testl	%ecx, %ecx
	jne	.L9784
	cmpb	$3, (%rax)
	movq	%rdi, %r15
	movq	%rsi, %rbx
	movl	%edx, %ebp
	jne	.L9785
	cmpb	$1, 28(%rax)
	jbe	.L9836
.L9785:
	movq	%r12, %rdi
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	je	.L9784
.L9786:
	leaq	-5(%rbx), %rax
	cmpq	$4090, %rax
	ja	.L9784
	cmpb	$46, -4(%r15,%rbx)
	leaq	-4(%rbx), %r14
	jne	.L9784
	movzbl	-3(%r15,%rbx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.L9784
	movzbl	-2(%r15,%rbx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.L9784
	movzbl	-1(%r15,%rbx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.L9784
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L9790:
	movzbl	(%r15,%rax), %edx
	testb	%dl, %dl
	je	.L9784
	movb	%dl, 528(%rsp,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L9790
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
	jb	.L9784
	cmpw	$32, %di
	jbe	.L9784
	leaq	1(%rdx), %rax
	movq	%rax, 8(%rsp)
	testl	%ebp, %ebp
	je	.L9792
	leaq	1(%rdi), %rax
	movq	%rax, 8(%rsp)
.L9792:
	movl	$9, %r15d
	movq	8(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$34, %r10d
	orq	$-1, %r8
	movq	%r15, %rax
	movl	$3, %edx
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L9784
	testq	%r15, %r15
	je	.L9784
	movq	%rsi, %rcx
	xorl	%eax, %eax
	subq	$1, %rcx
	je	.L9796
	imulq	$160912, %r13, %rdx
	addq	$hrdbf_wa_tab, %rdx
.L9793:
	movq	32960(%rdx), %rsi
	movzbl	(%rsi,%rax), %esi
	movb	%sil, (%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L9793
.L9796:
	testl	%ebp, %ebp
	je	.L9795
	xorl	%eax, %eax
	movl	%eax, 4(%r15)
.L9795:
	imulq	$160912, %r13, %r13
	movb	$0, 28(%r15)
	movb	$26, (%r15,%rcx)
	cmpq	$0, hrdbf_wa_tab+48(%r13)
	je	.L9797
	leaq	16(%rsp), %rdx
	movl	$64, %ecx
	xorl	%eax, %eax
	movq	32976(%r12), %rsi
	movq	%rdx, %rdi
	movq	32984(%r12), %r8
	leaq	4624(%rsp), %r12
	rep stosq
.L9798:
	movzbl	528(%rsp,%rax), %ecx
	movb	%cl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%r14, %rax
	jb	.L9798
	movb	$46, 4624(%rsp,%r14)
	cmpb	$-11, (%r15)
	je	.L9837
	movl	$7627364, 4621(%rsp,%rbx)
	testl	%ebp, %ebp
	je	.L9812
	movb	$1, 16(%rsp)
	movb	$2, 21(%rsp)
.L9801:
	movl	$512, %r8d
	movq	%rdx, %rsi
.L9812:
	movq	%r8, %rdx
	movq	%r12, %rdi
	call	hrdbf_app_create_new
	movl	%eax, %r8d
	cmpl	$1, %eax
	je	.L9838
.L9806:
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpl	$-1, %r8d
	je	.L9805
.L9804:
	xorl	%eax, %eax
	subl	$1, %r8d
	sete	%al
	jmp	.L9781
	.p2align 4,,10
	.p2align 3
.L9784:
	xorl	%eax, %eax
.L9781:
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
.L9835:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L9836:
	cmpq	$0, 48(%r12)
	jne	.L9785
	jmp	.L9786
.L9837:
	movl	$7630950, 4621(%rsp,%rbx)
	testl	%ebp, %ebp
	je	.L9812
	movb	$8, 19(%rsp)
	movb	$64, 23(%rsp)
	jmp	.L9801
.L9797:
	movq	8(%rsp), %rdx
	movq	%r15, %rsi
	leaq	528(%rsp), %rdi
	call	hrdbf_app_create_new
	movl	%eax, %r8d
	jmp	.L9806
.L9838:
	movq	8(%rsp), %rdx
	movq	%r15, %rsi
	leaq	528(%rsp), %rdi
	call	hrdbf_app_create_new
	movl	%eax, %r8d
	cmpl	$1, %eax
	je	.L9839
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L9806
	movl	$11, %eax
	movq	%r15, %rdi
	movq	8(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L9805:
	xorl	%edx, %edx
	jmp	.L9807
.L9808:
	addq	$1, %rdx
.L9807:
	cmpb	$0, .LC375(%rdx)
	jne	.L9808
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC375, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	orl	$-1, %r8d
	jmp	.L9804
.L9839:
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L9804
	.size	hrdbf_app_copy_snapshot, .-hrdbf_app_copy_snapshot
	.section	.rodata.str1.8
	.align 8
.LC378:
	.string	"hbc: COPY TO DELIMITED rejected (requires supported exclusive DBF view and new CSV/TXT path)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_export_csv
	.type	hrdbf_app_export_csv, @function
hrdbf_app_export_csv:
	pushq	%rbx
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	movl	%edx, %ebx
	call	hrdbf_app_export_text_impl
	testb	$1, %al
	jne	.L9840
	testl	%ebx, %ebx
	jne	.L9849
.L9840:
	popq	%rbx
	ret
.L9849:
	movl	$.LC378, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_export_csv, .-hrdbf_app_export_csv
	.section	.rodata.str1.8
	.align 8
.LC379:
	.string	"hbc: COPY TO SDF rejected (requires supported exclusive DBF view and new SDF/TXT path)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_export_sdf
	.type	hrdbf_app_export_sdf, @function
hrdbf_app_export_sdf:
	pushq	%rbx
	xorl	%r8d, %r8d
	movl	$1, %ecx
	movl	%edx, %ebx
	call	hrdbf_app_export_text_impl
	testb	$1, %al
	jne	.L9850
	testl	%ebx, %ebx
	jne	.L9859
.L9850:
	popq	%rbx
	ret
.L9859:
	movl	$.LC379, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_export_sdf, .-hrdbf_app_export_sdf
	.section	.rodata.str1.8
	.align 8
.LC380:
	.string	"hbc: scoped COPY TO rejected (invalid fields, scope, path or view)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_export_text_scope
	.type	hrdbf_app_export_text_scope, @function
hrdbf_app_export_text_scope:
	subq	$8, %rsp
	testq	%rdx, %rdx
	je	.L9861
	movl	48(%rdx), %ecx
	movq	%rdx, %r8
	movl	$1, %edx
	call	hrdbf_app_export_text_impl
	testq	%rax, %rax
	je	.L9861
	movl	$1, %eax
	addq	$8, %rsp
	ret
.L9861:
	movl	$.LC380, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_export_text_scope, .-hrdbf_app_export_text_scope
	.section	.rodata.str1.8
	.align 8
.LC381:
	.string	"hbc: APPEND FROM rejected (requires compatible DBF with exclusive destination and maintained indexes)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_append_from
	.type	hrdbf_app_append_from, @function
hrdbf_app_append_from:
	pushq	%rbx
	movl	%edx, %ebx
	call	hrdbf_app_append_from_impl
	testb	$1, %al
	jne	.L9870
	testl	%ebx, %ebx
	jne	.L9879
.L9870:
	popq	%rbx
	ret
.L9879:
	movl	$.LC381, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_append_from, .-hrdbf_app_append_from
	.section	.rodata.str1.8
	.align 8
.LC382:
	.string	"hbc: APPEND FROM DELIMITED rejected (requires valid CSV/TXT and supported exclusive unindexed DBF)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_import_csv
	.type	hrdbf_app_import_csv, @function
hrdbf_app_import_csv:
	pushq	%rbx
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	movl	%edx, %ebx
	call	hrdbf_app_import_text_impl
	testb	$1, %al
	jne	.L9880
	testl	%ebx, %ebx
	jne	.L9889
.L9880:
	popq	%rbx
	ret
.L9889:
	movl	$.LC382, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_import_csv, .-hrdbf_app_import_csv
	.section	.rodata.str1.8
	.align 8
.LC383:
	.string	"hbc: APPEND FROM SDF rejected (requires valid SDF/TXT and supported exclusive unindexed DBF)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_import_sdf
	.type	hrdbf_app_import_sdf, @function
hrdbf_app_import_sdf:
	pushq	%rbx
	xorl	%r8d, %r8d
	movl	$1, %ecx
	movl	%edx, %ebx
	call	hrdbf_app_import_text_impl
	testb	$1, %al
	jne	.L9890
	testl	%ebx, %ebx
	jne	.L9899
.L9890:
	popq	%rbx
	ret
.L9899:
	movl	$.LC383, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_import_sdf, .-hrdbf_app_import_sdf
	.section	.rodata.str1.8
	.align 8
.LC384:
	.string	"hbc: scoped APPEND FROM rejected (invalid fields, scope, input or destination)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_import_text_scope
	.type	hrdbf_app_import_text_scope, @function
hrdbf_app_import_text_scope:
	subq	$8, %rsp
	testq	%rdx, %rdx
	je	.L9901
	movl	48(%rdx), %ecx
	movq	%rdx, %r8
	movl	$1, %edx
	call	hrdbf_app_import_text_impl
	testq	%rax, %rax
	je	.L9901
	movl	$1, %eax
	addq	$8, %rsp
	ret
.L9901:
	movl	$.LC384, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_import_text_scope, .-hrdbf_app_import_text_scope
	.section	.rodata.str1.8
	.align 8
.LC385:
	.string	"hbc: SORT TO rejected (supported exclusive DBF view, field keys and new DBF path required)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_sort_to
	.type	hrdbf_app_sort_to, @function
hrdbf_app_sort_to:
	pushq	%rbx
	movl	%r8d, %ebx
	xorl	%r8d, %r8d
	call	hrdbf_sort_total_impl
	testb	$1, %al
	jne	.L9910
	testl	%ebx, %ebx
	jne	.L9919
.L9910:
	popq	%rbx
	ret
.L9919:
	movl	$.LC385, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_sort_to, .-hrdbf_app_sort_to
	.section	.rodata.str1.8
	.align 8
.LC386:
	.string	"hbc: TOTAL TO rejected (supported exclusive DBF view, key and numeric FIELDS, non-overflowing sum and new DBF path required)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_total_to
	.type	hrdbf_app_total_to, @function
hrdbf_app_total_to:
	pushq	%rbx
	movl	%r8d, %ebx
	movl	$1, %r8d
	call	hrdbf_sort_total_impl
	testb	$1, %al
	jne	.L9920
	testl	%ebx, %ebx
	jne	.L9929
.L9920:
	popq	%rbx
	ret
.L9929:
	movl	$.LC386, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_total_to, .-hrdbf_app_total_to
	.p2align 4
	.globl	hrdbf_app_pack
	.type	hrdbf_app_pack, @function
hrdbf_app_pack:
	xorl	%edi, %edi
	jmp	hrdbf_app_compact
	.size	hrdbf_app_pack, .-hrdbf_app_pack
	.p2align 4
	.globl	hrdbf_app_zap
	.type	hrdbf_app_zap, @function
hrdbf_app_zap:
	movl	$1, %edi
	jmp	hrdbf_app_compact
	.size	hrdbf_app_zap, .-hrdbf_app_zap
	.p2align 4
	.globl	hrdbf_app_reindex
	.type	hrdbf_app_reindex, @function
hrdbf_app_reindex:
	subq	$8, %rsp
	call	hrdbf_app_maintenance_guard
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	call	hrdbf_app_maintenance_rebuild
	addq	$8, %rsp
	jmp	hrdbf_app_maintenance_publish
	.size	hrdbf_app_reindex, .-hrdbf_app_reindex
	.p2align 4
	.globl	hrdbf_app_set_name
	.type	hrdbf_app_set_name, @function
hrdbf_app_set_name:
	pushq	%r13
	movq	%rsi, %r13
	pushq	%r12
	movq	%rdi, %r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$8, %rsp
	call	hrdbf_app_require_writable
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rsi
	movzwl	hrdbf_wa_tab+36(%rsi), %r9d
	testw	%r9w, %r9w
	je	.L9935
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L9945:
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L9936:
	cmpb	$0, (%rsi,%rax)
	je	.L9957
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L9936
	cmpq	$11, %r13
	je	.L9956
.L9937:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r9d, %r10d
	jne	.L9945
.L9935:
	movq	%r13, %rsi
	movq	%r12, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L9957:
	cmpq	%rax, %r13
	jne	.L9937
	testq	%r13, %r13
	je	.L9940
.L9956:
	xorl	%ecx, %ecx
	jmp	.L9944
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L9958:
	addq	$1, %rcx
	cmpq	%rcx, %r13
	je	.L9940
.L9944:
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
	je	.L9958
	cmpq	%rcx, %r13
	jne	.L9937
.L9940:
	addq	$8, %rsp
	movq	%rbp, %rdx
	leal	1(%r10), %edi
	movq	%rbx, %rsi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_fieldput
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.p2align 4
	.globl	hrdbf_app_append
	.type	hrdbf_app_append, @function
hrdbf_app_append:
	xorl	%edi, %edi
	jmp	hrdbf_app_append_impl
	.size	hrdbf_app_append, .-hrdbf_app_append
	.p2align 4
	.globl	hrdbf_app_try_append
	.type	hrdbf_app_try_append, @function
hrdbf_app_try_append:
	subq	$8, %rsp
	movl	$1, %edi
	call	hrdbf_app_append_impl
	testq	%rax, %rax
	setne	%al
	addq	$8, %rsp
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_try_append, .-hrdbf_app_try_append
	.section	.rodata.str1.8
	.align 8
.LC387:
	.string	"hbc: DBF scalar render rejected\n"
	.text
	.p2align 4
	.globl	hrdbf_app_render
	.type	hrdbf_app_render, @function
hrdbf_app_render:
	xchgq	%rdi, %rsi
	subq	$24, %rsp
	movl	$256, %ecx
	movq	%rsi, %rax
	leaq	8(%rsp), %r8
	movq	%rdi, %rsi
	movq	$0, 8(%rsp)
	movq	%rax, %rdi
	call	hrv_render
	testl	%eax, %eax
	jne	.L9965
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.L9965:
	movl	$.LC387, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata.str1.8
	.align 8
.LC388:
	.string	"hbc: DBF scalar cannot enter I64 operation\n"
	.align 8
.LC389:
	.string	"hbc: DBF decimal numeric cannot enter I64 operation\n"
	.text
	.p2align 4
	.globl	hrdbf_app_integer
	.type	hrdbf_app_integer, @function
hrdbf_app_integer:
	subq	$8, %rsp
	movq	%rdi, %r9
	movq	%rsi, %r10
	movzbl	%dil, %r11d
	call	hrv_validate
	testl	%eax, %eax
	jne	.L9971
	cmpl	$12, %r11d
	je	.L9978
	testl	%r11d, %r11d
	je	.L9974
	cmpl	$9, %r11d
	je	.L9974
.L9971:
	movl	$.LC388, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L9978:
	testl	$65280, %r9d
	jne	.L9979
.L9974:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9979:
	movl	$.LC389, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata.str1.8
	.align 8
.LC390:
	.string	"hbc: DBF scalar comparison is outside this increment\n"
	.text
	.p2align 4
	.globl	hrdbf_app_equal
	.type	hrdbf_app_equal, @function
hrdbf_app_equal:
	pushq	%rbx
	xchgq	%rdi, %rsi
	movq	%rsi, %rax
	movq	%rdi, %rsi
	movq	%rax, %rdi
	subq	$16, %rsp
	leaq	12(%rsp), %r8
	call	hrv_equal
	testl	%eax, %eax
	jne	.L9983
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	ret
.L9983:
	movl	$.LC390, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata.str1.8
	.align 8
.LC391:
	.string	"hbc: DBF invalid Date comparison\n"
	.text
	.p2align 4
	.globl	hrdbf_app_compare
	.type	hrdbf_app_compare, @function
hrdbf_app_compare:
	movq	%rdx, %r9
	subq	$24, %rsp
	movq	%rsi, %r11
	movq	%rcx, %r10
	movq	%rdi, %rax
	movq	%rsi, %rdx
	cmpb	$11, %dil
	jne	.L9985
	cmpb	$11, %r9b
	je	.L9992
.L9985:
	movq	%r9, %rsi
	movq	%rax, %r9
	movq	%rdx, %rax
	movq	%r10, %rcx
	movq	%rsi, %rdx
	leaq	8(%rsp), %r8
	movq	%r9, %rdi
	movq	%rax, %rsi
	call	hrv_compare
	testl	%eax, %eax
	jne	.L9993
	movq	8(%rsp), %rax
.L9984:
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L9992:
	call	hrv_validate
	testl	%eax, %eax
	jne	.L9987
	movq	%r10, %rsi
	movq	%r9, %rdi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L9987
	movq	$-1, %rax
	cmpq	%r10, %r11
	jb	.L9984
	xorl	%eax, %eax
	cmpq	%r11, %r10
	setb	%al
	jmp	.L9984
.L9993:
	movl	$.LC390, %edi
	call	hrdbf_app_fail
.L9987:
	movl	$.LC391, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata.str1.8
	.align 8
.LC392:
	.string	"hbc: DBF scalar Empty rejected\n"
	.text
	.p2align 4
	.globl	hrdbf_app_empty
	.type	hrdbf_app_empty, @function
hrdbf_app_empty:
	movzbl	%dil, %eax
	leal	-2(%rax), %edx
	andl	$-3, %edx
	jne	.L9995
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.L10003
	movabsq	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.L9997
	.p2align 4,,10
	.p2align 3
.L10014:
	btq	%rax, %rcx
	jc	.L10007
	addq	$1, %rsi
	cmpq	%rsi, %rdx
	je	.L10003
.L9997:
	movzbl	(%rsi), %eax
	cmpb	$32, %al
	jbe	.L10014
.L10007:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L9995:
	cmpl	$8, %eax
	je	.L10015
	cmpl	$5, %eax
	je	.L10016
	cmpl	$7, %eax
	je	.L10007
	subq	$24, %rsp
	leaq	12(%rsp), %rcx
	movq	%rcx, %rdx
	call	hrv_empty
	testl	%eax, %eax
	jne	.L10017
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L10003:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L10015:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L10011
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.L10011:
	ret
	.p2align 4,,10
	.p2align 3
.L10016:
	testq	%rdi, %rdi
	js	.L10018
.L10001:
	movq	%rsi, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	%xmm0, %xmm1
	setnp	%al
	cmovne	%rdx, %rax
	ret
.L10018:
	movq	(%rsi), %rsi
	jmp	.L10001
.L10017:
	movl	$.LC392, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata.str1.8
	.align 8
.LC393:
	.string	"hbc: DBF arithmetic division by zero\n"
	.align 8
.LC394:
	.string	"hbc: DBF arithmetic on a NIL or non-numeric operand\n"
	.section	.rodata.str1.1
.LC395:
	.string	"hbc: DBF arithmetic rejected\n"
	.text
	.p2align 4
	.globl	hrdbf_app_arith
	.type	hrdbf_app_arith, @function
hrdbf_app_arith:
	subq	$24, %rsp
	movq	%rsp, %r9
	call	hrv_arith
	cmpl	$5, %eax
	je	.L10024
	cmpl	$1, %eax
	je	.L10025
	testl	%eax, %eax
	jne	.L10026
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.L10024:
	movl	$.LC393, %edi
	call	hrdbf_app_fail
.L10026:
	movl	$.LC395, %edi
	call	hrdbf_app_fail
.L10025:
	movl	$.LC394, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata.str1.8
	.align 8
.LC396:
	.string	"hbc: DBF-active dynamic scalar consumer is outside the admitted subset\n"
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
	movl	$.LC396, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
	movq	%rdi, %r11
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rdi
	cmpb	$0, hrdbf_wa_tab+40(%rdi)
	je	.L10041
	pushq	%rbp
	pushq	%rbx
	movzwl	hrdbf_wa_tab+36(%rdi), %ebp
	testw	%bp, %bp
	je	.L10042
	movq	%rsi, %rbx
	addq	$hrdbf_wa_tab+64, %rdi
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L10040:
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L10030:
	cmpb	$0, (%rdi,%rax)
	je	.L10049
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L10030
	cmpq	$11, %rbx
	je	.L10034
.L10033:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.L10040
.L10042:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L10049:
	cmpq	%rax, %rbx
	jne	.L10033
	testq	%rbx, %rbx
	je	.L10036
.L10034:
	xorl	%esi, %esi
	jmp	.L10035
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L10039:
	addq	$1, %rsi
	cmpq	%rax, %rsi
	je	.L10036
.L10035:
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
	je	.L10039
	cmpq	%rax, %rsi
	jne	.L10033
.L10036:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.L10041:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.p2align 4
	.globl	hrdbf_app_metadata
	.type	hrdbf_app_metadata, @function
hrdbf_app_metadata:
	jmp	hrdbf_app_fieldmeta
	.size	hrdbf_app_metadata, .-hrdbf_app_metadata
	.section	.rodata.str1.8
	.align 8
.LC397:
	.string	"unsupported table version or header flags"
	.section	.rodata.str1.1
.LC398:
	.string	"unsupported field type"
	.section	.rodata.str1.8
	.align 8
.LC399:
	.string	"size or field-count limit exceeded"
	.section	.rodata.str1.1
.LC400:
	.string	"record content invalid"
.LC401:
	.string	"I/O error"
.LC402:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	CSWTCH.2122, @object
	.size	CSWTCH.2122, 56
CSWTCH.2122:
	.quad	.LC397
	.quad	.LC398
	.quad	.LC399
	.quad	.LC400
	.quad	.LC197
	.quad	.LC401
	.quad	.LC402
	.section	.rodata.str1.1
.LC403:
	.string	"ok"
	.section	.rodata.str1.8
	.align 8
.LC404:
	.string	"DBF value type outside admitted operation"
	.align 8
.LC405:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.LC406:
	.string	"DBF value output buffer too short"
	.align 8
.LC407:
	.string	"DBF value tag or metadata invalid"
	.align 8
.LC408:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	CSWTCH.1976, @object
	.size	CSWTCH.1976, 48
CSWTCH.1976:
	.quad	.LC403
	.quad	.LC404
	.quad	.LC405
	.quad	.LC406
	.quad	.LC407
	.quad	.LC408
	.align 16
	.type	CSWTCH.1949, @object
	.size	CSWTCH.1949, 18
CSWTCH.1949:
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
	.type	hrdbf_metadata_empty.0, @object
	.size	hrdbf_metadata_empty.0, 1
hrdbf_metadata_empty.0:
	.zero	1
	.align 32
	.type	days.1, @object
	.size	days.1, 48
days.1:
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
	.type	days.2, @object
	.size	days.2, 12
days.2:
	.ascii	"\037\034\037\036\037\036\037\037\036\037\036\037"
	.local	hrdbf_import_source
	.comm	hrdbf_import_source,34224,32
	.local	hrdbf_maintenance_view
	.comm	hrdbf_maintenance_view,32960,32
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
	.local	hrdbf_neterr
	.comm	hrdbf_neterr,4,4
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
	.local	hrdbf_app_data_stem
	.comm	hrdbf_app_data_stem,32768,32
	.local	hrdbf_app_struct_path
	.comm	hrdbf_app_struct_path,32768,32
	.local	hrdbf_callback_mode
	.comm	hrdbf_callback_mode,4,4
	.local	hrdbf_default_cdx
	.comm	hrdbf_default_cdx,4,4
	.local	hrdbf_wa_cur
	.comm	hrdbf_wa_cur,4,4
	.local	hrdbf_wa_tab
	.comm	hrdbf_wa_tab,1287296,32
	.local	hrdbf_open_conflict
	.comm	hrdbf_open_conflict,4,4
	.local	hrdbf_open_tmp
	.comm	hrdbf_open_tmp,32960,32
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	0
	.long	1076101120
	.align 8
.LC4:
	.byte	0
	.byte	4
	.byte	0
	.byte	2
	.byte	82
	.byte	67
	.byte	72
	.byte	66
	.set	.LC6,.LC118+8
	.align 8
.LC7:
	.byte	3
	.byte	0
	.byte	1
	.byte	0
	.byte	-1
	.byte	-1
	.byte	-1
	.byte	-1
	.set	.LC8,.LC7+4
	.section	.rodata.cst2,"aM",@progbits,2
	.align 2
.LC10:
	.byte	96
	.byte	1
	.set	.LC11,.LC4
	.section	.rodata.cst8
	.align 8
.LC33:
	.long	-798530048
	.long	1138748221
	.align 8
.LC34:
	.long	-798530048
	.long	-1008735427
	.align 8
.LC35:
	.long	0
	.long	1071644672
	.align 8
.LC95:
	.long	-1
	.long	4194303
	.align 8
.LC96:
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.align 8
.LC97:
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.align 8
.LC98:
	.long	0
	.long	1138753536
	.align 8
.LC99:
	.long	0
	.long	-1008730112
	.align 8
.LC100:
	.long	0
	.long	-1075838976
	.align 8
.LC101:
	.long	-4194304
	.long	1105199103
	.align 8
.LC102:
	.long	0
	.long	-1042284544
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC108:
	.quad	4
	.quad	0
	.section	.rodata.cst8
	.align 8
.LC110:
	.long	-1
	.long	2146435071
	.align 8
.LC111:
	.long	-1
	.long	-1048577
	.section	.rodata.cst16
	.align 16
.LC118:
	.quad	9223372036854775792
	.quad	1
	.align 16
.LC155:
	.quad	9223372028264841216
	.quad	4294967296
	.section	.rodata.cst8
	.align 8
.LC183:
	.long	0
	.long	1072693248
	.section	.rodata.cst16
	.align 16
.LC184:
	.long	0
	.long	-2147483648
	.long	0
	.long	0
	.section	.rodata.cst8
	.align 8
.LC187:
	.byte	-1
	.byte	-1
	.byte	-1
	.byte	-1
	.byte	15
	.byte	15
	.byte	32
	.byte	4
	.section	.note.GNU-stack,"",@progbits
