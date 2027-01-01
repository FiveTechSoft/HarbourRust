	.text
	.p2align 4,,15
hrdbfw_local_dset:
	leaq	32800(%rcx), %rax
	addq	$32959, %rcx
	jmp	.Lhrdbfw_8
	.p2align 4,,10
.Lhrdbfw_10:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.Lhrdbfw_2
.Lhrdbfw_8:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_10
.Lhrdbfw_2:
	movb	$0, (%rax)
	ret
	.p2align 4,,15
hrdbfw_local_dcat:
	cmpb	$0, 32800(%rcx)
	leaq	32800(%rcx), %rax
	leaq	32959(%rcx), %r8
	je	.Lhrdbfw_12
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_13
	.p2align 4,,10
.Lhrdbfw_21:
	cmpb	$0, (%rax)
	je	.Lhrdbfw_12
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.Lhrdbfw_21
.Lhrdbfw_13:
	movb	$0, (%rax)
	ret
	.p2align 4,,10
.Lhrdbfw_15:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_13
.Lhrdbfw_12:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_15
	movb	$0, (%rax)
	ret
	.p2align 4,,15
hrdbfw_local_ddec:
	pushq	%rbp
	movq	%rdx, %r9
	xorl	%r10d, %r10d
	movq	%rsp, %rbp
	pushq	%rbx
	movabs	$-3689348814741910323, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	.p2align 4,,10
.Lhrdbfw_23:
	movq	%r9, %rax
	movq	%r9, %r8
	mulq	%rbx
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %r8
	movl	%r10d, %eax
	addl	$1, %r10d
	addl	$48, %r8d
	cmpq	$9, %r9
	movq	%rdx, %r9
	seta	%r11b
	cmpl	$19, %r10d
	movb	%r8b, 16(%rsp,%rax)
	setbe	%al
	testb	%al, %r11b
	jne	.Lhrdbfw_23
	leaq	32959(%rcx), %r9
	leaq	32800(%rcx), %rbx
	.p2align 4,,10
.Lhrdbfw_29:
	cmpb	$0, 32800(%rcx)
	leal	-1(%r10), %r11d
	movb	%r8b, 14(%rsp)
	movq	%rbx, %rax
	movb	$0, 15(%rsp)
	je	.Lhrdbfw_24
	.p2align 4,,10
.Lhrdbfw_26:
	addq	$1, %rax
	cmpq	%r9, %rax
	jnb	.Lhrdbfw_25
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_26
.Lhrdbfw_24:
	leaq	14(%rsp), %rdx
	testb	%r8b, %r8b
	je	.Lhrdbfw_25
	.p2align 4,,10
.Lhrdbfw_27:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r9, %rax
	jnb	.Lhrdbfw_25
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_27
.Lhrdbfw_25:
	testl	%r11d, %r11d
	movb	$0, (%rax)
	je	.Lhrdbfw_22
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %r8d
	jmp	.Lhrdbfw_29
.Lhrdbfw_22:
	movq	-8(%rbp), %rbx
	leave
	ret
	.section .rdata,"dr"
.Lhrdbfw_C0:

.byte 48,49,50,51,52,53,54,55,56,57,65,66,67,68,69,70,0
	.text
	.p2align 4,,15
hrdbfw_local_dhex:
	pushq	%rbx
	leaq	.Lhrdbfw_C0(%rip), %rbx
	movl	%edx, %eax
	leaq	32959(%rcx), %r9
	shrl	$4, %eax
	subq	$16, %rsp
	cmpb	$0, 32800(%rcx)
	movzbl	(%rbx,%rax), %r10d
	movb	$0, 15(%rsp)
	leaq	32800(%rcx), %rax
	movq	%rax, %r8
	movb	%r10b, 14(%rsp)
	je	.Lhrdbfw_38
	.p2align 4,,10
.Lhrdbfw_40:
	addq	$1, %r8
	cmpq	%r9, %r8
	jnb	.Lhrdbfw_39
	cmpb	$0, (%r8)
	jne	.Lhrdbfw_40
.Lhrdbfw_38:
	leaq	14(%rsp), %r11
	testb	%r10b, %r10b
	je	.Lhrdbfw_39
	.p2align 4,,10
.Lhrdbfw_41:
	movb	%r10b, (%r8)
	addq	$1, %r8
	addq	$1, %r11
	cmpq	%r9, %r8
	jnb	.Lhrdbfw_39
	movzbl	(%r11), %r10d
	testb	%r10b, %r10b
	jne	.Lhrdbfw_41
.Lhrdbfw_39:
	andl	$15, %edx
	movb	$0, (%r8)
	cmpb	$0, 32800(%rcx)
	movzbl	(%rbx,%rdx), %edx
	movb	%dl, 14(%rsp)
	je	.Lhrdbfw_44
	.p2align 4,,10
.Lhrdbfw_43:
	addq	$1, %rax
	cmpq	%r9, %rax
	jnb	.Lhrdbfw_42
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_43
.Lhrdbfw_44:
	leaq	14(%rsp), %rcx
	testb	%dl, %dl
	je	.Lhrdbfw_42
	.p2align 4,,10
.Lhrdbfw_45:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r9, %rax
	jnb	.Lhrdbfw_42
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_45
.Lhrdbfw_42:
	movb	$0, (%rax)
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,15
hrdbfw_local_dname:
	pushq	%rbx
	leaq	32959(%rcx), %r10
	xorl	%r11d, %r11d
	movl	$63, %ebx
	subq	$16, %rsp
	.p2align 4,,10
.Lhrdbfw_59:
	movl	%r11d, %eax
	movzbl	(%rdx,%rax), %r8d
	testb	%r8b, %r8b
	je	.Lhrdbfw_58
	leal	-32(%r8), %eax
	movb	$0, 15(%rsp)
	cmpb	$95, %al
	cmovnb	%ebx, %r8d
	cmpb	$0, 32800(%rcx)
	movb	%r8b, 14(%rsp)
	leaq	32800(%rcx), %rax
	je	.Lhrdbfw_67
	.p2align 4,,10
.Lhrdbfw_62:
	addq	$1, %rax
	cmpq	%r10, %rax
	jnb	.Lhrdbfw_61
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_62
	movzbl	14(%rsp), %r8d
	testb	%r8b, %r8b
	je	.Lhrdbfw_61
.Lhrdbfw_67:
	leaq	14(%rsp), %r9
	.p2align 4,,10
.Lhrdbfw_64:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %r9
	cmpq	%r10, %rax
	jnb	.Lhrdbfw_61
	movzbl	(%r9), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_64
.Lhrdbfw_61:
	addl	$1, %r11d
	movb	$0, (%rax)
	cmpl	$11, %r11d
	jne	.Lhrdbfw_59
.Lhrdbfw_58:
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,15
hrv_to_double:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	(%rcx), %rbx
	andq	$-16, %rsp
	movq	8(%rcx), %rcx
	movl	%ebx, %r9d
	andl	$255, %r9d
	je	.Lhrdbfw_86
	cmpl	$9, %r9d
	je	.Lhrdbfw_86
	cmpl	$12, %r9d
	je	.Lhrdbfw_92
	cmpl	$5, %r9d
	movl	$1, %eax
	je	.Lhrdbfw_93
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_86:
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	xorl	%eax, %eax
	movq	-8(%rbp), %rbx
	movsd	%xmm0, (%rdx)
	movl	$0, (%r8)
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_93:
	testq	%rbx, %rbx
	movq	%rcx, %r10
	js	.Lhrdbfw_94
	shrq	$8, %rbx
	movl	$2, %eax
	testl	%ebx, %ebx
	cmove	%eax, %ebx
.Lhrdbfw_84:
	movq	%r10, (%rdx)
	xorl	%eax, %eax
	movl	%ebx, (%r8)
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_92:
	movzbl	%bh, %ebx
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	testl	%ebx, %ebx
	je	.Lhrdbfw_81
	movsd	.Lhrdbfw_C1(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_82:
	divsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%ebx, %eax
	jne	.Lhrdbfw_82
.Lhrdbfw_81:
	movsd	%xmm0, (%rdx)
	xorl	%eax, %eax
	movl	%ebx, (%r8)
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_94:
	movq	(%rcx), %r10
	movzwl	8(%rcx), %ebx
	jmp	.Lhrdbfw_84
	.p2align 4,,15
hrdbfw_local_bn_shl:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %edi
	movl	%edx, %ebx
	shrl	$5, %ebx
	leal	(%rdi,%rbx), %r10d
	cmpl	$71, %r10d
	ja	.Lhrdbfw_95
	movl	%edx, %esi
	movq	%rcx, %r9
	andl	$31, %esi
	je	.Lhrdbfw_98
	testl	%edi, %edi
	je	.Lhrdbfw_99
	movl	$32, %ebp
	movq	%rcx, %rax
	xorl	%r11d, %r11d
	leal	-1(%rdi), %ecx
	subl	%esi, %ebp
	leaq	4(%r9,%rcx,4), %r12
	.p2align 4,,10
.Lhrdbfw_100:
	movl	(%rax), %r10d
	movl	%esi, %ecx
	addq	$4, %rax
	movl	%r10d, %r8d
	sall	%cl, %r8d
	movl	%ebp, %ecx
	orl	%r11d, %r8d
	movl	%r10d, %r11d
	movl	%r8d, -4(%rax)
	shrl	%cl, %r11d
	cmpq	%r12, %rax
	jne	.Lhrdbfw_100
	testl	%r11d, %r11d
	je	.Lhrdbfw_101
	leal	1(%rdi), %eax
	movl	%eax, 288(%r9)
	movl	%r11d, (%r9,%rdi,4)
.Lhrdbfw_101:
	cmpl	$31, %edx
	jbe	.Lhrdbfw_95
	movl	288(%r9), %r10d
	leal	-1(%r10), %edx
	addl	%ebx, %r10d
	jmp	.Lhrdbfw_108
	.p2align 4,,10
.Lhrdbfw_99:
	cmpl	$31, %edx
	jbe	.Lhrdbfw_95
	movl	%ebx, %r10d
	.p2align 4,,10
.Lhrdbfw_103:
	testl	%ebx, %ebx
	je	.Lhrdbfw_107
	leal	-1(%rbx), %edx
	movq	%r9, %rax
	leaq	4(%r9,%rdx,4), %rdx
	.p2align 4,,10
.Lhrdbfw_106:
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_106
.Lhrdbfw_107:
	movl	%r10d, 288(%r9)
.Lhrdbfw_95:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_98:
	cmpl	$31, %edx
	jbe	.Lhrdbfw_95
	leal	-1(%rdi), %edx
	testl	%edi, %edi
	je	.Lhrdbfw_103
.Lhrdbfw_108:
	movl	%edx, %eax
	addl	%ebx, %edx
	leaq	(%r9,%rax,4), %rax
	jmp	.Lhrdbfw_104
	.p2align 4,,10
.Lhrdbfw_110:
	movq	%rcx, %rax
.Lhrdbfw_104:
	movl	(%rax), %r8d
	movl	%edx, %ecx
	subl	$1, %edx
	cmpq	%r9, %rax
	movl	%r8d, (%r9,%rcx,4)
	leaq	-4(%rax), %rcx
	jne	.Lhrdbfw_110
	jmp	.Lhrdbfw_103
	.p2align 4,,15
hrdbfw_local_put_number:
	movzbl	11(%rdx), %r10d
	movzwl	14(%rdx), %eax
	andl	$-9, %r10d
	addq	%rax, %rcx
	cmpb	$70, %r10b
	movl	$3, %eax
	jne	.Lhrdbfw_121
	movzbl	12(%rdx), %eax
	cmpl	%r9d, %eax
	jb	.Lhrdbfw_140
	subl	%r9d, %eax
	movl	%eax, %edx
	je	.Lhrdbfw_127
	leal	-1(%rdx), %r10d
	movq	%rcx, %rax
	leaq	1(%rcx,%r10), %r10
	.p2align 4,,10
.Lhrdbfw_128:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.Lhrdbfw_128
.Lhrdbfw_127:
	testl	%r9d, %r9d
	je	.Lhrdbfw_126
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %r10
	movl	%edx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
.Lhrdbfw_129:
	movzbl	(%r8), %r9d
	leal	(%rax,%r8), %edx
	addq	$1, %r8
	cmpq	%r10, %r8
	movb	%r9b, (%rcx,%rdx)
	jne	.Lhrdbfw_129
.Lhrdbfw_126:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_121:
	ret
	.p2align 4,,10
.Lhrdbfw_140:
	leal	-1(%rax), %edx
	addq	%rcx, %rdx
	testl	%eax, %eax
	jne	.Lhrdbfw_125
	jmp	.Lhrdbfw_126
	.p2align 4,,10
.Lhrdbfw_131:
	movq	%rax, %rcx
.Lhrdbfw_125:
	movb	$42, (%rcx)
	leaq	1(%rcx), %rax
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_131
	xorl	%eax, %eax
	ret
	.p2align 4,,15
hrdbfw_device_eq:
	testq	%rdx, %rdx
	movzbl	(%r8), %r9d
	je	.Lhrdbfw_154
	testb	%r9b, %r9b
	je	.Lhrdbfw_147
	pushq	%rbx
	xorl	%r10d, %r10d
	jmp	.Lhrdbfw_146
	.p2align 4,,10
.Lhrdbfw_158:
	addq	$1, %r10
	cmpq	%r10, %rdx
	je	.Lhrdbfw_145
	movzbl	(%r8,%r10), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_148
.Lhrdbfw_146:
	movzwl	(%rcx,%r10,2), %eax
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpl	$26, %ebx
	cmovb	%r11d, %eax
	cmpl	%eax, %r9d
	je	.Lhrdbfw_158
.Lhrdbfw_148:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_145:
	movzbl	(%r8,%rdx), %r9d
	xorl	%eax, %eax
	popq	%rbx
	testb	%r9b, %r9b
	sete	%al
	ret
.Lhrdbfw_147:
	xorl	%eax, %eax
	ret
.Lhrdbfw_154:
	xorl	%eax, %eax
	testb	%r9b, %r9b
	sete	%al
	ret
	.p2align 4,,15
hrdbfw_local_fset:
	leaq	hrdbfw_local_fsink(%rip), %r9
	leaq	159(%r9), %r8
	movq	%r9, %rax
	jmp	.Lhrdbfw_160
	.p2align 4,,10
.Lhrdbfw_162:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_161
.Lhrdbfw_160:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_162
.Lhrdbfw_161:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	ret
	.p2align 4,,15
hrdbfw_local_fdec:
	movabs	$-3689348814741910323, %r11
	pushq	%rbp
	xorl	%r9d, %r9d
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$48, %rsp
	.p2align 4,,10
.Lhrdbfw_164:
	movq	%rcx, %rax
	movq	%rcx, %r8
	mulq	%r11
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %r8
	movl	%r9d, %eax
	addl	$1, %r9d
	addl	$48, %r8d
	cmpq	$9, %rcx
	movq	%rdx, %rcx
	seta	%r10b
	cmpl	$19, %r9d
	movb	%r8b, 16(%rsp,%rax)
	setbe	%al
	testb	%al, %r10b
	jne	.Lhrdbfw_164
	movl	hrdbfw_local_fsink_len(%rip), %edx
	leaq	hrdbfw_local_fsink(%rip), %r11
	leaq	159(%r11), %rcx
	.p2align 4,,10
.Lhrdbfw_168:
	leal	-1(%r9), %r10d
	movl	%edx, %eax
	movb	%r8b, 14(%rsp)
	addq	%r11, %rax
	movb	$0, 15(%rsp)
	cmpq	%rcx, %rax
	jnb	.Lhrdbfw_165
	testb	%r8b, %r8b
	je	.Lhrdbfw_165
	leaq	14(%rsp), %rdx
	jmp	.Lhrdbfw_166
	.p2align 4,,10
.Lhrdbfw_175:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	je	.Lhrdbfw_165
.Lhrdbfw_166:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_175
.Lhrdbfw_165:
	movb	$0, (%rax)
	subq	%r11, %rax
	testl	%r10d, %r10d
	movl	%eax, %edx
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	je	.Lhrdbfw_163
	leal	-2(%r9), %eax
	movl	%r10d, %r9d
	movzbl	16(%rsp,%rax), %r8d
	jmp	.Lhrdbfw_168
	.p2align 4,,10
.Lhrdbfw_163:
	leave
	ret
	.section .rdata,"dr"
.Lhrdbfw_C2:

.byte 32,40,119,105,110,51,50,32,101,114,114,111,114,32,0
	.text
	.p2align 4,,15
hrdbfw_local_werr:
	pushq	%rsi
	leaq	hrdbfw_local_fsink(%rip), %rsi
	pushq	%rbx
	leaq	159(%rsi), %rbx
	movq	%rsi, %rax
	subq	$40, %rsp
	jmp	.Lhrdbfw_177
	.p2align 4,,10
.Lhrdbfw_179:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_178
.Lhrdbfw_177:
	movzbl	(%rcx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_179
.Lhrdbfw_178:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, %ecx
	movl	%eax, %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_180
	leaq	.Lhrdbfw_C2(%rip), %r8
	movl	$32, %r9d
	jmp	.Lhrdbfw_182
	.p2align 4,,10
.Lhrdbfw_181:
	movzbl	(%r8), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_186
.Lhrdbfw_182:
	movb	%r9b, (%rax)
	addq	$1, %rax
	addq	$1, %r8
	cmpq	%rbx, %rax
	jb	.Lhrdbfw_181
.Lhrdbfw_186:
	movl	%eax, %ecx
	subl	%esi, %ecx
.Lhrdbfw_180:
	movb	$0, (%rax)
	movl	%ecx, hrdbfw_local_fsink_len(%rip)
	movl	%edx, %ecx
	call	hrdbfw_local_fdec
	movl	hrdbfw_local_fsink_len(%rip), %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_183
	movb	$41, (%rax)
	addq	$1, %rax
.Lhrdbfw_183:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
hrdbfw_local_cxtok:
	movq	16(%rcx), %r9
	movq	8(%rcx), %r11
	cmpq	%r9, %r11
	jbe	.Lhrdbfw_188
	pushq	%rsi
	pushq	%rbx
	movq	(%rcx), %rbx
	movzbl	(%rbx,%r9), %eax
	cmpb	$32, %al
	je	.Lhrdbfw_204
	cmpb	$9, %al
	jne	.Lhrdbfw_189
.Lhrdbfw_204:
	addq	$1, %r9
	jmp	.Lhrdbfw_194
	.p2align 4,,10
.Lhrdbfw_191:
	movzbl	(%rbx,%r9), %eax
	leaq	1(%r9), %r8
	cmpb	$32, %al
	je	.Lhrdbfw_203
	cmpb	$9, %al
	jne	.Lhrdbfw_215
.Lhrdbfw_203:
	movq	%r8, %r9
.Lhrdbfw_194:
	cmpq	%r11, %r9
	movq	%r9, 16(%rcx)
	jne	.Lhrdbfw_191
	cmpb	$0, (%rdx)
	jne	.Lhrdbfw_196
.Lhrdbfw_200:
	movl	$1, %eax
	popq	%rbx
	movq	%r11, 16(%rcx)
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_215:
	movzbl	(%rdx), %r10d
	testb	%r10b, %r10b
	je	.Lhrdbfw_214
.Lhrdbfw_201:
	subq	%r9, %rdx
	jmp	.Lhrdbfw_197
	.p2align 4,,10
.Lhrdbfw_217:
	movzbl	(%rdx,%r8), %r10d
	testb	%r10b, %r10b
	je	.Lhrdbfw_216
	cmpq	%r11, %r8
	jnb	.Lhrdbfw_196
	movzbl	(%rbx,%r8), %eax
	addq	$1, %r8
.Lhrdbfw_197:
	leal	-97(%rax), %esi
	leal	-32(%rax), %r9d
	cmpb	$26, %sil
	cmovb	%r9d, %eax
	cmpb	%al, %r10b
	je	.Lhrdbfw_217
.Lhrdbfw_196:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_216:
	movq	%r8, %r11
	jmp	.Lhrdbfw_200
.Lhrdbfw_189:
	movzbl	(%rdx), %r10d
	testb	%r10b, %r10b
	je	.Lhrdbfw_214
	leaq	1(%r9), %r8
	jmp	.Lhrdbfw_201
.Lhrdbfw_188:
	cmpb	$0, (%rdx)
	je	.Lhrdbfw_218
	xorl	%eax, %eax
	ret
.Lhrdbfw_214:
	movq	%r9, %r11
	jmp	.Lhrdbfw_200
.Lhrdbfw_218:
	movq	%r9, 16(%rcx)
	movl	$1, %eax
	ret
	.p2align 4,,15
hrdbfw_local_nxkchar:
	movq	16(%rcx), %rax
	movq	8(%rcx), %r10
	cmpq	%rax, %r10
	jbe	.Lhrdbfw_224
	movq	(%rcx), %r11
	movzbl	(%r11,%rax), %r8d
	cmpb	$32, %r8b
	je	.Lhrdbfw_228
	cmpb	$9, %r8b
	jne	.Lhrdbfw_222
.Lhrdbfw_228:
	addq	$1, %rax
	jmp	.Lhrdbfw_225
	.p2align 4,,10
.Lhrdbfw_232:
	movzbl	(%r11,%rax), %r8d
	leaq	1(%rax), %r9
	cmpb	$32, %r8b
	je	.Lhrdbfw_227
	cmpb	$9, %r8b
	jne	.Lhrdbfw_222
.Lhrdbfw_227:
	movq	%r9, %rax
.Lhrdbfw_225:
	cmpq	%r10, %rax
	movq	%rax, 16(%rcx)
	jne	.Lhrdbfw_232
.Lhrdbfw_224:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_222:
	cmpl	%edx, %r8d
	jne	.Lhrdbfw_224
	addq	$1, %rax
	movq	%rax, 16(%rcx)
	movl	$1, %eax
	ret
	.p2align 4,,15
hrdbfw_local_nxknum:
	pushq	%rsi
	movq	16(%rcx), %rax
	pushq	%rbx
	movq	8(%rcx), %rbx
	cmpq	%rax, %rbx
	jbe	.Lhrdbfw_242
	movq	(%rcx), %rsi
	movzbl	(%rsi,%rax), %r8d
	cmpb	$9, %r8b
	je	.Lhrdbfw_244
	cmpb	$32, %r8b
	jne	.Lhrdbfw_235
.Lhrdbfw_244:
	addq	$1, %rax
	jmp	.Lhrdbfw_237
	.p2align 4,,10
.Lhrdbfw_250:
	movzbl	(%rsi,%rax), %r8d
	leaq	1(%rax), %r9
	cmpb	$32, %r8b
	je	.Lhrdbfw_243
	cmpb	$9, %r8b
	jne	.Lhrdbfw_235
.Lhrdbfw_243:
	movq	%r9, %rax
.Lhrdbfw_237:
	cmpq	%rax, %rbx
	movq	%rax, 16(%rcx)
	jne	.Lhrdbfw_250
.Lhrdbfw_242:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_235:
	movq	%rax, %r8
	xorl	%r10d, %r10d
	jmp	.Lhrdbfw_238
	.p2align 4,,10
.Lhrdbfw_241:
	leal	(%r10,%r10,4), %r10d
	addq	$1, %r8
	movq	%r8, 16(%rcx)
	movzbl	(%r11), %r9d
	leal	-48(%r9,%r10,2), %r10d
	cmpl	$255, %r10d
	ja	.Lhrdbfw_242
.Lhrdbfw_238:
	cmpq	%rbx, %r8
	jnb	.Lhrdbfw_240
	leaq	(%rsi,%r8), %r11
	movzbl	(%r11), %r9d
	subl	$48, %r9d
	cmpb	$9, %r9b
	jbe	.Lhrdbfw_241
.Lhrdbfw_240:
	cmpq	%rax, %r8
	je	.Lhrdbfw_242
	testl	%r10d, %r10d
	je	.Lhrdbfw_242
	movl	$1, %eax
	popq	%rbx
	movl	%r10d, (%rdx)
	popq	%rsi
	ret
	.p2align 4,,15
hrdbfw_local_nxputslot:
	imulq	%rdx, %r9
	movl	40(%rsp), %eax
	movl	64(%rsp), %r11d
	movq	56(%rsp), %r10
	addq	%r9, %r8
	leaq	(%rcx,%r8), %r9
	movw	%r8w, 2(%rcx,%rdx,2)
	movl	%eax, (%r9)
	movl	48(%rsp), %eax
	movl	%eax, 4(%rcx,%r8)
	movl	%r11d, %ecx
	xorl	%eax, %eax
	andl	$65535, %ecx
	je	.Lhrdbfw_251
	.p2align 4,,10
.Lhrdbfw_252:
	xorl	%edx, %edx
	testq	%r10, %r10
	je	.Lhrdbfw_253
	movzbl	(%r10,%rax), %edx
.Lhrdbfw_253:
	movb	%dl, 8(%r9,%rax)
	addq	$1, %rax
	cmpl	%eax, %ecx
	ja	.Lhrdbfw_252
.Lhrdbfw_251:
	ret
	.p2align 4,,15
hrdbfw_local_nxlayout:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$120, %rsp
	movq	232(%rsp), %rax
	movl	224(%rsp), %r12d
	movq	(%rax), %rdi
	cmpq	$65535, %rdi
	ja	.Lhrdbfw_261
	movq	%rcx, %r14
	movq	232(%rsp), %rcx
	movl	%r9d, %r13d
	movq	%rdx, %rbx
	leal	8(%r12), %eax
	movq	%r8, %rsi
	leal	1(%r9), %r9d
	movq	%rax, %rdx
	movq	%rax, 72(%rsp)
	leaq	1(%rdi), %rax
	sall	$10, %edi
	testq	%r14, %r14
	movq	%rax, (%rcx)
	leaq	2(%r9,%r9), %r15
	movl	%r13d, %eax
	je	.Lhrdbfw_300
	movl	%edi, %ebp
	addq	%r14, %rbp
	je	.Lhrdbfw_265
	leaq	2(%rbp), %rcx
	movl	%r15d, %r8d
	leaq	4(%rbp,%rax,2), %r11
	.p2align 4,,10
.Lhrdbfw_266:
	movl	%r8d, %r10d
	movb	%r8b, (%rcx)
	addq	$2, %rcx
	addl	%edx, %r8d
	shrw	$8, %r10w
	movb	%r10b, -1(%rcx)
	cmpq	%rcx, %r11
	jne	.Lhrdbfw_266
	cmpq	%rax, %rsi
	jbe	.Lhrdbfw_277
.Lhrdbfw_264:
	leaq	1(%rax), %rdx
	movq	%r9, %rcx
	addq	$1, %rsi
	imulq	%rdx, %rcx
	cmpq	%rcx, %rsi
	ja	.Lhrdbfw_271
	jmp	.Lhrdbfw_301
	.p2align 4,,10
.Lhrdbfw_279:
	movq	%rax, %rcx
.Lhrdbfw_271:
	movq	%r9, %rax
	imulq	%rcx, %rax
	cmpq	%rsi, %rax
	jb	.Lhrdbfw_279
	leaq	-1(%rcx), %rax
.Lhrdbfw_278:
	addq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rcx
	cmpq	$1, %rax
	movq	%rax, 64(%rsp)
	jbe	.Lhrdbfw_261
	cmpq	%rax, %r9
	jb	.Lhrdbfw_261
	subq	%rax, %rsi
	testq	%rbp, %rbp
	je	.Lhrdbfw_272
	subl	$1, %eax
	movw	%ax, 0(%rbp)
.Lhrdbfw_272:
	movq	%rsi, %rax
	xorl	%edx, %edx
	xorl	%r11d, %r11d
	movl	%edi, 108(%rsp)
	divq	64(%rsp)
	xorl	%esi, %esi
	movq	%rdx, 88(%rsp)
	movq	%r11, %rdi
	movq	%rax, 80(%rsp)
	movq	%r15, 96(%rsp)
.Lhrdbfw_276:
	xorl	%r10d, %r10d
	cmpq	%rdi, 88(%rsp)
	movq	%rsi, %rdx
	movl	%r12d, 32(%rsp)
	movq	80(%rsp), %rax
	movl	%r13d, %r9d
	movq	%r14, %rcx
	seta	%r10b
	salq	$4, %rdx
	leaq	(%r10,%rax), %r15
	addq	%rbx, %rdx
	movl	$0, %eax
	testq	%rbx, %rbx
	movq	%r15, %r8
	cmove	%rax, %rdx
	movq	232(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	hrdbfw_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbfw_261
	addq	%r15, %rsi
	testq	%rbp, %rbp
	leaq	1(%rdi), %r15
	je	.Lhrdbfw_274
	cmpq	%r15, 64(%rsp)
	jbe	.Lhrdbfw_281
	movq	%rsi, %rdx
	salq	$4, %rdx
	addq	%rbx, %rdx
	movq	8(%rdx), %rcx
	movl	(%rdx), %edx
.Lhrdbfw_275:
	movq	72(%rsp), %r9
	movq	%rcx, 48(%rsp)
	movq	%rbp, %rcx
	movq	96(%rsp), %r8
	movl	%edx, 40(%rsp)
	movq	%rdi, %rdx
	movl	%r12d, 56(%rsp)
	movl	%eax, 32(%rsp)
	call	hrdbfw_local_nxputslot
.Lhrdbfw_274:
	cmpq	%r15, 64(%rsp)
	jbe	.Lhrdbfw_297
	addq	$1, %rsi
	movq	%r15, %rdi
	jmp	.Lhrdbfw_276
	.p2align 4,,10
.Lhrdbfw_261:
	xorl	%edi, %edi
.Lhrdbfw_260:
	addq	$120, %rsp
	movl	%edi, %eax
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
.Lhrdbfw_297:
	movl	108(%rsp), %edi
	jmp	.Lhrdbfw_260
	.p2align 4,,10
.Lhrdbfw_281:
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_275
	.p2align 4,,10
.Lhrdbfw_300:
	xorl	%ebp, %ebp
	cmpq	%rax, %r8
	ja	.Lhrdbfw_264
	jmp	.Lhrdbfw_260
	.p2align 4,,10
.Lhrdbfw_277:
	xorl	%r13d, %r13d
	testq	%rsi, %rsi
	movw	%si, 0(%rbp)
	movq	72(%rsp), %r14
	je	.Lhrdbfw_270
	.p2align 4,,10
.Lhrdbfw_269:
	movl	%r12d, 56(%rsp)
	movq	8(%rbx), %rax
	movq	%r13, %rdx
	movq	%r14, %r9
	movq	%r15, %r8
	movq	%rbp, %rcx
	addq	$1, %r13
	addq	$16, %rbx
	movq	%rax, 48(%rsp)
	movl	-16(%rbx), %eax
	movl	$0, 32(%rsp)
	movl	%eax, 40(%rsp)
	call	hrdbfw_local_nxputslot
	cmpq	%r13, %rsi
	jne	.Lhrdbfw_269
.Lhrdbfw_270:
	movq	72(%rsp), %r9
	movl	%r12d, 56(%rsp)
	movq	%r15, %r8
	movq	%rsi, %rdx
	movq	$0, 48(%rsp)
	movq	%rbp, %rcx
	movl	$0, 40(%rsp)
	movl	$0, 32(%rsp)
	call	hrdbfw_local_nxputslot
	jmp	.Lhrdbfw_260
	.p2align 4,,10
.Lhrdbfw_265:
	cmpq	%rax, %r8
	ja	.Lhrdbfw_264
	jmp	.Lhrdbfw_260
	.p2align 4,,10
.Lhrdbfw_301:
	movq	%rdx, %rcx
	jmp	.Lhrdbfw_278
	.p2align 4,,15
hrntx_tree_capacity:
	subq	$72, %rsp
	cmpl	$1, %edx
	movq	$1, 56(%rsp)
	jbe	.Lhrdbfw_306
	movl	$4294967295, %eax
	cmpq	%rax, %rcx
	ja	.Lhrdbfw_306
	leaq	56(%rsp), %rax
	movl	%edx, %r9d
	movq	%rcx, %r8
	movl	$0, 32(%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	movq	%rax, 40(%rsp)
	call	hrdbfw_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbfw_306
	movq	56(%rsp), %rax
	addq	$72, %rsp
	salq	$10, %rax
	ret
	.p2align 4,,10
.Lhrdbfw_306:
	xorl	%eax, %eax
	addq	$72, %rsp
	ret
	.p2align 4,,15
hrdbfw_local_nxsort_sift:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%r8, %r12
	pushq	%rdi
	shrq $1, %r12
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$16, %rsp
	movl	48(%rbp), %eax
	cmpq	%r12, %rdx
	movl	%eax, 12(%rsp)
	jnb	.Lhrdbfw_311
	movq	%rdx, %rax
	movl	%r9d, %r9d
	salq	$4, %rax
	movq	8(%rcx,%rax), %r11
	.p2align 4,,10
.Lhrdbfw_327:
	leaq	(%rdx,%rdx), %rsi
	leaq	1(%rsi), %rdi
	addq	$2, %rsi
	leaq	1(%rdx), %r15
	movq	%rdi, %rbx
	salq	$4, %rbx
	addq	%rcx, %rbx
	cmpq	%r8, %rsi
	movq	8(%rbx), %r10
	jnb	.Lhrdbfw_313
	movl	12(%rsp), %r13d
	salq	$5, %r15
	xorl	%eax, %eax
	addq	%rcx, %r15
	movq	8(%r15), %r14
	testl	%r13d, %r13d
	je	.Lhrdbfw_314
	.p2align 4,,10
.Lhrdbfw_317:
	movzbl	(%r14,%rax), %r13d
	cmpb	%r13b, (%r10,%rax)
	jne	.Lhrdbfw_344
	addq	$1, %rax
	cmpq	%r9, %rax
	jne	.Lhrdbfw_317
	movl	(%rbx), %eax
	cmpl	(%r15), %eax
	cmovb	%r14, %r10
	cmovb	%r15, %rbx
	cmovb	%rsi, %rdi
.Lhrdbfw_316:
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_323:
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, (%r11,%rax)
	jne	.Lhrdbfw_345
	addq	$1, %rax
	cmpq	%r9, %rax
	jne	.Lhrdbfw_323
.Lhrdbfw_342:
	movq	%rdx, %rax
	movl	(%rbx), %ebx
	salq	$4, %rax
	cmpl	%ebx, (%rcx,%rax)
	setnb	%al
	testb	%al, %al
	jne	.Lhrdbfw_311
.Lhrdbfw_322:
	salq	$4, %rdx
	movq	%rdi, %rax
	addq	%rcx, %rdx
	salq	$4, %rax
	movl	(%rdx), %r10d
	addq	%rcx, %rax
	cmpq	%r12, %rdi
	movdqu	(%rax), %xmm0
	movups	%xmm0, (%rdx)
	movq	%rdi, %rdx
	movl	%r10d, (%rax)
	movq	%r11, 8(%rax)
	jb	.Lhrdbfw_327
.Lhrdbfw_311:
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
.Lhrdbfw_314:
	movzbl	(%r14,%rax), %r13d
	cmpb	%r13b, (%r10,%rax)
	jne	.Lhrdbfw_341
	addq	$1, %rax
	cmpq	%r9, %rax
	jne	.Lhrdbfw_314
	movl	(%rbx), %eax
	cmpl	(%r15), %eax
.Lhrdbfw_341:
	cmovb	%r14, %r10
	cmovb	%r15, %rbx
	cmovb	%rsi, %rdi
.Lhrdbfw_319:
	xorl	%eax, %eax
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, (%r11,%rax)
	jne	.Lhrdbfw_346
	.p2align 4,,10
.Lhrdbfw_325:
	addq	$1, %rax
	cmpq	%r9, %rax
	je	.Lhrdbfw_342
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, (%r11,%rax)
	je	.Lhrdbfw_325
.Lhrdbfw_346:
	jb	.Lhrdbfw_322
	jmp	.Lhrdbfw_311
	.p2align 4,,10
.Lhrdbfw_313:
	movl	12(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_319
	jmp	.Lhrdbfw_316
	.p2align 4,,10
.Lhrdbfw_345:
	jb	.Lhrdbfw_311
	jmp	.Lhrdbfw_322
	.p2align 4,,10
.Lhrdbfw_344:
	cmovnb	%r14, %r10
	cmovnb	%r15, %rbx
	cmovnb	%rsi, %rdi
	jmp	.Lhrdbfw_316
	.p2align 4,,15
hrdbfw_local_cxleaf_header:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzbl	3(%rcx), %r9d
	movzbl	2(%rcx), %eax
	sall	$8, %r9d
	orl	%eax, %r9d
	movw	%r9w, (%r8)
	movzbl	13(%rcx), %r10d
	movzbl	12(%rcx), %eax
	sall	$8, %r10d
	orl	%eax, %r10d
	movw	%r10w, 2(%r8)
	movl	14(%rcx), %r12d
	movl	%r12d, 20(%r8)
	movzbl	18(%rcx), %r13d
	movl	%r13d, 24(%r8)
	movzbl	19(%rcx), %r14d
	movl	%r14d, 28(%r8)
	movzbl	20(%rcx), %r11d
	movl	%r11d, 4(%r8)
	movzbl	21(%rcx), %edi
	leal	-1(%r11), %eax
	cmpl	$31, %eax
	movl	%edi, 8(%r8)
	movzbl	22(%rcx), %r15d
	leal	-1(%rdi), %eax
	movl	%r15d, 12(%r8)
	movzbl	23(%rcx), %ebp
	movl	%ebp, 16(%r8)
	seta	%r8b
	cmpb	$7, %al
	seta	%al
	orl	%r8d, %eax
	leal	-1(%r15), %r8d
	cmpb	$7, %r8b
	seta	%r8b
	orb	%r8b, %al
	jne	.Lhrdbfw_353
	movl	%ebp, %ecx
	subl	$1, %ecx
	cmpb	$5, %cl
	jbe	.Lhrdbfw_355
.Lhrdbfw_353:
	movl	$1, %eax
.Lhrdbfw_347:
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
.Lhrdbfw_355:
	movl	%edi, %ebx
	addl	%r11d, %edi
	movl	%r15d, %esi
	leal	0(,%rbp,8), %ecx
	addl	%edi, %r15d
	movl	$1, %eax
	cmpl	%ecx, %r15d
	jne	.Lhrdbfw_347
	movl	$1, %r8d
	movl	%r11d, %ecx
	salq	%cl, %r8
	subl	$1, %r8d
	cmpl	%r12d, %r8d
	jne	.Lhrdbfw_347
	movl	%ebx, %ecx
	movl	%eax, %edi
	sall	%cl, %edi
	movl	%edi, %ecx
	subl	$1, %ecx
	cmpl	%ecx, %r13d
	jne	.Lhrdbfw_347
	movl	%esi, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r14d, %eax
	setne	%cl
	cmpl	%edx, %r13d
	setb	%al
	orb	%al, %cl
	jne	.Lhrdbfw_353
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_353
	xorl	%edx, %edx
	movl	$488, %eax
	movzwl	%r9w, %r9d
	divl	%ebp
	cmpl	%eax, %r9d
	seta	%al
	cmpw	$488, %r10w
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.Lhrdbfw_347
	.p2align 4,,15
hrdbfw_local_cxkey:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	16(%rdx), %r10d
	movq	%rcx, %rbx
	movq	72(%rsp), %rdi
	movq	80(%rsp), %rsi
	testl	%r10d, %r10d
	je	.Lhrdbfw_357
	movl	%r8d, %ecx
	xorl	%r11d, %r11d
	imull	%r10d, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%r10), %ebp
	xorl	%ecx, %ecx
	.p2align 4,,10
.Lhrdbfw_358:
	movl	%eax, %r10d
	addl	$1, %eax
	movzbl	(%rbx,%r10), %r10d
	salq	%cl, %r10
	addl	$8, %ecx
	orq	%r10, %r11
	cmpl	%ebp, %eax
	jne	.Lhrdbfw_358
	movl	20(%rdx), %eax
	movq	%r11, %r10
	movq	88(%rsp), %rcx
	andl	%r11d, %eax
	movl	%eax, (%rcx)
	movl	4(%rdx), %ecx
	shrq	%cl, %r10
	andl	24(%rdx), %r10d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_359
	testl	%r10d, %r10d
	je	.Lhrdbfw_359
.Lhrdbfw_361:
	popq	%rbx
	movl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_359:
	addl	8(%rdx), %ecx
	shrq	%cl, %r11
	andl	28(%rdx), %r11d
	leal	(%r10,%r11), %eax
	cmpl	%eax, %r9d
	jb	.Lhrdbfw_361
.Lhrdbfw_367:
	movq	(%rsi), %rcx
	movl	%r9d, %r8d
	subl	%eax, %r8d
	movl	%r8d, %eax
	cmpq	%rax, %rcx
	jb	.Lhrdbfw_361
	subq	%rax, %rcx
	movzwl	(%rdx), %eax
	movl	16(%rdx), %edx
	imulq	%rdx, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.Lhrdbfw_361
	testl	%r8d, %r8d
	movq	%rcx, (%rsi)
	je	.Lhrdbfw_362
	subl	$1, %r8d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_363
	.p2align 4,,10
.Lhrdbfw_380:
	movq	(%rsi), %rcx
	movq	%rdx, %rax
.Lhrdbfw_363:
	leaq	(%rbx,%rax), %rdx
	cmpq	%rax, %r8
	movzbl	(%rdx,%rcx), %ecx
	leal	(%r10,%rax), %edx
	movb	%cl, (%rdi,%rdx)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_380
.Lhrdbfw_362:
	movl	%r9d, %eax
	subl	%r11d, %eax
	cmpl	%eax, %r9d
	jbe	.Lhrdbfw_366
	leal	-1(%r11), %ecx
	movl	%eax, %edx
	leaq	(%rdi,%rdx), %rax
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
.Lhrdbfw_365:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_365
.Lhrdbfw_366:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_357:
	movq	88(%rsp), %rax
	xorl	%r11d, %r11d
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_367
	.p2align 4,,15
hrdbfw_local_cxjulian:
	xorl	%eax, %eax
	testl	%ecx, %ecx
	je	.Lhrdbfw_381
	movl	$1374389535, %r8d
	movl	%ecx, %eax
	mull	%r8d
	shrl	$5, %edx
	movl	%edx, %eax
	movl	%edx, %r11d
	mull	%r8d
	movl	%r11d, %r10d
	imull	$100, %r11d, %r11d
	movl	%edx, %r8d
	movabs	$3074457345618258603, %rdx
	shrl	$5, %r8d
	imull	$100, %r8d, %r8d
	subl	%r8d, %r10d
	movl	$14, %r8d
	subq	%r10, %r8
	movq	%r8, %rax
	sarq	$63, %r8
	imulq	%rdx
	movl	%ecx, %eax
	subl	%r11d, %ecx
	movabs	$737869762948382065, %r11
	sarq $1, %rdx
	subq	%r8, %rdx
	movl	$-776530087, %r8d
	movq	%rdx, %r9
	mull	%r8d
	shrl	$13, %edx
	movl	%edx, %eax
	subq	%r9, %rax
	leaq	4800(%rax), %r8
	imull	$365, %r8d, %eax
	movq	%r8, %rdx
	shrq	$4, %rdx
	leal	-32045(%rcx,%rax), %ecx
	movq	%r8, %rax
	shrq	$2, %r8
	sarq	$2, %rax
	addl	%eax, %ecx
	movq	%rdx, %rax
	mulq	%r11
	movq	%r8, %rax
	addl	%edx, %ecx
	movabs	$2951479051793528259, %rdx
	mulq	%rdx
	leaq	(%r9,%r9,2), %rax
	leaq	-3(%r10,%rax,4), %r8
	imulq	$153, %r8, %r8
	shrq	$2, %rdx
	subl	%edx, %ecx
	movabs	$7378697629483820647, %rdx
	addq	$2, %r8
	movq	%r8, %rax
	sarq	$63, %r8
	imulq	%rdx
	sarq $1, %rdx
	subq	%r8, %rdx
	leal	(%rcx,%rdx), %eax
.Lhrdbfw_381:
	ret
	.p2align 4,,15
hrdbfw_local_cxheader:
	movzbl	14(%rcx), %r10d
	movl	%r10d, %eax
	movl	%r10d, %r11d
	andl	$-14, %eax
	testl	%r8d, %r8d
	cmove	%eax, %r10d
	movl	$2, %eax
	cmpl	%edx, %r10d
	jne	.Lhrdbfw_417
	cmpb	$1, 15(%rcx)
	jne	.Lhrdbfw_417
	movzbl	503(%rcx), %r10d
	pushq	%rbx
	movl	%r8d, %edx
	xorl	$1, %edx
	movl	%r10d, %ebx
	movzbl	502(%rcx), %r10d
	sall	$8, %ebx
	orl	%ebx, %r10d
	cmpw	%dx, %r10w
	ja	.Lhrdbfw_385
	movzbl	17(%rcx), %r10d
	movl	%r10d, %ebx
	movzbl	16(%rcx), %r10d
	sall	$8, %ebx
	orl	%ebx, %r10d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_422
	cmpw	$1024, %r10w
	jne	.Lhrdbfw_385
	movzbl	19(%rcx), %r10d
	movl	%r10d, %ebx
	movzbl	18(%rcx), %r10d
	sall	$8, %ebx
	orl	%ebx, %r10d
	cmpw	$512, %r10w
	jne	.Lhrdbfw_385
.Lhrdbfw_420:
	movl	$20, %eax
	andl	$1, %edx
	jmp	.Lhrdbfw_391
	.p2align 4,,10
.Lhrdbfw_424:
	cmpl	$23, %eax
	ja	.Lhrdbfw_401
.Lhrdbfw_390:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.Lhrdbfw_423
.Lhrdbfw_391:
	cmpb	$0, (%rcx,%rax)
	je	.Lhrdbfw_390
	testl	%r9d, %r9d
	setne	%r10b
	orb	%dl, %r10b
	je	.Lhrdbfw_424
.Lhrdbfw_401:
	movl	$2, %eax
.Lhrdbfw_385:
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_417:
	ret
	.p2align 4,,10
.Lhrdbfw_422:
	testw	%r10w, %r10w
	jne	.Lhrdbfw_385
	movzbl	19(%rcx), %r10d
	movzbl	18(%rcx), %ebx
	sall	$8, %r10d
	orw	%r10w, %bx
	je	.Lhrdbfw_420
	popq	%rbx
	ret
.Lhrdbfw_423:
	testl	%r9d, %r9d
	jne	.Lhrdbfw_392
	andl	$1, %r8d
	je	.Lhrdbfw_392
	cmpb	$82, 20(%rcx)
	movl	$2, %eax
	jne	.Lhrdbfw_385
	cmpb	$67, 21(%rcx)
	jne	.Lhrdbfw_385
	cmpb	$72, 22(%rcx)
	jne	.Lhrdbfw_385
	cmpb	$66, 23(%rcx)
	jne	.Lhrdbfw_385
.Lhrdbfw_392:
	andl	$8, %r11d
	jne	.Lhrdbfw_393
	movzbl	507(%rcx), %edx
	movl	%edx, %eax
	movzbl	506(%rcx), %edx
	sall	$8, %eax
	orl	%eax, %edx
	movl	$2, %eax
	cmpw	$1, %dx
	jne	.Lhrdbfw_385
.Lhrdbfw_393:
	movzbl	511(%rcx), %r8d
	movzbl	505(%rcx), %edx
	movl	%r8d, %eax
	movzbl	510(%rcx), %r8d
	sall	$8, %eax
	orl	%eax, %r8d
	movl	%edx, %eax
	movzbl	504(%rcx), %edx
	sall	$8, %eax
	orl	%eax, %edx
	movl	$2, %eax
	cmpw	%dx, %r8w
	jne	.Lhrdbfw_385
	movzbl	509(%rcx), %eax
	movzbl	508(%rcx), %edx
	popq	%rbx
	sall	$8, %eax
	orw	%ax, %dx
	setne	%al
	movzbl	%al, %eax
	addl	%eax, %eax
	ret
	.p2align 4,,15
hrdbfw_local_cxsort_sift:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	movq	%r8, %rdi
	pushq	%rsi
	shrq $1, %rdi
	pushq	%rbx
	andq	$-16, %rsp
	cmpq	%rdi, %rdx
	jnb	.Lhrdbfw_425
	movq	%rdx, %rax
	movl	%r9d, %r10d
	salq	$4, %rax
	movq	8(%rcx,%rax), %r11
	.p2align 4,,10
.Lhrdbfw_434:
	leaq	(%rdx,%rdx), %rax
	leaq	1(%rax), %rsi
	leaq	2(%rax), %r12
	movq	%rsi, %rbx
	leaq	1(%rdx), %r13
	salq	$4, %rbx
	addq	%rcx, %rbx
	cmpq	%r8, %r12
	movq	8(%rbx), %r9
	jb	.Lhrdbfw_443
.Lhrdbfw_427:
	salq	$4, %rdx
	xorl	%eax, %eax
	addq	%rcx, %rdx
	.p2align 4,,10
.Lhrdbfw_433:
	movzbl	(%r9,%rax), %r14d
	cmpb	%r14b, (%r11,%rax)
	jne	.Lhrdbfw_442
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.Lhrdbfw_433
	movl	(%rbx), %eax
	cmpl	%eax, (%rdx)
.Lhrdbfw_442:
	jnb	.Lhrdbfw_425
	movl	(%rdx), %eax
	cmpq	%rdi, %rsi
	movdqu	(%rbx), %xmm0
	movups	%xmm0, (%rdx)
	movq	%rsi, %rdx
	movl	%eax, (%rbx)
	movq	%r11, 8(%rbx)
	jb	.Lhrdbfw_434
.Lhrdbfw_425:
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
.Lhrdbfw_443:
	salq	$5, %r13
	xorl	%eax, %eax
	addq	%rcx, %r13
	movq	8(%r13), %r14
	.p2align 4,,10
.Lhrdbfw_429:
	movzbl	(%r14,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.Lhrdbfw_441
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.Lhrdbfw_429
	movl	(%rbx), %eax
	cmpl	0(%r13), %eax
.Lhrdbfw_441:
	cmovb	%r14, %r9
	cmovb	%r13, %rbx
	cmovb	%r12, %rsi
	jmp	.Lhrdbfw_427
	.p2align 4,,15
hrntx_reverse_view:
	pushq	%r15
	movq	%rcx, %r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$24, %rsp
	movl	24(%rcx), %eax
	movl	%eax, %r8d
	movl	%eax, 12(%rsp)
	shrl $1, %r8d
	je	.Lhrdbfw_445
	movq	16(%rcx), %r9
	leal	-1(%rax), %ecx
	movl	%ecx, %esi
	subl	%r8d, %esi
	movq	%r9, %rax
	.p2align 4,,10
.Lhrdbfw_446:
	movl	%ecx, %r8d
	movl	(%rax), %r11d
	subl	$1, %ecx
	addq	$8, %rax
	leaq	(%r9,%r8,8), %r8
	movl	-4(%rax), %r10d
	movq	(%r8), %rbx
	movq	%rbx, -8(%rax)
	cmpl	%esi, %ecx
	movl	%r11d, (%r8)
	movl	%r10d, 4(%r8)
	jne	.Lhrdbfw_446
	xorl	%ecx, %ecx
	testl	%edx, %edx
	jne	.Lhrdbfw_445
	movq	%r15, 96(%rsp)
	.p2align 4,,10
.Lhrdbfw_457:
	leal	1(%rcx), %edi
	cmpl	12(%rsp), %edi
	jnb	.Lhrdbfw_477
	movq	96(%rsp), %rax
	movq	(%rax), %rbp
	movzwl	28(%rax), %r13d
	movl	%ecx, %eax
	movl	4(%r9,%rax,8), %r10d
	movl	%edi, %eax
	leaq	4(%r9,%rax,8), %r12
	leaq	0(%rbp,%r13), %r11
	leaq	0(%rbp,%r10), %r14
	movq	%r10, %rsi
	addq	%r10, %r11
	leaq	1(%r10), %r15
.Lhrdbfw_449:
	testq	%r13, %r13
	movl	(%r12), %ebx
	je	.Lhrdbfw_452
	movzbl	(%r14), %eax
	cmpb	%al, 0(%rbp,%rbx)
	jne	.Lhrdbfw_453
	leaq	0(%rbp,%r15), %rax
	jmp	.Lhrdbfw_454
	.p2align 4,,10
.Lhrdbfw_455:
	movzbl	(%rax), %r8d
	addq	$1, %rax
	movq	%rax, %rdx
	subq	%r10, %rdx
	cmpb	-1(%rdx,%rbx), %r8b
	jne	.Lhrdbfw_453
.Lhrdbfw_454:
	cmpq	%rax, %r11
	jne	.Lhrdbfw_455
.Lhrdbfw_452:
	addl	$1, %edi
	addq	$8, %r12
	cmpl	12(%rsp), %edi
	jb	.Lhrdbfw_449
	movl	%edi, %r11d
	subl	%ecx, %r11d
	shrl $1, %r11d
	je	.Lhrdbfw_477
	.p2align 4,,10
.Lhrdbfw_450:
	leal	-1(%rdi,%rcx), %ebx
	addl	%ecx, %r11d
	movl	%ecx, %eax
	jmp	.Lhrdbfw_456
	.p2align 4,,10
.Lhrdbfw_478:
	movl	%ecx, %eax
	movl	4(%r9,%rax,8), %esi
.Lhrdbfw_456:
	leaq	(%r9,%rax,8), %rdx
	movl	%ebx, %eax
	subl	%ecx, %eax
	movl	(%rdx), %r8d
	addl	$1, %ecx
	leaq	(%r9,%rax,8), %rax
	cmpl	%ecx, %r11d
	movq	(%rax), %r10
	movq	%r10, (%rdx)
	movl	%r8d, (%rax)
	movl	%esi, 4(%rax)
	jne	.Lhrdbfw_478
	cmpl	12(%rsp), %edi
	movl	%edi, %ecx
	jb	.Lhrdbfw_457
.Lhrdbfw_477:
	movq	96(%rsp), %r15
.Lhrdbfw_445:
	movl	204(%r15), %edx
	xorl	%eax, %eax
	movl	200(%r15), %ecx
	testl	%edx, %edx
	sete	%al
	movl	%eax, 204(%r15)
	xorl	%eax, %eax
	testl	%ecx, %ecx
	sete	%al
	movl	%eax, 200(%r15)
	addq	$24, %rsp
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
.Lhrdbfw_453:
	movl	%edi, %r11d
	subl	%ecx, %r11d
	shrl $1, %r11d
	jne	.Lhrdbfw_450
	cmpl	12(%rsp), %edi
	movl	%edi, %ecx
	jb	.Lhrdbfw_457
	jmp	.Lhrdbfw_477
	.p2align 4,,15
hrdbf_app_find_bag:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	pushq	%rdi
	movl	$-1, %eax
	pushq	%rsi
	pushq	%rbx
	imulq	$126432, %rdx, %rdx
	movl	119268(%r8,%rdx), %edi
	testl	%edi, %edi
	je	.Lhrdbfw_479
	movzbl	(%rcx), %esi
	leaq	119784(%r8,%rdx), %r11
	xorl	%ebx, %ebx
	.p2align 4,,10
.Lhrdbfw_488:
	movzbl	(%r11), %eax
	testb	%al, %al
	je	.Lhrdbfw_492
	testb	%sil, %sil
	je	.Lhrdbfw_482
	movl	%esi, %edx
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_487
	.p2align 4,,10
.Lhrdbfw_510:
	leal	-97(%rax), %r9d
	cmpb	$25, %r9b
	ja	.Lhrdbfw_484
	subl	$32, %eax
	cmpb	$92, %dl
	je	.Lhrdbfw_482
.Lhrdbfw_485:
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
.Lhrdbfw_486:
	cmpb	%al, %dl
	jne	.Lhrdbfw_482
.Lhrdbfw_490:
	addq	$1, %r8
	movzbl	(%r11,%r8), %eax
	movzbl	(%rcx,%r8), %edx
	testb	%al, %al
	je	.Lhrdbfw_481
	testb	%dl, %dl
	je	.Lhrdbfw_482
.Lhrdbfw_487:
	cmpb	$92, %al
	jne	.Lhrdbfw_510
	cmpb	$92, %dl
	movl	$47, %eax
	jne	.Lhrdbfw_485
	jmp	.Lhrdbfw_490
	.p2align 4,,10
.Lhrdbfw_484:
	cmpb	$92, %dl
	jne	.Lhrdbfw_485
	movl	$47, %edx
	jmp	.Lhrdbfw_486
.Lhrdbfw_492:
	movl	%esi, %edx
	.p2align 4,,10
.Lhrdbfw_481:
	testb	%dl, %dl
	je	.Lhrdbfw_511
.Lhrdbfw_482:
	addl	$1, %ebx
	addq	$260, %r11
	cmpl	%edi, %ebx
	jne	.Lhrdbfw_488
	movl	$-1, %eax
.Lhrdbfw_479:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.Lhrdbfw_511:
	movl	%ebx, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,15
hrdbf_app_clear_view:
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %r10, %rax
	addq	%rax, %rdx
	xorl	%eax, %eax
	movl	$0, 121996(%rdx)
	movq	$0, 122320(%rdx)
	movq	$0, 126424(%rdx)
	movl	$0, 119296(%rdx)
	movl	$0, 119292(%rdx)
	movq	$0, 119304(%rdx)
	.p2align 4,,10
.Lhrdbfw_513:
	movl	$0, 122160(%rdx,%rax,4)
	movl	$0, 122192(%rdx,%rax,4)
	movb	$0, 122224(%rdx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_513
	leaq	hrdbf_wa_tab+32(%rip), %rcx
	leaq	1011456(%rcx), %r11
	leaq	0(,%r10,4), %r9
	.p2align 4,,10
.Lhrdbfw_517:
	movl	122160(%r9,%rcx), %r8d
	movl	$0, 122128(%r9,%rcx)
	movl	$0, 122160(%r9,%rcx)
	movb	$0, 122192(%r10,%rcx)
	testl	%r8d, %r8d
	je	.Lhrdbfw_514
	leaq	-32(%rcx), %rax
	.p2align 4,,10
.Lhrdbfw_516:
	movl	122192(%rax), %edx
	cmpl	%edx, %r8d
	jnb	.Lhrdbfw_515
	subl	$1, %edx
	movl	%edx, 122192(%rax)
.Lhrdbfw_515:
	addq	$4, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_516
.Lhrdbfw_514:
	addq	$126432, %rcx
	cmpq	%r11, %rcx
	jne	.Lhrdbfw_517
	ret
	.p2align 4,,15
hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %rcx, %r10
	leaq	(%rdx,%r10), %r8
	movl	119264(%r8), %eax
	movl	$0, 119288(%r8)
	movq	119272(%r8), %r9
	imulq	$1928, %rax, %rax
	addq	%r10, %rax
	addq	%rdx, %rax
	movl	34232(%rax), %r10d
	cmpq	%r10, %r9
	jnb	.Lhrdbfw_525
	movq	34224(%rax), %rax
	movl	(%rax,%r9,8), %eax
.Lhrdbfw_526:
	imulq	$126432, %rcx, %rcx
	addq	%rcx, %rdx
	cmpq	%r10, %r9
	setnb	39(%rdx)
	movq	%rax, 24(%rdx)
	ret
	.p2align 4,,10
.Lhrdbfw_525:
	movl	16(%r8), %eax
	addq	$1, %rax
	jmp	.Lhrdbfw_526
	.p2align 4,,15
hrdbf_app_scope_active:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %rdx, %r8
	movl	119264(%rcx,%r8), %r9d
	imulq	$1928, %r9, %rax
	addq	%r8, %rax
	xorl	%r8d, %r8d
	addq	%rcx, %rax
	movl	36132(%rax), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_528
	movl	36084(%rax), %r8d
.Lhrdbfw_528:
	imulq	$126432, %rdx, %rdx
	xorl	%eax, %eax
	movl	119284(%rcx,%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_527
	imulq	$1928, %r9, %r10
	addq	%rdx, %r10
	cmpq	$0, 34208(%rcx,%r10)
	je	.Lhrdbfw_527
	imulq	$1088, %r8, %r8
	movl	$1, %eax
	imulq	$8704, %r9, %r9
	addq	%r8, %rdx
	addq	%r9, %rdx
	addq	%rdx, %rcx
	movl	49648(%rcx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_534
.Lhrdbfw_527:
	ret
	.p2align 4,,10
.Lhrdbfw_534:
	movl	50192(%rcx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	setne	%al
	ret
	.p2align 4,,15
hrdbf_app_view_place:
	pushq	%rsi
	movl	%edx, %esi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$126432, %r11, %r9
	leaq	(%rbx,%r9), %rax
	movl	119284(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_537
	movl	119264(%rax), %r8d
	imulq	$1928, %r8, %r8
	addq	%r9, %r8
	cmpq	$0, 34208(%rbx,%r8)
	je	.Lhrdbfw_537
	movq	%rcx, 119272(%rax)
	call	hrdbf_app_order_sync
	jmp	.Lhrdbfw_538
	.p2align 4,,10
.Lhrdbfw_537:
	movl	16(%rax), %r8d
	leaq	1(%rcx), %rax
	leaq	1(%r8), %r9
	cmpq	%r8, %rcx
	cmovb	%rax, %r9
	imulq	$126432, %r11, %rax
	addq	%rbx, %rax
	cmpq	%r8, %rcx
	setnb	39(%rax)
	movq	%r9, 24(%rax)
.Lhrdbfw_538:
	imulq	$126432, %r11, %r11
	movb	%sil, 38(%rbx,%r11)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
hrdbf_app_pad_ll:
	pushq	%rbp
	movq	%rcx, %r9
	movq	%rsp, %rbp
	pushq	%r12
	pushq	%rdi
	movl	%edx, %edi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$32, %rsp
	testq	%rcx, %rcx
	js	.Lhrdbfw_565
	jne	.Lhrdbfw_546
	cmpl	$1, %edi
	movb	$48, (%rsp)
	movl	%edx, %edx
	jbe	.Lhrdbfw_566
	movl	$1, %ebx
	xorl	%eax, %eax
	movl	$1, %r11d
.Lhrdbfw_547:
	subq	%rbx, %rdx
	movq	%rdx, %r9
	je	.Lhrdbfw_548
	leaq	(%r8,%rax), %rdx
	leaq	(%rdx,%r9), %rcx
	.p2align 4,,10
.Lhrdbfw_552:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_552
	addq	%r9, %rax
	jmp	.Lhrdbfw_548
	.p2align 4,,10
.Lhrdbfw_566:
	xorl	%eax, %eax
	movl	$1, %r11d
.Lhrdbfw_548:
	movq	%rsp, %r9
	addq	%rax, %r8
	leaq	(%r9,%r11), %rdx
	.p2align 4,,10
.Lhrdbfw_553:
	movzbl	-1(%rdx), %ecx
	subq	$1, %rdx
	addq	$1, %r8
	movb	%cl, -1(%r8)
	cmpq	%r9, %rdx
	jne	.Lhrdbfw_553
	leaq	-32(%rbp), %rsp
	addq	%r11, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_565:
	negq	%r9
.Lhrdbfw_546:
	leaq	-1(%rsp), %r12
	xorl	%ebx, %ebx
	movabs	$-3689348814741910323, %rsi
	jmp	.Lhrdbfw_549
	.p2align 4,,10
.Lhrdbfw_555:
	movq	%rdx, %r9
	movq	%r11, %rbx
.Lhrdbfw_549:
	leaq	1(%rbx), %r11
	movq	%r9, %rax
	movq	%r9, %r10
	mulq	%rsi
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %r10
	addl	$48, %r10d
	cmpq	$9, %r9
	movb	%r10b, (%r12,%r11)
	ja	.Lhrdbfw_555
	testq	%rcx, %rcx
	jns	.Lhrdbfw_556
	movb	$45, (%r8)
	addq	$2, %rbx
	movl	$1, %eax
.Lhrdbfw_550:
	movl	%edi, %edx
	cmpq	%rbx, %rdx
	jbe	.Lhrdbfw_548
	jmp	.Lhrdbfw_547
.Lhrdbfw_556:
	movq	%r11, %rbx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_550
	.p2align 4,,15
hrdbf_app_relation_shape:
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_567
	movzwl	36(%rcx), %r9d
	cmpl	%edx, %r9d
	jb	.Lhrdbfw_567
	movl	119284(%r8), %r9d
	subl	$1, %edx
	testl	%r9d, %r9d
	je	.Lhrdbfw_569
	movl	119264(%r8), %r11d
	imulq	$1928, %r11, %r9
	addq	%r8, %r9
	cmpq	$0, 34208(%r9)
	je	.Lhrdbfw_569
	movzwl	34238(%r9), %r10d
	cmpw	36(%r8), %r10w
	jnb	.Lhrdbfw_567
	salq	$4, %rdx
	addq	%rdx, %rcx
	movzbl	75(%rcx), %edx
	cmpb	$67, %dl
	je	.Lhrdbfw_584
	cmpb	$78, %dl
	jne	.Lhrdbfw_567
	cmpb	$16, 76(%rcx)
	ja	.Lhrdbfw_567
	salq	$4, %r10
	leaq	(%r8,%r10), %rdx
	cmpb	$78, 75(%rdx)
	jne	.Lhrdbfw_567
	movzbl	77(%rcx), %ecx
	cmpb	%cl, 77(%rdx)
	jne	.Lhrdbfw_567
	imulq	$1928, %r11, %r11
	movl	34336(%r8,%r11), %edx
	cmpl	$2, %edx
	sete	%al
	cmpl	$7, %edx
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
.Lhrdbfw_567:
	ret
	.p2align 4,,10
.Lhrdbfw_569:
	salq	$4, %rdx
	xorl	%eax, %eax
	addq	%rdx, %rcx
	cmpb	$78, 75(%rcx)
	jne	.Lhrdbfw_567
	cmpb	$0, 77(%rcx)
	jne	.Lhrdbfw_567
	xorl	%eax, %eax
	cmpb	$16, 76(%rcx)
	setbe	%al
	ret
	.p2align 4,,10
.Lhrdbfw_584:
	addq	$4, %r10
	salq	$4, %r10
	cmpb	$67, 11(%r8,%r10)
	jne	.Lhrdbfw_567
	movzbl	76(%rcx), %edx
	cmpw	%dx, 34236(%r9)
	jne	.Lhrdbfw_567
	movl	34336(%r9), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	sete	%al
	ret
	.p2align 4,,15
hrdbf_app_relation_reaches:
	cmpl	%edx, %ecx
	movl	$1, %eax
	je	.Lhrdbfw_594
	xorl	%eax, %eax
	btl	%ecx, %r8d
	jc	.Lhrdbfw_594
	pushq	%rbp
	leaq	hrdbf_wa_tab(%rip), %rax
	movl	%edx, %ebp
	pushq	%rdi
	movl	%r8d, %edi
	btsl	%ecx, %edi
	movl	%ecx, %ecx
	pushq	%rsi
	imulq	$126432, %rcx, %rsi
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$40, %rsp
	addq	%rax, %rsi
	jmp	.Lhrdbfw_588
	.p2align 4,,10
.Lhrdbfw_587:
	addq	$1, %rbx
	cmpq	$8, %rbx
	je	.Lhrdbfw_597
.Lhrdbfw_588:
	movl	122160(%rsi,%rbx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_587
	movl	%edi, %r8d
	movl	%ebp, %edx
	movl	%ebx, %ecx
	call	hrdbf_app_relation_reaches
	testl	%eax, %eax
	je	.Lhrdbfw_587
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_597:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_594:
	ret
	.p2align 4,,15
hrdbf_app_bag_parts:
	movl	hrdbf_wa_cur(%rip), %eax
	movl	%ecx, %ecx
	movq	$0, (%r8)
	imulq	$260, %rcx, %rcx
	movq	$0, (%rdx)
	imulq	$126432, %rax, %rax
	leaq	119784(%rax,%rcx), %r11
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rax, %r11
	movzbl	(%r11), %eax
	testb	%al, %al
	je	.Lhrdbfw_605
	xorl	%r10d, %r10d
	jmp	.Lhrdbfw_603
	.p2align 4,,10
.Lhrdbfw_600:
	cmpb	$46, %al
	jne	.Lhrdbfw_602
	movq	%r10, (%r8)
.Lhrdbfw_602:
	movzbl	(%r11,%rcx), %eax
	movq	%rcx, %r10
	testb	%al, %al
	je	.Lhrdbfw_599
.Lhrdbfw_603:
	leaq	1(%r10), %rcx
	cmpb	$47, %al
	je	.Lhrdbfw_606
	cmpb	$92, %al
	jne	.Lhrdbfw_600
.Lhrdbfw_606:
	movq	%rcx, (%rdx)
	movq	%rcx, %r10
	movq	$0, (%r8)
	movzbl	(%r11,%rcx), %eax
	testb	%al, %al
	jne	.Lhrdbfw_603
.Lhrdbfw_599:
	cmpq	$0, (%r8)
	jne	.Lhrdbfw_604
	movq	%rcx, (%r8)
.Lhrdbfw_604:
	movq	%rcx, (%r9)
	ret
	.p2align 4,,10
.Lhrdbfw_605:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_599
	.p2align 4,,15
hrdbf_app_fieldmeta:
	leaq	hrdbf_metadata_empty.94945(%rip), %r9
	cmpl	$1, %r8d
	movq	%rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %r11
	movl	$0, %ecx
	cmova	%rcx, %r9
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %r10
	addq	%r11, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_610
	testq	%rdx, %rdx
	je	.Lhrdbfw_610
	movzwl	36(%r10), %r10d
	cmpq	%rdx, %r10
	jb	.Lhrdbfw_610
	subq	$1, %rdx
	cmpl	$1, %r8d
	je	.Lhrdbfw_613
	testl	%r8d, %r8d
	je	.Lhrdbfw_614
	cmpl	$2, %r8d
	je	.Lhrdbfw_615
	cmpl	$3, %r8d
	je	.Lhrdbfw_616
.Lhrdbfw_623:
	xorl	%ecx, %ecx
.Lhrdbfw_617:
	movq	%r9, (%rax)
	movq	%rcx, 8(%rax)
	ret
	.p2align 4,,10
.Lhrdbfw_610:
	movq	%r9, (%rax)
	movq	$0, 8(%rax)
	ret
	.p2align 4,,10
.Lhrdbfw_616:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %rdx
	salq	$4, %rdx
	movzbl	13(%r11,%rdx), %r9d
	jmp	.Lhrdbfw_623
	.p2align 4,,10
.Lhrdbfw_615:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %rdx
	xorl	%ecx, %ecx
	salq	$4, %rdx
	movzbl	12(%r11,%rdx), %r9d
	jmp	.Lhrdbfw_617
	.p2align 4,,10
.Lhrdbfw_614:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %r9
	addq	%rcx, %rdx
	xorl	%ecx, %ecx
	salq	$4, %r9
	salq	$4, %rdx
	addq	%r11, %r9
	addq	%r11, %rdx
	.p2align 4,,10
.Lhrdbfw_618:
	cmpb	$0, 64(%rdx,%rcx)
	je	.Lhrdbfw_617
	addq	$1, %rcx
	cmpq	$11, %rcx
	jne	.Lhrdbfw_618
	jmp	.Lhrdbfw_617
	.p2align 4,,10
.Lhrdbfw_613:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %rdx
	movl	$1, %ecx
	salq	$4, %rdx
	leaq	11(%r11,%rdx), %r9
	jmp	.Lhrdbfw_617
	.p2align 4,,15
hrdbf_transfer_memo_profile:
	xorl	%eax, %eax
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_683
	movq	32960(%rcx), %r9
	testq	%r9, %r9
	je	.Lhrdbfw_683
	movq	48(%rcx), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_683
	cmpq	32976(%rcx), %rdx
	je	.Lhrdbfw_688
.Lhrdbfw_683:
	ret
	.p2align 4,,10
.Lhrdbfw_688:
	movq	32984(%rcx), %r8
	cmpq	$511, %r8
	jbe	.Lhrdbfw_683
	cmpb	$0, 14(%r9)
	jne	.Lhrdbfw_683
	cmpb	$0, 15(%r9)
	jne	.Lhrdbfw_683
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movzbl	28(%r9), %r10d
	movl	%r10d, %esi
	andl	$-2, %esi
	jne	.Lhrdbfw_624
	movzbl	(%r9), %r11d
	cmpb	$-125, %r11b
	je	.Lhrdbfw_689
	cmpb	$-11, %r11b
	movl	%esi, %eax
	jne	.Lhrdbfw_624
	movzwl	6(%rdx), %eax
	movl	(%rdx), %r10d
	rolw	$8, %ax
	movzwl	%ax, %r15d
	bswap	%r10d
	movl	%r10d, %r10d
	testq	%r15, %r15
	sete	%al
.Lhrdbfw_627:
	testq	%r10, %r10
	je	.Lhrdbfw_666
	testb	%al, %al
	jne	.Lhrdbfw_666
	movq	%r10, %rax
	imulq	%r15, %rax
	cmpq	$1073741824, %rax
	ja	.Lhrdbfw_666
	cmpq	%rax, %r8
	ja	.Lhrdbfw_666
	movzwl	36(%rcx), %ebp
	cmpb	$-125, %r11b
	movl	$4, %ebx
	movl	$10, %r12d
	cmovne	%ebx, %r12d
	movl	$2571, %r13d
	xorl	%eax, %eax
	movzwl	%bp, %edi
	salq	$4, %rdi
	jmp	.Lhrdbfw_628
	.p2align 4,,10
.Lhrdbfw_629:
	subl	$67, %ebx
	cmpb	$11, %bl
	ja	.Lhrdbfw_666
	btq	%rbx, %r13
	jnc	.Lhrdbfw_666
.Lhrdbfw_630:
	addq	$16, %rax
.Lhrdbfw_628:
	cmpq	%rdi, %rax
	je	.Lhrdbfw_690
	cmpb	$0, 50(%r9,%rax,2)
	jne	.Lhrdbfw_666
	movzbl	75(%rcx,%rax), %ebx
	cmpb	$77, %bl
	jne	.Lhrdbfw_629
	movzbl	76(%rcx,%rax), %ebx
	cmpl	%r12d, %ebx
	jne	.Lhrdbfw_666
	movl	$1, %esi
	jmp	.Lhrdbfw_630
.Lhrdbfw_661:
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_633
	.p2align 4,,10
.Lhrdbfw_637:
	addq	$1, %rbx
	cmpq	$10, %rbx
	je	.Lhrdbfw_635
	movzbl	(%rdi,%rbx), %eax
.Lhrdbfw_633:
	cmpb	$32, %al
	movl	%ebx, %r9d
	je	.Lhrdbfw_637
	leal	-48(%rax), %ebx
	cmpb	$9, %bl
	ja	.Lhrdbfw_666
	leal	1(%r9), %esi
	movl	$9, %ebp
	leaq	(%rdi,%rsi), %rbx
	subl	%r9d, %ebp
	movq	%rbp, %r9
	addq	%rsi, %r9
	leaq	(%r9,%rdi), %rbp
	xorl	%r9d, %r9d
	.p2align 4,,10
.Lhrdbfw_636:
	leaq	(%r9,%r9,4), %r9
	cmpq	%rbp, %rbx
	leaq	-48(%rax,%r9,2), %r9
	je	.Lhrdbfw_634
	movzbl	(%rbx), %eax
	addq	$1, %rbx
	leal	-48(%rax), %esi
	cmpb	$9, %sil
	jbe	.Lhrdbfw_636
	.p2align 4,,10
.Lhrdbfw_666:
	xorl	%eax, %eax
.Lhrdbfw_624:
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
.Lhrdbfw_689:
	movl	(%rdx), %r10d
	movl	$512, %r15d
	jmp	.Lhrdbfw_627
.Lhrdbfw_690:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbfw_624
	testl	%ebp, %ebp
	je	.Lhrdbfw_660
	leal	-1(%rbp), %eax
	leaq	75(%rcx), %r14
	salq	$4, %rax
	leaq	91(%rcx,%rax), %rax
	movq	%rax, 8(%rsp)
	jmp	.Lhrdbfw_643
	.p2align 4,,10
.Lhrdbfw_632:
	addq	$16, %r14
	cmpq	8(%rsp), %r14
	je	.Lhrdbfw_660
.Lhrdbfw_643:
	cmpb	$77, (%r14)
	jne	.Lhrdbfw_632
	movl	16(%rcx), %eax
	testl	%eax, %eax
	movl	%eax, 28(%rsp)
	je	.Lhrdbfw_632
	movzwl	34(%rcx), %eax
	xorl	%r12d, %r12d
	movzwl	32(%rcx), %edi
	movzbl	1(%r14), %r13d
	movq	%rax, 16(%rsp)
	movzwl	3(%r14), %eax
	addq	%rax, %rdi
	addq	(%rcx), %rdi
.Lhrdbfw_642:
	cmpb	$4, %r13b
	movzbl	(%rdi), %eax
	jne	.Lhrdbfw_661
	movl	(%rdi), %r9d
.Lhrdbfw_634:
	testq	%r9, %r9
	je	.Lhrdbfw_635
	cmpq	%r9, %r10
	jbe	.Lhrdbfw_666
	imulq	%r15, %r9
	cmpq	%r9, %r8
	jbe	.Lhrdbfw_666
	cmpq	$511, %r9
	jbe	.Lhrdbfw_666
	cmpb	$-125, %r11b
	je	.Lhrdbfw_686
.Lhrdbfw_635:
	addl	$1, %r12d
	addq	16(%rsp), %rdi
	cmpl	28(%rsp), %r12d
	jne	.Lhrdbfw_642
	jmp	.Lhrdbfw_632
	.p2align 4,,10
.Lhrdbfw_686:
	cmpb	$26, (%rdx,%r9)
	je	.Lhrdbfw_635
	addq	$1, %r9
	cmpq	%r9, %r8
	ja	.Lhrdbfw_686
	jne	.Lhrdbfw_635
	xorl	%eax, %eax
	jmp	.Lhrdbfw_624
.Lhrdbfw_660:
	movl	$1, %eax
	jmp	.Lhrdbfw_624
	.p2align 4,,15
hrdbf_transfer_plain_profile:
	xorl	%eax, %eax
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_691
	movq	32960(%rcx), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_691
	cmpb	$3, (%r8)
	je	.Lhrdbfw_705
.Lhrdbfw_691:
	ret
	.p2align 4,,10
.Lhrdbfw_705:
	cmpb	$0, 14(%r8)
	jne	.Lhrdbfw_691
	cmpb	$0, 15(%r8)
	jne	.Lhrdbfw_691
	movzbl	28(%r8), %r9d
	notl	%edx
	andl	%r9d, %edx
	jne	.Lhrdbfw_691
	cmpq	$0, 48(%rcx)
	movl	%edx, %eax
	jne	.Lhrdbfw_691
	movzwl	36(%rcx), %r9d
	xorl	%eax, %eax
	movl	$2571, %r10d
	salq	$4, %r9
	jmp	.Lhrdbfw_693
	.p2align 4,,10
.Lhrdbfw_707:
	btq	%rdx, %r10
	jnc	.Lhrdbfw_704
	addq	$16, %rax
	cmpb	$0, 18(%r8,%rax,2)
	jne	.Lhrdbfw_704
.Lhrdbfw_693:
	cmpq	%r9, %rax
	je	.Lhrdbfw_706
	movzbl	75(%rcx,%rax), %edx
	subl	$67, %edx
	cmpb	$11, %dl
	jbe	.Lhrdbfw_707
.Lhrdbfw_704:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_706:
	movl	$1, %eax
	ret
	.p2align 4,,15
hrdbf_transfer_project:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$24, %rsp
	testq	%rcx, %rcx
	movl	$0, 512(%r8)
	movq	%rdx, 104(%rsp)
	je	.Lhrdbfw_709
	movq	8(%rcx), %r13
	testq	%r13, %r13
	je	.Lhrdbfw_709
	cmpq	$3072, %r13
	movq	(%rcx), %r14
	ja	.Lhrdbfw_710
	testq	%r14, %r14
	je	.Lhrdbfw_710
	xorl	%eax, %eax
	movq	%r8, 112(%rsp)
.Lhrdbfw_711:
	leaq	(%r14,%rax), %rsi
	movzbl	(%rsi), %r15d
	cmpb	$44, %r15b
	je	.Lhrdbfw_710
	movq	%rax, %rbp
	jmp	.Lhrdbfw_713
	.p2align 4,,10
.Lhrdbfw_748:
	cmpb	$44, 1(%r14,%rbp)
	je	.Lhrdbfw_712
	movq	%rdi, %rbp
.Lhrdbfw_713:
	leaq	1(%rbp), %rdi
	cmpq	%rdi, %r13
	ja	.Lhrdbfw_748
.Lhrdbfw_712:
	cmpq	%rdi, %rax
	je	.Lhrdbfw_710
	movq	%rdi, %r11
	subq	%rax, %r11
	cmpq	$11, %r11
	ja	.Lhrdbfw_710
	movq	112(%rsp), %rax
	movl	512(%rax), %eax
	cmpl	$255, %eax
	movl	%eax, 12(%rsp)
	ja	.Lhrdbfw_710
	movq	104(%rsp), %rax
	movzwl	36(%rax), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbfw_710
	leaq	64(%rax), %r8
	xorl	%ebx, %ebx
	.p2align 4,,10
.Lhrdbfw_725:
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_714:
	cmpb	$0, (%r8,%rax)
	je	.Lhrdbfw_715
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_714
.Lhrdbfw_715:
	cmpq	%r11, %rax
	je	.Lhrdbfw_749
.Lhrdbfw_717:
	addl	$1, %ebx
	addq	$16, %r8
	cmpl	%r12d, %ebx
	jne	.Lhrdbfw_725
.Lhrdbfw_710:
	xorl	%eax, %eax
.Lhrdbfw_708:
	addq	$24, %rsp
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
.Lhrdbfw_749:
	movl	%r15d, %eax
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_722
	.p2align 4,,10
.Lhrdbfw_750:
	movzbl	(%rsi,%rcx), %eax
.Lhrdbfw_722:
	movzbl	(%r8,%rcx), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	leal	-97(%rax), %r10d
	cmovb	%r9d, %edx
	cmpb	$26, %r10b
	leal	-32(%rax), %r9d
	cmovb	%r9d, %eax
	cmpb	%dl, %al
	jne	.Lhrdbfw_720
	addq	$1, %rcx
	cmpq	%rcx, %r11
	jne	.Lhrdbfw_750
.Lhrdbfw_721:
	movl	12(%rsp), %esi
	testl	%esi, %esi
	je	.Lhrdbfw_723
	movq	112(%rsp), %rax
	leal	1(%rbx), %ecx
	movzwl	(%rax), %eax
	cmpl	%eax, %ecx
	je	.Lhrdbfw_710
	movq	112(%rsp), %rax
	leal	-1(%rsi), %edx
	addq	$2, %rax
	leaq	(%rax,%rdx,2), %r8
	jmp	.Lhrdbfw_724
	.p2align 4,,10
.Lhrdbfw_726:
	movzwl	(%rax), %edx
	addq	$2, %rax
	cmpl	%ecx, %edx
	je	.Lhrdbfw_710
.Lhrdbfw_724:
	cmpq	%rax, %r8
	jne	.Lhrdbfw_726
.Lhrdbfw_723:
	movl	12(%rsp), %esi
	addl	$1, %ebx
	cmpq	%rdi, %r13
	movq	112(%rsp), %rcx
	leal	1(%rsi), %eax
	movl	%eax, 512(%rcx)
	movl	%esi, %eax
	movw	%bx, (%rcx,%rax,2)
	je	.Lhrdbfw_709
	leaq	2(%rbp), %rax
	cmpq	%rax, %r13
	je	.Lhrdbfw_710
	ja	.Lhrdbfw_711
.Lhrdbfw_709:
	movl	$1, %eax
	jmp	.Lhrdbfw_708
	.p2align 4,,10
.Lhrdbfw_720:
	cmpq	%rcx, %r11
	jne	.Lhrdbfw_717
	jmp	.Lhrdbfw_721
	.p2align 4,,15
hrdbf_transfer_options_ok:
	testq	%rcx, %rcx
	movl	$1, %eax
	je	.Lhrdbfw_751
	xorl	%eax, %eax
	cmpq	$1, 48(%rcx)
	jbe	.Lhrdbfw_761
.Lhrdbfw_751:
	ret
	.p2align 4,,10
.Lhrdbfw_761:
	movq	32(%rcx), %rdx
	cmpq	$3, %rdx
	ja	.Lhrdbfw_751
	movq	40(%rcx), %r8
	testq	%r8, %r8
	js	.Lhrdbfw_751
	cmpq	$2, %rdx
	je	.Lhrdbfw_762
	cmpq	$1, %rdx
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_762:
	testq	%r8, %r8
	je	.Lhrdbfw_751
	xorl	%eax, %eax
	cmpq	$0, 24(%rcx)
	sete	%al
	ret
	.section .rdata,"dr"
.Lhrdbfw_C3:

.byte 46,116,120,116,0
.Lhrdbfw_C4:

.byte 46,115,100,102,0
.Lhrdbfw_C5:

.byte 46,99,115,118,0
	.text
	.p2align 4,,15
hrdbf_text_path:
	leaq	-1(%rdx), %rax
	xorl	%r10d, %r10d
	movq	%rdx, %r11
	cmpq	$258, %rax
	jbe	.Lhrdbfw_764
	jmp	.Lhrdbfw_805
	.p2align 4,,10
.Lhrdbfw_810:
	cmpb	$46, %al
	leaq	1(%r10), %rax
	cmove	%r10, %r11
	cmpq	%rax, %rdx
	je	.Lhrdbfw_809
.Lhrdbfw_788:
	movq	%rax, %r10
.Lhrdbfw_764:
	movzbl	(%rcx,%r10), %eax
	testb	%al, %al
	je	.Lhrdbfw_805
	cmpb	$47, %al
	movb	%al, (%r9,%r10)
	je	.Lhrdbfw_787
	cmpb	$92, %al
	jne	.Lhrdbfw_810
.Lhrdbfw_787:
	leaq	1(%r10), %rax
	movq	%rdx, %r11
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_788
.Lhrdbfw_809:
	movzbl	-1(%rcx,%rax), %edx
	cmpb	$47, %dl
	je	.Lhrdbfw_805
	cmpb	$92, %dl
	je	.Lhrdbfw_805
	cmpq	%rax, %r11
	pushq	%rsi
	pushq	%rbx
	je	.Lhrdbfw_811
	movq	%rax, %rdx
	subq	%r11, %rdx
	cmpq	$4, %rdx
	jne	.Lhrdbfw_766
	movl	56(%rsp), %r10d
	movzbl	1(%rcx,%r11), %edx
	testl	%r10d, %r10d
	leal	-97(%rdx), %r8d
	jne	.Lhrdbfw_812
	cmpb	$25, %r8b
	ja	.Lhrdbfw_779
	cmpb	$99, %dl
	jne	.Lhrdbfw_808
.Lhrdbfw_780:
	movzbl	2(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$83, %r10b
	je	.Lhrdbfw_813
.Lhrdbfw_777:
	cmpb	$25, %r8b
	ja	.Lhrdbfw_783
.Lhrdbfw_808:
	subl	$32, %edx
.Lhrdbfw_783:
	cmpb	$84, %dl
	jne	.Lhrdbfw_766
	movzbl	2(%rcx,%r11), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	cmpb	$88, %dl
	jne	.Lhrdbfw_766
	movzbl	3(%rcx,%r11), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
	cmpb	$84, %dl
	jne	.Lhrdbfw_766
.Lhrdbfw_791:
	movq	%rax, %r10
.Lhrdbfw_771:
	movl	$1, %eax
	popq	%rbx
	movb	$0, (%r9,%r10)
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_811:
	leaq	.Lhrdbfw_C3(%rip), %rcx
	testl	%r8d, %r8d
	je	.Lhrdbfw_814
.Lhrdbfw_769:
	addq	$5, %r10
	cmpq	$259, %r10
	ja	.Lhrdbfw_766
	leaq	(%r9,%rax), %r8
	xorl	%edx, %edx
.Lhrdbfw_770:
	movzbl	(%rcx,%rdx), %eax
	movb	%al, (%r8,%rdx)
	addq	$1, %rdx
	cmpq	$4, %rdx
	jne	.Lhrdbfw_770
	jmp	.Lhrdbfw_771
	.p2align 4,,10
.Lhrdbfw_766:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_805:
	xorl	%eax, %eax
	ret
.Lhrdbfw_814:
	movl	56(%rsp), %r11d
	leaq	.Lhrdbfw_C4(%rip), %rcx
	leaq	.Lhrdbfw_C5(%rip), %rdx
	testl	%r11d, %r11d
	cmove	%rdx, %rcx
	jmp	.Lhrdbfw_769
.Lhrdbfw_812:
	cmpb	$25, %r8b
	ja	.Lhrdbfw_773
	cmpb	$115, %dl
	jne	.Lhrdbfw_808
.Lhrdbfw_774:
	movzbl	2(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$68, %r10b
	jne	.Lhrdbfw_777
	movzbl	3(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$70, %r10b
	jne	.Lhrdbfw_777
	jmp	.Lhrdbfw_791
	.p2align 4,,10
.Lhrdbfw_779:
	cmpb	$67, %dl
	je	.Lhrdbfw_780
	jmp	.Lhrdbfw_783
.Lhrdbfw_773:
	cmpb	$83, %dl
	jne	.Lhrdbfw_783
	jmp	.Lhrdbfw_774
.Lhrdbfw_813:
	movzbl	3(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$86, %r10b
	jne	.Lhrdbfw_777
	jmp	.Lhrdbfw_791
	.p2align 4,,15
hrdbf_sort_field:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	(%r9), %rbx
	cmpq	%r8, %rbx
	jnb	.Lhrdbfw_816
	movzbl	(%rdx,%rbx), %r10d
	cmpb	$32, %r10b
	je	.Lhrdbfw_834
	cmpb	$9, %r10b
	jne	.Lhrdbfw_820
.Lhrdbfw_834:
	addq	$1, %rbx
	jmp	.Lhrdbfw_819
	.p2align 4,,10
.Lhrdbfw_841:
	movzbl	(%rdx,%rbx), %r10d
	leaq	1(%rbx), %rax
	cmpb	$32, %r10b
	je	.Lhrdbfw_833
	cmpb	$9, %r10b
	jne	.Lhrdbfw_820
.Lhrdbfw_833:
	movq	%rax, %rbx
.Lhrdbfw_819:
	cmpq	%rbx, %r8
	movq	%rbx, (%r9)
	jne	.Lhrdbfw_841
.Lhrdbfw_816:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	ret
.Lhrdbfw_820:
	movq	%rbx, %rax
	jmp	.Lhrdbfw_822
	.p2align 4,,10
.Lhrdbfw_842:
	movzbl	(%rdx,%rax), %r10d
.Lhrdbfw_822:
	movl	%r10d, %r11d
	andl	$-33, %r11d
	subl	$65, %r11d
	cmpb	$25, %r11b
	jbe	.Lhrdbfw_823
	leal	-48(%r10), %r11d
	cmpb	$9, %r11b
	jbe	.Lhrdbfw_823
	cmpb	$95, %r10b
	jne	.Lhrdbfw_821
.Lhrdbfw_823:
	addq	$1, %rax
	cmpq	%r8, %rax
	movq	%rax, (%r9)
	jb	.Lhrdbfw_842
.Lhrdbfw_821:
	cmpq	%rbx, %rax
	je	.Lhrdbfw_816
	subq	%rbx, %rax
	cmpq	$10, %rax
	movq	%rax, %r9
	ja	.Lhrdbfw_816
	movzwl	36(%rcx), %edi
	testq	%rdi, %rdi
	je	.Lhrdbfw_816
	xorl	%esi, %esi
	addq	%rdx, %rbx
	.p2align 4,,10
.Lhrdbfw_832:
	xorl	%r8d, %r8d
	.p2align 4,,10
.Lhrdbfw_829:
	movzbl	64(%rcx,%r8), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %edx
	cmpb	$26, %r10b
	cmovb	%edx, %eax
	movzbl	(%rbx,%r8), %edx
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %edx
	cmpb	%al, %dl
	jne	.Lhrdbfw_828
	addq	$1, %r8
	cmpq	%r8, %r9
	jne	.Lhrdbfw_829
.Lhrdbfw_830:
	cmpb	$0, 64(%rcx,%r9)
	je	.Lhrdbfw_843
.Lhrdbfw_831:
	addq	$1, %rsi
	addq	$16, %rcx
	cmpq	%rdi, %rsi
	jne	.Lhrdbfw_832
	jmp	.Lhrdbfw_816
	.p2align 4,,10
.Lhrdbfw_828:
	cmpq	%r8, %r9
	jne	.Lhrdbfw_831
	jmp	.Lhrdbfw_830
	.p2align 4,,10
.Lhrdbfw_843:
	leal	1(%rsi), %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,15
hrntx_file_close:
	pushq	%rsi
	xorl	%eax, %eax
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$40, %rsp
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movw	%ax, 32(%rcx)
	movq	$0, 200(%rcx)
	movl	$0, 128(%rcx)
	movl	$0, 36(%rcx)
	movq	$0, 40(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	movl	$0, 1920(%rcx)
	movq	$0, 1872(%rcx)
	movq	1912(%rcx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_847
	movq	$0, 1912(%rbx)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_859
.Lhrdbfw_847:
	xorl	%esi, %esi
.Lhrdbfw_846:
	movq	1880(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_848
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	jne	.Lhrdbfw_860
	movl	$7, %esi
.Lhrdbfw_848:
	movq	1888(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_844
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_851
	movq	$0, 1888(%rbx)
	movq	$0, 1904(%rbx)
.Lhrdbfw_844:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_860:
	movq	$0, 1880(%rbx)
	movq	$0, 1896(%rbx)
	jmp	.Lhrdbfw_848
	.p2align 4,,10
.Lhrdbfw_859:
	movl	$7, %esi
	jmp	.Lhrdbfw_846
	.p2align 4,,10
.Lhrdbfw_851:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
hrdbfw_unlock_native:
	pushq	%rbp
	xorl	%r9d, %r9d
	xorl	%edx, %edx
	movl	$1, %r8d
	movabs	$9223372036854775792, %rax
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	%rax, 64(%rsp)
	leaq	48(%rsp), %rax
	movq	$0, 48(%rsp)
	movq	$0, 56(%rsp)
	movq	$0, 72(%rsp)
	movq	%rax, 32(%rsp)
	call UnlockFileEx
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,15
hrdbf_refresh_bytes:
	pushq	%r13
	movq	%r8, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$72, %rsp
	leaq	56(%rsp), %rdx
	call GetFileSizeEx
	testl	%eax, %eax
	je	.Lhrdbfw_883
	movq	56(%rsp), %rax
	cmpq	$1073741824, %rax
	jg	.Lhrdbfw_883
	cmpq	%rbx, %rax
	jl	.Lhrdbfw_883
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	call SetFilePointerEx
	testl	%eax, %eax
	je	.Lhrdbfw_883
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	56(%rsp), %rdx
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %rsi
	je	.Lhrdbfw_883
	movq	56(%rsp), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_871
	leaq	52(%rsp), %r12
	xorl	%ebx, %ebx
	leaq ReadFile(%rip), %rbp
	jmp	.Lhrdbfw_870
	.p2align 4,,10
.Lhrdbfw_884:
	movl	52(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_868
	movq	56(%rsp), %r8
	addq	%rax, %rbx
	cmpq	%rbx, %r8
	movq	%r8, %rax
	jbe	.Lhrdbfw_867
.Lhrdbfw_870:
	subl	%ebx, %r8d
	movq	%r12, %r9
	movq	%rdi, %rcx
	movl	$0, 52(%rsp)
	movq	$0, 32(%rsp)
	leaq	(%rsi,%rbx), %rdx
	call	*%rbp
	testl	%eax, %eax
	jne	.Lhrdbfw_884
.Lhrdbfw_868:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call VirtualFree
.Lhrdbfw_883:
	addq	$72, %rsp
	xorl	%esi, %esi
	popq	%rbx
	movq	%rsi, %rax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.Lhrdbfw_871:
	xorl	%eax, %eax
.Lhrdbfw_867:
	movq	%rax, 0(%r13)
	addq	$72, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,15
hrdbf_file_stamp:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	movl	%edx, %esi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	leaq	32(%rsp), %rcx
	call GetSystemTime
	movzwl	32(%rsp), %eax
	movl	%esi, 4(%rbx)
	subl	$108, %eax
	movb	%al, 1(%rbx)
	movzwl	34(%rsp), %eax
	movb	%al, 2(%rbx)
	movzwl	38(%rsp), %eax
	movb	%al, 3(%rbx)
	leaq	-16(%rbp), %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,15
hrdbf_app_write:
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	subq	$72, %rsp
	cmpb	$0, (%rcx)
	je	.Lhrdbfw_890
	xorl	%r8d, %r8d
	.p2align 4,,10
.Lhrdbfw_889:
	addq	$1, %r8
	cmpb	$0, (%rsi,%r8)
	jne	.Lhrdbfw_889
	movl	%r8d, %ebx
.Lhrdbfw_888:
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
	.p2align 4,,10
.Lhrdbfw_890:
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_888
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
	.p2align 4,,15
hrdbfw_path:
	movzbl	(%rcx), %eax
	testb	%al, %al
	je	.Lhrdbfw_948
	cmpb	$92, %al
	je	.Lhrdbfw_950
	cmpb	$47, %al
	jne	.Lhrdbfw_944
	cmpb	$47, 1(%rcx)
	movl	$47, %eax
	je	.Lhrdbfw_948
.Lhrdbfw_898:
	pushq	%r15
	movl	$92, %r9d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$40, %rsp
	jmp	.Lhrdbfw_899
	.p2align 4,,10
.Lhrdbfw_900:
	cmpb	$47, %al
	cmove	%r9d, %eax
	movw	%ax, (%rdx,%rbx,2)
	addq	$1, %rbx
	movzbl	(%rcx,%rbx), %eax
	testb	%al, %al
	je	.Lhrdbfw_902
	cmpq	$259, %rbx
	je	.Lhrdbfw_897
.Lhrdbfw_901:
	cmpb	$31, %al
	jle	.Lhrdbfw_897
	movl	%eax, %r8d
	andl	$-9, %r8d
	cmpb	$34, %r8b
	je	.Lhrdbfw_897
	cmpb	$63, %al
	je	.Lhrdbfw_897
.Lhrdbfw_899:
	movl	%eax, %r8d
	andl	$-3, %r8d
	cmpb	$60, %r8b
	je	.Lhrdbfw_897
	cmpb	$124, %al
	je	.Lhrdbfw_897
	cmpb	$58, %al
	jne	.Lhrdbfw_900
	cmpq	$1, %rbx
	jne	.Lhrdbfw_897
	movzbl	(%rcx), %eax
	andl	$-33, %eax
	subl	$65, %eax
	cmpb	$25, %al
	ja	.Lhrdbfw_897
	movl	$58, %r8d
	movl	$2, %ebx
	movw	%r8w, 2(%rdx)
	movzbl	2(%rcx), %eax
	testb	%al, %al
	jne	.Lhrdbfw_901
.Lhrdbfw_902:
	xorl	%eax, %eax
	movq	%rdx, %rsi
	xorl	%r15d, %r15d
	movw	%ax, (%rdx,%rbx,2)
	leaq	.Lhrdbfw_C6(%rip), %rdi
	xorl	%eax, %eax
	leaq	.Lhrdbfw_C7(%rip), %rbp
	leaq	.Lhrdbfw_C8(%rip), %r12
	jmp	.Lhrdbfw_918
	.p2align 4,,10
.Lhrdbfw_952:
	addq	$1, %r15
.Lhrdbfw_906:
	cmpq	%r15, %rbx
	jb	.Lhrdbfw_951
.Lhrdbfw_918:
	cmpq	%r15, %rbx
	je	.Lhrdbfw_905
	cmpw	$92, (%rsi,%r15,2)
	jne	.Lhrdbfw_952
.Lhrdbfw_905:
	movq	%r15, %r13
	subq	%rax, %r13
	je	.Lhrdbfw_907
	movzwl	-2(%rsi,%r15,2), %edx
	cmpw	$32, %dx
	je	.Lhrdbfw_908
	cmpw	$46, %dx
	je	.Lhrdbfw_908
	leaq	(%rsi,%rax,2), %r14
	movzwl	(%r14), %edx
.Lhrdbfw_909:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_911
	.p2align 4,,10
.Lhrdbfw_912:
	movzwl	(%r14,%rax,2), %edx
.Lhrdbfw_911:
	cmpw	$46, %dx
	je	.Lhrdbfw_953
	addq	$1, %rax
	leaq	(%rax,%rax), %rdx
	cmpq	%rax, %r13
	jne	.Lhrdbfw_912
.Lhrdbfw_913:
	cmpw	$32, -2(%r14,%rdx)
	je	.Lhrdbfw_915
	jmp	.Lhrdbfw_914
	.p2align 4,,10
.Lhrdbfw_954:
	cmpw	$32, -2(%r14,%r13,2)
	jne	.Lhrdbfw_914
.Lhrdbfw_915:
	subq	$1, %r13
	jne	.Lhrdbfw_954
.Lhrdbfw_914:
	movq	%rdi, %r8
	movq	%r13, %rdx
	movq	%r14, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	movq	%rbp, %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	movq	%r12, %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	leaq	.Lhrdbfw_C9(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	leaq	.Lhrdbfw_C10(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	leaq	.Lhrdbfw_C11(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	leaq	.Lhrdbfw_C12(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	cmpq	$4, %r13
	jne	.Lhrdbfw_907
	movzwl	6(%r14), %eax
	subl	$48, %eax
	cmpw	$9, %ax
	ja	.Lhrdbfw_907
	leaq	.Lhrdbfw_C13(%rip), %r8
	movl	$3, %edx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_897
	leaq	.Lhrdbfw_C14(%rip), %r8
	movl	$3, %edx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	je	.Lhrdbfw_907
	.p2align 4,,10
.Lhrdbfw_897:
	xorl	%eax, %eax
.Lhrdbfw_893:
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
.Lhrdbfw_950:
	cmpb	$92, 1(%rcx)
	jne	.Lhrdbfw_898
.Lhrdbfw_948:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_944:
	testb	%al, %al
	js	.Lhrdbfw_948
	cmpb	$63, %al
	ja	.Lhrdbfw_898
	movabs	$-9223367617333428225, %r8
	btq	%rax, %r8
	jnc	.Lhrdbfw_898
	jmp	.Lhrdbfw_948
	.p2align 4,,10
.Lhrdbfw_907:
	addq	$1, %r15
	movq	%r15, %rax
	jmp	.Lhrdbfw_906
	.p2align 4,,10
.Lhrdbfw_908:
	cmpq	$1, %r13
	je	.Lhrdbfw_955
	cmpq	$2, %r13
	jne	.Lhrdbfw_897
	addq	%rax, %rax
	leaq	(%rsi,%rax), %r14
	cmpw	$46, (%r14)
	jne	.Lhrdbfw_897
	movzwl	2(%rsi,%rax), %edx
	cmpw	$46, %dx
	je	.Lhrdbfw_909
	jmp	.Lhrdbfw_897
	.p2align 4,,10
.Lhrdbfw_953:
	testq	%rax, %rax
	je	.Lhrdbfw_923
	leaq	(%rax,%rax), %rdx
	movq	%rax, %r13
	jmp	.Lhrdbfw_913
	.p2align 4,,10
.Lhrdbfw_955:
	leaq	(%rsi,%rax,2), %r14
	movzwl	(%r14), %edx
	cmpw	$46, %dx
	jne	.Lhrdbfw_897
	jmp	.Lhrdbfw_909
.Lhrdbfw_951:
	cmpw	$92, (%rsi)
	je	.Lhrdbfw_897
	cmpq	$1, %rbx
	movl	$1, %eax
	je	.Lhrdbfw_893
	cmpw	$58, 2(%rsi)
	jne	.Lhrdbfw_893
	cmpq	$2, %rbx
	je	.Lhrdbfw_897
	cmpw	$92, 4(%rsi)
	jne	.Lhrdbfw_897
	jmp	.Lhrdbfw_893
	.p2align 4,,10
.Lhrdbfw_923:
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_914
	.p2align 4,,15
hrdbfw_local_fpt_plan.part.7:
	movzwl	6(%rcx), %r10d
	movl	(%rcx), %ecx
	rolw	$8, %r10w
	movzwl	%r10w, %r10d
	bswap	%ecx
	movl	%ecx, (%r9)
	testq	%r10, %r10
	je	.Lhrdbfw_964
	testl	%ecx, %ecx
	je	.Lhrdbfw_964
	movl	$1073741824, %r9d
	pushq	%rsi
	movl	%ecx, %r11d
	movq	%rdx, %rsi
	movq	%r9, %rax
	xorl	%edx, %edx
	pushq	%rbx
	divq	%r10
	cmpq	%rax, %r11
	ja	.Lhrdbfw_960
	movq	%r11, %rbx
	movq	64(%rsp), %rax
	imulq	%r10, %rbx
	cmpq	%rsi, %rbx
	movq	%rbx, (%rax)
	jb	.Lhrdbfw_960
	cmpq	$1073741816, %r8
	movl	$4, %r11d
	ja	.Lhrdbfw_956
	leaq	7(%r10,%r8), %rax
	xorl	%edx, %edx
	divq	%r10
	movq	%rax, %r8
	movq	%r9, %rax
	xorl	%edx, %edx
	subq	%rbx, %rax
	divq	%r10
	cmpq	%rax, %r8
	ja	.Lhrdbfw_956
	imulq	%r8, %r10
	movq	72(%rsp), %rax
	addl	%r8d, %ecx
	xorl	%r11d, %r11d
	addq	%rbx, %r10
	movq	%r10, (%rax)
	movq	56(%rsp), %rax
	movl	%ecx, (%rax)
	movl	%r11d, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_964:
	movl	$1, %r11d
	movl	%r11d, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_960:
	movl	$1, %r11d
.Lhrdbfw_956:
	movl	%r11d, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
hrdbfw_local_fpt_fill.part.8:
	movb	$1, 3(%rcx,%rdx)
	movb	$0, 2(%rcx,%rdx)
	movb	$0, 1(%rcx,%rdx)
	addq	%rcx, %rdx
	movl	%r8d, %ecx
	movb	$0, (%rdx)
	leaq	-4(%rdx), %r10
	movq	%rdx, %rax
.Lhrdbfw_967:
	movb	%cl, 7(%rax)
	subq	$1, %rax
	shrl	$8, %ecx
	cmpq	%rax, %r10
	jne	.Lhrdbfw_967
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.Lhrdbfw_966
	.p2align 4,,10
.Lhrdbfw_968:
	movzbl	(%r9,%rax), %ecx
	movb	%cl, 8(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.Lhrdbfw_968
.Lhrdbfw_966:
	ret
	.p2align 4,,15
hrntx_ts_key:
	movl	%ecx, %eax
	orl	%edx, %eax
	je	.Lhrdbfw_984
	movabs	$4137408090565272301, %r11
	movl	%ecx, %ecx
	pushq	%r13
	subq	$1721120, %rcx
	pushq	%r12
	movq	%rcx, %rax
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movabs	$3234497591006606311, %rsi
	pushq	%rbx
	movl	%edx, %ebx
	mulq	%r11
	movq	%rdx, %r10
	movq	%rdx, %r11
	shrq	$15, %r10
	shrq	$15, %r11
	imulq	$146097, %r10, %r10
	imulq	$400, %r11, %r11
	subq	%r10, %rcx
	movq	%rcx, %r10
	movabs	$-1896998432287073591, %rcx
	movq	%r10, %rax
	mulq	%rcx
	movq	%rdx, %rcx
	movq	%rdx, %r9
	movq	%r10, %rdx
	shrq	$2, %rdx
	shrq	$15, %r9
	movq	%rdx, %rax
	addq	%r10, %r9
	shrq	$17, %rcx
	mulq	%rsi
	shrq	$6, %rdx
	subq	%rdx, %r9
	movabs	$7429236654343298871, %rdx
	subq	%rcx, %r9
	movq	%r9, %rax
	movq	%r9, %rcx
	shrq	$2, %r9
	mulq	%rdx
	movq	%r9, %rax
	subq	%rdx, %rcx
	shrq $1, %rcx
	addq	%rdx, %rcx
	movabs	$2070078458244228039, %rdx
	mulq	%rdx
	movq	%r9, %rax
	shrq	$8, %rcx
	addq	%rcx, %r11
	imulq	$365, %rcx, %rcx
	shrq	$10, %rdx
	addq	%rdx, %r10
	mulq	%rsi
	movq	%rdx, %r9
	shrq	$6, %r9
	subq	%r9, %r10
	movq	%r10, %r9
	subq	%rcx, %r9
	movabs	$3858142551364089227, %rcx
	leaq	2(%r9,%r9,4), %r10
	movq	%r10, %rax
	mulq	%rcx
	movq	%rdx, %rcx
	movabs	$-3689348814741910323, %rdx
	shrq	$5, %rcx
	addq	$1, %r9
	imulq	$153, %rcx, %rax
	addq	$2, %rax
	mulq	%rdx
	shrq	$2, %rdx
	subq	%rdx, %r9
	cmpq	$1529, %r10
	jbe	.Lhrdbfw_985
	subq	$9, %rcx
	cmpq	$3, %rcx
	adcq	$0, %r11
.Lhrdbfw_979:
	movl	%ebx, %eax
	movl	$274877907, %edx
	movl	$-2004318071, %r10d
	movabs	$2361183241434822607, %r12
	mull	%edx
	movl	%ebx, %eax
	movl	%edx, %edi
	movl	%edx, %esi
	shrl	$6, %edi
	shrl	$6, %esi
	imull	$1000, %edi, %edi
	subl	%edi, %eax
	movl	%eax, %edi
	movl	%esi, %eax
	mull	%r10d
	movl	%ebx, %eax
	shrl	$5, %edx
	imull	$60, %edx, %ebp
	subl	%ebp, %esi
	movl	%esi, %ebp
	movl	$1172812403, %esi
	mull	%esi
	movl	%edx, %esi
	shrl	$14, %esi
	movl	%esi, %eax
	mull	%r10d
	movl	%edx, %r10d
	movq	%r11, %rdx
	shrq	$3, %rdx
	shrl	$5, %r10d
	movq	%rdx, %rax
	imull	$60, %r10d, %r10d
	mulq	%r12
	subl	%r10d, %esi
	movl	%esi, %r10d
	movl	$-858993459, %esi
	shrq	$4, %rdx
	movl	%edx, %eax
	movq	%rdx, %r12
	mull	%esi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	movl	%r12d, %edx
	movabs	$2951479051793528259, %r12
	addl	%eax, %eax
	subl	%eax, %edx
	movl	%edx, %eax
	movq	%r11, %rdx
	addl	$48, %eax
	shrq	$2, %rdx
	movb	%al, (%r8)
	movq	%rdx, %rax
	mulq	%r12
	shrq	$2, %rdx
	movl	%edx, %eax
	movq	%rdx, %r12
	mull	%esi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	movl	%r12d, %edx
	movabs	$-3689348814741910323, %r12
	addl	%eax, %eax
	subl	%eax, %edx
	movl	%edx, %eax
	addl	$48, %eax
	movb	%al, 1(%r8)
	movq	%r11, %rax
	mulq	%r12
	shrq	$3, %rdx
	movl	%edx, %eax
	movq	%rdx, %r13
	mull	%esi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	movl	%r13d, %edx
	addl	%eax, %eax
	subl	%eax, %edx
	movl	%edx, %eax
	addl	$48, %eax
	movb	%al, 2(%r8)
	movl	%r11d, %eax
	mull	%esi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r11d
	movq	%rcx, %rax
	mulq	%r12
	addl	$48, %r11d
	movb	%r11b, 3(%r8)
	shrq	$3, %rdx
	leal	48(%rdx), %eax
	movb	%al, 4(%r8)
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	movq	%r9, %rax
	mulq	%r12
	addl	$48, %ecx
	movb	%cl, 5(%r8)
	movl	$-1792967503, %ecx
	shrq	$3, %rdx
	leal	48(%rdx), %eax
	movb	%al, 6(%r8)
	leaq	(%rdx,%rdx,4), %rax
	movl	$-291767627, %edx
	addq	%rax, %rax
	subq	%rax, %r9
	movl	%ebx, %eax
	mull	%edx
	movl	%ebx, %eax
	addl	$48, %r9d
	movb	%r9b, 7(%r8)
	shrl	$25, %edx
	addl	$48, %edx
	movb	%dl, 8(%r8)
	mull	%ecx
	movl	%edx, %ecx
	shrl	$21, %ecx
	movl	%ecx, %eax
	mull	%esi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %ecx
	movl	%r10d, %eax
	mull	%esi
	addl	$48, %ecx
	movb	%cl, 9(%r8)
	shrl	$3, %edx
	leal	48(%rdx), %eax
	movb	%al, 10(%r8)
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r10d
	movl	%ebp, %eax
	mull	%esi
	addl	$48, %r10d
	movb	%r10b, 11(%r8)
	shrl	$3, %edx
	leal	48(%rdx), %eax
	movb	%al, 12(%r8)
	leal	(%rdx,%rdx,4), %eax
	movl	$1374389535, %edx
	addl	%eax, %eax
	subl	%eax, %ebp
	movl	%edi, %eax
	mull	%edx
	movl	%edi, %eax
	addl	$48, %ebp
	movb	%bpl, 13(%r8)
	shrl	$5, %edx
	addl	$48, %edx
	movb	%dl, 14(%r8)
	mull	%esi
	movl	%edx, %ecx
	shrl	$3, %ecx
	movl	%ecx, %eax
	movl	%ecx, %ebx
	mull	%esi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %ebx
	movl	%ebx, %eax
	popq	%rbx
	addl	$48, %eax
	popq	%rsi
	movb	%al, 15(%r8)
	leal	(%rcx,%rcx,4), %eax
	addl	%eax, %eax
	subl	%eax, %edi
	addl	$48, %edi
	movb	%dil, 16(%r8)
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.Lhrdbfw_985:
	addq	$3, %rcx
	jmp	.Lhrdbfw_979
	.p2align 4,,10
.Lhrdbfw_984:
	leaq	17(%r8), %rax
	.p2align 4,,10
.Lhrdbfw_976:
	movb	$48, (%r8)
	addq	$1, %r8
	cmpq	%r8, %rax
	jne	.Lhrdbfw_976
	ret
	.p2align 4,,15
hrcdx_tree_capacity.part.16:
	testq	%rcx, %rcx
	movl	%edx, %r9d
	movl	$512, %eax
	je	.Lhrdbfw_986
	leal	6(%rdx), %r8d
	movl	$488, %eax
	xorl	%edx, %edx
	divl	%r8d
	xorl	%edx, %edx
	movl	%eax, %r8d
	leaq	-1(%r8,%rcx), %rax
	divq	%r8
	cmpq	$1, %rax
	movq	%rax, %rcx
	jbe	.Lhrdbfw_992
	addl	$8, %r9d
	movl	$500, %eax
	xorl	%edx, %edx
	divl	%r9d
	movq	%rcx, %r8
	movl	%eax, %r9d
	leaq	-1(%r9), %r10
	.p2align 4,,10
.Lhrdbfw_989:
	addq	%r10, %rcx
	xorl	%edx, %edx
	movq	%rcx, %rax
	divq	%r9
	addq	%rax, %r8
	cmpq	$1, %rax
	movq	%rax, %rcx
	ja	.Lhrdbfw_989
	xorl	%eax, %eax
	cmpq	$131072, %r8
	jbe	.Lhrdbfw_988
.Lhrdbfw_986:
	ret
.Lhrdbfw_992:
	movq	%rax, %r8
.Lhrdbfw_988:
	movq	%r8, %rax
	salq	$9, %rax
	ret
	.p2align 4,,15
hrcdx_options.isra.17:
	movl	36(%rdx), %r11d
	movl	40(%rdx), %r9d
	testl	%r11d, %r11d
	setne	%al
	addl	$96, %eax
	testl	%r9d, %r9d
	je	.Lhrdbfw_998
	orl	$4, %eax
.Lhrdbfw_998:
	movl	44(%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_999
	orl	$8, %eax
.Lhrdbfw_999:
	movb	%al, 14(%rcx)
	movl	44(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1004
	movl	56(%rdx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1004
	leaq	(%rcx,%r8), %r9
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_1001:
	movq	48(%rdx), %r8
	movzbl	(%r8,%rax), %r8d
	movb	%r8b, 513(%r9,%rax)
	movl	56(%rdx), %r8d
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.Lhrdbfw_1001
	addl	$1, %eax
	movl	%eax, %edx
	movzbl	%ah, %eax
	movb	%dl, 506(%rcx)
	movb	%al, 507(%rcx)
	ret
	.p2align 4,,10
.Lhrdbfw_1004:
	xorl	%eax, %eax
	movl	$1, %edx
	movb	%dl, 506(%rcx)
	movb	%al, 507(%rcx)
	ret
	.p2align 4,,15
hrntx_file_has_custom.part.20:
	movl	1872(%rcx), %edx
	cmpl	$1, %edx
	je	.Lhrdbfw_1007
	testl	%edx, %edx
	je	.Lhrdbfw_1011
	movl	248(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_1013
	leaq	456(%rcx), %rax
	subl	$2, %edx
	imulq	$208, %rdx, %rdx
	leaq	664(%rcx,%rdx), %rdx
	.p2align 4,,10
.Lhrdbfw_1010:
	movl	(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_1013
	addq	$208, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_1010
.Lhrdbfw_1011:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1013:
	movl	$1, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1007:
	movl	40(%rcx), %r8d
	xorl	%eax, %eax
	testl	%r8d, %r8d
	setne	%al
	ret
	.section .rdata,"dr"
.Lhrdbfw_C15:

.byte 68,66,70,78,84,88,0
.Lhrdbfw_C16:

.byte 68,66,70,67,68,88,0
	.text
	.p2align 4,,15
hrdbf_driver_mode.part.21:
	pushq	%r12
	movl	$1, %eax
	movl	$1, %r9d
	xorl	%r8d, %r8d
	pushq	%rbp
	leaq	.Lhrdbfw_C15(%rip), %r12
	xorl	%r10d, %r10d
	pushq	%rdi
	leaq	.Lhrdbfw_C16(%rip), %rbp
	movl	$68, %edi
	pushq	%rsi
	movl	$68, %esi
	pushq	%rbx
	jmp	.Lhrdbfw_1021
	.p2align 4,,10
.Lhrdbfw_1025:
	movzbl	(%r12,%r8), %esi
	movzbl	0(%rbp,%r8), %edi
.Lhrdbfw_1021:
	movzbl	(%rcx,%r8), %edx
	leal	-97(%rdx), %ebx
	leal	-32(%rdx), %r11d
	cmpb	$26, %bl
	cmovb	%r11d, %edx
	cmpb	%dl, %sil
	cmovne	%r10d, %r9d
	cmpb	%dil, %dl
	cmovne	%r10d, %eax
	addq	$1, %r8
	cmpq	$6, %r8
	jne	.Lhrdbfw_1025
	testl	%r9d, %r9d
	jne	.Lhrdbfw_1023
	testl	%eax, %eax
	je	.Lhrdbfw_1026
.Lhrdbfw_1016:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_1023:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_1026:
	movl	$-1, %eax
	jmp	.Lhrdbfw_1016
	.p2align 4,,15
hrdbf_app_scope_match.part.22:
	addq	$28, %rdx
	pushq	%rdi
	salq	$3, %r8
	movl	$-1, %edi
	pushq	%rsi
	xorl	%esi, %esi
	pushq	%rbx
	movl	-12(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_1056
.Lhrdbfw_1028:
	addq	$544, %rdx
	cmpl	$1, %esi
	jne	.Lhrdbfw_1042
	movl	$1, %eax
.Lhrdbfw_1027:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_1042:
	movl	-12(%rdx), %r9d
	movl	$1, %esi
	testl	%r9d, %r9d
	je	.Lhrdbfw_1028
.Lhrdbfw_1056:
	movl	-8(%rdx), %ebx
	movq	16(%rcx), %rax
	movq	(%rcx), %r11
	testq	%rbx, %rbx
	movl	4(%rax,%r8), %eax
	je	.Lhrdbfw_1029
	addq	%rax, %r11
	movzbl	(%rdx), %r9d
	movzbl	(%r11), %r10d
	cmpb	%r9b, %r10b
	jne	.Lhrdbfw_1030
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1031
	.p2align 4,,10
.Lhrdbfw_1034:
	movzbl	(%r11,%rax), %r10d
	movzbl	(%rdx,%rax), %r9d
	cmpb	%r9b, %r10b
	jne	.Lhrdbfw_1030
.Lhrdbfw_1031:
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_1034
.Lhrdbfw_1029:
	movl	204(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1028
	xorl	%eax, %eax
.Lhrdbfw_1040:
	testl	%eax, %eax
	setg	%al
.Lhrdbfw_1039:
	testl	%esi, %esi
	je	.Lhrdbfw_1028
	testb	%al, %al
	je	.Lhrdbfw_1028
.Lhrdbfw_1045:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1027
	.p2align 4,,10
.Lhrdbfw_1030:
	cmpb	%r9b, %r10b
	movl	204(%rcx), %eax
	jnb	.Lhrdbfw_1057
	testl	%eax, %eax
	je	.Lhrdbfw_1035
	movl	$1, %eax
	jmp	.Lhrdbfw_1040
	.p2align 4,,10
.Lhrdbfw_1057:
	testl	%eax, %eax
	je	.Lhrdbfw_1043
	cmpl	$1, %esi
	jne	.Lhrdbfw_1045
	movl	%edi, %eax
	jmp	.Lhrdbfw_1040
	.p2align 4,,10
.Lhrdbfw_1043:
	movl	$1, %eax
	jmp	.Lhrdbfw_1039
	.p2align 4,,10
.Lhrdbfw_1035:
	cmpl	$1, %esi
	je	.Lhrdbfw_1028
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1027
	.p2align 4,,15
hrdbf_app_view_active:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	movl	$1, %eax
	imulq	$126432, %rdx, %rdx
	leaq	(%r8,%rdx), %rcx
	cmpq	$0, 122320(%rcx)
	jne	.Lhrdbfw_1065
	movl	121996(%rcx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_1067
.Lhrdbfw_1065:
	ret
	.p2align 4,,10
.Lhrdbfw_1067:
	movl	hrdbf_app_set_del(%rip), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_1060
	movl	119284(%rcx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1060
	movl	119264(%rcx), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%r8,%rdx)
	jne	.Lhrdbfw_1065
.Lhrdbfw_1060:
	subq	$40, %rsp
	call	hrdbf_app_scope_active
	testl	%eax, %eax
	setne	%al
	addq	$40, %rsp
	movzbl	%al, %eax
	ret
	.p2align 4,,15
hrdbf_app_meta_eq.part.24:
	testq	%rdx, %rdx
	je	.Lhrdbfw_1101
	xorl	%r9d, %r9d
.Lhrdbfw_1085:
	movzbl	(%rcx,%r9), %r10d
	movzbl	(%r8,%r9), %eax
	cmpb	$92, %r10b
	je	.Lhrdbfw_1086
	leal	-97(%r10), %r11d
	cmpb	$25, %r11b
	ja	.Lhrdbfw_1089
	subl	$32, %r10d
	cmpb	$92, %al
	je	.Lhrdbfw_1094
.Lhrdbfw_1099:
	pushq	%rbx
	.p2align 4,,10
.Lhrdbfw_1072:
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpb	$26, %bl
	cmovb	%r11d, %eax
.Lhrdbfw_1073:
	cmpb	%r10b, %al
	jne	.Lhrdbfw_1079
.Lhrdbfw_1075:
	addq	$1, %r9
	cmpq	%rdx, %r9
	je	.Lhrdbfw_1102
	movzbl	(%rcx,%r9), %r10d
	movzbl	(%r8,%r9), %eax
	cmpb	$92, %r10b
	je	.Lhrdbfw_1070
	leal	-97(%r10), %r11d
	cmpb	$25, %r11b
	ja	.Lhrdbfw_1071
	subl	$32, %r10d
	cmpb	$92, %al
	jne	.Lhrdbfw_1072
.Lhrdbfw_1079:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_1070:
	cmpb	$92, %al
	je	.Lhrdbfw_1075
	movl	$47, %r10d
	jmp	.Lhrdbfw_1072
	.p2align 4,,10
.Lhrdbfw_1071:
	cmpb	$92, %al
	jne	.Lhrdbfw_1072
	movl	$47, %eax
	jmp	.Lhrdbfw_1073
	.p2align 4,,10
.Lhrdbfw_1086:
	cmpb	$92, %al
	jne	.Lhrdbfw_1103
.Lhrdbfw_1095:
	addq	$1, %r9
	cmpq	%rdx, %r9
	jne	.Lhrdbfw_1085
.Lhrdbfw_1101:
	movl	$1, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1103:
	movl	$47, %r10d
	jmp	.Lhrdbfw_1099
	.p2align 4,,10
.Lhrdbfw_1102:
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_1089:
	cmpb	$92, %al
	jne	.Lhrdbfw_1099
	movl	$47, %eax
	cmpb	%r10b, %al
	je	.Lhrdbfw_1095
.Lhrdbfw_1094:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
hrntx_file_missing:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	andq	$-16, %rsp
	subq	$592, %rsp
	leaq	64(%rsp), %rbx
	movq	%rbx, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	jne	.Lhrdbfw_1111
.Lhrdbfw_1104:
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_1111:
	xorl	%r9d, %r9d
	movl	$-2147483648, %edx
	movq	%rbx, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1, %r8d
	movl	$3, 32(%rsp)
	call CreateFileW
	cmpq	$-1, %rax
	je	.Lhrdbfw_1112
	movq	%rax, %rcx
	call CloseHandle
	xorl	%eax, %eax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_1112:
	call GetLastError
	subl	$2, %eax
	cmpl	$1, %eax
	setbe	%al
	movzbl	%al, %eax
	jmp	.Lhrdbfw_1104
	.section .rdata,"dr"
.Lhrdbfw_C17:

.byte 99,100,120,0
.Lhrdbfw_C18:

.byte 110,116,120,0
	.text
	.p2align 4,,15
hrdbf_app_has_unopened_sibling:
	pushq	%rbp
	leaq	hrdbf_wa_tab(%rip), %rcx
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$304, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rax
	movq	119776(%rcx,%rax), %rbx
	leaq	4(%rbx), %r9
	cmpq	$259, %r9
	ja	.Lhrdbfw_1114
	testq	%rbx, %rbx
	je	.Lhrdbfw_1139
	imulq	$260, %rdx, %rdx
	leaq	hrdbf_app_data_stem(%rip), %rax
	leaq	32(%rsp), %rsi
	leaq	(%rsi,%rbx), %r8
	addq	%rax, %rdx
	movq	%rsi, %rax
	.p2align 4,,10
.Lhrdbfw_1117:
	movzbl	(%rdx), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rax)
	cmpq	%r8, %rax
	jne	.Lhrdbfw_1117
.Lhrdbfw_1118:
	movb	$46, 32(%rsp,%rbx)
	xorl	%edi, %edi
	addq	%rsi, %rbx
	movb	$0, 32(%rsp,%r9)
	leaq	.Lhrdbfw_C17(%rip), %r13
	leaq	.Lhrdbfw_C18(%rip), %r12
.Lhrdbfw_1116:
	testl	%edi, %edi
	movq	%r12, %r15
	cmovne	%r13, %r15
	xorl	%r14d, %r14d
	.p2align 4,,10
.Lhrdbfw_1123:
	xorl	%eax, %eax
.Lhrdbfw_1121:
	btl	%eax, %r14d
	movzbl	(%r15,%rax), %edx
	jnc	.Lhrdbfw_1119
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
.Lhrdbfw_1119:
	movb	%dl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	jne	.Lhrdbfw_1121
	movq	%rsi, %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	js	.Lhrdbfw_1122
.Lhrdbfw_1125:
	addl	$1, %r14d
	cmpl	$8, %r14d
	jne	.Lhrdbfw_1123
	cmpl	$1, %edi
	jne	.Lhrdbfw_1140
	xorl	%eax, %eax
.Lhrdbfw_1113:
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
.Lhrdbfw_1122:
	call	hrntx_file_missing
	testl	%eax, %eax
	jne	.Lhrdbfw_1125
.Lhrdbfw_1114:
	movl	$1, %eax
	jmp	.Lhrdbfw_1113
	.p2align 4,,10
.Lhrdbfw_1140:
	movl	$1, %edi
	jmp	.Lhrdbfw_1116
.Lhrdbfw_1139:
	leaq	32(%rsp), %rsi
	jmp	.Lhrdbfw_1118
	.p2align 4,,15
hrdbf_guard_take.isra.28:
	pushq	%rbp
	movl	$1, %r9d
	movabs	$9223372036854775792, %rax
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	%rax, 64(%rsp)
	movl	%r8d, %eax
	xorl	$3, %r8d
	xorl	$1, %eax
	testl	%edx, %edx
	movq	$0, 48(%rsp)
	cmovne	%r8d, %eax
	xorl	%r8d, %r8d
	movq	$0, 56(%rsp)
	movq	$0, 72(%rsp)
	leaq	48(%rsp), %rdx
	movl	$0, 32(%rsp)
	movq	%rdx, 40(%rsp)
	movl	%eax, %edx
	call LockFileEx
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,15
hrdbf_record_range.isra.30:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$80, %rsp
	cmpl	$1, %edx
	sbbl	%eax, %eax
	xorl	%r9d, %r9d
	movl	%edx, 64(%rsp)
	addl	$1, %eax
	cmpl	$1, %edx
	movq	$0, 48(%rsp)
	setb	%r9b
	testl	%r8d, %r8d
	movq	$0, 56(%rsp)
	movq	$0, 72(%rsp)
	leaq	48(%rsp), %rdx
	movl	$2147483646, 68(%rsp)
	jne	.Lhrdbfw_1152
	movq	%rdx, 40(%rsp)
	xorl	%r8d, %r8d
	movl	$3, %edx
	movl	%r9d, 32(%rsp)
	movl	%eax, %r9d
	call LockFileEx
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1152:
	movq	%rdx, 32(%rsp)
	movl	%eax, %r8d
	xorl	%edx, %edx
	call UnlockFileEx
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,15
hrdbfw_local_write_handle:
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
	call SetFilePointerEx
	testl	%eax, %eax
	je	.Lhrdbfw_1156
	leaq	60(%rsp), %r12
	testq	%rbx, %rbx
	leaq WriteFile(%rip), %rbp
	jne	.Lhrdbfw_1157
	jmp	.Lhrdbfw_1158
	.p2align 4,,10
.Lhrdbfw_1169:
	movl	60(%rsp), %eax
	cmpq	%rax, %rbx
	jb	.Lhrdbfw_1156
	testl	%eax, %eax
	je	.Lhrdbfw_1156
	addq	%rax, %rsi
	subq	%rax, %rbx
	je	.Lhrdbfw_1158
.Lhrdbfw_1157:
	movl	$0, 60(%rsp)
	movq	%r12, %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movq	$0, 32(%rsp)
	movq	%rdi, %rcx
	call	*%rbp
	testl	%eax, %eax
	jne	.Lhrdbfw_1169
.Lhrdbfw_1156:
	addq	$64, %rsp
	movl	$7, %edx
	popq	%rbx
	movl	%edx, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_1158:
	addq	$64, %rsp
	xorl	%edx, %edx
	popq	%rbx
	movl	%edx, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,15
hrdbf_file_write_memo_locked.part.33:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$104, %rsp
	movq	32976(%rcx), %rax
	testq	%rax, %rax
	je	.Lhrdbfw_1173
	movq	32984(%rcx), %r10
	cmpq	$511, %r10
	jbe	.Lhrdbfw_1173
	movq	%rdx, %rdi
	movq	(%rcx), %rdx
	movq	%r9, %r12
	movq	%r8, %rsi
	movq	%rcx, %rbx
	movzbl	(%rdx), %edx
	cmpb	$-11, %dl
	je	.Lhrdbfw_1215
	cmpb	$-125, %dl
	jne	.Lhrdbfw_1173
	movl	(%rax), %eax
	leal	-1(%rax), %edx
	movl	%eax, 72(%rsp)
	cmpl	$2097151, %edx
	ja	.Lhrdbfw_1173
	salq	$9, %rax
	cmpq	%rax, %r10
	movq	%rax, 80(%rsp)
	ja	.Lhrdbfw_1173
	cmpq	$1073741822, %rax
	movl	$4, %ebp
	ja	.Lhrdbfw_1170
	movl	$1073741822, %edx
	subq	%rax, %rdx
	cmpq	%rdx, %r8
	ja	.Lhrdbfw_1170
	leaq	2(%r8), %rbp
	xorl	%ecx, %ecx
	movl	$4, %r9d
	leaq	0(%rbp,%rax), %rdx
	movl	$12288, %r8d
	movq	%rdx, 88(%rsp)
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %r13
	je	.Lhrdbfw_1180
	xorl	%eax, %eax
	cmpq	$0, 32984(%rbx)
	je	.Lhrdbfw_1184
	.p2align 4,,10
.Lhrdbfw_1181:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	32984(%rbx), %rax
	jb	.Lhrdbfw_1181
.Lhrdbfw_1184:
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbfw_1183
	.p2align 4,,10
.Lhrdbfw_1182:
	movzbl	(%rdi,%rax), %ecx
	leaq	0(%r13,%rax), %rdx
	addq	$1, %rax
	addq	80(%rsp), %rdx
	cmpq	%rax, %rsi
	movb	%cl, (%rdx)
	jne	.Lhrdbfw_1182
.Lhrdbfw_1183:
	movq	88(%rsp), %rax
	addq	$513, %rsi
	movq	%rbp, %r9
	shrq	$9, %rsi
	movb	$26, -2(%r13,%rax)
	movq	88(%rsp), %rax
	movb	$26, -1(%r13,%rax)
	movl	72(%rsp), %eax
	addl	%esi, %eax
	movl	%eax, 76(%rsp)
	movb	%al, 0(%r13)
	movl	76(%rsp), %eax
	movzbl	%ah, %eax
	movb	%al, 1(%r13)
	movzwl	78(%rsp), %eax
	movb	%al, 2(%r13)
	movzbl	79(%rsp), %eax
	movb	%al, 3(%r13)
	movq	80(%rsp), %rdx
	movq	34032(%rbx), %rcx
	jmp	.Lhrdbfw_1214
	.p2align 4,,10
.Lhrdbfw_1173:
	movl	$1, %ebp
.Lhrdbfw_1170:
	addq	$104, %rsp
	movl	%ebp, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.Lhrdbfw_1215:
	leaq	88(%rsp), %rdx
	movq	%rax, %rcx
	movq	%rdx, 48(%rsp)
	leaq	80(%rsp), %rdx
	movq	%rdx, 40(%rsp)
	leaq	76(%rsp), %rdx
	movq	%rdx, 32(%rsp)
	leaq	72(%rsp), %r9
	movq	%r10, %rdx
	call	hrdbfw_local_fpt_plan.part.7
	testl	%eax, %eax
	movl	%eax, %ebp
	jne	.Lhrdbfw_1170
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	88(%rsp), %rdx
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %r13
	je	.Lhrdbfw_1180
	xorl	%eax, %eax
	cmpq	$0, 32984(%rbx)
	je	.Lhrdbfw_1179
	.p2align 4,,10
.Lhrdbfw_1176:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	32984(%rbx), %rax
	jb	.Lhrdbfw_1176
.Lhrdbfw_1179:
	movl	76(%rsp), %eax
	movq	%rdi, %r9
	movq	%r13, %rcx
	movq	%rsi, %r8
	movq	80(%rsp), %rdx
	bswap	%eax
	movl	%eax, 0(%r13)
	call	hrdbfw_local_fpt_fill.part.8
	movq	80(%rsp), %rdx
	movq	88(%rsp), %r9
	movq	34032(%rbx), %rcx
	subq	%rdx, %r9
.Lhrdbfw_1214:
	leaq	0(%r13,%rdx), %r8
	call	hrdbfw_local_write_handle
	leaq VirtualFree(%rip), %rsi
	testl	%eax, %eax
	movl	%eax, %ebp
	jne	.Lhrdbfw_1177
	movq	34032(%rbx), %rcx
	xorl	%edx, %edx
	movl	$4, %r9d
	movq	%r13, %r8
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	movl	%eax, %ebp
	jne	.Lhrdbfw_1177
	xorl	%edx, %edx
	movq	32976(%rbx), %rcx
	movl	$32768, %r8d
	call	*%rsi
	testl	%eax, %eax
	je	.Lhrdbfw_1192
	movq	88(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movl	72(%rsp), %eax
	movl	%eax, (%r12)
	jmp	.Lhrdbfw_1170
	.p2align 4,,10
.Lhrdbfw_1180:
	movl	$8, %ebp
	jmp	.Lhrdbfw_1170
.Lhrdbfw_1192:
	movl	$7, %ebp
	.p2align 4,,10
.Lhrdbfw_1177:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	*%rsi
	jmp	.Lhrdbfw_1170
	.p2align 4,,15
hrdbfw_create_new:
	pushq	%rbp
	xorl	%r9d, %r9d
	movq	%rdx, %rbp
	movl	$1073741824, %edx
	pushq	%rdi
	movl	%r8d, %edi
	xorl	%r8d, %r8d
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	subq	$88, %rsp
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1, 32(%rsp)
	call CreateFileW
	movl	$0, 76(%rsp)
	movq	%rax, %rbx
	xorl	%eax, %eax
	cmpq	$-1, %rbx
	je	.Lhrdbfw_1216
	movq	%rbx, %rcx
	movl	%edi, %r8d
	movq	%rbp, %rdx
	movq	$0, 32(%rsp)
	leaq	76(%rsp), %r9
	call WriteFile
	movq	%rbx, %rcx
	testl	%eax, %eax
	jne	.Lhrdbfw_1229
.Lhrdbfw_1218:
	call CloseHandle
.Lhrdbfw_1219:
	movq	%rsi, %rcx
	call DeleteFileW
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	negl	%eax
.Lhrdbfw_1216:
	addq	$88, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_1229:
	cmpl	%edi, 76(%rsp)
	jne	.Lhrdbfw_1218
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_1219
	movl	$1, %eax
	jmp	.Lhrdbfw_1216
	.p2align 4,,15
hrntx_file_flush.part.36:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	movq	%rdx, %rcx
	pushq	%rbx
	andq	$-16, %rsp
	subq	$608, %rsp
	leaq	80(%rsp), %rbx
	movq	%rbx, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_1262
	movq	1912(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_1233
	movq	$0, 1912(%rsi)
	call CloseHandle
.Lhrdbfw_1233:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%rbx, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1073741824, %edx
	movl	$3, 32(%rsp)
	call CreateFileW
	cmpq	$-1, %rax
	movq	%rax, %rdi
	je	.Lhrdbfw_1262
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call SetFilePointerEx
	testl	%eax, %eax
	je	.Lhrdbfw_1238
	movq	%rdi, %rcx
	leaq SetEndOfFile(%rip), %r14
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_1238
	movq	1896(%rsi), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_1237
	leaq	76(%rsp), %r13
	xorl	%ebx, %ebx
	leaq WriteFile(%rip), %r12
	jmp	.Lhrdbfw_1236
	.p2align 4,,10
.Lhrdbfw_1264:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1238
	movq	1896(%rsi), %r8
	addq	%rax, %rbx
	cmpq	%rbx, %r8
	jbe	.Lhrdbfw_1237
.Lhrdbfw_1236:
	movq	1880(%rsi), %rdx
	subl	%ebx, %r8d
	movq	%r13, %r9
	movq	%rdi, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	addq	%rbx, %rdx
	call	*%r12
	testl	%eax, %eax
	jne	.Lhrdbfw_1264
.Lhrdbfw_1238:
	movq	%rdi, %rcx
.Lhrdbfw_1263:
	call CloseHandle
.Lhrdbfw_1262:
	movl	$7, %eax
.Lhrdbfw_1230:
	leaq	-48(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_1237:
	movq	%rdi, %rcx
	call	*%r14
	movq	%rdi, %rcx
	testl	%eax, %eax
	je	.Lhrdbfw_1263
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_1262
	movl	$0, 1920(%rsi)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1230
	.p2align 4,,15
hrntx_file_flush:
	movl	1920(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1265
	cmpq	$0, 1880(%rcx)
	je	.Lhrdbfw_1265
	cmpq	$0, 1896(%rcx)
	jne	.Lhrdbfw_1270
.Lhrdbfw_1265:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1270:
	jmp	hrntx_file_flush.part.36
	.p2align 4,,15
hrdbf_file_replace_image:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movl	$6, %esi
	pushq	%rbx
	subq	$40, %rsp
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_1271
	movl	34028(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1271
	cmpl	$1, 34020(%rcx)
	jne	.Lhrdbfw_1271
	movq	34040(%rcx), %r10
	testq	%r10, %r10
	je	.Lhrdbfw_1271
	movzwl	32(%rcx), %eax
	movl	$1, %esi
	cmpq	%r8, %rax
	jb	.Lhrdbfw_1284
.Lhrdbfw_1271:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_1284:
	movq	%r8, %r9
	movq	%r8, %rdi
	movq	%rdx, %rbp
	leaq	(%rdx,%rax), %r8
	subq	%rax, %r9
	movq	%rcx, %rbx
	movq	%rax, %rdx
	movq	%r10, %rcx
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	movl	%eax, %esi
	jne	.Lhrdbfw_1271
	movq	34040(%rbx), %rcx
	xorl	%edx, %edx
	movq	%rbp, %r8
	movzwl	32(%rbx), %r9d
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	movl	%eax, %esi
	jne	.Lhrdbfw_1271
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	34040(%rbx), %rcx
	movq	%rdi, %rdx
	call SetFilePointerEx
	testl	%eax, %eax
	je	.Lhrdbfw_1274
	movq	34040(%rbx), %rcx
	call SetEndOfFile
	testl	%eax, %eax
	jne	.Lhrdbfw_1271
.Lhrdbfw_1274:
	movl	$7, %esi
	jmp	.Lhrdbfw_1271
	.p2align 4,,15
hrntx_file_sync.isra.38.part.39:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	movq	%rcx, %rsi
	movq	%rdx, %rcx
	pushq	%rbx
	andq	$-16, %rsp
	subq	$592, %rsp
	leaq	64(%rsp), %rbx
	movq	%rbx, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_1286
	movq	(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_1289
	movq	$0, (%rsi)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_1286
.Lhrdbfw_1289:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%rbx, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1073741824, %edx
	movl	$3, 32(%rsp)
	call CreateFileW
	cmpq	$-1, %rax
	movq	%rax, %rbx
	je	.Lhrdbfw_1286
	movq	%rax, %rcx
	call FlushFileBuffers
	movq	%rbx, %rcx
	movl	%eax, %esi
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_1286
	xorl	%eax, %eax
	testl	%esi, %esi
	jne	.Lhrdbfw_1285
	.p2align 4,,10
.Lhrdbfw_1286:
	movl	$7, %eax
.Lhrdbfw_1285:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,15
hrdbf_skip.part.40:
	testq	%rdx, %rdx
	movb	$0, 38(%rcx)
	movq	24(%rcx), %rax
	jle	.Lhrdbfw_1308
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
.Lhrdbfw_1310:
	testl	%r9d, %r9d
	movl	$1, %eax
	jne	.Lhrdbfw_1317
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1317:
	cmpq	%r9, 24(%rcx)
	seta	%al
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1308:
	movq	%rdx, %r8
	negq	%r8
	cmpq	%rax, %r8
	jb	.Lhrdbfw_1311
	xorl	%eax, %eax
	movq	$1, 24(%rcx)
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	movb	$1, 38(%rcx)
	ret
	.p2align 4,,10
.Lhrdbfw_1311:
	addq	%rdx, %rax
	movl	16(%rcx), %r9d
	movq	%rax, 24(%rcx)
	jmp	.Lhrdbfw_1310
	.p2align 4,,15
hrdbf_write_int64_scaled.part.43:
	movzbl	13(%rdx), %eax
	movq	%rdx, %r11
	cmpl	%r9d, %eax
	jb	.Lhrdbfw_1319
	subl	%r9d, %eax
	movq	%r8, %rdx
	movl	%eax, %r9d
	je	.Lhrdbfw_1340
	movabs	$1844674407370955160, %r10
	pushq	%rbx
	movabs	$922337203685477580, %rbx
	leaq	(%r8,%rbx), %rax
	cmpq	%r10, %rax
	ja	.Lhrdbfw_1332
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1322
	.p2align 4,,10
.Lhrdbfw_1327:
	leaq	(%r8,%rbx), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbfw_1332
.Lhrdbfw_1322:
	leaq	(%r8,%r8,4), %r8
	addl	$1, %eax
	addq	%r8, %r8
	cmpl	%r9d, %eax
	movq	%r8, %rdx
	jne	.Lhrdbfw_1327
	movzwl	14(%r11), %r8d
	leaq	(%rcx,%r8), %rax
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.Lhrdbfw_1328:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_1328
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_1319:
	subl	%eax, %r9d
	movl	$1, %r10d
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_1323:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%r9d, %eax
	jne	.Lhrdbfw_1323
	movq	%r8, %rax
	cqto
	idivq	%r10
	movq	%rdx, %r9
	sarq	$63, %r9
	xorq	%r9, %rdx
	subq	%r9, %rdx
	addq	%rdx, %rdx
	cmpq	%rdx, %r10
	jle	.Lhrdbfw_1347
.Lhrdbfw_1324:
	movzwl	14(%r11), %r8d
	leaq	(%rcx,%r8), %rdx
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.Lhrdbfw_1326:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1326
.Lhrdbfw_1341:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1332:
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_1347:
	sarq	$63, %r8
	orq	$1, %r8
	addq	%r8, %rax
	jmp	.Lhrdbfw_1324
.Lhrdbfw_1340:
	movzwl	14(%r11), %r8d
	leaq	(%rcx,%r8), %rax
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.Lhrdbfw_1343:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_1343
	jmp	.Lhrdbfw_1341
	.p2align 4,,15
hrdbf_write_int64_double.part.44:
	movzbl	13(%rdx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_1349
	movsd	.Lhrdbfw_C1(%rip), %xmm0
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_1350:
	mulsd	%xmm0, %xmm2
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_1350
.Lhrdbfw_1349:
	comisd	.Lhrdbfw_C19(%rip), %xmm2
	movl	$4, %eax
	ja	.Lhrdbfw_1348
	movsd	.Lhrdbfw_C20(%rip), %xmm0
	comisd	%xmm2, %xmm0
	ja	.Lhrdbfw_1348
	cvttsd2siq	%xmm2, %rax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
	subsd	%xmm0, %xmm2
	comisd	.Lhrdbfw_C21(%rip), %xmm2
	jnb	.Lhrdbfw_1367
	movsd	.Lhrdbfw_C22(%rip), %xmm0
	comisd	%xmm2, %xmm0
	adcq	$-1, %rax
.Lhrdbfw_1354:
	movzwl	14(%rdx), %r8d
	movq	%rax, %rdx
	leaq	(%rcx,%r8), %rax
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.Lhrdbfw_1356:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_1356
	xorl	%eax, %eax
.Lhrdbfw_1348:
	ret
	.p2align 4,,10
.Lhrdbfw_1367:
	addq	$1, %rax
	jmp	.Lhrdbfw_1354
	.p2align 4,,15
hrdbf_write_int32_scaled.part.45:
	cmpl	$17, %r9d
	pushq	%rsi
	pushq	%rbx
	movzbl	13(%rdx), %ebx
	ja	.Lhrdbfw_1384
	cmpb	$17, %bl
	ja	.Lhrdbfw_1384
	movq	%rdx, %r11
	movzbl	%bl, %edx
	cmpl	%edx, %r9d
	ja	.Lhrdbfw_1370
	subl	%r9d, %edx
	movq	%r8, %rsi
	je	.Lhrdbfw_1371
	movabs	$922337203685477580, %rbx
	movabs	$1844674407370955160, %r10
	leaq	(%r8,%rbx), %rax
	cmpq	%r10, %rax
	ja	.Lhrdbfw_1384
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1372
	.p2align 4,,10
.Lhrdbfw_1378:
	leaq	(%r8,%rbx), %r9
	cmpq	%r10, %r9
	ja	.Lhrdbfw_1384
.Lhrdbfw_1372:
	leaq	(%r8,%r8,4), %r8
	addl	$1, %eax
	addq	%r8, %r8
	cmpl	%edx, %eax
	movq	%r8, %rsi
	jne	.Lhrdbfw_1378
.Lhrdbfw_1371:
	movzwl	14(%r11), %eax
	movl	$4294967295, %edx
	addq	%rax, %rcx
	movl	$2147483648, %eax
	addq	%rax, %rsi
	movl	$4, %eax
	cmpq	%rdx, %rsi
	ja	.Lhrdbfw_1368
	movl	%r8d, (%rcx)
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_1384:
	movl	$4, %eax
.Lhrdbfw_1368:
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_1370:
	subl	%edx, %r9d
	je	.Lhrdbfw_1373
	xorl	%eax, %eax
	movl	$1, %r10d
	.p2align 4,,10
.Lhrdbfw_1374:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%r9d, %eax
	jne	.Lhrdbfw_1374
	movq	%r8, %rax
	cqto
	idivq	%r10
	testb	%bl, %bl
	movq	%rax, %r9
	je	.Lhrdbfw_1375
	movq	%rdx, %rax
	sarq	$63, %rax
	xorq	%rax, %rdx
	subq	%rax, %rdx
	addq	%rdx, %rdx
	cmpq	%r10, %rdx
	jl	.Lhrdbfw_1375
	sarq	$63, %r8
	orq	$1, %r8
	addq	%r8, %r9
.Lhrdbfw_1375:
	movzwl	14(%r11), %eax
	movl	$2147483648, %edx
	movl	$4294967295, %r8d
	addq	%r9, %rdx
	addq	%rax, %rcx
	cmpq	%r8, %rdx
	movl	$4, %eax
	ja	.Lhrdbfw_1368
	movl	%r9d, (%rcx)
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_1373:
	movq	%r8, %r9
	jmp	.Lhrdbfw_1375
	.p2align 4,,15
hrdbf_write_int32_double.part.46:
	movzbl	13(%rdx), %r8d
	xorl	%eax, %eax
	movsd	.Lhrdbfw_C1(%rip), %xmm0
	testl	%r8d, %r8d
	movl	%r8d, %r9d
	je	.Lhrdbfw_1417
	.p2align 4,,10
.Lhrdbfw_1397:
	mulsd	%xmm0, %xmm2
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_1397
	comisd	.Lhrdbfw_C23(%rip), %xmm2
	movl	$4, %eax
	ja	.Lhrdbfw_1396
	movsd	.Lhrdbfw_C24(%rip), %xmm0
	comisd	%xmm2, %xmm0
	ja	.Lhrdbfw_1396
	cvttsd2siq	%xmm2, %r8
	testb	%r9b, %r9b
	je	.Lhrdbfw_1399
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%r8, %xmm0
	subsd	%xmm0, %xmm2
	comisd	.Lhrdbfw_C21(%rip), %xmm2
	jb	.Lhrdbfw_1416
	addq	$1, %r8
.Lhrdbfw_1399:
	movzwl	14(%rdx), %eax
	movl	$2147483648, %edx
	movl	$4294967295, %r9d
	addq	%r8, %rdx
	addq	%rax, %rcx
	cmpq	%r9, %rdx
	movl	$4, %eax
	ja	.Lhrdbfw_1396
	movl	%r8d, (%rcx)
	xorl	%eax, %eax
.Lhrdbfw_1396:
	ret
	.p2align 4,,10
.Lhrdbfw_1416:
	movsd	.Lhrdbfw_C22(%rip), %xmm0
	comisd	%xmm2, %xmm0
	adcq	$-1, %r8
	jmp	.Lhrdbfw_1399
	.p2align 4,,10
.Lhrdbfw_1417:
	comisd	.Lhrdbfw_C23(%rip), %xmm2
	movl	$4, %eax
	ja	.Lhrdbfw_1396
	movsd	.Lhrdbfw_C24(%rip), %xmm0
	comisd	%xmm2, %xmm0
	ja	.Lhrdbfw_1396
	cvttsd2siq	%xmm2, %r8
	jmp	.Lhrdbfw_1399
	.p2align 4,,15
hrntx_find_field.part.54:
	movzwl	36(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1442
	pushq	%r12
	pushq	%rbp
	xorl	%ebp, %ebp
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	pushq	%rbx
	.p2align 4,,10
.Lhrdbfw_1420:
	testq	%r8, %r8
	movl	%ebp, %r12d
	movzbl	64(%rdi), %r9d
	je	.Lhrdbfw_1426
	xorl	%r11d, %r11d
	testb	%r9b, %r9b
	jne	.Lhrdbfw_1427
	jmp	.Lhrdbfw_1422
	.p2align 4,,10
.Lhrdbfw_1425:
	addq	$1, %r11
	cmpq	%r8, %r11
	je	.Lhrdbfw_1421
	movzbl	64(%rdi,%r11), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_1422
.Lhrdbfw_1427:
	movzbl	(%rdx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	leal	-97(%r9), %esi
	cmovb	%ebx, %r10d
	cmpb	$26, %sil
	leal	-32(%r9), %ebx
	cmovb	%ebx, %r9d
	cmpb	%r10b, %r9b
	je	.Lhrdbfw_1425
.Lhrdbfw_1422:
	addq	$1, %rbp
	addq	$16, %rdi
	cmpl	%ebp, %eax
	ja	.Lhrdbfw_1420
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_1421:
	cmpq	$11, %r8
	je	.Lhrdbfw_1429
	movl	%r12d, %r9d
	salq	$4, %r9
	addq	%rcx, %r9
	movzbl	64(%r8,%r9), %r9d
.Lhrdbfw_1426:
	testb	%r9b, %r9b
	jne	.Lhrdbfw_1422
.Lhrdbfw_1429:
	popq	%rbx
	movl	%r12d, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_1442:
	ret
	.section .rdata,"dr"
.Lhrdbfw_C25:

.byte 32,101,120,99,101,101,100,115,32,116,104,101,32,49,32,71,105,66,32,108,105,109,105,116,0
	.text
	.p2align 4,,15
hrdbfw_local_fcat.constprop.77:
	movl	hrdbfw_local_fsink_len(%rip), %eax
	leaq	hrdbfw_local_fsink(%rip), %r9
	leaq	159(%r9), %r8
	addq	%r9, %rax
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_1446
	leaq	.Lhrdbfw_C25(%rip), %rdx
	movl	$32, %ecx
	jmp	.Lhrdbfw_1447
	.p2align 4,,10
.Lhrdbfw_1449:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_1446
.Lhrdbfw_1447:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jb	.Lhrdbfw_1449
.Lhrdbfw_1446:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C26:

.byte 112,97,116,104,32,105,115,32,110,111,116,32,97,32,115,117,112,112,111,114,116,101,100,32,112,108,97,105,110,32,102,105,108,101,32,112,97,116,104,32,40,114,101,115,101,114,118,101,100,32,100,101,118,105,99,101,32,110,97,109,101,32,111,114,32,99,104,97,114,97,99,116,101,114,115,41,0
	.align 8
.Lhrdbfw_C27:

.byte 79,83,32,111,112,101,110,32,102,97,105,108,101,100,32,40,50,61,109,105,115,115,105,110,103,44,32,53,61,97,99,99,101,115,115,32,100,101,110,105,101,100,44,32,51,50,61,97,110,111,116,104,101,114,32,112,114,111,103,114,97,109,32,104,97,115,32,105,116,32,111,112,101,110,41,0
.Lhrdbfw_C28:

.byte 68,66,70,32,115,104,97,114,105,110,103,47,108,111,99,107,32,99,111,110,102,108,105,99,116,0
.Lhrdbfw_C29:

.byte 71,101,116,70,105,108,101,83,105,122,101,69,120,32,102,97,105,108,101,100,0
	.align 8
.Lhrdbfw_C30:

.byte 102,105,108,101,32,104,97,115,32,102,101,119,101,114,32,116,104,97,110,32,116,104,101,32,51,51,32,104,101,97,100,101,114,32,98,121,116,101,115,0
.Lhrdbfw_C31:

.byte 102,105,108,101,32,115,105,122,101,32,0
	.align 8
.Lhrdbfw_C32:

.byte 102,105,108,101,32,115,105,122,101,32,105,115,32,110,111,116,32,97,32,119,104,111,108,101,32,110,117,109,98,101,114,32,111,102,32,112,97,103,101,115,0
	.align 8
.Lhrdbfw_C33:

.byte 111,117,116,32,111,102,32,109,101,109,111,114,121,32,115,110,97,112,115,104,111,116,116,105,110,103,32,116,104,101,32,102,105,108,101,0
.Lhrdbfw_C34:

.byte 79,83,32,114,101,97,100,32,102,97,105,108,101,100,0
	.align 8
.Lhrdbfw_C35:

.byte 102,105,108,101,32,99,104,97,110,103,101,100,32,115,105,122,101,32,119,104,105,108,101,32,98,101,105,110,103,32,114,101,97,100,0
	.text
	.p2align 4,,15
hrdbfw_snapshot_ex:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%r9, %r12
	pushq	%rdi
	movq	%r8, %rdi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$640, %rsp
	movl	$0, hrdbfw_snapshot_conflict(%rip)
	leaq	112(%rsp), %rbx
	movq	%rbx, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_1509
	xorl	%eax, %eax
	movl	64(%rbp), %edx
	movl	$-2147483648, %ecx
	movq	$0, 48(%rsp)
	cmpl	$1, 64(%rbp)
	movl	$128, 40(%rsp)
	movl	$3, 32(%rsp)
	setg	%al
	andl	$-3, %edx
	leal	(%rax,%rax,2), %r8d
	cmpl	$1, %edx
	movl	$-1073741824, %edx
	cmovne	%ecx, %edx
	xorl	%r9d, %r9d
	movq	%rbx, %rcx
	call CreateFileW
	cmpq	$-1, %rax
	movq	%rax, %rbx
	je	.Lhrdbfw_1510
	cmpl	$1, 64(%rbp)
	movq	%rax, (%r12)
	jle	.Lhrdbfw_1456
	movabs	$9223372036854775792, %rax
	xorl	%r8d, %r8d
	movq	%rbx, %rcx
	movq	$0, 80(%rsp)
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movl	$1, %r9d
	movl	$1, %edx
	movq	$0, 88(%rsp)
	movq	$0, 104(%rsp)
	movq	%rax, 40(%rsp)
	movl	$0, 32(%rsp)
	call LockFileEx
	testl	%eax, %eax
	je	.Lhrdbfw_1511
.Lhrdbfw_1456:
	leaq	72(%rsp), %rdx
	movq	%rbx, %rcx
	leaq GetFileSizeEx(%rip), %r14
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_1512
	movq	72(%rsp), %rcx
	cmpq	48(%rbp), %rcx
	jl	.Lhrdbfw_1513
	cmpq	$1073741824, %rcx
	jg	.Lhrdbfw_1514
	movl	56(%rbp), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_1460
	movl	56(%rbp), %r8d
	movq	%rcx, %rax
	cqto
	idivq	%r8
	testq	%rdx, %rdx
	jne	.Lhrdbfw_1515
.Lhrdbfw_1460:
	testq	%rcx, %rcx
	movq	%rcx, (%rdi)
	jne	.Lhrdbfw_1461
	leaq ReadFile(%rip), %r13
	movq	$0, (%rsi)
	leaq	68(%rsp), %r12
.Lhrdbfw_1462:
	movl	$0, 68(%rsp)
	leaq	67(%rsp), %rdx
	movq	%r12, %r9
	movq	%rbx, %rcx
	movq	$0, 32(%rsp)
	movl	$1, %r8d
	call	*%r13
	testl	%eax, %eax
	je	.Lhrdbfw_1516
	movl	68(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_1474
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_1474
	movq	72(%rsp), %rax
	cmpq	%rax, 80(%rsp)
	jne	.Lhrdbfw_1474
	cmpl	$1, 64(%rbp)
	jle	.Lhrdbfw_1475
	testb	$1, 72(%rbp)
	jne	.Lhrdbfw_1475
	movq	%rbx, %rcx
	call	hrdbfw_unlock_native
	movl	%eax, %edx
	movl	$7, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_1450
.Lhrdbfw_1475:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1450
	.p2align 4,,10
.Lhrdbfw_1514:
	leaq	.Lhrdbfw_C31(%rip), %rcx
	call	hrdbfw_local_fset
	movq	72(%rsp), %rcx
	call	hrdbfw_local_fdec
	call	hrdbfw_local_fcat.constprop.77
	movl	$1, %eax
.Lhrdbfw_1450:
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
.Lhrdbfw_1511:
	call GetLastError
	leaq	.Lhrdbfw_C28(%rip), %rcx
	movl	%eax, %ebx
	movl	%eax, %edx
.Lhrdbfw_1507:
	call	hrdbfw_local_werr
	subl	$32, %ebx
	xorl	%eax, %eax
	cmpl	$1, %ebx
	setbe	%al
	movl	%eax, hrdbfw_snapshot_conflict(%rip)
	movl	$7, %eax
	jmp	.Lhrdbfw_1450
	.p2align 4,,10
.Lhrdbfw_1474:
	leaq	.Lhrdbfw_C35(%rip), %rcx
	call	hrdbfw_local_fset
	movl	$7, %eax
	jmp	.Lhrdbfw_1450
	.p2align 4,,10
.Lhrdbfw_1513:
	leaq	.Lhrdbfw_C30(%rip), %rcx
	call	hrdbfw_local_fset
	movl	$1, %eax
	jmp	.Lhrdbfw_1450
	.p2align 4,,10
.Lhrdbfw_1461:
	movl	$12288, %r8d
	movq	%rcx, %rdx
	movl	$4, %r9d
	xorl	%ecx, %ecx
	call VirtualAlloc
	movq	(%rdi), %r8
	testq	%rax, %rax
	movq	%rax, (%rsi)
	jne	.Lhrdbfw_1480
	testq	%r8, %r8
	jne	.Lhrdbfw_1463
.Lhrdbfw_1480:
	testq	%r8, %r8
	je	.Lhrdbfw_1517
	leaq	68(%rsp), %r12
	xorl	%r15d, %r15d
	leaq ReadFile(%rip), %r13
	jmp	.Lhrdbfw_1465
	.p2align 4,,10
.Lhrdbfw_1471:
	movl	68(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1508
	movq	(%rdi), %r8
	movq	%r8, %rdx
	subq	%r15, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbfw_1518
	addq	%rax, %r15
	cmpq	%r15, %r8
	jbe	.Lhrdbfw_1462
.Lhrdbfw_1465:
	movq	(%rsi), %rdx
	subl	%r15d, %r8d
	movq	%r12, %r9
	movq	%rbx, %rcx
	movl	$0, 68(%rsp)
	movq	$0, 32(%rsp)
	addq	%r15, %rdx
	call	*%r13
	testl	%eax, %eax
	jne	.Lhrdbfw_1471
	call GetLastError
	testl	%eax, %eax
	je	.Lhrdbfw_1471
	.p2align 4,,10
.Lhrdbfw_1508:
	leaq	.Lhrdbfw_C34(%rip), %rcx
	movl	%eax, %edx
	call	hrdbfw_local_werr
	movl	$7, %eax
	jmp	.Lhrdbfw_1450
	.p2align 4,,10
.Lhrdbfw_1509:
	leaq	.Lhrdbfw_C26(%rip), %rcx
	call	hrdbfw_local_fset
	movl	$7, %eax
	jmp	.Lhrdbfw_1450
	.p2align 4,,10
.Lhrdbfw_1518:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1508
	.p2align 4,,10
.Lhrdbfw_1512:
	call GetLastError
	leaq	.Lhrdbfw_C29(%rip), %rcx
	movl	%eax, %edx
	call	hrdbfw_local_werr
	movl	$7, %eax
	jmp	.Lhrdbfw_1450
	.p2align 4,,10
.Lhrdbfw_1515:
	leaq	.Lhrdbfw_C32(%rip), %rcx
	call	hrdbfw_local_fset
	movl	$1, %eax
	jmp	.Lhrdbfw_1450
.Lhrdbfw_1516:
	call GetLastError
	jmp	.Lhrdbfw_1508
	.p2align 4,,10
.Lhrdbfw_1510:
	call GetLastError
	leaq	.Lhrdbfw_C27(%rip), %rcx
	movl	%eax, %ebx
	movl	%eax, %edx
	jmp	.Lhrdbfw_1507
.Lhrdbfw_1463:
	leaq	.Lhrdbfw_C33(%rip), %rcx
	call	hrdbfw_local_fset
	movl	$8, %eax
	jmp	.Lhrdbfw_1450
.Lhrdbfw_1517:
	leaq	68(%rsp), %r12
	leaq ReadFile(%rip), %r13
	jmp	.Lhrdbfw_1462
	.p2align 4,,15
hrdbfw_local_nxkid:
	movq	16(%rcx), %r8
	movq	8(%rcx), %r10
	cmpq	%r10, %r8
	jnb	.Lhrdbfw_1520
	movq	(%rcx), %r11
	movzbl	(%r11,%r8), %eax
	cmpb	$9, %al
	je	.Lhrdbfw_1527
	cmpb	$32, %al
	jne	.Lhrdbfw_1520
.Lhrdbfw_1527:
	addq	$1, %r8
	jmp	.Lhrdbfw_1522
	.p2align 4,,10
.Lhrdbfw_1533:
	movzbl	(%r11,%r8), %eax
	leaq	1(%r8), %r9
	cmpb	$32, %al
	je	.Lhrdbfw_1526
	cmpb	$9, %al
	jne	.Lhrdbfw_1520
.Lhrdbfw_1526:
	movq	%r9, %r8
.Lhrdbfw_1522:
	cmpq	%r8, %r10
	movq	%r8, 16(%rcx)
	jne	.Lhrdbfw_1533
.Lhrdbfw_1520:
	movq	%r8, (%rdx)
	movq	16(%rcx), %rax
	movq	8(%rcx), %r10
	cmpq	%rax, %r10
	jbe	.Lhrdbfw_1523
	movq	(%rcx), %r11
	.p2align 4,,10
.Lhrdbfw_1524:
	movzbl	(%r11,%rax), %r9d
	movl	%r9d, %r8d
	andl	$-33, %r8d
	subl	$65, %r8d
	cmpb	$25, %r8b
	jbe	.Lhrdbfw_1525
	leal	-48(%r9), %r8d
	cmpl	$9, %r8d
	jbe	.Lhrdbfw_1525
	cmpl	$95, %r9d
	je	.Lhrdbfw_1525
.Lhrdbfw_1532:
	movq	(%rdx), %r8
.Lhrdbfw_1523:
	subl	%r8d, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_1525:
	addq	$1, %rax
	cmpq	%r10, %rax
	movq	%rax, 16(%rcx)
	jne	.Lhrdbfw_1524
	jmp	.Lhrdbfw_1532
	.p2align 4,,15
hrdbfw_local_bn_shr_round:
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_1584
	pushq	%rdi
	movq	%rcx, %r10
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %ebx
	movl	%ebx, %r9d
	sall	$5, %r9d
	cmpl	%edx, %r9d
	jbe	.Lhrdbfw_1587
	leal	-1(%rdx), %r11d
	cmpl	%r11d, %r9d
	jbe	.Lhrdbfw_1542
	movl	%r11d, %eax
	shrl	$5, %eax
	movl	(%rcx,%rax,4), %eax
	movl	%r11d, %ecx
	shrl	%cl, %eax
	andl	$1, %eax
.Lhrdbfw_1542:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1543
	.p2align 4,,10
.Lhrdbfw_1546:
	cmpl	%ecx, %r9d
	jbe	.Lhrdbfw_1544
	movl	%ecx, %r8d
	shrl	$5, %r8d
	movl	(%r10,%r8,4), %r8d
	shrl	%cl, %r8d
	andl	$1, %r8d
	jne	.Lhrdbfw_1545
.Lhrdbfw_1544:
	addl	$1, %ecx
.Lhrdbfw_1543:
	cmpl	%ecx, %r11d
	jne	.Lhrdbfw_1546
	testl	%eax, %eax
	movl	$2, %ecx
	cmovne	%ecx, %eax
.Lhrdbfw_1559:
	cmpl	$31, %edx
	jbe	.Lhrdbfw_1552
	movl	%edx, %esi
	shrl	$5, %esi
	cmpl	%esi, %ebx
	jbe	.Lhrdbfw_1554
	leal	-1(%rbx), %r8d
	movq	%r10, %rcx
	movl	%esi, %r9d
	subl	%esi, %r8d
	leaq	4(%r10,%r8,4), %r11
	.p2align 4,,10
.Lhrdbfw_1553:
	movl	(%rcx,%r9,4), %r8d
	addq	$4, %rcx
	movl	%r8d, -4(%rcx)
	cmpq	%r11, %rcx
	jne	.Lhrdbfw_1553
.Lhrdbfw_1554:
	movl	%ebx, %ecx
	subl	%esi, %ecx
	cmpl	%ecx, %ebx
	movl	%ecx, 288(%r10)
	jbe	.Lhrdbfw_1552
	leal	-1(%rsi), %r9d
	movl	%ecx, %r8d
	leaq	(%r10,%r8,4), %rcx
	addq	%r9, %r8
	leaq	4(%r10,%r8,4), %r8
	.p2align 4,,10
.Lhrdbfw_1555:
	movl	$0, (%rcx)
	addq	$4, %rcx
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_1555
.Lhrdbfw_1552:
	andl	$31, %edx
	je	.Lhrdbfw_1534
	movl	288(%r10), %ecx
	leal	-1(%rcx), %esi
	cmpl	$1, %ecx
	jbe	.Lhrdbfw_1556
	movl	$32, %r11d
	subl	$2, %ecx
	movq	%r10, %r8
	leaq	4(%r10,%rcx,4), %rbx
	subl	%edx, %r11d
	.p2align 4,,10
.Lhrdbfw_1557:
	movl	(%r8), %r9d
	movl	%edx, %ecx
	addq	$4, %r8
	movl	(%r8), %edi
	shrl	%cl, %r9d
	movl	%r11d, %ecx
	sall	%cl, %edi
	orl	%edi, %r9d
	movl	%r9d, -4(%r8)
	cmpq	%r8, %rbx
	jne	.Lhrdbfw_1557
	movl	%esi, %ecx
	leaq	(%r10,%rcx,4), %r8
	movl	%edx, %ecx
	movl	(%r8), %ebx
	shrl	%cl, %ebx
	testl	%ebx, %ebx
	movl	%ebx, (%r8)
	jne	.Lhrdbfw_1534
	movl	%esi, 288(%r10)
	jmp	.Lhrdbfw_1534
	.p2align 4,,10
.Lhrdbfw_1587:
	testl	%r9d, %r9d
	je	.Lhrdbfw_1537
	xorl	%r11d, %r11d
	xorl	%ecx, %ecx
	.p2align 4,,10
.Lhrdbfw_1539:
	movl	%ecx, %r8d
	shrl	$5, %r8d
	movl	(%r10,%r8,4), %r8d
	shrl	%cl, %r8d
	andl	$1, %r8d
	cmovne	%r8d, %eax
	cmovne	%ecx, %r11d
	addl	$1, %ecx
	cmpl	%ecx, %r9d
	jne	.Lhrdbfw_1539
	testl	%eax, %eax
	je	.Lhrdbfw_1537
	xorl	%ebx, %ebx
	xorl	%ecx, %ecx
	.p2align 4,,10
.Lhrdbfw_1540:
	movl	%ecx, %r8d
	shrl	$5, %r8d
	movl	(%r10,%r8,4), %r8d
	shrl	%cl, %r8d
	addl	$1, %ecx
	andl	$1, %r8d
	addl	%r8d, %ebx
	cmpl	%ecx, %r9d
	jne	.Lhrdbfw_1540
	subl	$1, %edx
	cmpl	%r11d, %edx
	ja	.Lhrdbfw_1537
	cmpl	$1, %ebx
	jne	.Lhrdbfw_1565
	cmpl	%r11d, %edx
	movl	$2, %eax
	je	.Lhrdbfw_1537
.Lhrdbfw_1565:
	movl	$3, %eax
	.p2align 4,,10
.Lhrdbfw_1537:
	movl	$1, 288(%r10)
	movl	$0, (%r10)
.Lhrdbfw_1534:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_1584:
	ret
	.p2align 4,,10
.Lhrdbfw_1545:
	testl	%eax, %eax
	movl	$3, %eax
	cmove	%r8d, %eax
	jmp	.Lhrdbfw_1559
.Lhrdbfw_1556:
	movl	%edx, %ecx
	shrl	%cl, (%r10,%rsi,4)
	jmp	.Lhrdbfw_1534
	.p2align 4,,15
hrdbf_fmt_harbour.part.42:
	pushq	%rbp
	movq	%xmm2, %rax
	movq	%rsp, %rbp
	pushq	%r15
	shrq	$63, %rax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$2336, %rsp
	movq	%rax, 40(%rsp)
	movq	%xmm2, %rax
	shrq	$52, %rax
	andl	$2047, %eax
	cmpq	$2047, %rax
	je	.Lhrdbfw_1596
	movl	%edx, 48(%rsp)
	movq	%xmm2, %rsi
	movabs	$4503599627370495, %rdx
	andq	%rdx, %rsi
	testq	%rax, %rax
	movl	%r9d, 52(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%rsi, 72(%rsp)
	je	.Lhrdbfw_1880
	btsq	$52, 72(%rsp)
	movq	72(%rsp), %rsi
	leal	-1075(%rax), %r15d
	leal	-735(%rax), %edx
	movq	%rsi, 80(%rsp)
	movl	$2, %esi
.Lhrdbfw_1594:
	movl	%esi, 368(%rsp)
	movl	$340, %r11d
	xorl	%edi, %edi
	leaq	80(%rsp), %rbx
	.p2align 4,,10
.Lhrdbfw_1599:
	leal	-1(%rsi), %eax
	movq	%rbx, %r9
	leaq	4(%rbx), %r8
	leaq	(%r8,%rax,4), %r10
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1600
	.p2align 4,,10
.Lhrdbfw_1881:
	addq	$4, %r8
.Lhrdbfw_1600:
	movl	(%r9), %ecx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, (%r9)
	shrq	$32, %rax
	cmpq	%r10, %r8
	movq	%r8, %r9
	jne	.Lhrdbfw_1881
	testq	%rax, %rax
	je	.Lhrdbfw_1601
	movl	%esi, %ecx
	movl	$1, %edi
	addl	$1, %esi
	movl	%eax, 80(%rsp,%rcx,4)
.Lhrdbfw_1601:
	subl	$1, %r11d
	jne	.Lhrdbfw_1599
	testb	%dil, %dil
	je	.Lhrdbfw_1603
	movl	%esi, 368(%rsp)
.Lhrdbfw_1603:
	testl	%edx, %edx
	js	.Lhrdbfw_1604
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shl
.Lhrdbfw_1878:
	movl	368(%rsp), %esi
.Lhrdbfw_1607:
	movabs	$19342813113834067, %r11
	xorl	%edi, %edi
	xorl	%r12d, %r12d
	leal	-1(%rsi), %eax
	cmpl	$1, %esi
	movl	%edi, %r10d
	je	.Lhrdbfw_1882
	.p2align 4,,10
.Lhrdbfw_1614:
	cmpl	$80, %r10d
	je	.Lhrdbfw_1883
.Lhrdbfw_1617:
	testl	%esi, %esi
	movl	%eax, %r9d
	je	.Lhrdbfw_1884
.Lhrdbfw_1720:
	movl	%r9d, %r10d
	xorl	%ecx, %ecx
	leaq	(%rbx,%r10,4), %r8
	jmp	.Lhrdbfw_1611
	.p2align 4,,10
.Lhrdbfw_1724:
	movq	%rax, %r8
.Lhrdbfw_1611:
	movl	(%r8), %eax
	salq	$32, %rcx
	orq	%rax, %rcx
	movq	%rcx, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%r11
	leaq	-4(%r8), %rax
	shrq	$11, %rdx
	movl	%edx, (%r8)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %rcx
	cmpq	%rbx, %r8
	jne	.Lhrdbfw_1724
	cmpl	$1, %esi
	je	.Lhrdbfw_1725
	movl	80(%rsp,%r10,4), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1613
	jmp	.Lhrdbfw_1885
	.p2align 4,,10
.Lhrdbfw_1886:
	leal	-1(%r9), %edx
	movl	80(%rsp,%rdx,4), %r14d
	movq	%rdx, %rax
	testl	%r14d, %r14d
	jne	.Lhrdbfw_1727
	movl	%eax, %r9d
.Lhrdbfw_1613:
	cmpl	$1, %r9d
	jne	.Lhrdbfw_1886
.Lhrdbfw_1727:
	movl	$1, %r12d
.Lhrdbfw_1612:
	movl	%r9d, %esi
	movl	%ecx, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
	leal	-1(%rsi), %eax
	cmpl	$1, %esi
	movl	%edi, %r10d
	jne	.Lhrdbfw_1614
.Lhrdbfw_1882:
	movl	80(%rsp), %r13d
	testl	%r13d, %r13d
	je	.Lhrdbfw_1887
	cmpl	$80, %edi
	je	.Lhrdbfw_1888
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_1720
.Lhrdbfw_1887:
	testb	%r12b, %r12b
	je	.Lhrdbfw_1620
	movl	$1, 368(%rsp)
.Lhrdbfw_1620:
	testl	%r10d, %r10d
	jne	.Lhrdbfw_1889
	movl	52(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1595
	addl	$2, %eax
	cmpl	%eax, 48(%rsp)
	jnb	.Lhrdbfw_1890
.Lhrdbfw_1596:
	xorl	%eax, %eax
.Lhrdbfw_1588:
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
.Lhrdbfw_1880:
	testq	%rsi, %rsi
	jne	.Lhrdbfw_1891
	movl	52(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1595
	addl	$2, %eax
	cmpl	%eax, 48(%rsp)
	jb	.Lhrdbfw_1596
	movq	56(%rsp), %rsi
	movl	$11824, %ecx
	movl	52(%rsp), %edi
	movw	%cx, (%rsi)
	leaq	2(%rsi), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rsi,%rcx), %rcx
.Lhrdbfw_1598:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1598
	jmp	.Lhrdbfw_1588
.Lhrdbfw_1595:
	movl	48(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1596
	movq	56(%rsp), %rax
	movb	$48, (%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_1588
.Lhrdbfw_1884:
	movl	$0, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%edi, %r10d
	cmpl	$80, %r10d
	jne	.Lhrdbfw_1617
.Lhrdbfw_1883:
	testb	%r12b, %r12b
	je	.Lhrdbfw_1618
	movl	%esi, 368(%rsp)
.Lhrdbfw_1618:
	movl	$79, %r10d
.Lhrdbfw_1619:
	movl	%r10d, %eax
	movl	$1, %r9d
	movl	$-858993459, %r11d
	leaq	992(%rsp), %rsi
	movl	1296(%rsp,%rax,4), %r8d
	movq	%rsi, %rcx
	subl	%esi, %r9d
	jmp	.Lhrdbfw_1624
.Lhrdbfw_1729:
	movl	%edx, %r8d
.Lhrdbfw_1624:
	leal	(%r9,%rcx), %r13d
	movl	%r8d, %eax
	movl	%r8d, %edi
	mull	%r11d
	addq	$1, %rcx
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %edi
	movl	%edi, %eax
	addl	$48, %eax
	movb	%al, -1(%rcx)
	cmpl	$9, %r8d
	ja	.Lhrdbfw_1729
	leaq	1616(%rsp), %rbx
	movl	%r13d, %ecx
	leal	-1(%r13,%rbx), %r8d
	addq	%rbx, %rcx
	movq	%rbx, %rdx
	jmp	.Lhrdbfw_1626
.Lhrdbfw_1892:
	movl	%r8d, %eax
	subl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.Lhrdbfw_1626:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1892
	testl	%r10d, %r10d
	je	.Lhrdbfw_1627
	leaq	1296(%rsp), %rax
	movq	%rax, 64(%rsp)
	leal	-1(%r13), %r11d
	movq	%rax, %rdi
	leal	-1(%r10), %eax
	leaq	(%rdi,%rax,4), %r12
	movl	$-858993459, %edi
.Lhrdbfw_1629:
	movl	(%r12), %ecx
	leal	9(%r11), %r14d
	movl	%r14d, %r8d
	.p2align 4,,10
.Lhrdbfw_1628:
	movl	%ecx, %eax
	movl	%r8d, %r9d
	subl	$1, %r8d
	mull	%edi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %ecx
	addl	$48, %ecx
	cmpl	%r8d, %r11d
	movb	%cl, 1616(%rsp,%r9)
	movl	%edx, %ecx
	jne	.Lhrdbfw_1628
	cmpq	%r12, 64(%rsp)
	leaq	-4(%r12), %rax
	movl	%r14d, %r11d
	je	.Lhrdbfw_1893
	movq	%rax, %r12
	jmp	.Lhrdbfw_1629
.Lhrdbfw_1885:
	movl	%esi, %r9d
	jmp	.Lhrdbfw_1612
.Lhrdbfw_1891:
	movq	72(%rsp), %rax
	movl	$-734, %edx
	movl	$-1074, %r15d
	movq	%rax, 80(%rsp)
	shrq	$32, %rax
	cmpq	$1, %rax
	sbbl	%esi, %esi
	addl	$2, %esi
	jmp	.Lhrdbfw_1594
.Lhrdbfw_1604:
	movl	$-340, %edx
	movq	%rbx, %rcx
	subl	%r15d, %edx
	call	hrdbfw_local_bn_shr_round
	cmpl	$1, %eax
	jbe	.Lhrdbfw_1878
	movl	368(%rsp), %esi
	testl	%esi, %esi
	je	.Lhrdbfw_1723
	leal	-1(%rsi), %eax
	movq	%rbx, %rcx
	leaq	4(%rbx,%rax,4), %r8
	movl	$1, %eax
.Lhrdbfw_1609:
	movl	(%rcx), %edx
	addq	$4, %rcx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_1609
	testq	%rax, %rax
	je	.Lhrdbfw_1607
	leal	1(%rsi), %eax
.Lhrdbfw_1608:
	movl	$1, 80(%rsp,%rsi,4)
	movl	%eax, %esi
	movl	%eax, 368(%rsp)
	jmp	.Lhrdbfw_1607
.Lhrdbfw_1893:
	leal	(%r10,%r10,8), %eax
	addl	%eax, %r13d
.Lhrdbfw_1627:
	leal	-341(%r13), %eax
	xorl	%edi, %edi
	movl	$340, %r11d
	movl	%eax, 64(%rsp)
	movq	72(%rsp), %rax
	leaq	384(%rsp), %rcx
	leaq	(%rax,%rax), %r14
	leaq	1(%r14), %rax
	movq	%rax, 384(%rsp)
	shrq	$32, %rax
	testq	%rax, %rax
	setne	%dil
	xorl	%r12d, %r12d
	addl	$1, %edi
	movl	%edi, 672(%rsp)
	.p2align 4,,10
.Lhrdbfw_1631:
	leal	-1(%rdi), %eax
	movq	%rcx, %r8
	leaq	4(%rcx), %rdx
	leaq	(%rdx,%rax,4), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1632
	.p2align 4,,10
.Lhrdbfw_1894:
	addq	$4, %rdx
.Lhrdbfw_1632:
	movl	(%r8), %r10d
	leaq	(%r10,%r10,4), %r10
	addq	%r10, %rax
	movl	%eax, (%r8)
	shrq	$32, %rax
	cmpq	%rdx, %r9
	movq	%rdx, %r8
	jne	.Lhrdbfw_1894
	testq	%rax, %rax
	je	.Lhrdbfw_1633
	movl	%edi, %edx
	movl	$1, %r12d
	addl	$1, %edi
	movl	%eax, 384(%rsp,%rdx,4)
.Lhrdbfw_1633:
	subl	$1, %r11d
	jne	.Lhrdbfw_1631
	testb	%r12b, %r12b
	je	.Lhrdbfw_1635
	movl	%edi, 672(%rsp)
.Lhrdbfw_1635:
	leal	339(%r15), %eax
	movl	%eax, %edx
	movl	%eax, 36(%rsp)
	call	hrdbfw_local_bn_shl
	cmpl	$-1074, %r15d
	movabs	$4503599627370496, %rax
	setne	%r12b
	cmpq	%rax, 72(%rsp)
	sete	%al
	andb	%al, %r12b
	je	.Lhrdbfw_1636
	movl	$340, %r11d
	xorl	%r14d, %r14d
	movl	$2, %edi
	movl	$2, 976(%rsp)
	movabs	$18014398509481983, %rax
	movq	%rax, 688(%rsp)
	leaq	688(%rsp), %rcx
	.p2align 4,,10
.Lhrdbfw_1637:
	leal	-1(%rdi), %eax
	movq	%rcx, %r8
	leaq	4(%rcx), %rdx
	leaq	(%rdx,%rax,4), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1638
	.p2align 4,,10
.Lhrdbfw_1895:
	addq	$4, %rdx
.Lhrdbfw_1638:
	movl	(%r8), %r10d
	leaq	(%r10,%r10,4), %r10
	addq	%r10, %rax
	movl	%eax, (%r8)
	shrq	$32, %rax
	cmpq	%rdx, %r9
	movq	%rdx, %r8
	jne	.Lhrdbfw_1895
	testq	%rax, %rax
	je	.Lhrdbfw_1639
	movl	%edi, %edx
	movl	%r12d, %r14d
	addl	$1, %edi
	movl	%eax, 688(%rsp,%rdx,4)
.Lhrdbfw_1639:
	subl	$1, %r11d
	jne	.Lhrdbfw_1637
	testb	%r14b, %r14b
	je	.Lhrdbfw_1641
	movl	%edi, 976(%rsp)
.Lhrdbfw_1641:
	leal	338(%r15), %edx
	call	hrdbfw_local_bn_shl
.Lhrdbfw_1642:
	cmpl	$1, %r13d
	je	.Lhrdbfw_1649
	leaq	1(%rbx), %rdi
	movl	$1, %r12d
.Lhrdbfw_1677:
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	.p2align 4,,10
.Lhrdbfw_1650:
	movzbl	(%rcx), %eax
	leaq	(%r8,%r8,4), %rdx
	addq	$1, %rcx
	subl	$48, %eax
	cmpq	%rcx, %rdi
	cltq
	leaq	(%rax,%rdx,2), %r8
	jne	.Lhrdbfw_1650
	cmpb	$53, (%rdi)
	ja	.Lhrdbfw_1651
	je	.Lhrdbfw_1896
.Lhrdbfw_1652:
	movl	%r13d, %r10d
	movq	%r8, %rcx
	movl	$1, %r9d
	subl	%r12d, %r10d
	cmpq	$9, %r8
	ja	.Lhrdbfw_1656
.Lhrdbfw_1655:
	movq	%r8, 992(%rsp)
	shrq	$32, %r8
	xorl	%r9d, %r9d
	testq	%r8, %r8
	setne	%r9b
	xorl	%r11d, %r11d
	xorl	%r14d, %r14d
	addl	$1, %r9d
	testl	%r10d, %r10d
	movl	%r9d, 1280(%rsp)
	je	.Lhrdbfw_1659
	.p2align 4,,10
.Lhrdbfw_1658:
	leal	-1(%r9), %eax
	movq	%rsi, %rcx
	leaq	4(%rsi), %rdx
	leaq	(%rdx,%rax,4), %r8
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1660
	.p2align 4,,10
.Lhrdbfw_1897:
	addq	$4, %rdx
.Lhrdbfw_1660:
	movl	(%rcx), %r15d
	leaq	(%r15,%r15,4), %r15
	addq	%r15, %rax
	movl	%eax, (%rcx)
	shrq	$32, %rax
	cmpq	%rdx, %r8
	movq	%rdx, %rcx
	jne	.Lhrdbfw_1897
	testq	%rax, %rax
	je	.Lhrdbfw_1661
	movl	%r9d, %edx
	movl	$1, %r14d
	addl	$1, %r9d
	movl	%eax, 992(%rsp,%rdx,4)
.Lhrdbfw_1661:
	addl	$1, %r11d
	cmpl	%r10d, %r11d
	jne	.Lhrdbfw_1658
	testb	%r14b, %r14b
	je	.Lhrdbfw_1659
	movl	%r9d, 1280(%rsp)
.Lhrdbfw_1659:
	movl	%r10d, %edx
	movq	%rsi, %rcx
	call	hrdbfw_local_bn_shl
	movl	1280(%rsp), %r8d
	cmpl	976(%rsp), %r8d
	je	.Lhrdbfw_1664
	jnb	.Lhrdbfw_1665
	cmpl	672(%rsp), %r8d
	jne	.Lhrdbfw_1666
	leal	-1(%r8), %eax
	movl	$-1, %ecx
	jmp	.Lhrdbfw_1673
	.p2align 4,,10
.Lhrdbfw_1676:
	movl	%eax, %edx
	subl	$1, %eax
	movl	384(%rsp,%rdx,4), %r14d
	cmpl	%r14d, 992(%rsp,%rdx,4)
	jne	.Lhrdbfw_1898
.Lhrdbfw_1673:
	cmpl	$-1, %eax
	jne	.Lhrdbfw_1676
.Lhrdbfw_1672:
	testb	$1, 72(%rsp)
	je	.Lhrdbfw_1679
.Lhrdbfw_1666:
	addl	$1, %r12d
	addq	$1, %rdi
	cmpl	$17, %r12d
	ja	.Lhrdbfw_1649
	cmpl	%r13d, %r12d
	jb	.Lhrdbfw_1677
.Lhrdbfw_1649:
	cmpl	$17, %r13d
	movl	$17, %r12d
	cmovbe	%r13d, %r12d
.Lhrdbfw_1679:
	xorl	%edx, %edx
	xorl	%r8d, %r8d
.Lhrdbfw_1680:
	movzbl	(%rbx,%rdx), %eax
	leaq	(%r8,%r8,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cmpl	%edx, %r12d
	cltq
	leaq	(%rax,%rcx,2), %r8
	ja	.Lhrdbfw_1680
	cmpl	%r13d, %r12d
	jnb	.Lhrdbfw_1681
	movl	%r12d, %eax
	cmpb	$53, 1616(%rsp,%rax)
	ja	.Lhrdbfw_1682
	jne	.Lhrdbfw_1681
	testb	$1, %r8b
	jne	.Lhrdbfw_1682
	leal	1(%r12), %eax
	cmpl	%r13d, %eax
	jnb	.Lhrdbfw_1681
	cmpb	$48, 1616(%rsp,%rax)
	jne	.Lhrdbfw_1682
	leal	2(%r12), %eax
	leal	-2(%r13), %edx
	addq	%rbx, %rax
	subl	%r12d, %edx
	addq	%rax, %rdx
.Lhrdbfw_1683:
	cmpq	%rax, %rdx
	je	.Lhrdbfw_1681
	addq	$1, %rax
	cmpb	$48, -1(%rax)
	je	.Lhrdbfw_1683
.Lhrdbfw_1682:
	addq	$1, %r8
.Lhrdbfw_1681:
	movabs	$-3689348814741910323, %r10
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1685
.Lhrdbfw_1738:
	movl	%r9d, %ecx
	movq	%rdx, %r8
.Lhrdbfw_1685:
	movq	%r8, %rax
	movq	%r8, %rdi
	addq	$1, %rsi
	mulq	%r10
	leal	1(%rcx), %r9d
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rdi
	movq	%rdi, %rax
	addl	$48, %eax
	movb	%al, -1(%rsi)
	cmpq	$9, %r8
	ja	.Lhrdbfw_1738
	cmpl	%r12d, %r9d
	jbe	.Lhrdbfw_1686
	leal	-340(%r13), %eax
	testl	%ecx, %ecx
	movl	%eax, 64(%rsp)
	je	.Lhrdbfw_1690
	leal	-1(%rcx), %eax
	movl	%ecx, %r9d
	movq	%rax, %rdx
	movzbl	992(%rsp,%rax), %eax
	movl	%edx, %ecx
.Lhrdbfw_1686:
	xorl	%edx, %edx
	jmp	.Lhrdbfw_1689
.Lhrdbfw_1899:
	movl	%ecx, %eax
	subl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.Lhrdbfw_1689:
	movb	%al, (%rbx,%rdx)
	addq	$1, %rdx
	cmpl	%edx, %r9d
	ja	.Lhrdbfw_1899
	cmpl	$1, %r9d
	je	.Lhrdbfw_1739
	movl	%ecx, %eax
	cmpb	$48, 1616(%rsp,%rax)
	je	.Lhrdbfw_1691
	jmp	.Lhrdbfw_1900
	.p2align 4,,10
.Lhrdbfw_1692:
	leal	-1(%rcx), %edx
	cmpb	$48, 1616(%rsp,%rdx)
	jne	.Lhrdbfw_1690
	movl	%edx, %ecx
.Lhrdbfw_1691:
	cmpl	$1, %ecx
	jne	.Lhrdbfw_1692
.Lhrdbfw_1690:
	movl	52(%rsp), %esi
	movl	64(%rsp), %eax
	leal	1(%rsi), %r8d
	addl	%r8d, %eax
	testl	%eax, %eax
	jle	.Lhrdbfw_1901
	cmpl	%ecx, %eax
	jge	.Lhrdbfw_1697
	movslq	%eax, %rdx
	cmpb	$52, 1616(%rsp,%rdx)
	ja	.Lhrdbfw_1902
.Lhrdbfw_1698:
	cmpl	$1, %eax
	je	.Lhrdbfw_1704
	leal	-1(%rax), %r9d
	movq	%r9, %rcx
.Lhrdbfw_1719:
	cmpb	$48, 1616(%rsp,%r9)
	je	.Lhrdbfw_1705
	jmp	.Lhrdbfw_1903
	.p2align 4,,10
.Lhrdbfw_1706:
	leal	-1(%rcx), %edx
	cmpb	$48, 1616(%rsp,%rdx)
	jne	.Lhrdbfw_1695
	movl	%edx, %ecx
.Lhrdbfw_1705:
	cmpl	$1, %ecx
	jne	.Lhrdbfw_1706
.Lhrdbfw_1704:
	cmpb	$48, 1616(%rsp)
	movl	$0, %eax
	cmovne	40(%rsp), %eax
	movl	%eax, 40(%rsp)
.Lhrdbfw_1879:
	movl	$1, %ecx
	jmp	.Lhrdbfw_1695
	.p2align 4,,10
.Lhrdbfw_1733:
	movq	%rdx, %rcx
.Lhrdbfw_1656:
	movabs	$-3689348814741910323, %rax
	addl	$1, %r9d
	mulq	%rcx
	shrq	$3, %rdx
	cmpq	$99, %rcx
	ja	.Lhrdbfw_1733
	cmpl	%r12d, %r9d
	jbe	.Lhrdbfw_1655
	movabs	$-3689348814741910323, %rax
	mulq	%r8
	leal	1(%r13), %r10d
	subl	%r12d, %r10d
	movq	%rdx, %r8
	shrq	$3, %r8
	jmp	.Lhrdbfw_1655
.Lhrdbfw_1664:
	leal	-1(%r8), %eax
	movl	%eax, %edx
	jmp	.Lhrdbfw_1669
	.p2align 4,,10
.Lhrdbfw_1671:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	688(%rsp,%rcx,4), %r14d
	cmpl	%r14d, 992(%rsp,%rcx,4)
	jne	.Lhrdbfw_1904
.Lhrdbfw_1669:
	cmpl	$-1, %edx
	jne	.Lhrdbfw_1671
	xorl	%ecx, %ecx
	cmpl	672(%rsp), %r8d
	je	.Lhrdbfw_1673
	jmp	.Lhrdbfw_1672
.Lhrdbfw_1896:
	testb	$1, %r8b
	jne	.Lhrdbfw_1651
	leal	1(%r12), %eax
	cmpl	%r13d, %eax
	jnb	.Lhrdbfw_1652
	cmpb	$48, 1(%rdi)
	jne	.Lhrdbfw_1651
	leal	-2(%r13), %edx
	leaq	2(%rdi), %rax
	subl	%r12d, %edx
	addq	%rax, %rdx
.Lhrdbfw_1653:
	cmpq	%rax, %rdx
	je	.Lhrdbfw_1652
	addq	$1, %rax
	cmpb	$48, -1(%rax)
	je	.Lhrdbfw_1653
.Lhrdbfw_1651:
	addq	$1, %r8
	jmp	.Lhrdbfw_1652
.Lhrdbfw_1898:
	jnb	.Lhrdbfw_1675
	cmpl	$1, %ecx
	je	.Lhrdbfw_1679
.Lhrdbfw_1675:
	testl	%ecx, %ecx
	jne	.Lhrdbfw_1666
	jmp	.Lhrdbfw_1672
.Lhrdbfw_1665:
	cmpl	672(%rsp), %r8d
	je	.Lhrdbfw_1736
	jb	.Lhrdbfw_1679
	jmp	.Lhrdbfw_1666
.Lhrdbfw_1904:
	jnb	.Lhrdbfw_1670
	cmpl	%r8d, 672(%rsp)
	movl	$-1, %ecx
	je	.Lhrdbfw_1673
	jmp	.Lhrdbfw_1666
.Lhrdbfw_1736:
	leal	-1(%r8), %eax
	movl	$1, %ecx
	jmp	.Lhrdbfw_1673
.Lhrdbfw_1670:
	cmpl	%r8d, 672(%rsp)
	je	.Lhrdbfw_1737
	ja	.Lhrdbfw_1679
	jmp	.Lhrdbfw_1666
.Lhrdbfw_1737:
	movl	$1, %ecx
	jmp	.Lhrdbfw_1673
.Lhrdbfw_1636:
	subq	$1, %r14
	xorl	%edi, %edi
	movl	$340, %r11d
	movq	%r14, 688(%rsp)
	shrq	$32, %r14
	leaq	688(%rsp), %rcx
	testq	%r14, %r14
	setne	%dil
	addl	$1, %edi
	movl	%edi, 976(%rsp)
	.p2align 4,,10
.Lhrdbfw_1644:
	leal	-1(%rdi), %eax
	movq	%rcx, %r9
	leaq	4(%rcx), %r8
	leaq	(%r8,%rax,4), %r10
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1645
	.p2align 4,,10
.Lhrdbfw_1905:
	addq	$4, %r8
.Lhrdbfw_1645:
	movl	(%r9), %edx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, (%r9)
	shrq	$32, %rax
	cmpq	%r10, %r8
	movq	%r8, %r9
	jne	.Lhrdbfw_1905
	testq	%rax, %rax
	je	.Lhrdbfw_1646
	movl	%edi, %edx
	movl	$1, %r12d
	addl	$1, %edi
	movl	%eax, 688(%rsp,%rdx,4)
.Lhrdbfw_1646:
	subl	$1, %r11d
	jne	.Lhrdbfw_1644
	testb	%r12b, %r12b
	je	.Lhrdbfw_1648
	movl	%edi, 976(%rsp)
.Lhrdbfw_1648:
	movl	36(%rsp), %edx
	call	hrdbfw_local_bn_shl
	jmp	.Lhrdbfw_1642
.Lhrdbfw_1697:
	cmpl	$1, %ecx
	je	.Lhrdbfw_1704
.Lhrdbfw_1695:
	movl	64(%rsp), %esi
	movl	$1, %edx
	leal	1(%rsi), %eax
	testl	%esi, %esi
	cmovs	%edx, %eax
.Lhrdbfw_1707:
	movl	52(%rsp), %r10d
	movl	40(%rsp), %r11d
	leal	(%rax,%r8), %edx
	testl	%r10d, %r10d
	cmovne	%edx, %eax
	testl	%r11d, %r11d
	je	.Lhrdbfw_1906
	addl	$1, %eax
	cmpl	48(%rsp), %eax
	jg	.Lhrdbfw_1596
	cmpl	$400, %eax
	jg	.Lhrdbfw_1596
	movq	56(%rsp), %rax
	movb	$45, (%rax)
	leaq	1(%rax), %rdx
	movl	$2, %eax
.Lhrdbfw_1718:
	movl	64(%rsp), %esi
	testl	%esi, %esi
	js	.Lhrdbfw_1711
	movslq	%esi, %r10
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1713
.Lhrdbfw_1744:
	movq	%rdx, %rax
.Lhrdbfw_1713:
	movl	40(%rsp), %edi
	cmpl	%ecx, %eax
	movl	$48, %r9d
	leal	(%rdi,%rax), %edx
	jnb	.Lhrdbfw_1712
	movzbl	(%rbx,%rax), %r9d
.Lhrdbfw_1712:
	movq	56(%rsp), %rsi
	cmpq	%rax, %r10
	movb	%r9b, (%rsi,%rdx)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_1744
	movl	40(%rsp), %eax
	movl	64(%rsp), %edi
	leal	1(%rax,%rdi), %eax
.Lhrdbfw_1714:
	movl	52(%rsp), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1588
	movl	64(%rsp), %esi
	movl	%eax, %edx
	movl	%eax, %r11d
	movq	56(%rsp), %rdi
	leal	(%r8,%rsi), %ebx
	subl	%esi, %r11d
	movb	$46, (%rdi,%rdx)
	leal	1(%rsi), %edx
	jmp	.Lhrdbfw_1716
.Lhrdbfw_1908:
	cmpl	%ecx, %edx
	jnb	.Lhrdbfw_1745
	movslq	%edx, %r10
	movzbl	1616(%rsp,%r10), %r10d
.Lhrdbfw_1715:
	movq	56(%rsp), %rsi
	addl	$1, %edx
	cmpl	%edx, %ebx
	movb	%r10b, (%rsi,%r9)
	je	.Lhrdbfw_1907
.Lhrdbfw_1716:
	leal	(%r11,%rdx), %r9d
	testl	%edx, %edx
	jns	.Lhrdbfw_1908
.Lhrdbfw_1745:
	movl	$48, %r10d
	jmp	.Lhrdbfw_1715
.Lhrdbfw_1906:
	cmpl	48(%rsp), %eax
	jg	.Lhrdbfw_1596
	cmpl	$400, %eax
	jg	.Lhrdbfw_1596
	movq	56(%rsp), %rdx
	movl	$1, %eax
	jmp	.Lhrdbfw_1718
.Lhrdbfw_1901:
	jne	.Lhrdbfw_1694
	cmpb	$52, 1616(%rsp)
	jbe	.Lhrdbfw_1694
	negl	%esi
	movb	$49, 1616(%rsp)
	movl	$1, %ecx
	movl	%esi, 64(%rsp)
	jmp	.Lhrdbfw_1695
.Lhrdbfw_1694:
	movb	$48, 1616(%rsp)
	movl	$1, %eax
	movl	$1, %ecx
	movl	$0, 40(%rsp)
	movl	$0, 64(%rsp)
	jmp	.Lhrdbfw_1707
.Lhrdbfw_1711:
	movb	$48, (%rdx)
	jmp	.Lhrdbfw_1714
.Lhrdbfw_1907:
	addl	%r8d, %eax
	jmp	.Lhrdbfw_1588
.Lhrdbfw_1888:
	testb	%r12b, %r12b
	je	.Lhrdbfw_1618
	movl	$1, 368(%rsp)
	jmp	.Lhrdbfw_1618
.Lhrdbfw_1902:
	leal	-1(%rax), %r9d
	movzbl	1616(%rsp,%r9), %edx
	leaq	(%rbx,%r9), %r10
	movq	%r9, %rcx
	movl	%r9d, %esi
	cmpb	$57, %dl
	je	.Lhrdbfw_1701
	jmp	.Lhrdbfw_1909
	.p2align 4,,10
.Lhrdbfw_1702:
	movl	%esi, %r11d
	subq	$1, %r10
	movzbl	1616(%rsp,%r11), %edx
	cmpb	$57, %dl
	jne	.Lhrdbfw_1699
.Lhrdbfw_1701:
	subl	$1, %esi
	cmpq	%rbx, %r10
	movb	$48, (%r10)
	jne	.Lhrdbfw_1702
	addl	$1, 64(%rsp)
	cmpl	$1, %eax
	movb	$49, 1616(%rsp)
	jne	.Lhrdbfw_1719
	jmp	.Lhrdbfw_1879
	.p2align 4,,10
.Lhrdbfw_1889:
	subl	$1, %r10d
	jmp	.Lhrdbfw_1619
.Lhrdbfw_1890:
	movl	52(%rsp), %edi
	movl	$11824, %edx
	movq	56(%rsp), %rsi
	leal	-1(%rdi), %ecx
	movw	%dx, (%rsi)
	leaq	3(%rsi,%rcx), %rcx
	leaq	2(%rsi), %rdx
.Lhrdbfw_1623:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1623
	jmp	.Lhrdbfw_1588
.Lhrdbfw_1909:
	movq	%r9, %r11
.Lhrdbfw_1699:
	addl	$1, %edx
	movb	%dl, 1616(%rsp,%r11)
	jmp	.Lhrdbfw_1698
.Lhrdbfw_1903:
	movl	%eax, %ecx
	jmp	.Lhrdbfw_1695
.Lhrdbfw_1900:
	movl	%r9d, %ecx
	jmp	.Lhrdbfw_1690
.Lhrdbfw_1739:
	movl	$1, %ecx
	jmp	.Lhrdbfw_1690
	.p2align 4,,10
.Lhrdbfw_1723:
	movl	$1, %eax
	jmp	.Lhrdbfw_1608
.Lhrdbfw_1725:
	movl	$1, %r9d
	jmp	.Lhrdbfw_1612
	.section .rdata,"dr"
.Lhrdbfw_C36:

.byte 46,78,79,84,46,0
.Lhrdbfw_C37:

.byte 33,0
.Lhrdbfw_C38:

.byte 40,0
.Lhrdbfw_C39:

.byte 41,0
.Lhrdbfw_C40:

.byte 46,84,46,0
.Lhrdbfw_C41:

.byte 46,70,46,0
.Lhrdbfw_C42:

.byte 61,61,0
.Lhrdbfw_C43:

.byte 60,62,0
.Lhrdbfw_C44:

.byte 33,61,0
.Lhrdbfw_C45:

.byte 60,61,0
.Lhrdbfw_C46:

.byte 62,61,0
.Lhrdbfw_C47:

.byte 61,0
.Lhrdbfw_C48:

.byte 60,0
.Lhrdbfw_C49:

.byte 62,0
	.text
	.p2align 4,,15
hrdbfw_local_cxprimary:
	movl	24(%rcx), %edx
	xorl	%eax, %eax
	cmpl	$15, %edx
	jbe	.Lhrdbfw_2089
	ret
	.p2align 4,,10
.Lhrdbfw_2089:
	pushq	%r15
	addl	$1, %edx
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$56, %rsp
	movl	%edx, 24(%rcx)
	leaq	.Lhrdbfw_C36(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1915
	leaq	.Lhrdbfw_C37(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbfw_2090
.Lhrdbfw_1915:
	movq	%rbx, %rcx
	call	hrdbfw_local_cxprimary
	testl	%eax, %eax
	je	.Lhrdbfw_1985
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbfw_1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-128, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_1917
.Lhrdbfw_2063:
	movzbl	(%rcx,%rdi), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.Lhrdbfw_2086
	movzbl	1(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.Lhrdbfw_1929
	subl	$32, %eax
.Lhrdbfw_1929:
	cmpb	$69, %al
	jne	.Lhrdbfw_2086
	movzbl	2(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.Lhrdbfw_1930
	subl	$32, %eax
.Lhrdbfw_1930:
	cmpb	$76, %al
	jne	.Lhrdbfw_2086
	movzbl	3(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.Lhrdbfw_1931
	subl	$32, %eax
.Lhrdbfw_1931:
	cmpb	$69, %al
	jne	.Lhrdbfw_2086
	movzbl	4(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.Lhrdbfw_1932
	subl	$32, %eax
.Lhrdbfw_1932:
	cmpb	$84, %al
	jne	.Lhrdbfw_2086
	movzbl	5(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.Lhrdbfw_1933
	subl	$32, %eax
.Lhrdbfw_1933:
	cmpb	$69, %al
	jne	.Lhrdbfw_2086
	movzbl	6(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.Lhrdbfw_1934
	subl	$32, %eax
.Lhrdbfw_1934:
	cmpb	$68, %al
	jne	.Lhrdbfw_2086
	leaq	.Lhrdbfw_C38(%rip), %rdx
	movq	%rbx, %rcx
	movq	%r8, 40(%rsp)
	call	hrdbfw_local_cxtok
	movq	40(%rsp), %r8
	testl	%eax, %eax
	jne	.Lhrdbfw_2091
	cmpq	%rdi, %rsi
	movq	%rsi, 16(%rbx)
	ja	.Lhrdbfw_2087
	.p2align 4,,10
.Lhrdbfw_1985:
	xorl	%eax, %eax
.Lhrdbfw_1917:
	subl	$1, 24(%rbx)
	addq	$56, %rsp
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
.Lhrdbfw_2090:
	leaq	.Lhrdbfw_C38(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbfw_1918
	call	hrdbfw_local_cxand
	testl	%eax, %eax
	je	.Lhrdbfw_1985
	movq	%rbx, %rcx
	call	hrdbfw_local_cxor.part.56
	testl	%eax, %eax
	je	.Lhrdbfw_1985
	leaq	.Lhrdbfw_C39(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	jmp	.Lhrdbfw_1917
	.p2align 4,,10
.Lhrdbfw_1918:
	leaq	.Lhrdbfw_C40(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbfw_1919
	movq	32(%rcx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbfw_1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-125, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_1917
	.p2align 4,,10
.Lhrdbfw_1919:
	leaq	.Lhrdbfw_C41(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1920
	movq	16(%rcx), %r8
	movq	8(%rcx), %r9
	movq	%r8, %rdi
	cmpq	%r9, %r8
	jnb	.Lhrdbfw_1983
	movq	(%rcx), %rcx
	movzbl	(%rcx,%r8), %eax
	cmpb	$9, %al
	je	.Lhrdbfw_1922
	cmpb	$32, %al
	jne	.Lhrdbfw_1923
.Lhrdbfw_1922:
	leaq	1(%r8), %rdi
	jmp	.Lhrdbfw_1924
	.p2align 4,,10
.Lhrdbfw_2062:
	movzbl	(%rcx,%rdi), %eax
	leaq	1(%rdi), %rdx
	cmpb	$32, %al
	je	.Lhrdbfw_1984
	cmpb	$9, %al
	jne	.Lhrdbfw_1923
.Lhrdbfw_1984:
	movq	%rdx, %rdi
.Lhrdbfw_1924:
	cmpq	%r9, %rdi
	movq	%rdi, 16(%rbx)
	jne	.Lhrdbfw_2062
	movq	%r9, %r8
.Lhrdbfw_1921:
	movq	%r9, %rdi
.Lhrdbfw_1927:
	cmpq	%rdi, %r8
	jbe	.Lhrdbfw_1985
	subq	%rdi, %r8
	leaq	-1(%r8), %rax
	cmpq	$10, %rax
	ja	.Lhrdbfw_1985
.Lhrdbfw_2087:
	addq	(%rbx), %rdi
	movq	40(%rbx), %rbp
	movq	%rdi, %rdx
	movq	%rbp, %rcx
	call	hrntx_find_field.part.54
	movl	%eax, %esi
	movzwl	36(%rbp), %eax
	cmpl	%esi, %eax
	jbe	.Lhrdbfw_1985
	cmpl	$126, %esi
	ja	.Lhrdbfw_1985
	leaq	.Lhrdbfw_C42(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1938
	leaq	.Lhrdbfw_C43(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1939
	leaq	.Lhrdbfw_C44(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1939
	leaq	.Lhrdbfw_C45(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1986
	leaq	.Lhrdbfw_C46(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	movl	%eax, %edi
	jne	.Lhrdbfw_1987
	leaq	.Lhrdbfw_C47(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1940
	leaq	.Lhrdbfw_C48(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_1988
	leaq	.Lhrdbfw_C49(%rip), %rdx
	movl	$4, %edi
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbfw_2092
.Lhrdbfw_1940:
	movq	40(%rbx), %rbp
	movl	%esi, %eax
	leaq	4(%rax), %rdx
	salq	$4, %rdx
	cmpb	$78, 11(%rbp,%rdx)
	jne	.Lhrdbfw_1985
.Lhrdbfw_1979:
	salq	$4, %rax
	addq	%rbp, %rax
	cmpb	$16, 76(%rax)
	ja	.Lhrdbfw_1985
	movzbl	77(%rax), %r12d
	cmpb	$16, %r12b
	ja	.Lhrdbfw_1985
	movq	8(%rbx), %r11
	jmp	.Lhrdbfw_1943
.Lhrdbfw_2094:
	movq	(%rbx), %r9
	leaq	(%r9,%r8), %rdx
	movzbl	(%rdx), %eax
	cmpb	$32, %al
	je	.Lhrdbfw_1945
	cmpb	$9, %al
	jne	.Lhrdbfw_2093
.Lhrdbfw_1945:
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.Lhrdbfw_1943:
	movq	16(%rbx), %r8
	cmpq	%r11, %r8
	jb	.Lhrdbfw_2094
.Lhrdbfw_1944:
	movzbl	%r12b, %r10d
	jmp	.Lhrdbfw_1949
.Lhrdbfw_2096:
	movq	(%rbx), %rcx
	leaq	(%rcx,%r8), %rdx
	movzbl	(%rdx), %eax
	cmpb	$32, %al
	je	.Lhrdbfw_1951
	cmpb	$9, %al
	jne	.Lhrdbfw_2095
.Lhrdbfw_1951:
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.Lhrdbfw_1949:
	cmpq	%r8, %r11
	ja	.Lhrdbfw_2096
	jmp	.Lhrdbfw_1985
	.p2align 4,,10
.Lhrdbfw_1920:
	movq	32(%rcx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbfw_1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-124, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_1917
.Lhrdbfw_1923:
	movq	%rdi, %rsi
	.p2align 4,,10
.Lhrdbfw_1981:
	movl	%eax, %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.Lhrdbfw_1926
	leal	-48(%rax), %edx
	cmpl	$9, %edx
	jbe	.Lhrdbfw_1926
	cmpl	$95, %eax
	je	.Lhrdbfw_1926
.Lhrdbfw_1925:
	movq	%rsi, %r8
	subq	%rdi, %r8
	cmpq	$7, %r8
	je	.Lhrdbfw_2063
.Lhrdbfw_2086:
	movq	16(%rbx), %r8
	jmp	.Lhrdbfw_1927
	.p2align 4,,10
.Lhrdbfw_1926:
	addq	$1, %rsi
	cmpq	%r9, %rsi
	movq	%rsi, 16(%rbx)
	jnb	.Lhrdbfw_1925
	movzbl	(%rcx,%rsi), %eax
	jmp	.Lhrdbfw_1981
.Lhrdbfw_1983:
	movq	%r8, %r9
	jmp	.Lhrdbfw_1921
.Lhrdbfw_2092:
	movl	%esi, %eax
	addq	$4, %rax
	salq	$4, %rax
	addq	40(%rbx), %rax
	cmpb	$76, 11(%rax)
	jne	.Lhrdbfw_1985
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbfw_1985
	leal	1(%rax), %ecx
	addl	$1, %esi
	movl	%ecx, 60(%rdx)
	movb	%sil, 64(%rdx,%rax)
.Lhrdbfw_2088:
	movl	$1, %eax
	jmp	.Lhrdbfw_1917
.Lhrdbfw_1939:
	movl	$1, %edi
	jmp	.Lhrdbfw_1940
.Lhrdbfw_1986:
	movl	$3, %edi
	jmp	.Lhrdbfw_1940
.Lhrdbfw_1938:
	movq	40(%rbx), %rbp
	movl	%esi, %eax
	leaq	4(%rax), %rdx
	salq	$4, %rdx
	movzbl	11(%rbp,%rdx), %edx
	cmpb	$78, %dl
	je	.Lhrdbfw_2097
	cmpb	$67, %dl
	jne	.Lhrdbfw_1985
	movq	8(%rbx), %r9
	jmp	.Lhrdbfw_1966
.Lhrdbfw_2098:
	movq	(%rbx), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbfw_1968
	cmpb	$9, %dl
	jne	.Lhrdbfw_1969
.Lhrdbfw_1968:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
.Lhrdbfw_1966:
	movq	16(%rbx), %rax
	cmpq	%r9, %rax
	jb	.Lhrdbfw_2098
	je	.Lhrdbfw_1985
	movq	(%rbx), %rcx
.Lhrdbfw_1969:
	leaq	(%rcx,%rax), %r11
	movzbl	(%r11), %edx
	cmpb	$39, %dl
	je	.Lhrdbfw_1992
	cmpb	$34, %dl
	jne	.Lhrdbfw_1985
.Lhrdbfw_1992:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
	movzbl	(%r11), %r10d
	jmp	.Lhrdbfw_1971
.Lhrdbfw_2099:
	movzbl	(%rcx,%r8), %edx
	cmpb	%dl, %r10b
	je	.Lhrdbfw_1974
	subl	$32, %edx
	cmpb	$94, %dl
	ja	.Lhrdbfw_1985
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.Lhrdbfw_1971:
	movq	16(%rbx), %r8
	cmpq	%r8, %r9
	ja	.Lhrdbfw_2099
	je	.Lhrdbfw_1985
.Lhrdbfw_1974:
	movq	%r8, %rdi
	subq	%rax, %rdi
	cmpq	$63, %rdi
	ja	.Lhrdbfw_1985
	movq	32(%rbx), %rcx
	movl	60(%rcx), %edx
	cmpl	$63, %edx
	ja	.Lhrdbfw_1985
	leal	1(%rdx), %r10d
	movl	%edx, %r9d
	cmpl	$64, %r10d
	movl	%r10d, 60(%rcx)
	movb	$-120, 64(%rcx,%r9)
	je	.Lhrdbfw_1985
	leal	2(%rdx), %r9d
	addl	$1, %esi
	cmpl	$64, %r9d
	movl	%r9d, 60(%rcx)
	movb	%sil, 64(%rcx,%r10)
	je	.Lhrdbfw_1985
	movl	%r8d, %esi
	addl	$3, %edx
	subl	%eax, %esi
	movl	%edx, 60(%rcx)
	xorl	%edx, %edx
	movb	%sil, 64(%rcx,%r9)
.Lhrdbfw_1975:
	cmpq	%rdi, %rdx
	je	.Lhrdbfw_2100
	movl	60(%rcx), %eax
	addq	$1, %rdx
	cmpl	$63, %eax
	ja	.Lhrdbfw_1985
	movzbl	(%r11,%rdx), %r9d
	leal	1(%rax), %r10d
	movl	%r10d, 60(%rcx)
	movb	%r9b, 64(%rcx,%rax)
	jmp	.Lhrdbfw_1975
.Lhrdbfw_2091:
	leaq	.Lhrdbfw_C39(%rip), %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbfw_1917
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbfw_1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-123, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_1917
.Lhrdbfw_2097:
	movl	$6, %edi
	jmp	.Lhrdbfw_1979
.Lhrdbfw_2100:
	leaq	1(%r8), %rax
	movq	%rax, 16(%rbx)
	movl	$1, %eax
	jmp	.Lhrdbfw_1917
.Lhrdbfw_1987:
	movl	$5, %edi
	jmp	.Lhrdbfw_1940
.Lhrdbfw_2093:
	movl	%eax, %ecx
	andl	$-33, %ecx
	subl	$65, %ecx
	cmpb	$25, %cl
	jbe	.Lhrdbfw_1991
	cmpb	$95, %al
	jne	.Lhrdbfw_1944
.Lhrdbfw_1991:
	movq	%r8, %rax
.Lhrdbfw_1978:
	movzbl	(%r9,%rax), %ecx
	movl	%ecx, %r10d
	andl	$-33, %r10d
	subl	$65, %r10d
	cmpb	$25, %r10b
	jbe	.Lhrdbfw_1948
	leal	-48(%rcx), %r10d
	cmpl	$9, %r10d
	jbe	.Lhrdbfw_1948
	cmpl	$95, %ecx
	je	.Lhrdbfw_1948
.Lhrdbfw_1947:
	subq	%r8, %rax
	movq	%rax, %r8
	leaq	-1(%rax), %rax
	cmpq	$10, %rax
	ja	.Lhrdbfw_1985
	movq	%rbp, %rcx
	call	hrntx_find_field.part.54
	movzwl	36(%rbp), %edx
	cmpl	%edx, %eax
	jnb	.Lhrdbfw_1985
	cmpl	$126, %eax
	ja	.Lhrdbfw_1985
	movl	%eax, %edx
	salq	$4, %rdx
	addq	%rdx, %rbp
	cmpb	$78, 75(%rbp)
	jne	.Lhrdbfw_1985
	cmpb	$16, 76(%rbp)
	ja	.Lhrdbfw_1985
	cmpb	77(%rbp), %r12b
	jne	.Lhrdbfw_1985
	movq	32(%rbx), %rdx
	movl	60(%rdx), %ecx
	cmpl	$63, %ecx
	ja	.Lhrdbfw_1985
	leal	1(%rcx), %r8d
	movl	%ecx, %r9d
	cmpl	$64, %r8d
	movl	%r8d, 60(%rdx)
	movb	$-121, 64(%rdx,%r9)
	je	.Lhrdbfw_1985
	leal	2(%rcx), %r9d
	addl	$1, %esi
	cmpl	$64, %r9d
	movl	%r9d, 60(%rdx)
	movb	%sil, 64(%rdx,%r8)
	je	.Lhrdbfw_1985
	leal	3(%rcx), %r8d
	cmpl	$64, %r8d
	movl	%r8d, 60(%rdx)
	movb	%dil, 64(%rdx,%r9)
	je	.Lhrdbfw_1985
	addl	$1, %eax
	addl	$4, %ecx
	movl	%ecx, 60(%rdx)
	movb	%al, 64(%rdx,%r8)
	movl	$1, %eax
	jmp	.Lhrdbfw_1917
.Lhrdbfw_1948:
	addq	$1, %rax
	cmpq	%rax, %r11
	movq	%rax, 16(%rbx)
	ja	.Lhrdbfw_1978
	jmp	.Lhrdbfw_1947
.Lhrdbfw_1988:
	movl	$2, %edi
	jmp	.Lhrdbfw_1940
.Lhrdbfw_2095:
	subl	$43, %eax
	xorl	%r13d, %r13d
	testb	$-3, %al
	jne	.Lhrdbfw_1955
	addq	$1, %r8
	xorl	%r13d, %r13d
	movq	%r8, 16(%rbx)
	cmpb	$45, (%rdx)
	sete	%r13b
	jmp	.Lhrdbfw_1953
.Lhrdbfw_2101:
	movzbl	(%rcx,%r8), %eax
	cmpb	$32, %al
	je	.Lhrdbfw_1954
	cmpb	$9, %al
	jne	.Lhrdbfw_1955
.Lhrdbfw_1954:
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.Lhrdbfw_1953:
	movq	16(%rbx), %r8
	cmpq	%r8, %r11
	ja	.Lhrdbfw_2101
	jmp	.Lhrdbfw_1985
.Lhrdbfw_1955:
	xorl	%r12d, %r12d
	xorl	%eax, %eax
	xorl	%ebp, %ebp
	movabs	$9223372036854775807, %r14
	xorl	%r9d, %r9d
.Lhrdbfw_1960:
	cmpq	%r8, %r11
	jbe	.Lhrdbfw_1957
	movzbl	(%rcx,%r8), %edx
	cmpl	$46, %edx
	jne	.Lhrdbfw_1956
	testl	%r12d, %r12d
	jne	.Lhrdbfw_1956
	leaq	1(%r8), %r12
	cmpq	%r12, %r11
	ja	.Lhrdbfw_2102
.Lhrdbfw_1957:
	testl	%eax, %eax
	je	.Lhrdbfw_1985
	movabs	$922337203685477580, %rax
	jmp	.Lhrdbfw_1962
.Lhrdbfw_1963:
	cmpq	%rax, %r9
	ja	.Lhrdbfw_1985
	imulq	$10, %r9, %r9
	addl	$1, %ebp
.Lhrdbfw_1962:
	cmpl	%ebp, %r10d
	ja	.Lhrdbfw_1963
	testl	%r13d, %r13d
	je	.Lhrdbfw_1964
	negq	%r9
.Lhrdbfw_1964:
	movq	32(%rbx), %rax
	movl	60(%rax), %edx
	cmpl	$63, %edx
	ja	.Lhrdbfw_1985
	leal	1(%rdx), %r8d
	movl	%edx, %ecx
	cmpl	$64, %r8d
	movl	%r8d, 60(%rax)
	movb	$-122, 64(%rax,%rcx)
	je	.Lhrdbfw_1985
	leal	2(%rdx), %ecx
	addl	$1, %esi
	cmpl	$64, %ecx
	movl	%ecx, 60(%rax)
	movb	%sil, 64(%rax,%r8)
	je	.Lhrdbfw_1985
	addl	$3, %edx
	movl	%edx, 60(%rax)
	movb	%dil, 64(%rax,%rcx)
	xorl	%ecx, %ecx
.Lhrdbfw_1965:
	movl	60(%rax), %edx
	cmpl	$63, %edx
	ja	.Lhrdbfw_1985
	leal	1(%rdx), %r8d
	movl	%r8d, 60(%rax)
	movq	%r9, %r8
	shrq	%cl, %r8
	addl	$8, %ecx
	cmpl	$64, %ecx
	movb	%r8b, 64(%rax,%rdx)
	jne	.Lhrdbfw_1965
	jmp	.Lhrdbfw_2088
.Lhrdbfw_2102:
	movzbl	1(%rcx,%r8), %edx
	subl	$48, %edx
	cmpb	$9, %dl
	ja	.Lhrdbfw_1957
	movq	%r12, 16(%rbx)
	movl	$1, %r12d
.Lhrdbfw_1958:
	movq	16(%rbx), %r8
	jmp	.Lhrdbfw_1960
.Lhrdbfw_1956:
	leal	-48(%rdx), %r15d
	cmpl	$9, %r15d
	ja	.Lhrdbfw_1957
	addq	$1, %r8
	cmpl	%ebp, %r10d
	movq	%r8, 16(%rbx)
	ja	.Lhrdbfw_1959
	testl	%r12d, %r12d
	je	.Lhrdbfw_1959
	cmpl	$48, %edx
	jne	.Lhrdbfw_1985
	movl	$1, %r12d
	movl	$1, %eax
	jmp	.Lhrdbfw_1958
.Lhrdbfw_1959:
	movl	%r15d, %r8d
	movq	%r14, %rax
	xorl	%edx, %edx
	subq	%r8, %rax
	movl	$10, %r15d
	divq	%r15
	cmpq	%r9, %rax
	jb	.Lhrdbfw_1985
	imulq	$10, %r9, %r9
	movl	$1, %eax
	addq	%r8, %r9
	testl	%r12d, %r12d
	je	.Lhrdbfw_1958
	addl	$1, %ebp
	movl	%r12d, %eax
	jmp	.Lhrdbfw_1958
	.section .rdata,"dr"
.Lhrdbfw_C50:

.byte 46,65,78,68,46,0
	.text
	.p2align 4,,15
hrdbfw_local_cxand:
	pushq	%rsi
	leaq	.Lhrdbfw_C50(%rip), %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$40, %rsp
	call	hrdbfw_local_cxprimary
	testl	%eax, %eax
	je	.Lhrdbfw_2106
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbfw_2114
.Lhrdbfw_2107:
	movq	%rbx, %rcx
	call	hrdbfw_local_cxprimary
	testl	%eax, %eax
	je	.Lhrdbfw_2106
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbfw_2106
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movq	%rbx, %rcx
	movb	$-127, 64(%rdx,%rax)
	movq	%rsi, %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_2107
.Lhrdbfw_2114:
	movl	$1, %eax
	jmp	.Lhrdbfw_2103
	.p2align 4,,10
.Lhrdbfw_2106:
	xorl	%eax, %eax
.Lhrdbfw_2103:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
.Lhrdbfw_C51:

.byte 46,79,82,46,0
	.text
	.p2align 4,,15
hrdbfw_local_cxor.part.56:
	pushq	%rsi
	leaq	.Lhrdbfw_C51(%rip), %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	movq	%rsi, %rdx
	subq	$40, %rsp
	movq	%rbx, %rcx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbfw_2124
.Lhrdbfw_2118:
	movq	%rbx, %rcx
	call	hrdbfw_local_cxand
	testl	%eax, %eax
	je	.Lhrdbfw_2115
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbfw_2119
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movq	%rbx, %rcx
	movb	$-126, 64(%rdx,%rax)
	movq	%rsi, %rdx
	call	hrdbfw_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbfw_2118
.Lhrdbfw_2124:
	movl	$1, %eax
.Lhrdbfw_2115:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_2119:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
.Lhrdbfw_C52:

.byte 85,80,80,69,82,0
.Lhrdbfw_C53:

.byte 76,79,87,69,82,0
.Lhrdbfw_C54:

.byte 68,84,79,83,0
.Lhrdbfw_C55:

.byte 76,69,70,84,0
.Lhrdbfw_C56:

.byte 82,73,71,72,84,0
.Lhrdbfw_C57:

.byte 83,85,66,83,84,82,0
.Lhrdbfw_C58:

.byte 72,82,69,83,49,95,52,51,55,0
.Lhrdbfw_C59:

.byte 72,82,69,83,49,95,56,53,48,0
.Lhrdbfw_C60:

.byte 72,82,69,83,49,95,49,50,53,50,0
	.text
	.p2align 4,,15
hrdbfw_local_nxkcomponent:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$56, %rsp
	leaq	40(%rsp), %rsi
	movq	%rsi, %rdx
	call	hrdbfw_local_nxkid
	testl	%eax, %eax
	je	.Lhrdbfw_2128
	movl	%eax, %edi
	movq	32(%rcx), %rax
	cmpl	$7, 148(%rax)
	jbe	.Lhrdbfw_2242
.Lhrdbfw_2128:
	xorl	%eax, %eax
.Lhrdbfw_2125:
	addq	$56, %rsp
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
.Lhrdbfw_2242:
	movl	$40, %edx
	call	hrdbfw_local_nxkchar
	movl	%edi, %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_2243
	xorl	%edi, %edi
.Lhrdbfw_2129:
	leaq	-1(%r8), %rax
	cmpq	$10, %rax
	ja	.Lhrdbfw_2128
	movq	24(%rbx), %rsi
	movq	40(%rsp), %rdx
	addq	(%rbx), %rdx
	movq	%rsi, %rcx
	call	hrntx_find_field.part.54
	movl	%eax, %ebp
	movzwl	36(%rsi), %eax
	cmpl	%ebp, %eax
	jbe	.Lhrdbfw_2128
	movl	%ebp, %eax
	salq	$4, %rax
	addq	%rsi, %rax
	movzbl	76(%rax), %r12d
	testl	%r12d, %r12d
	movq	%r12, %rdx
	je	.Lhrdbfw_2128
	cmpl	$3, %edi
	movzbl	75(%rax), %ecx
	je	.Lhrdbfw_2244
	cmpb	$67, %cl
	jne	.Lhrdbfw_2128
	leal	-1(%rdi), %ecx
	movl	%r12d, 32(%rsp)
	cmpl	$1, %ecx
	jbe	.Lhrdbfw_2203
	cmpl	$6, %edi
	jbe	.Lhrdbfw_2204
	cmpb	$0, 40(%rsi)
	je	.Lhrdbfw_2128
	movq	(%rsi), %r10
	testq	%r10, %r10
	je	.Lhrdbfw_2128
	cmpq	$31, 8(%rsi)
	jbe	.Lhrdbfw_2128
	movzbl	29(%r10), %r8d
	movl	%r8d, %ecx
	subl	$1, %ecx
	cmpb	$2, %cl
	ja	.Lhrdbfw_2128
	leal	-6(%rdi), %ecx
	cmpl	%r8d, %ecx
	jne	.Lhrdbfw_2128
	movq	32(%rbx), %r8
	movl	148(%r8), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_2128
	leal	-4(%rdi), %r13d
	xorl	%edi, %edi
	cmpl	$3, %ecx
	je	.Lhrdbfw_2245
.Lhrdbfw_2169:
	movl	$41, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_nxkchar
	testl	%eax, %eax
	je	.Lhrdbfw_2128
	movl	32(%rsp), %r12d
.Lhrdbfw_2175:
	movq	32(%rbx), %rax
	movzwl	28(%rax), %edx
	movl	%edx, %ecx
	addl	%r12d, %edx
	cmpl	40(%rbx), %edx
	ja	.Lhrdbfw_2128
	movl	148(%rax), %edx
	leal	1(%rdx), %r8d
	leaq	(%rdx,%rdx,2), %rdx
	cmpl	$1, %r8d
	movl	%r8d, 148(%rax)
	leaq	(%rax,%rdx,2), %rdx
	movw	%bp, 152(%rdx)
	movb	%dil, 154(%rdx)
	movb	%r12b, 155(%rdx)
	movb	%r13b, 156(%rdx)
	jne	.Lhrdbfw_2176
	movw	%bp, 30(%rax)
.Lhrdbfw_2176:
	addl	%r12d, %ecx
	movw	%cx, 28(%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_2125
	.p2align 4,,10
.Lhrdbfw_2243:
	movq	40(%rsp), %r11
	xorl	%ecx, %ecx
	movl	$85, %eax
	addq	(%rbx), %r11
	leaq	.Lhrdbfw_C52(%rip), %rdi
	jmp	.Lhrdbfw_2130
	.p2align 4,,10
.Lhrdbfw_2247:
	addq	$1, %rcx
	movzbl	(%rdi,%rcx), %eax
	testb	%al, %al
	je	.Lhrdbfw_2246
	cmpq	%r8, %rcx
	je	.Lhrdbfw_2180
.Lhrdbfw_2130:
	movzbl	(%r11,%rcx), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpb	%al, %dl
	je	.Lhrdbfw_2247
.Lhrdbfw_2180:
	leaq	.Lhrdbfw_C53(%rip), %rdi
	movl	$76, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2136
	.p2align 4,,10
.Lhrdbfw_2249:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2248
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2183
.Lhrdbfw_2136:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.Lhrdbfw_2249
.Lhrdbfw_2183:
	leaq	.Lhrdbfw_C54(%rip), %rdi
	movl	$68, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2140
	.p2align 4,,10
.Lhrdbfw_2251:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2250
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2186
.Lhrdbfw_2140:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.Lhrdbfw_2251
.Lhrdbfw_2186:
	leaq	.Lhrdbfw_C55(%rip), %rdi
	movl	$76, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2144
	.p2align 4,,10
.Lhrdbfw_2253:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2252
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2189
.Lhrdbfw_2144:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.Lhrdbfw_2253
.Lhrdbfw_2189:
	leaq	.Lhrdbfw_C56(%rip), %rdi
	movl	$82, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2148
	.p2align 4,,10
.Lhrdbfw_2255:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2254
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2192
.Lhrdbfw_2148:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.Lhrdbfw_2255
.Lhrdbfw_2192:
	leaq	.Lhrdbfw_C57(%rip), %rdi
	movl	$83, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2152
	.p2align 4,,10
.Lhrdbfw_2257:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2256
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2195
.Lhrdbfw_2152:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.Lhrdbfw_2257
.Lhrdbfw_2195:
	leaq	.Lhrdbfw_C58(%rip), %rdi
	movl	$72, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2156
	.p2align 4,,10
.Lhrdbfw_2259:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2258
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2198
.Lhrdbfw_2156:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.Lhrdbfw_2259
.Lhrdbfw_2198:
	leaq	.Lhrdbfw_C59(%rip), %rdi
	movl	$72, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2160
.Lhrdbfw_2261:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2260
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2201
.Lhrdbfw_2160:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.Lhrdbfw_2261
.Lhrdbfw_2201:
	leaq	.Lhrdbfw_C60(%rip), %rdi
	movl	$72, %ecx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2163
.Lhrdbfw_2263:
	addq	$1, %rax
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_2262
	cmpq	%r8, %rax
	je	.Lhrdbfw_2128
.Lhrdbfw_2163:
	movzbl	(%r11,%rax), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpb	%dl, %cl
	je	.Lhrdbfw_2263
	jmp	.Lhrdbfw_2128
	.p2align 4,,10
.Lhrdbfw_2246:
	cmpq	%r8, %rcx
	movl	$1, %edi
	jne	.Lhrdbfw_2180
.Lhrdbfw_2134:
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_nxkid
	movl	%eax, %r8d
	jmp	.Lhrdbfw_2129
	.p2align 4,,10
.Lhrdbfw_2248:
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2183
	movl	$2, %edi
	jmp	.Lhrdbfw_2134
	.p2align 4,,10
.Lhrdbfw_2203:
	movl	%edi, %r13d
.Lhrdbfw_2168:
	leal	-4(%rdi), %eax
	cmpl	$2, %eax
	jbe	.Lhrdbfw_2264
	testl	%edi, %edi
	je	.Lhrdbfw_2175
	xorl	%edi, %edi
	jmp	.Lhrdbfw_2169
	.p2align 4,,10
.Lhrdbfw_2244:
	cmpl	$8, %r12d
	jne	.Lhrdbfw_2128
	cmpb	$68, %cl
	jne	.Lhrdbfw_2128
	movl	$8, 32(%rsp)
	xorl	%r13d, %r13d
	xorl	%edi, %edi
	jmp	.Lhrdbfw_2169
	.p2align 4,,10
.Lhrdbfw_2250:
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2186
	movl	$3, %edi
	jmp	.Lhrdbfw_2134
.Lhrdbfw_2252:
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2189
	movl	$4, %edi
	jmp	.Lhrdbfw_2134
.Lhrdbfw_2264:
	movl	$44, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_nxkchar
	testl	%eax, %eax
	je	.Lhrdbfw_2128
	leaq	36(%rsp), %rdx
	call	hrdbfw_local_nxknum
	testl	%eax, %eax
	je	.Lhrdbfw_2128
	cmpl	$6, %edi
	movl	36(%rsp), %eax
	je	.Lhrdbfw_2265
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	subl	%eax, %r12d
	cmpl	$5, %edi
	movl	$0, %edi
	movl	%eax, 32(%rsp)
	cmove	%r12d, %edi
	jmp	.Lhrdbfw_2169
.Lhrdbfw_2254:
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2192
	movl	$5, %edi
	jmp	.Lhrdbfw_2134
.Lhrdbfw_2256:
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2195
	movl	$6, %edi
	jmp	.Lhrdbfw_2134
.Lhrdbfw_2258:
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2198
	movl	$7, %edi
	jmp	.Lhrdbfw_2134
.Lhrdbfw_2265:
	cmpl	%eax, %r12d
	jb	.Lhrdbfw_2128
	movl	$44, %edx
	call	hrdbfw_local_nxkchar
	testl	%eax, %eax
	je	.Lhrdbfw_2128
	leaq	32(%rsp), %rdx
	call	hrdbfw_local_nxknum
	testl	%eax, %eax
	je	.Lhrdbfw_2128
	movl	36(%rsp), %eax
	leal	-1(%rax), %edi
	subl	%edi, %r12d
	cmpl	32(%rsp), %r12d
	jnb	.Lhrdbfw_2169
	movl	%r12d, 32(%rsp)
	jmp	.Lhrdbfw_2169
	.p2align 4,,10
.Lhrdbfw_2245:
	movzwl	32(%rsi), %ecx
	movl	16(%rsi), %r12d
	addq	%rcx, %r10
	testq	%r12, %r12
	je	.Lhrdbfw_2169
	movzwl	78(%rax), %edi
	leaq	hrdbf_es1_ranks(%rip), %r9
	xorl	%r11d, %r11d
	leaq	1(%rdi), %r15
	leaq	(%rdi,%rdx), %r14
.Lhrdbfw_2177:
	testq	%rdx, %rdx
	je	.Lhrdbfw_2170
	movzbl	(%r10,%rdi), %eax
	cmpb	$-1, 512(%r9,%rax)
	je	.Lhrdbfw_2128
	leaq	(%r10,%r15), %rax
	leaq	(%r10,%r14), %r8
	jmp	.Lhrdbfw_2171
	.p2align 4,,10
.Lhrdbfw_2172:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	cmpb	$-1, 512(%r9,%rcx)
	je	.Lhrdbfw_2128
.Lhrdbfw_2171:
	cmpq	%rax, %r8
	jne	.Lhrdbfw_2172
.Lhrdbfw_2170:
	movzwl	34(%rsi), %eax
	addq	$1, %r11
	addq	%rax, %r10
	cmpq	%r11, %r12
	jne	.Lhrdbfw_2177
	xorl	%edi, %edi
	jmp	.Lhrdbfw_2169
.Lhrdbfw_2260:
	cmpq	%r8, %rdx
	movl	$8, %edi
	je	.Lhrdbfw_2134
	jmp	.Lhrdbfw_2201
.Lhrdbfw_2262:
	cmpq	%r8, %rax
	jne	.Lhrdbfw_2128
	movl	$9, %edi
	jmp	.Lhrdbfw_2134
.Lhrdbfw_2204:
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_2168
	.p2align 4,,15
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
	.p2align 4,,15
	.globl	hrdbf_number
hrdbf_number:
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzbl	12(%rdx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_2268
	cmpb	$32, (%rcx)
	jne	.Lhrdbfw_2290
	leaq	1(%rcx), %rax
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_2270
	.p2align 4,,10
.Lhrdbfw_2319:
	addq	$1, %rax
	cmpb	$32, -1(%rax)
	jne	.Lhrdbfw_2269
.Lhrdbfw_2270:
	addl	$1, %r9d
	cmpl	%r9d, %edx
	jne	.Lhrdbfw_2319
.Lhrdbfw_2268:
	movq	$0, (%r8)
	xorl	%eax, %eax
.Lhrdbfw_2267:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbfw_2290:
	xorl	%r9d, %r9d
	.p2align 4,,10
.Lhrdbfw_2269:
	leal	-1(%rdx), %eax
	cmpb	$32, (%rcx,%rax)
	movq	%rax, %rbx
	je	.Lhrdbfw_2289
	jmp	.Lhrdbfw_2320
	.p2align 4,,10
.Lhrdbfw_2322:
	movl	%edx, %ebx
.Lhrdbfw_2289:
	cmpl	%r9d, %ebx
	jbe	.Lhrdbfw_2321
	leal	-1(%rbx), %edx
	cmpb	$32, (%rcx,%rdx)
	je	.Lhrdbfw_2322
.Lhrdbfw_2271:
	movabs	$9223372036854775807, %rdi
	movl	%r9d, %eax
	xorl	%r14d, %r14d
	movzbl	(%rcx,%rax), %r10d
	leal	-43(%r10), %eax
	testb	$-3, %al
	jne	.Lhrdbfw_2287
	cmpb	$45, %r10b
	sete	%al
.Lhrdbfw_2288:
	movl	%eax, %r14d
	addl	$1, %r9d
	movabs	$-9223372036854775808, %rdi
	andl	$1, %r14d
	testb	%al, %al
	movabs	$9223372036854775807, %rax
	cmove	%rax, %rdi
.Lhrdbfw_2275:
	cmpl	%ebx, %r9d
	jnb	.Lhrdbfw_2298
	movl	%r9d, %eax
	movzbl	(%rcx,%rax), %r10d
.Lhrdbfw_2287:
	leal	1(%r9), %eax
	xorl	%r11d, %r11d
	xorl	%esi, %esi
	movq	%rax, %r9
	addq	%rax, %rcx
	xorl	%edx, %edx
	movabs	$-3689348814741910323, %r12
	xorl	%ebp, %ebp
	subl	%ecx, %r9d
	jmp	.Lhrdbfw_2279
	.p2align 4,,10
.Lhrdbfw_2323:
	testl	%esi, %esi
	jne	.Lhrdbfw_2304
	movl	$1, %esi
.Lhrdbfw_2276:
	leal	(%r9,%rcx), %eax
	cmpl	%ebx, %eax
	jnb	.Lhrdbfw_2278
.Lhrdbfw_2324:
	movzbl	(%rcx), %r10d
	addq	$1, %rcx
.Lhrdbfw_2279:
	movzbl	%r10b, %eax
	cmpl	$46, %eax
	je	.Lhrdbfw_2323
.Lhrdbfw_2304:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbfw_2298
	movq	%rdi, %rdx
	subq	%rax, %rdx
	movq	%rdx, %rax
	mulq	%r12
	shrq	$3, %rdx
	cmpq	%r11, %rdx
	jb	.Lhrdbfw_2301
	leaq	(%r11,%r11,4), %rax
	testl	%esi, %esi
	movl	$1, %edx
	leaq	-48(%r10,%rax,2), %r11
	je	.Lhrdbfw_2276
	leal	(%r9,%rcx), %eax
	addl	$1, %ebp
	movl	%esi, %edx
	cmpl	%ebx, %eax
	jb	.Lhrdbfw_2324
.Lhrdbfw_2278:
	testl	%edx, %edx
	je	.Lhrdbfw_2298
	movzbl	13(%r13), %ecx
	movl	$5, %eax
	cmpl	%ebp, %ecx
	jb	.Lhrdbfw_2267
	leal	1(%rbp), %eax
	jbe	.Lhrdbfw_2280
	movabs	$922337203685477580, %r9
	cmpq	%r9, %r11
	jbe	.Lhrdbfw_2281
.Lhrdbfw_2301:
	popq	%rbx
	movl	$4, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
.Lhrdbfw_2282:
	cmpq	%r9, %r11
	movl	%edx, %eax
	ja	.Lhrdbfw_2301
.Lhrdbfw_2281:
	leaq	(%r11,%r11,4), %r11
	leal	1(%rax), %edx
	addq	%r11, %r11
	cmpl	%eax, %ecx
	jne	.Lhrdbfw_2282
	testl	%r14d, %r14d
	jne	.Lhrdbfw_2286
.Lhrdbfw_2285:
	popq	%rbx
	xorl	%eax, %eax
	movq	%r11, (%r8)
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbfw_2321:
	je	.Lhrdbfw_2268
	movabs	$9223372036854775807, %rdi
	movl	%r9d, %eax
	xorl	%r14d, %r14d
	movzbl	(%rcx,%rax), %eax
	leal	-43(%rax), %edx
	andl	$253, %edx
	jne	.Lhrdbfw_2275
	cmpb	$45, %al
	sete	%al
	jmp	.Lhrdbfw_2288
	.p2align 4,,10
.Lhrdbfw_2298:
	popq	%rbx
	movl	$5, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbfw_2280:
	testl	%r14d, %r14d
	je	.Lhrdbfw_2285
	movabs	$-9223372036854775808, %rax
	cmpq	%rax, %r11
	je	.Lhrdbfw_2285
.Lhrdbfw_2286:
	negq	%r11
	jmp	.Lhrdbfw_2285
.Lhrdbfw_2320:
	movl	%edx, %ebx
	jmp	.Lhrdbfw_2271
	.p2align 4,,15
hrdbfw_local_nxnum_record:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	movq	%rcx, %rdi
	movq	%rdx, %rcx
	pushq	%rsi
	movq	%rdi, %rdx
	pushq	%rbx
	movq	%r8, %rbx
	subq	$48, %rsp
	leaq	40(%rsp), %r8
	call	hrdbf_number
	testl	%eax, %eax
	je	.Lhrdbfw_2326
.Lhrdbfw_2328:
	addq	$48, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_2326:
	movzbl	12(%rdi), %r9d
	leal	-1(%r9), %esi
	cmpl	$15, %esi
	ja	.Lhrdbfw_2328
	movzbl	13(%rdi), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_2350
.Lhrdbfw_2329:
	movq	40(%rsp), %r12
	leaq	(%rbx,%rsi), %r8
	movl	%r9d, %ebp
	movq	%rbx, %r10
	movabs	$-3689348814741910323, %rdi
	subl	%r11d, %ebp
	subl	%r8d, %r9d
	movq	%r12, %rax
	sarq	$63, %rax
	movq	%rax, %rcx
	xorq	%r12, %rcx
	subq	%rax, %rcx
	jmp	.Lhrdbfw_2333
	.p2align 4,,10
.Lhrdbfw_2338:
	movq	%rax, %r8
.Lhrdbfw_2333:
	testl	%r11d, %r11d
	je	.Lhrdbfw_2331
	leal	(%r9,%r8), %eax
	cmpl	%eax, %ebp
	je	.Lhrdbfw_2351
.Lhrdbfw_2331:
	movq	%rcx, %rax
	mulq	%rdi
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	addl	$48, %ecx
	movb	%cl, (%r8)
	movq	%rdx, %rcx
.Lhrdbfw_2332:
	leaq	-1(%r8), %rax
	cmpq	%r8, %rbx
	jne	.Lhrdbfw_2338
	testq	%rcx, %rcx
	jne	.Lhrdbfw_2328
	testq	%r12, %r12
	js	.Lhrdbfw_2334
.Lhrdbfw_2337:
	addq	$48, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_2350:
	leal	2(%r11), %eax
	cmpl	%eax, %r9d
	jnb	.Lhrdbfw_2329
	jmp	.Lhrdbfw_2328
	.p2align 4,,10
.Lhrdbfw_2351:
	movb	$46, (%r8)
	jmp	.Lhrdbfw_2332
	.p2align 4,,10
.Lhrdbfw_2334:
	leaq	1(%rbx,%rsi), %rdx
	movl	$92, %ecx
	.p2align 4,,10
.Lhrdbfw_2336:
	movzbl	(%r10), %eax
	cmpb	$46, %al
	je	.Lhrdbfw_2335
	movl	%ecx, %esi
	subl	%eax, %esi
	movb	%sil, (%r10)
.Lhrdbfw_2335:
	addq	$1, %r10
	cmpq	%rdx, %r10
	jne	.Lhrdbfw_2336
	jmp	.Lhrdbfw_2337
	.p2align 4,,15
	.globl	hrdbf_top
hrdbf_top:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.Lhrdbfw_2352
	movl	16(%rcx), %eax
	movq	$1, 24(%rcx)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rcx)
	movb	%al, 38(%rcx)
	xorl	%eax, %eax
.Lhrdbfw_2352:
	ret
	.p2align 4,,15
	.globl	hrdbf_skip
hrdbf_skip:
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2357
	testq	%rdx, %rdx
	je	.Lhrdbfw_2358
	jmp	hrdbf_skip.part.40
	.p2align 4,,10
.Lhrdbfw_2358:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_2357:
	movl	$6, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_get
hrdbf_get:
	movl	$85, %eax
	movb	$0, 56(%r8)
	movw	%ax, (%r8)
	movb	$0, 2(%r8)
	movq	$0, 8(%r8)
	movq	$0, 16(%r8)
	movl	$0, 40(%r8)
	movq	$0, 64(%r8)
	movb	$0, 24(%r8)
	movq	$0x000000000, 32(%r8)
	movq	$0, 48(%r8)
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2400
	testl	%edx, %edx
	je	.Lhrdbfw_2454
	movzwl	36(%rcx), %eax
	cmpl	%edx, %eax
	jb	.Lhrdbfw_2454
	leal	-1(%rdx), %r11d
	pushq	%rdi
	movq	%r11, %rax
	pushq	%rsi
	salq	$4, %rax
	pushq	%rbx
	addq	%rcx, %rax
	movzbl	75(%rax), %r9d
	movb	%r9b, (%r8)
	movzbl	76(%rax), %ebx
	movb	%bl, 1(%r8)
	movzbl	77(%rax), %r10d
	movb	%r10b, 2(%r8)
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	cmpq	%rsi, %rdx
	ja	.Lhrdbfw_2418
	movzwl	34(%rcx), %edi
	subq	$1, %rdx
	movzwl	78(%rax), %eax
	movq	(%rcx), %rsi
	imulq	%rdi, %rdx
	movzwl	32(%rcx), %edi
	addq	%rdi, %rax
	addq	%rdx, %rax
	addq	%rsi, %rax
	cmpb	$67, %r9b
	je	.Lhrdbfw_2458
	movl	%r9d, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbfw_2459
	cmpb	$77, %r9b
	movzbl	(%rax), %edx
	je	.Lhrdbfw_2460
	cmpb	$68, %r9b
	je	.Lhrdbfw_2461
	cmpb	$73, %r9b
	je	.Lhrdbfw_2462
	cmpb	$89, %r9b
	je	.Lhrdbfw_2384
	cmpb	$66, %r9b
	je	.Lhrdbfw_2463
	subl	$61, %r9d
	cmpb	$23, %r9b
	ja	.Lhrdbfw_2397
	movl	$8388617, %ecx
	btq	%r9, %rcx
	jnc	.Lhrdbfw_2397
	movl	(%rax), %edx
	xorl	%r9d, %r9d
	movl	4(%rax), %eax
	salq	$32, %rdx
	orq	%rax, %rdx
	movq	%rdx, 48(%r8)
	jmp	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2397:
	movl	%edx, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.Lhrdbfw_2398
	cmpb	$89, %al
	je	.Lhrdbfw_2398
	movl	%edx, %eax
	xorl	%r9d, %r9d
	andl	$-9, %eax
	cmpb	$102, %al
	je	.Lhrdbfw_2359
	subl	$32, %edx
	movl	$5, %r9d
	cmpb	$46, %dl
	ja	.Lhrdbfw_2359
	movabs	$70645769568257, %rax
	btq	%rdx, %rax
	jnc	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2418:
	xorl	%r9d, %r9d
.Lhrdbfw_2359:
	popq	%rbx
	movl	%r9d, %eax
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_2400:
	movl	$6, %r9d
	movl	%r9d, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_2454:
	xorl	%r9d, %r9d
	movl	%r9d, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_2458:
	movq	%rax, 8(%r8)
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2463:
	movsd	(%rax), %xmm2
	testl	%r10d, %r10d
	movapd	%xmm2, %xmm0
	je	.Lhrdbfw_2389
	movsd	.Lhrdbfw_C1(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_2390:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r10d, %eax
	jne	.Lhrdbfw_2390
.Lhrdbfw_2389:
	comisd	.Lhrdbfw_C62(%rip), %xmm0
	movb	$20, 1(%r8)
	ja	.Lhrdbfw_2391
	movsd	.Lhrdbfw_C63(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_2391
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_2464
	addsd	.Lhrdbfw_C21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
.Lhrdbfw_2396:
	movq	%rax, 16(%r8)
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2462:
	cmpb	$4, %bl
	movslq	(%rax), %rdx
	je	.Lhrdbfw_2465
.Lhrdbfw_2384:
	movq	(%rax), %rax
	testb	%r10b, %r10b
	movl	$20, %edx
	movq	%rax, 16(%r8)
	leal	21(%r10), %eax
	cmove	%edx, %eax
	xorl	%r9d, %r9d
	movb	%al, 1(%r8)
	jmp	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2459:
	popq	%rbx
	leaq	4(%r11), %rdx
	addq	$16, %r8
	popq	%rsi
	salq	$4, %rdx
	popq	%rdi
	leaq	(%rcx,%rdx), %rdx
	movq	%rax, %rcx
	jmp	hrdbf_number
	.p2align 4,,10
.Lhrdbfw_2398:
	movb	$1, 56(%r8)
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2460:
	xorl	%r9d, %r9d
	cmpb	$4, %bl
	jne	.Lhrdbfw_2365
	jmp	.Lhrdbfw_2466
	.p2align 4,,10
.Lhrdbfw_2468:
	movzbl	(%rax,%r9), %edx
.Lhrdbfw_2365:
	cmpb	$32, %dl
	movl	%r9d, %r10d
	jne	.Lhrdbfw_2467
	addq	$1, %r9
	cmpq	$10, %r9
	jne	.Lhrdbfw_2468
	jmp	.Lhrdbfw_2418
	.p2align 4,,10
.Lhrdbfw_2391:
	movb	$1, 24(%r8)
	xorl	%r9d, %r9d
	movsd	%xmm2, 32(%r8)
	jmp	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2461:
	leaq	1(%rax), %r10
	movl	%edx, %r9d
	addq	$8, %rax
	movq	%r10, %rcx
	jmp	.Lhrdbfw_2379
	.p2align 4,,10
.Lhrdbfw_2470:
	movzbl	(%rcx), %r9d
	addq	$1, %rcx
.Lhrdbfw_2379:
	cmpb	$32, %r9b
	jne	.Lhrdbfw_2469
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_2470
	jmp	.Lhrdbfw_2418
.Lhrdbfw_2467:
	leal	-48(%rdx), %r9d
	cmpb	$9, %r9b
	ja	.Lhrdbfw_2419
	leal	1(%r10), %ebx
	movl	$9, %r11d
	leaq	(%rax,%rbx), %r9
	subl	%r10d, %r11d
	xorl	%r10d, %r10d
	addq	%rbx, %r11
	addq	%rax, %r11
	jmp	.Lhrdbfw_2367
	.p2align 4,,10
.Lhrdbfw_2370:
	movzbl	(%r9), %edx
	addq	$1, %r9
	leal	-48(%rdx), %eax
	cmpb	$9, %al
	ja	.Lhrdbfw_2419
.Lhrdbfw_2367:
	leaq	(%r10,%r10,4), %rax
	subl	$48, %edx
	cmpq	%r11, %r9
	movslq	%edx, %rdx
	leaq	(%rdx,%rax,2), %r10
	jne	.Lhrdbfw_2370
.Lhrdbfw_2366:
	testq	%r10, %r10
	je	.Lhrdbfw_2418
	movzbl	(%rsi), %eax
	movq	56(%rcx), %r11
	leal	-48(%rax), %edx
	cmpb	$2, %dl
	jbe	.Lhrdbfw_2429
	cmpb	$-11, %al
	je	.Lhrdbfw_2429
	movq	%r11, %rax
	xorl	%r9d, %r9d
	shrq	$9, %rax
	cmpq	%rax, %r10
	ja	.Lhrdbfw_2359
	salq	$9, %r10
	cmpq	%r10, %r11
	jbe	.Lhrdbfw_2359
	movq	48(%rcx), %rdx
	movq	%r10, %rax
	.p2align 4,,10
.Lhrdbfw_2373:
	cmpb	$26, (%rdx,%rax)
	je	.Lhrdbfw_2374
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.Lhrdbfw_2373
.Lhrdbfw_2374:
	addq	%r10, %rdx
	subq	%r10, %rax
	xorl	%r9d, %r9d
	movq	%rdx, 8(%r8)
	movq	%rax, 64(%r8)
	jmp	.Lhrdbfw_2359
.Lhrdbfw_2419:
	movl	$5, %r9d
	jmp	.Lhrdbfw_2359
.Lhrdbfw_2465:
	movq	%rdx, 16(%r8)
	leal	11(%r10), %eax
	testb	%r10b, %r10b
	movl	$10, %edx
	cmove	%edx, %eax
	xorl	%r9d, %r9d
	movb	%al, 1(%r8)
	jmp	.Lhrdbfw_2359
.Lhrdbfw_2469:
	leal	-48(%rdx), %ecx
	cmpb	$9, %cl
	ja	.Lhrdbfw_2419
	leal	-48(%rdx), %ecx
	.p2align 4,,10
.Lhrdbfw_2380:
	movzbl	(%r10), %edx
	leal	-48(%rdx), %r9d
	cmpb	$9, %r9b
	ja	.Lhrdbfw_2419
	leal	(%rcx,%rcx,4), %ecx
	addq	$1, %r10
	leal	-48(%rdx,%rcx,2), %ecx
	cmpq	%rax, %r10
	jne	.Lhrdbfw_2380
	movl	$1374389535, %r9d
	movl	%ecx, %eax
	mull	%r9d
	shrl	$5, %edx
	movl	%edx, %eax
	movl	%edx, %r10d
	mull	%r9d
	movl	$5, %r9d
	shrl	$5, %edx
	imull	$100, %edx, %eax
	movl	%r10d, %edx
	imull	$100, %r10d, %r10d
	subl	%eax, %edx
	movl	%ecx, %eax
	subl	%r10d, %eax
	cmpl	$9999, %ecx
	movl	%eax, %r10d
	leal	-1(%rdx), %eax
	jbe	.Lhrdbfw_2359
	cmpl	$11, %eax
	ja	.Lhrdbfw_2359
	testl	%r10d, %r10d
	je	.Lhrdbfw_2359
	leaq	hrdbfw_local_days.1810(%rip), %r9
	cmpl	$2, %edx
	movzbl	(%r9,%rax), %r11d
	je	.Lhrdbfw_2471
.Lhrdbfw_2381:
	cmpl	%r11d, %r10d
	movl	$5, %r9d
	ja	.Lhrdbfw_2359
	movl	%ecx, 40(%r8)
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_2359
.Lhrdbfw_2466:
	movl	(%rax), %r10d
	jmp	.Lhrdbfw_2366
.Lhrdbfw_2429:
	cmpq	$511, %r11
	movl	$1, %r9d
	jbe	.Lhrdbfw_2359
	movq	48(%rcx), %rcx
	movl	$5, %r9d
	movzwl	6(%rcx), %eax
	rolw	$8, %ax
	testw	%ax, %ax
	movzwl	%ax, %ebx
	je	.Lhrdbfw_2359
	xorl	%edx, %edx
	movq	%r11, %rax
	divq	%rbx
	cmpq	%rax, %r10
	ja	.Lhrdbfw_2359
	movq	%r10, %rax
	imulq	%rbx, %rax
	cmpq	%rax, %r11
	jb	.Lhrdbfw_2419
	cmpq	$511, %rax
	jbe	.Lhrdbfw_2419
	subq	%rax, %r11
	cmpq	$7, %r11
	jbe	.Lhrdbfw_2359
	addq	%rcx, %rax
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_2412
	cmpb	$0, 1(%rax)
	jne	.Lhrdbfw_2412
	cmpb	$0, 2(%rax)
	jne	.Lhrdbfw_2412
	cmpb	$1, 3(%rax)
	jne	.Lhrdbfw_2412
	movl	4(%rax), %edx
	subq	$8, %r11
	bswap	%edx
	movl	%edx, %edx
	cmpq	%r11, %rdx
	ja	.Lhrdbfw_2419
	addq	$8, %rax
	movq	%rdx, 64(%r8)
	xorl	%r9d, %r9d
	movq	%rax, 8(%r8)
	jmp	.Lhrdbfw_2359
	.p2align 4,,10
.Lhrdbfw_2464:
	subsd	.Lhrdbfw_C21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
	jmp	.Lhrdbfw_2396
.Lhrdbfw_2471:
	movl	$-776530087, %edx
	movl	%ecx, %eax
	mull	%edx
	shrl	$13, %edx
	testb	$3, %dl
	movl	%edx, %r9d
	jne	.Lhrdbfw_2381
	movl	%edx, %eax
	movl	$100, %ebx
	xorl	%edx, %edx
	divl	%ebx
	testl	%edx, %edx
	jne	.Lhrdbfw_2382
	xorl	%edx, %edx
	movl	$400, %ebx
	movl	%r9d, %eax
	divl	%ebx
	testl	%edx, %edx
	jne	.Lhrdbfw_2381
.Lhrdbfw_2382:
	addl	$1, %r11d
	jmp	.Lhrdbfw_2381
.Lhrdbfw_2412:
	movl	$3, %r9d
	jmp	.Lhrdbfw_2359
	.p2align 4,,15
hrdbf_sort_compare:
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
	subq	$224, %rsp
	movl	48(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2511
	subl	$1, %eax
	movl	%r8d, 44(%rsp)
	movq	%rcx, %rbx
	movl	%edx, %r12d
	leaq	4(%r9,%rax,4), %rax
	movq	24(%rcx), %rdi
	movq	%r9, %rsi
	movq	%rax, 32(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 56(%rsp)
	leaq	144(%rsp), %rax
	movq	%rax, 48(%rsp)
	jmp	.Lhrdbfw_2491
	.p2align 4,,10
.Lhrdbfw_2513:
	movq	160(%rsp), %rax
	cmpq	%rax, 80(%rsp)
	jl	.Lhrdbfw_2496
	setg	%al
	movzbl	%al, %eax
.Lhrdbfw_2489:
	testl	%eax, %eax
	jne	.Lhrdbfw_2486
.Lhrdbfw_2481:
	addq	$4, %rsi
	cmpq	32(%rsp), %rsi
	je	.Lhrdbfw_2511
.Lhrdbfw_2491:
	movzwl	(%rsi), %edx
	movq	%rbx, %rcx
	movq	%r12, 24(%rbx)
	movq	56(%rsp), %r8
	call	hrdbf_get
	movq	%rdi, 24(%rbx)
	testl	%eax, %eax
	jne	.Lhrdbfw_2476
	movl	44(%rsp), %eax
	movq	%rbx, %rcx
	movzwl	(%rsi), %edx
	movq	48(%rsp), %r8
	movq	%rax, 24(%rbx)
	call	hrdbf_get
	movq	%rdi, 24(%rbx)
	testl	%eax, %eax
	jne	.Lhrdbfw_2476
	movzbl	64(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbfw_2512
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbfw_2513
	cmpb	$68, %al
	je	.Lhrdbfw_2514
	cmpb	$76, %al
	jne	.Lhrdbfw_2476
	movzbl	200(%rsp), %eax
	cmpb	%al, 120(%rsp)
	jb	.Lhrdbfw_2496
.Lhrdbfw_2510:
	seta	%al
	movzbl	%al, %eax
	jmp	.Lhrdbfw_2489
	.p2align 4,,10
.Lhrdbfw_2512:
	movzbl	65(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_2481
	movq	72(%rsp), %r14
	xorl	%eax, %eax
	movq	152(%rsp), %r13
	movzbl	3(%rsi), %r11d
	jmp	.Lhrdbfw_2487
	.p2align 4,,10
.Lhrdbfw_2485:
	addq	$1, %rax
	cmpl	%eax, %r10d
	jbe	.Lhrdbfw_2481
.Lhrdbfw_2487:
	movzbl	(%r14,%rax), %r9d
	testb	%r11b, %r11b
	movzbl	0(%r13,%rax), %r8d
	movl	%r9d, %ecx
	movl	%r8d, %edx
	je	.Lhrdbfw_2482
	leal	-97(%r9), %r15d
	cmpb	$25, %r15b
	ja	.Lhrdbfw_2483
	subl	$32, %ecx
	movzbl	%cl, %r9d
.Lhrdbfw_2483:
	leal	-97(%rdx), %ecx
	cmpb	$25, %cl
	ja	.Lhrdbfw_2482
	subl	$32, %edx
	movzbl	%dl, %r8d
.Lhrdbfw_2482:
	cmpl	%r8d, %r9d
	je	.Lhrdbfw_2485
	sbbl	%eax, %eax
	orl	$1, %eax
.Lhrdbfw_2486:
	cmpb	$0, 2(%rsi)
	je	.Lhrdbfw_2472
	negl	%eax
.Lhrdbfw_2472:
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
.Lhrdbfw_2514:
	movl	184(%rsp), %eax
	cmpl	%eax, 104(%rsp)
	jnb	.Lhrdbfw_2510
	.p2align 4,,10
.Lhrdbfw_2496:
	movl	$-1, %eax
	jmp	.Lhrdbfw_2486
	.p2align 4,,10
.Lhrdbfw_2476:
	movq	56(%rbp), %rax
	movl	$0, (%rax)
.Lhrdbfw_2511:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2472
	.p2align 4,,15
	.globl	hrdbf_deleted
hrdbf_deleted:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.Lhrdbfw_2515
	movq	24(%rcx), %rax
	xorl	%r8d, %r8d
	movl	16(%rcx), %r9d
	cmpq	%r9, %rax
	ja	.Lhrdbfw_2517
	movzwl	34(%rcx), %r8d
	subq	$1, %rax
	imulq	%r8, %rax
	movzwl	32(%rcx), %r8d
	addq	(%rcx), %rax
	cmpb	$42, (%rax,%r8)
	sete	%r8b
.Lhrdbfw_2517:
	movb	%r8b, (%rdx)
	xorl	%eax, %eax
.Lhrdbfw_2515:
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C64:

.byte 39,32,110,117,109,101,114,105,99,32,99,111,110,116,101,110,116,32,111,118,101,114,102,108,111,119,115,32,105,110,116,54,52,0
	.align 8
.Lhrdbfw_C65:

.byte 39,32,99,111,110,116,101,110,116,32,105,115,32,110,111,116,32,118,97,108,105,100,32,102,111,114,32,105,116,115,32,116,121,112,101,0
.Lhrdbfw_C66:

.byte 118,101,114,115,105,111,110,32,98,121,116,101,32,48,120,0
	.align 8
.Lhrdbfw_C67:

.byte 32,105,115,32,110,111,116,32,48,120,48,51,32,40,100,66,65,83,69,32,73,73,73,32,116,97,98,108,101,32,119,105,116,104,111,117,116,32,109,101,109,111,59,32,48,120,56,51,47,48,120,70,53,32,99,97,114,114,121,32,97,32,109,101,109,111,32,102,105,108,101,41,0
.Lhrdbfw_C68:

.byte 105,110,118,97,108,105,100,32,70,80,84,32,104,101,97,100,101,114,0
	.align 8
.Lhrdbfw_C69:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,86,70,80,32,116,97,98,108,101,32,102,108,97,103,115,32,40,68,66,67,32,111,114,32,111,116,104,101,114,41,0
.Lhrdbfw_C70:

.byte 105,109,112,108,97,117,115,105,98,108,101,32,104,101,97,100,101,114,32,108,101,110,103,116,104,32,0
.Lhrdbfw_C71:

.byte 32,111,114,32,114,101,99,111,114,100,32,108,101,110,103,116,104,32,0
.Lhrdbfw_C72:

.byte 32,102,111,114,32,102,105,108,101,32,115,105,122,101,32,0
.Lhrdbfw_C73:

.byte 102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,32,0
	.align 8
.Lhrdbfw_C74:

.byte 32,116,114,117,110,99,97,116,101,100,32,98,101,102,111,114,101,32,101,110,100,32,111,102,32,104,101,97,100,101,114,0
	.align 8
.Lhrdbfw_C75:

.byte 109,111,114,101,32,116,104,97,110,32,50,48,52,54,32,102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,0
.Lhrdbfw_C76:

.byte 32,104,97,115,32,97,110,32,101,109,112,116,121,32,110,97,109,101,0
	.align 8
.Lhrdbfw_C77:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,86,70,80,32,102,105,101,108,100,32,102,108,97,103,115,32,111,114,32,111,102,102,115,101,116,0
	.align 8
.Lhrdbfw_C78:

.byte 86,70,80,32,109,101,109,111,32,114,101,113,117,105,114,101,115,32,70,80,84,32,97,110,100,32,102,111,117,114,45,98,121,116,101,32,112,111,105,110,116,101,114,0
	.align 8
.Lhrdbfw_C79:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,86,70,80,32,105,110,116,101,103,101,114,32,108,97,121,111,117,116,0
.Lhrdbfw_C80:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,86,70,80,32,102,105,101,108,100,32,116,121,112,101,0
.Lhrdbfw_C81:

.byte 102,105,101,108,100,32,39,0
.Lhrdbfw_C82:

.byte 39,32,104,97,115,32,122,101,114,111,32,119,105,100,116,104,0
.Lhrdbfw_C83:

.byte 67,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C84:

.byte 39,32,100,101,99,108,97,114,101,115,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C85:

.byte 78,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C86:

.byte 39,32,119,105,100,116,104,32,0
.Lhrdbfw_C87:

.byte 32,47,32,100,101,99,105,109,97,108,115,32,0
.Lhrdbfw_C88:

.byte 32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,0
.Lhrdbfw_C89:

.byte 70,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C90:

.byte 76,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C91:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,49,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C92:

.byte 68,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C93:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,56,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C94:

.byte 77,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C95:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,52,32,111,114,32,49,48,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
	.align 8
.Lhrdbfw_C96:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,86,70,80,32,99,117,114,114,101,110,99,121,32,108,97,121,111,117,116,0
.Lhrdbfw_C97:

.byte 73,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C98:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,52,32,111,114,32,56,32,119,105,116,104,32,110,111,32,109,111,114,101,32,116,104,97,110,32,49,55,32,100,101,99,105,109,97,108,115,32,40,98,105,110,97,114,121,32,105,110,116,101,103,101,114,41,0
.Lhrdbfw_C99:

.byte 66,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C100:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,56,32,119,105,116,104,32,110,111,32,109,111,114,101,32,116,104,97,110,32,49,55,32,100,101,99,105,109,97,108,115,32,40,73,69,69,69,32,100,111,117,98,108,101,41,0
.Lhrdbfw_C101:

.byte 116,105,109,101,115,116,97,109,112,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C102:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,56,32,40,74,117,108,105,97,110,32,100,97,121,32,112,108,117,115,32,109,105,108,108,105,115,101,99,111,110,100,115,41,0
	.align 8
.Lhrdbfw_C103:

.byte 109,111,100,105,102,105,99,97,116,105,111,110,32,115,116,97,109,112,32,109,117,115,116,32,104,97,118,101,32,119,105,100,116,104,32,56,44,32,100,101,99,105,109,97,108,115,32,48,32,97,110,100,32,102,108,97,103,32,52,0
.Lhrdbfw_C104:

.byte 39,32,104,97,115,32,117,110,115,117,112,112,111,114,116,101,100,32,116,121,112,101,32,39,0
	.align 8
.Lhrdbfw_C105:

.byte 39,32,40,111,110,108,121,32,67,47,78,47,68,47,76,47,70,47,73,47,66,47,64,47,84,47,61,44,32,110,111,32,109,101,109,111,41,0
	.align 8
.Lhrdbfw_C106:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,101,120,99,101,101,100,32,116,104,101,32,54,53,53,51,53,32,114,101,99,111,114,100,32,108,105,109,105,116,0
	.align 8
.Lhrdbfw_C107:

.byte 102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,110,111,116,32,116,101,114,109,105,110,97,116,101,100,32,98,121,32,48,120,48,68,0
.Lhrdbfw_C108:

.byte 116,97,98,108,101,32,100,101,99,108,97,114,101,115,32,110,111,32,102,105,101,108,100,115,0
	.align 8
.Lhrdbfw_C109:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,112,108,117,115,32,100,101,108,101,116,101,32,102,108,97,103,32,115,117,109,32,116,111,32,0
.Lhrdbfw_C110:

.byte 32,98,117,116,32,104,101,97,100,101,114,32,114,101,99,111,114,100,32,108,101,110,103,116,104,32,105,115,32,0
	.align 8
.Lhrdbfw_C111:

.byte 86,70,80,32,114,101,113,117,105,114,101,115,32,50,54,51,45,98,121,116,101,32,98,97,99,107,108,105,110,107,32,97,114,101,97,0
	.align 8
.Lhrdbfw_C112:

.byte 110,111,110,122,101,114,111,32,98,121,116,101,32,98,101,116,119,101,101,110,32,102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,97,110,100,32,104,101,97,100,101,114,32,101,110,100,0
.Lhrdbfw_C113:

.byte 104,101,97,100,101,114,32,114,101,99,111,114,100,32,99,111,117,110,116,32,0
.Lhrdbfw_C114:

.byte 32,101,120,99,101,101,100,115,32,116,104,101,32,0
.Lhrdbfw_C115:

.byte 32,114,101,99,111,114,100,115,32,112,104,121,115,105,99,97,108,108,121,32,112,114,101,115,101,110,116,0
	.align 8
.Lhrdbfw_C116:

.byte 117,110,101,120,112,101,99,116,101,100,32,116,114,97,105,108,105,110,103,32,98,121,116,101,115,32,97,102,116,101,114,32,116,104,101,32,108,97,115,116,32,114,101,99,111,114,100,32,40,110,111,32,48,120,49,65,32,116,101,114,109,105,110,97,116,111,114,41,0
.Lhrdbfw_C117:

.byte 114,101,99,111,114,100,32,0
.Lhrdbfw_C118:

.byte 32,104,97,115,32,100,101,108,101,116,101,32,102,108,97,103,32,48,120,0
.Lhrdbfw_C119:

.byte 32,40,101,120,112,101,99,116,101,100,32,115,112,97,99,101,32,111,114,32,39,42,39,41,0
.Lhrdbfw_C120:

.byte 32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C121:

.byte 32,40,108,111,103,105,99,97,108,32,98,121,116,101,32,109,117,115,116,32,98,101,32,84,47,70,47,89,47,78,47,63,47,115,112,97,99,101,41,0
.Lhrdbfw_C122:

.byte 32,105,110,115,105,100,101,32,97,32,100,101,108,101,116,101,100,32,114,101,99,111,114,100,0
.Lhrdbfw_C123:

.byte 100,117,112,108,105,99,97,116,101,32,102,105,101,108,100,32,110,97,109,101,32,39,0
.Lhrdbfw_C124:

.byte 39,0
	.text
	.p2align 4,,15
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
	subq	$160, %rsp
	cmpq	$32, %r8
	movq	%r8, 32(%rbp)
	movb	$0, 32800(%rcx)
	movb	$0, hrdbf_open_tmp+32800(%rip)
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, hrdbf_open_tmp+8(%rip)
	movl	$0, hrdbf_open_tmp+16(%rip)
	movq	$0, hrdbf_open_tmp+24(%rip)
	movq	$0, hrdbf_open_tmp+48(%rip)
	movq	$0, hrdbf_open_tmp+56(%rip)
	movl	$16842752, hrdbf_open_tmp+36(%rip)
	movb	$0, hrdbf_open_tmp+40(%rip)
	jbe	.Lhrdbfw_2700
	movzbl	(%rdx), %eax
	movq	%rdx, %rdi
	leal	-48(%rax), %edx
	cmpb	$2, %dl
	jbe	.Lhrdbfw_2523
	cmpb	$3, %al
	je	.Lhrdbfw_2523
	cmpb	$-125, %al
	setne	%r8b
	cmpb	$-11, %al
	setne	%cl
	testb	%cl, %r8b
	jne	.Lhrdbfw_2606
	testq	%r9, %r9
	je	.Lhrdbfw_2606
.Lhrdbfw_2523:
	cmpb	$-11, %al
	sete	%cl
	cmpb	$2, %dl
	jbe	.Lhrdbfw_2607
	testb	%cl, %cl
	jne	.Lhrdbfw_2607
.Lhrdbfw_2525:
	movq	48(%rbp), %rax
	movq	%r9, hrdbf_open_tmp+48(%rip)
	movq	%rax, hrdbf_open_tmp+56(%rip)
	movzwl	8(%rdi), %eax
	movw	%ax, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rdi), %ecx
	cmpw	$32, %ax
	movw	%cx, hrdbf_open_tmp+34(%rip)
	movl	4(%rdi), %esi
	movw	%cx, 46(%rsp)
	movl	%ecx, 40(%rsp)
	movl	%esi, 56(%rsp)
	movl	%esi, hrdbf_open_tmp+16(%rip)
	jbe	.Lhrdbfw_2531
	testl	%ecx, %ecx
	movq	%rax, 48(%rsp)
	je	.Lhrdbfw_2531
	cmpq	32(%rbp), %rax
	ja	.Lhrdbfw_2531
	movq	48(%rsp), %rax
	leaq	32(%rdi), %r12
	movl	$1, 60(%rsp)
	movq	$32, 72(%rsp)
	movq	%r9, 40(%rbp)
	subq	$32, %rax
	andq	$-32, %rax
	addq	$32, %rax
	movq	%rax, 32(%rsp)
.Lhrdbfw_2578:
	cmpb	$13, (%r12)
	je	.Lhrdbfw_2701
	movq	32(%rsp), %rsi
	cmpq	%rsi, 72(%rsp)
	je	.Lhrdbfw_2702
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.Lhrdbfw_2703
	leal	1(%rax), %esi
	movq	%rax, %r10
	movzwl	%ax, %r15d
	movq	%rax, 64(%rsp)
	salq	$4, %r10
	movw	%si, hrdbf_open_tmp+36(%rip)
	leaq	hrdbf_open_tmp(%rip), %rax
	leaq	(%rax,%r10), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_2539:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 64(%rcx,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_2539
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rcx
	salq	$4, %rax
	movzbl	(%rcx,%rax), %r13d
	testb	%r13b, %r13b
	je	.Lhrdbfw_2540
	movq	64(%rsp), %r9
	xorl	%r11d, %r11d
	movzwl	%si, %esi
	xorl	%r8d, %r8d
	leaq	75(%rcx), %rax
	addl	$1, %r11d
	leaq	65(%rcx,%r10), %r14
	addq	%rax, %r10
	negq	%r9
	salq	$4, %r9
	cmpl	%esi, %r11d
	jnb	.Lhrdbfw_2704
.Lhrdbfw_2603:
	movq	%r14, %rax
	movl	%r13d, %edx
	jmp	.Lhrdbfw_2544
	.p2align 4,,10
.Lhrdbfw_2706:
	movzbl	(%rax), %edx
	addq	$1, %rax
.Lhrdbfw_2544:
	leaq	(%r9,%rax), %rcx
	cmpb	%dl, -1(%rcx,%r8)
	jne	.Lhrdbfw_2705
	cmpq	%rax, %r10
	jne	.Lhrdbfw_2706
	leaq	.Lhrdbfw_C123(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C124(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2607:
	cmpb	$-125, %al
	je	.Lhrdbfw_2527
	testb	%cl, %cl
	jne	.Lhrdbfw_2527
	movzbl	28(%rdi), %eax
	testb	$2, %al
	je	.Lhrdbfw_2528
.Lhrdbfw_2527:
	testq	%r9, %r9
	je	.Lhrdbfw_2529
	cmpq	$511, 48(%rbp)
	jbe	.Lhrdbfw_2529
	cmpb	$0, 6(%r9)
	jne	.Lhrdbfw_2530
	cmpb	$0, 7(%r9)
	je	.Lhrdbfw_2529
.Lhrdbfw_2530:
	cmpb	$2, %dl
	ja	.Lhrdbfw_2525
	movzbl	28(%rdi), %eax
.Lhrdbfw_2528:
	testb	$-4, %al
	je	.Lhrdbfw_2525
	leaq	.Lhrdbfw_C69(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$3, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2531:
	leaq	.Lhrdbfw_C70(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C71(%rip), %rdx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C72(%rip), %rdx
	call	hrdbfw_local_dcat
	movq	32(%rbp), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	movl	$1, %eax
.Lhrdbfw_2520:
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
.Lhrdbfw_2705:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%esi, %r11d
	jb	.Lhrdbfw_2603
.Lhrdbfw_2704:
	movzbl	11(%r12), %ecx
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	addq	%rsi, %rax
	movzwl	60(%rsp), %esi
	movb	%cl, 11(%rax)
	movzbl	16(%r12), %edx
	movb	%dl, 12(%rax)
	movzbl	17(%r12), %r8d
	movw	%si, 14(%rax)
	movb	%r8b, 13(%rax)
	movzbl	(%rdi), %eax
	leal	-48(%rax), %r9d
	cmpb	$2, %r9b
	ja	.Lhrdbfw_2545
	subl	$49, %eax
	movzbl	18(%r12), %r10d
	cmpb	$1, %al
	ja	.Lhrdbfw_2546
	cmpb	$73, %cl
	jne	.Lhrdbfw_2546
	cmpb	$12, %r10b
	jne	.Lhrdbfw_2546
	cmpb	$0, 23(%r12)
	jne	.Lhrdbfw_2547
.Lhrdbfw_2548:
	leaq	.Lhrdbfw_C77(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$3, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2700:
	leaq	.Lhrdbfw_C30(%rip), %rdx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2606:
	leaq	.Lhrdbfw_C66(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movzbl	(%rdi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C67(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	$2, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2529:
	leaq	.Lhrdbfw_C68(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2546:
	testb	%r10b, %r10b
	jne	.Lhrdbfw_2548
	movl	60(%rsp), %eax
	cmpl	%eax, 12(%r12)
	jne	.Lhrdbfw_2548
	cmpb	$77, %cl
	je	.Lhrdbfw_2707
	cmpb	$73, %cl
	je	.Lhrdbfw_2601
	cmpb	$64, %cl
	je	.Lhrdbfw_2609
	cmpb	$61, %cl
	jne	.Lhrdbfw_2545
.Lhrdbfw_2609:
	leaq	.Lhrdbfw_C80(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$3, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2545:
	testb	%dl, %dl
	je	.Lhrdbfw_2600
	cmpb	$67, %cl
	je	.Lhrdbfw_2708
	cmpb	$78, %cl
	je	.Lhrdbfw_2709
	cmpb	$70, %cl
	jne	.Lhrdbfw_2561
	cmpb	%r8b, %dl
	jbe	.Lhrdbfw_2611
	cmpb	$17, %r8b
	jbe	.Lhrdbfw_2558
.Lhrdbfw_2611:
	leaq	.Lhrdbfw_C89(%rip), %rdx
.Lhrdbfw_2699:
	leaq	hrdbf_open_tmp(%rip), %rdi
	movq	%rbx, %rcx
	movq	%r15, %rsi
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	addq	$4, %rsi
	movq	%rbx, %rcx
	salq	$4, %rsi
	addq	%rdi, %rsi
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rdi, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C86(%rip), %rdx
	call	hrdbfw_local_dcat
	movzbl	12(%rsi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C87(%rip), %rdx
	call	hrdbfw_local_dcat
	movzbl	13(%rsi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C88(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$4, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2708:
	testb	%r8b, %r8b
	jne	.Lhrdbfw_2710
.Lhrdbfw_2558:
	addl	%edx, 60(%rsp)
	movl	60(%rsp), %eax
	cmpl	$65535, %eax
	ja	.Lhrdbfw_2711
	addq	$32, 72(%rsp)
	addq	$32, %r12
	movq	72(%rsp), %rax
	cmpq	%rax, 48(%rsp)
	ja	.Lhrdbfw_2578
	leaq	.Lhrdbfw_C107(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2709:
	cmpb	%r8b, %dl
	jbe	.Lhrdbfw_2610
	cmpb	$17, %r8b
	jbe	.Lhrdbfw_2558
.Lhrdbfw_2610:
	leaq	.Lhrdbfw_C85(%rip), %rdx
	jmp	.Lhrdbfw_2699
	.p2align 4,,10
.Lhrdbfw_2707:
	testb	$2, 28(%rdi)
	je	.Lhrdbfw_2608
	cmpb	$4, %dl
	jne	.Lhrdbfw_2608
	cmpq	$0, 40(%rbp)
	je	.Lhrdbfw_2696
.Lhrdbfw_2602:
	cmpb	$4, %dl
	setne	%cl
	cmpb	$10, %dl
	setne	%al
	testb	%al, %cl
	jne	.Lhrdbfw_2612
	testb	%r8b, %r8b
	je	.Lhrdbfw_2558
.Lhrdbfw_2612:
	leaq	.Lhrdbfw_C94(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C95(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2547:
	movl	60(%rsp), %eax
	cmpl	%eax, 12(%r12)
	jne	.Lhrdbfw_2548
.Lhrdbfw_2601:
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$4, 12(%rsi,%rax)
	jne	.Lhrdbfw_2712
	testb	%dl, %dl
	je	.Lhrdbfw_2600
.Lhrdbfw_2564:
	cmpq	$0, 40(%rbp)
	je	.Lhrdbfw_2565
	cmpb	$77, %cl
	je	.Lhrdbfw_2602
.Lhrdbfw_2565:
	cmpb	$89, %cl
	jne	.Lhrdbfw_2567
	cmpb	$2, %r9b
	jbe	.Lhrdbfw_2713
.Lhrdbfw_2567:
	cmpb	$73, %cl
	jne	.Lhrdbfw_2568
	leal	-4(%rdx), %eax
	testb	$-5, %al
	jne	.Lhrdbfw_2613
	cmpb	$17, %r8b
	jbe	.Lhrdbfw_2558
.Lhrdbfw_2613:
	leaq	.Lhrdbfw_C97(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C98(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2561:
	cmpb	$76, %cl
	jne	.Lhrdbfw_2563
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$1, 12(%rsi,%rax)
	je	.Lhrdbfw_2558
	leaq	.Lhrdbfw_C90(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C91(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2563:
	cmpb	$68, %cl
	jne	.Lhrdbfw_2564
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$8, 12(%rsi,%rax)
	je	.Lhrdbfw_2558
	leaq	.Lhrdbfw_C92(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C93(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2702:
	leaq	.Lhrdbfw_C73(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbx, %rcx
	leaq	1(%rax), %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C74(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2703:
	leaq	.Lhrdbfw_C75(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$4, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2701:
	cmpw	$0, hrdbf_open_tmp+36(%rip)
	je	.Lhrdbfw_2714
	movl	60(%rsp), %esi
	cmpl	%esi, 40(%rsp)
	jne	.Lhrdbfw_2715
	movq	72(%rsp), %rax
	leaq	1(%rax), %rdx
	movzbl	(%rdi), %eax
	subl	$48, %eax
	cmpb	$2, %al
	ja	.Lhrdbfw_2580
	movq	48(%rsp), %rax
	subq	%rdx, %rax
	cmpq	$263, %rax
	jne	.Lhrdbfw_2716
.Lhrdbfw_2580:
	movq	48(%rsp), %rsi
	cmpq	%rdx, %rsi
	jbe	.Lhrdbfw_2583
	movq	72(%rsp), %rax
	addq	$2, %rax
	cmpb	$0, (%rdi,%rdx)
	jne	.Lhrdbfw_2581
	leaq	(%rdi,%rsi), %rdx
	addq	%rdi, %rax
	jmp	.Lhrdbfw_2584
.Lhrdbfw_2582:
	addq	$1, %rax
	cmpb	$0, -1(%rax)
	jne	.Lhrdbfw_2581
.Lhrdbfw_2584:
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2582
.Lhrdbfw_2583:
	movl	56(%rsp), %r8d
	xorl	%edx, %edx
	movzwl	46(%rsp), %ecx
	movq	32(%rbp), %rax
	subq	48(%rsp), %rax
	divq	%rcx
	cmpq	%rax, %r8
	ja	.Lhrdbfw_2717
	movq	%r8, %rax
	imulq	%rcx, %rax
	addq	48(%rsp), %rax
	cmpq	%rax, 32(%rbp)
	je	.Lhrdbfw_2586
	movq	32(%rbp), %rdx
	subq	%rax, %rdx
	subq	$1, %rdx
	jne	.Lhrdbfw_2587
	cmpb	$26, (%rdi,%rax)
	je	.Lhrdbfw_2586
.Lhrdbfw_2587:
	leaq	.Lhrdbfw_C116(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2696:
	leaq	.Lhrdbfw_C81(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rdi
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rdi, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C104(%rip), %rdx
	call	hrdbfw_local_dcat
	movq	%r15, %rax
	movb	$0, 81(%rsp)
	addq	$4, %rax
	salq	$4, %rax
	movzbl	11(%rdi,%rax), %eax
	movb	%al, 80(%rsp)
	subl	$32, %eax
	cmpb	$94, %al
	jbe	.Lhrdbfw_2576
	movb	$63, 80(%rsp)
.Lhrdbfw_2576:
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	leaq	.Lhrdbfw_C105(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2540:
	leaq	.Lhrdbfw_C73(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C76(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2600:
	leaq	.Lhrdbfw_C81(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C82(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2568:
	cmpb	$66, %cl
	jne	.Lhrdbfw_2570
	cmpb	$17, %r8b
	ja	.Lhrdbfw_2614
	cmpb	$8, %dl
	je	.Lhrdbfw_2558
.Lhrdbfw_2614:
	leaq	.Lhrdbfw_C99(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C100(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2570:
	cmpb	$64, %cl
	je	.Lhrdbfw_2615
	cmpb	$84, %cl
	jne	.Lhrdbfw_2572
.Lhrdbfw_2615:
	cmpb	$8, %dl
	je	.Lhrdbfw_2558
	leaq	.Lhrdbfw_C101(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C102(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2711:
	leaq	.Lhrdbfw_C106(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$4, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2710:
	leaq	.Lhrdbfw_C83(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C84(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2713:
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$1032, 12(%rsi,%rax)
	je	.Lhrdbfw_2558
	leaq	.Lhrdbfw_C96(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$3, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2572:
	cmpb	$61, %cl
	jne	.Lhrdbfw_2696
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$8, 12(%rsi,%rax)
	jne	.Lhrdbfw_2575
	cmpb	$4, 18(%r12)
	je	.Lhrdbfw_2558
.Lhrdbfw_2575:
	leaq	.Lhrdbfw_C103(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
	.p2align 4,,10
.Lhrdbfw_2715:
	leaq	.Lhrdbfw_C109(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	60(%rsp), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C110(%rip), %rdx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2581:
	leaq	.Lhrdbfw_C112(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2714:
	leaq	.Lhrdbfw_C108(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2608:
	leaq	.Lhrdbfw_C78(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2716:
	leaq	.Lhrdbfw_C111(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2712:
	leaq	.Lhrdbfw_C79(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	$3, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2586:
	movq	32(%rbp), %rax
	movq	%rdi, hrdbf_open_tmp(%rip)
	leaq	hrdbf_open_tmp(%rip), %r15
	cmpl	$0, 56(%rsp)
	movb	$1, hrdbf_open_tmp+40(%rip)
	leaq	80(%rsp), %r14
	movl	hrdbf_open_tmp+16(%rip), %edx
	movq	$1, hrdbf_open_tmp+24(%rip)
	movzwl	hrdbf_open_tmp+32(%rip), %ecx
	movq	%rax, hrdbf_open_tmp+8(%rip)
	sete	%al
	xorl	%esi, %esi
	movb	%al, hrdbf_open_tmp+39(%rip)
	movb	%al, hrdbf_open_tmp+38(%rip)
.Lhrdbfw_2588:
	movl	%edx, %eax
	cmpq	%rsi, %rax
	jbe	.Lhrdbfw_2718
	movzwl	hrdbf_open_tmp+34(%rip), %eax
	movzwl	%cx, %r8d
	imulq	%rsi, %rax
	addq	$1, %rsi
	addq	%rdi, %rax
	movzbl	(%rax,%r8), %r12d
	cmpb	$32, %r12b
	je	.Lhrdbfw_2589
	cmpb	$42, %r12b
	jne	.Lhrdbfw_2719
.Lhrdbfw_2589:
	cmpw	$0, hrdbf_open_tmp+36(%rip)
	movq	%rsi, hrdbf_open_tmp+24(%rip)
	movl	$1, %r13d
	jne	.Lhrdbfw_2590
	jmp	.Lhrdbfw_2588
	.p2align 4,,10
.Lhrdbfw_2591:
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	addl	$1, %r13d
	cmpl	%r13d, %eax
	jb	.Lhrdbfw_2720
.Lhrdbfw_2590:
	leaq	hrdbf_open_tmp(%rip), %rcx
	movq	%r14, %r8
	movl	%r13d, %edx
	call	hrdbf_get
	testl	%eax, %eax
	je	.Lhrdbfw_2591
	leaq	.Lhrdbfw_C117(%rip), %rdx
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	hrdbfw_local_dset
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leal	-1(%r13), %esi
	leaq	.Lhrdbfw_C120(%rip), %rdx
	addq	$4, %rsi
	call	hrdbfw_local_dcat
	salq	$4, %rsi
	movq	%rbx, %rcx
	addq	%r15, %rsi
	movq	%rsi, %rdx
	call	hrdbfw_local_dname
	movl	72(%rsp), %eax
	leaq	.Lhrdbfw_C65(%rip), %rcx
	leaq	.Lhrdbfw_C64(%rip), %rdx
	cmpl	$4, %eax
	cmovne	%rcx, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	cmpb	$76, 11(%rsi)
	movl	72(%rsp), %eax
	je	.Lhrdbfw_2721
.Lhrdbfw_2593:
	cmpb	$42, %r12b
	jne	.Lhrdbfw_2520
	leaq	.Lhrdbfw_C122(%rip), %rdx
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	hrdbfw_local_dcat
	movl	72(%rsp), %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2718:
	cmpb	$0, hrdbf_open_tmp+40(%rip)
	je	.Lhrdbfw_2596
	movq	$1, hrdbf_open_tmp+24(%rip)
	testl	%edx, %edx
	sete	%al
	movb	%al, hrdbf_open_tmp+39(%rip)
	movb	%al, hrdbf_open_tmp+38(%rip)
.Lhrdbfw_2596:
	movq	hrdbf_open_tmp(%rip), %rax
	movl	%edx, 16(%rbx)
	leaq	hrdbf_open_tmp(%rip), %rdx
	xorl	%r8d, %r8d
	movw	%cx, 32(%rbx)
	movq	%rax, (%rbx)
	movq	hrdbf_open_tmp+8(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	hrdbf_open_tmp+24(%rip), %rax
	movq	%rax, 24(%rbx)
	movzwl	hrdbf_open_tmp+34(%rip), %eax
	movw	%ax, 34(%rbx)
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movw	%ax, 36(%rbx)
	movzbl	hrdbf_open_tmp+38(%rip), %eax
	movzwl	hrdbf_open_tmp+36(%rip), %r9d
	movb	%al, 38(%rbx)
	movzbl	hrdbf_open_tmp+39(%rip), %eax
	movb	%al, 39(%rbx)
	movq	hrdbf_open_tmp+48(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	hrdbf_open_tmp+56(%rip), %rax
	movq	%rax, 56(%rbx)
	movl	$75, %eax
.Lhrdbfw_2597:
	cmpl	%r8d, %r9d
	jbe	.Lhrdbfw_2722
	leaq	-11(%rax), %rcx
.Lhrdbfw_2598:
	movzbl	(%r15,%rcx), %r10d
	movb	%r10b, (%rbx,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_2598
	movzbl	75(%rdx), %ecx
	addl	$1, %r8d
	addq	$16, %rdx
	movb	%cl, (%rbx,%rax)
	movzbl	60(%rdx), %ecx
	movb	%cl, 1(%rbx,%rax)
	movzbl	61(%rdx), %ecx
	movb	%cl, 2(%rbx,%rax)
	movzwl	62(%rdx), %ecx
	movw	%cx, 3(%rbx,%rax)
	addq	$16, %rax
	jmp	.Lhrdbfw_2597
.Lhrdbfw_2720:
	movl	hrdbf_open_tmp+16(%rip), %edx
	movzwl	hrdbf_open_tmp+32(%rip), %ecx
	jmp	.Lhrdbfw_2588
.Lhrdbfw_2717:
	leaq	.Lhrdbfw_C113(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movl	hrdbf_open_tmp+16(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C114(%rip), %rdx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+32(%rip), %eax
	xorl	%edx, %edx
	movq	32(%rbp), %rdi
	movzwl	hrdbf_open_tmp+34(%rip), %ecx
	subq	%rax, %rdi
	movq	%rdi, %rax
	divq	%rcx
	movq	%rbx, %rcx
	movq	%rax, %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C115(%rip), %rdx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2722:
	movb	$0, 32800(%rbx)
	xorl	%eax, %eax
	movb	$1, 40(%rbx)
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2719:
	leaq	.Lhrdbfw_C117(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	%rbx, %rcx
	movq	%rsi, %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C118(%rip), %rdx
	call	hrdbfw_local_dcat
	movzbl	%r12b, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C119(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbfw_2520
.Lhrdbfw_2721:
	leaq	.Lhrdbfw_C121(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	72(%rsp), %eax
	jmp	.Lhrdbfw_2593
	.p2align 4,,15
	.globl	hrdbf_open
hrdbf_open:
	subq	$56, %rsp
	xorl	%r9d, %r9d
	movq	$0, 32(%rsp)
	call	hrdbf_open_memo
	addq	$56, %rsp
	ret
	.p2align 4,,15
hrdbf_file_refresh_locked:
	pushq	%r14
	movl	$33, %edx
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$64, %rsp
	movq	24(%rcx), %rbp
	movzbl	39(%rcx), %edi
	leaq	48(%rsp), %r8
	movq	$0, 48(%rsp)
	movq	$0, 56(%rsp)
	movzbl	38(%rcx), %r12d
	movq	34040(%rcx), %rcx
	call	hrdbf_refresh_bytes
	testq	%rax, %rax
	je	.Lhrdbfw_2761
	movq	32960(%rbx), %rdx
	movq	%rax, %rsi
	movzbl	(%rax), %ecx
	cmpb	(%rdx), %cl
	je	.Lhrdbfw_2762
.Lhrdbfw_2760:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call VirtualFree
.Lhrdbfw_2761:
	movl	$7, %eax
.Lhrdbfw_2725:
	addq	$64, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
.Lhrdbfw_2762:
	movzbl	28(%rax), %r9d
	cmpb	28(%rdx), %r9b
	jne	.Lhrdbfw_2760
	leal	-48(%rcx), %r11d
	movl	$-2, %eax
	movl	$-4, %r10d
	cmpb	$2, %r11b
	movzbl	%r9b, %r8d
	cmovbe	%r10d, %eax
	testl	%eax, %r8d
	jne	.Lhrdbfw_2760
	movzwl	32(%rbx), %r10d
	movq	48(%rsp), %r8
	cmpq	%r8, %r10
	ja	.Lhrdbfw_2760
	movl	$8, %eax
.Lhrdbfw_2733:
	movzbl	(%rdx,%rax), %r14d
	cmpb	%r14b, (%rsi,%rax)
	jne	.Lhrdbfw_2760
	addq	$1, %rax
	cmpq	$12, %rax
	jne	.Lhrdbfw_2733
	cmpq	$32, %r10
	jbe	.Lhrdbfw_2734
	movzbl	32(%rdx), %eax
	cmpb	%al, 32(%rsi)
	jne	.Lhrdbfw_2760
	movl	$32, %eax
	jmp	.Lhrdbfw_2735
	.p2align 4,,10
.Lhrdbfw_2736:
	movzbl	(%rdx,%rax), %r14d
	cmpb	%r14b, (%rsi,%rax)
	jne	.Lhrdbfw_2760
.Lhrdbfw_2735:
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.Lhrdbfw_2736
.Lhrdbfw_2734:
	movl	16(%rbx), %eax
	cmpl	%eax, 4(%rsi)
	jb	.Lhrdbfw_2760
	cmpb	$-125, %cl
	je	.Lhrdbfw_2738
	cmpb	$-11, %cl
	je	.Lhrdbfw_2738
	cmpb	$2, %r11b
	ja	.Lhrdbfw_2739
	andl	$2, %r9d
	jne	.Lhrdbfw_2738
.Lhrdbfw_2739:
	movq	56(%rsp), %rax
	xorl	%r9d, %r9d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	movq	%rax, 32(%rsp)
	call	hrdbf_open_memo
	testl	%eax, %eax
	jne	.Lhrdbfw_2748
	xorl	%r13d, %r13d
.Lhrdbfw_2747:
	movq	32960(%rbx), %rcx
	xorl	%edx, %edx
	movl	$32768, %r8d
	leaq VirtualFree(%rip), %r14
	call	*%r14
	movq	48(%rsp), %rax
	movq	%rsi, 32960(%rbx)
	movq	32976(%rbx), %rcx
	movq	%rax, 32968(%rbx)
	testq	%rcx, %rcx
	je	.Lhrdbfw_2743
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*%r14
.Lhrdbfw_2743:
	movq	56(%rsp), %rax
	testb	%dil, %dil
	movq	%r13, 32976(%rbx)
	movq	%rax, 32984(%rbx)
	movl	16(%rbx), %eax
	movq	%rax, %rdx
	jne	.Lhrdbfw_2744
	cmpq	%rax, %rbp
	jbe	.Lhrdbfw_2745
.Lhrdbfw_2744:
	leaq	1(%rax), %rbp
	movl	$1, %edi
.Lhrdbfw_2745:
	testb	%r12b, %r12b
	movq	%rbp, 24(%rbx)
	setne	%al
	testl	%edx, %edx
	movb	%dil, 39(%rbx)
	sete	%dl
	orl	%edx, %eax
	movb	%al, 38(%rbx)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2725
	.p2align 4,,10
.Lhrdbfw_2738:
	movq	34032(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2760
	leaq	56(%rsp), %r8
	movl	$512, %edx
	call	hrdbf_refresh_bytes
	testq	%rax, %rax
	movq	%rax, %r13
	je	.Lhrdbfw_2760
	movq	56(%rsp), %rax
	movq	%r13, %r9
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	movq	48(%rsp), %r8
	movq	%rax, 32(%rsp)
	call	hrdbf_open_memo
	testl	%eax, %eax
	je	.Lhrdbfw_2747
	movq	32984(%rbx), %rax
	movq	%rbx, %rcx
	movq	32960(%rbx), %rdx
	movq	%rax, 32(%rsp)
	movq	32976(%rbx), %r9
	movq	32968(%rbx), %r8
	call	hrdbf_open_memo
	movq	%rbp, 24(%rbx)
	movq	%rsi, %rcx
	xorl	%edx, %edx
	movb	%dil, 39(%rbx)
	movl	$32768, %r8d
	movb	%r12b, 38(%rbx)
	leaq VirtualFree(%rip), %rbx
	call	*%rbx
	movq	%r13, %rcx
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*%rbx
	addq	$64, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbfw_2748:
	movq	32984(%rbx), %rax
	movq	%rbx, %rcx
	movq	32960(%rbx), %rdx
	movq	%rax, 32(%rsp)
	movq	32976(%rbx), %r9
	movq	32968(%rbx), %r8
	call	hrdbf_open_memo
	movq	%rbp, 24(%rbx)
	movb	%dil, 39(%rbx)
	movb	%r12b, 38(%rbx)
	jmp	.Lhrdbfw_2760
	.p2align 4,,15
	.globl	hrv_date
hrv_date:
	movq	%rcx, %rax
	movq	$11, (%rcx)
	movl	%edx, %ecx
	movq	%rcx, 8(%rax)
	ret
	.p2align 4,,15
	.globl	hrv_number
hrv_number:
	movl	%r9d, %r9d
	movl	%r8d, %r8d
	movq	%rcx, %rax
	movq	%rdx, 8(%rcx)
	salq	$8, %r9
	salq	$16, %r8
	orq	%r8, %r9
	orq	$12, %r9
	movq	%r9, (%rcx)
	ret
	.p2align 4,,15
	.globl	hrv_validate
hrv_validate:
	pushq	%rbp
	movq	(%rcx), %rdx
	movq	8(%rcx), %r8
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movzbl	%dl, %ecx
	cmpl	$12, %ecx
	jbe	.Lhrdbfw_2787
	cmpl	$17, %ecx
	movl	$4, %eax
	jne	.Lhrdbfw_2765
.Lhrdbfw_2787:
	cmpl	$12, %ecx
	je	.Lhrdbfw_2800
	cmpl	$5, %ecx
	je	.Lhrdbfw_2770
	shrq	$8, %rdx
	movl	$4, %eax
	testq	%rdx, %rdx
	jne	.Lhrdbfw_2765
	xorl	%eax, %eax
	cmpl	$11, %ecx
	jne	.Lhrdbfw_2765
	cmpq	$99991231, %r8
	movl	$4, %eax
	ja	.Lhrdbfw_2765
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.Lhrdbfw_2765
	movabs	$3777893186295716171, %rdx
	movq	%r8, %rax
	mulq	%rdx
	movl	$4, %eax
	shrq	$11, %rdx
	movq	%rdx, %rcx
	leal	-1(%rdx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbfw_2765
	movabs	$2951479051793528259, %r10
	movq	%r8, %rax
	shrq	$2, %rax
	mulq	%r10
	movq	%rdx, %r9
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %r9
	mulq	%r10
	shrq	$2, %rdx
	imulq	$100, %rdx, %rax
	movq	%r9, %rdx
	imulq	$100, %r9, %r9
	subq	%rax, %rdx
	leal	-1(%rdx), %eax
	subq	%r9, %r8
	cmpl	$11, %eax
	ja	.Lhrdbfw_2785
	testq	%r8, %r8
	je	.Lhrdbfw_2785
	leaq	hrdbfw_local_days.1950(%rip), %r9
	cmpl	$2, %edx
	movl	(%r9,%rax,4), %r9d
	je	.Lhrdbfw_2801
.Lhrdbfw_2772:
	xorl	%eax, %eax
	cmpl	%r8d, %r9d
	setb	%al
	sall	$2, %eax
.Lhrdbfw_2765:
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_2800:
	movq	%rdx, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	testq	%rcx, %rcx
	jne	.Lhrdbfw_2765
	movq	%rdx, %rcx
	shrq	$16, %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2765
	testb	$-1, %ch
	jne	.Lhrdbfw_2765
	movzbl	%dh, %edx
	cmpl	%ecx, %edx
	jnb	.Lhrdbfw_2785
	xorl	%eax, %eax
	cmpl	$17, %edx
	jbe	.Lhrdbfw_2765
.Lhrdbfw_2785:
	leave
	movl	$4, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_2770:
	movabs	$-9223372036854775803, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2780
	testq	%rdx, %rdx
	js	.Lhrdbfw_2785
.Lhrdbfw_2780:
	leave
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_2801:
	testb	$3, %cl
	jne	.Lhrdbfw_2772
	movl	%ecx, %eax
	movl	$1374389535, %edx
	mull	%edx
	movl	%edx, %eax
	shrl	$5, %eax
	imull	$100, %eax, %eax
	cmpl	%ecx, %eax
	je	.Lhrdbfw_2773
	addl	$1, %r9d
	jmp	.Lhrdbfw_2772
.Lhrdbfw_2773:
	shrl	$7, %edx
	imull	$400, %edx, %eax
	subl	%eax, %ecx
	cmpl	$1, %ecx
	adcl	$0, %r9d
	jmp	.Lhrdbfw_2772
	.p2align 4,,15
	.globl	hrv_valtype
hrv_valtype:
	movzbl	(%rcx), %edx
	pushq	%rbp
	movl	$63, %eax
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$17, %edx
	ja	.Lhrdbfw_2802
	leaq	hrdbfw_local_CSWTCH.1663(%rip), %rax
	movzbl	(%rax,%rdx), %eax
.Lhrdbfw_2802:
	leave
	ret
	.p2align 4,,15
	.globl	hrv_i64
hrv_i64:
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
	jne	.Lhrdbfw_2807
	movzbl	%r11b, %edx
	cmpl	$12, %edx
	je	.Lhrdbfw_2818
	testl	%edx, %edx
	je	.Lhrdbfw_2810
	cmpl	$9, %edx
	je	.Lhrdbfw_2810
	movl	$1, %eax
.Lhrdbfw_2807:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2818:
	testl	$65280, %r11d
	jne	.Lhrdbfw_2819
.Lhrdbfw_2810:
	movq	%rbx, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2819:
	movl	$2, %eax
	jmp	.Lhrdbfw_2807
	.p2align 4,,15
	.globl	hrv_equal
hrv_equal:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r14
	movq	%r8, %r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$96, %rsp
	movq	(%rcx), %rsi
	movq	8(%rcx), %rdi
	leaq	32(%rsp), %rbx
	movq	%rbx, %rcx
	movq	(%rdx), %r12
	movq	8(%rdx), %r13
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2820
	movq	%rbx, %rcx
	movq	%r12, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2820
	movzbl	%sil, %edx
	movzbl	%r12b, %ecx
	cmpl	$11, %edx
	jne	.Lhrdbfw_2822
	cmpl	$11, %ecx
	jne	.Lhrdbfw_2822
	xorl	%edx, %edx
	cmpq	%r13, %rdi
	sete	%dl
	movl	%edx, (%r14)
.Lhrdbfw_2820:
	leaq	-48(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2822:
	cmpl	$1, %edx
	je	.Lhrdbfw_2828
	cmpl	$1, %ecx
	je	.Lhrdbfw_2828
	cmpl	$3, %edx
	jne	.Lhrdbfw_2825
	cmpl	$3, %ecx
	jne	.Lhrdbfw_2825
	testq	%rdi, %rdi
	sete	%dl
	testq	%r13, %r13
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%r14)
	jmp	.Lhrdbfw_2820
	.p2align 4,,10
.Lhrdbfw_2828:
	cmpl	%edx, %ecx
	sete	%dl
	movzbl	%dl, %edx
	movl	%edx, (%r14)
	jmp	.Lhrdbfw_2820
	.p2align 4,,10
.Lhrdbfw_2825:
	leaq	64(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.Lhrdbfw_2826
	leaq	72(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%r12, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.Lhrdbfw_2826
	xorl	%edx, %edx
	movq	72(%rsp), %rdi
	cmpq	%rdi, 64(%rsp)
	sete	%dl
	movl	%edx, (%r14)
	jmp	.Lhrdbfw_2820
	.p2align 4,,10
.Lhrdbfw_2826:
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%rsi, 32(%rsp)
	leaq	56(%rsp), %r8
	movq	%rdi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_2842
.Lhrdbfw_2827:
	movl	$1, %eax
	jmp	.Lhrdbfw_2820
	.p2align 4,,10
.Lhrdbfw_2842:
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%r12, 32(%rsp)
	leaq	60(%rsp), %r8
	movq	%r13, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_2827
	xorl	%edx, %edx
	movsd	80(%rsp), %xmm0
	ucomisd	88(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%r14)
	jmp	.Lhrdbfw_2820
	.p2align 4,,15
	.globl	hrv_compare
hrv_compare:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	movq	%r8, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$96, %rsp
	movdqu	(%rcx), %xmm1
	leaq	32(%rsp), %rbx
	movdqu	(%rdx), %xmm3
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2843
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	je	.Lhrdbfw_2852
.Lhrdbfw_2843:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2852:
	leaq	64(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.Lhrdbfw_2845
	leaq	72(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.Lhrdbfw_2845
	movq	72(%rsp), %rbx
	movq	$-1, %rdx
	cmpq	%rbx, 64(%rsp)
	jl	.Lhrdbfw_2848
	setg	%dl
	movzbl	%dl, %edx
.Lhrdbfw_2848:
	movq	%rdx, (%rsi)
	jmp	.Lhrdbfw_2843
	.p2align 4,,10
.Lhrdbfw_2845:
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	leaq	56(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_2853
.Lhrdbfw_2847:
	leaq	-16(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2853:
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	leaq	60(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_2847
	movsd	80(%rsp), %xmm1
	movq	$-1, %rdx
	movsd	88(%rsp), %xmm0
	comisd	%xmm1, %xmm0
	ja	.Lhrdbfw_2848
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
	jmp	.Lhrdbfw_2848
	.p2align 4,,15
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
	jne	.Lhrdbfw_2854
	movzbl	%r11b, %ecx
	cmpl	$17, %ecx
	ja	.Lhrdbfw_2858
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.Lhrdbfw_2856
	andl	$2, %edx
	je	.Lhrdbfw_2858
	movl	$1, (%rsi)
.Lhrdbfw_2854:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2858:
	leaq	-16(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2856:
	xorl	%edx, %edx
	testq	%rbx, %rbx
	sete	%dl
	movl	%edx, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,15
	.globl	hrv_render
hrv_render:
	pushq	%rbp
	movq	%rdx, %r11
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	movq	%r9, %r14
	pushq	%r13
	movq	%r8, %r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$96, %rsp
	movq	(%rcx), %rbx
	movq	8(%rcx), %rsi
	leaq	48(%rsp), %rcx
	movq	%rbx, 48(%rsp)
	movq	%rsi, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.Lhrdbfw_2860
	movzbl	%bl, %eax
	cmpl	$11, %eax
	je	.Lhrdbfw_2907
	cmpl	$12, %eax
	jne	.Lhrdbfw_2886
	movl	%ebx, %r15d
	movq	%rsi, %r10
	movl	$1, %r8d
	shrl	$16, %r15d
	negq	%r10
	testq	%rsi, %rsi
	leaq	64(%rsp), %rcx
	movl	%r15d, 44(%rsp)
	movzbl	%bh, %ebx
	movabs	$-3689348814741910323, %r9
	cmovns	%rsi, %r10
	subl	%ecx, %r8d
	jmp	.Lhrdbfw_2868
	.p2align 4,,10
.Lhrdbfw_2887:
	movq	%rdx, %r10
.Lhrdbfw_2868:
	leal	(%r8,%rcx), %edi
	movq	%r10, %rax
	movq	%r10, %r15
	mulq	%r9
	addq	$1, %rcx
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %r15
	movq	%r15, %rax
	addl	$48, %eax
	movb	%al, -1(%rcx)
	cmpq	$9, %r10
	ja	.Lhrdbfw_2887
	cmpl	%edi, %ebx
	jb	.Lhrdbfw_2908
	movl	$1, %r8d
.Lhrdbfw_2869:
	leal	1(%r8,%rbx), %eax
.Lhrdbfw_2870:
	movq	%rsi, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	44(%rsp), %edx
	cmpq	%r13, %rdx
	ja	.Lhrdbfw_2871
	cmpl	%edx, %eax
	movq	%rdx, (%r14)
	ja	.Lhrdbfw_2909
	movl	44(%rsp), %r15d
	subl	%eax, %r15d
	je	.Lhrdbfw_2879
	leal	-1(%r15), %edx
	movq	%r11, %rax
	leaq	1(%r11,%rdx), %rdx
	.p2align 4,,10
.Lhrdbfw_2878:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2878
.Lhrdbfw_2879:
	testq	%rsi, %rsi
	jns	.Lhrdbfw_2877
	movl	%r15d, %eax
	addl	$1, %r15d
	movb	$45, (%r11,%rax)
.Lhrdbfw_2877:
	testl	%r8d, %r8d
	je	.Lhrdbfw_2880
	leal	-1(%r8,%rbx), %eax
	leal	(%r15,%rax), %r9d
	jmp	.Lhrdbfw_2882
	.p2align 4,,10
.Lhrdbfw_2891:
	movl	%edx, %eax
.Lhrdbfw_2882:
	movl	%r9d, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%edi, %eax
	jnb	.Lhrdbfw_2881
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.Lhrdbfw_2881:
	cmpl	%eax, %ebx
	movb	%cl, (%r11,%rdx)
	leal	-1(%rax), %edx
	jne	.Lhrdbfw_2891
	addl	%r8d, %r15d
.Lhrdbfw_2880:
	testl	%ebx, %ebx
	je	.Lhrdbfw_2860
	leal	(%r15,%rbx), %r8d
	movl	%r15d, %eax
	movb	$46, (%r11,%rax)
	leal	-1(%rbx), %eax
	.p2align 4,,10
.Lhrdbfw_2884:
	movl	%r8d, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%edi, %eax
	jnb	.Lhrdbfw_2883
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.Lhrdbfw_2883:
	subl	$1, %eax
	movb	%cl, (%r11,%rdx)
	cmpl	$-1, %eax
	jne	.Lhrdbfw_2884
.Lhrdbfw_2860:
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
.Lhrdbfw_2907:
	cmpq	$7, %r13
	jbe	.Lhrdbfw_2871
	testq	%rsi, %rsi
	movq	$8, (%r14)
	jne	.Lhrdbfw_2864
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2866
	.p2align 4,,10
.Lhrdbfw_2865:
	movb	%dl, (%r11,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	je	.Lhrdbfw_2860
.Lhrdbfw_2866:
	cmpl	$2, %eax
	je	.Lhrdbfw_2885
	cmpl	$5, %eax
	movl	$32, %edx
	jne	.Lhrdbfw_2865
.Lhrdbfw_2885:
	movl	$47, %edx
	jmp	.Lhrdbfw_2865
	.p2align 4,,10
.Lhrdbfw_2886:
	movl	$1, %r12d
	jmp	.Lhrdbfw_2860
	.p2align 4,,10
.Lhrdbfw_2908:
	movl	%edi, %r8d
	subl	%ebx, %r8d
	testl	%ebx, %ebx
	jne	.Lhrdbfw_2869
	movl	%r8d, %eax
	jmp	.Lhrdbfw_2870
	.p2align 4,,10
.Lhrdbfw_2871:
	movl	$3, %r12d
	jmp	.Lhrdbfw_2860
	.p2align 4,,10
.Lhrdbfw_2864:
	movq	%rsi, %rax
	movb	$47, 2(%r11)
	movabs	$3777893186295716171, %rdx
	movabs	$2951479051793528259, %r9
	mulq	%rdx
	movq	%rsi, %rax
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
	movq	%r8, %r9
	imulq	$100, %r8, %r8
	shrq	$2, %rdx
	imulq	$100, %rdx, %rax
	subq	%r8, %rsi
	movl	$-858993459, %r8d
	subq	%rax, %r9
	movl	%r9d, %eax
	mull	%r8d
	shrl	$3, %edx
	leal	48(%rdx), %eax
	movb	%al, (%r11)
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r9d
	movl	%esi, %eax
	mull	%r8d
	addl	$48, %r9d
	movb	%r9b, 1(%r11)
	shrl	$3, %edx
	leal	48(%rdx), %eax
	movb	%al, 3(%r11)
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %esi
	movl	%ecx, %eax
	mull	%r8d
	addl	$48, %esi
	movb	%sil, 4(%r11)
	shrl	$3, %edx
	movl	%edx, %eax
	movl	%edx, %r9d
	mull	%r8d
	movl	%r9d, %edi
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %edi
	movl	%edi, %eax
	addl	$48, %eax
	movb	%al, 6(%r11)
	leal	(%r9,%r9,4), %eax
	addl	%eax, %eax
	subl	%eax, %ecx
	addl	$48, %ecx
	movb	%cl, 7(%r11)
	jmp	.Lhrdbfw_2860
	.p2align 4,,10
.Lhrdbfw_2909:
	testl	%edx, %edx
	movl	%edx, %eax
	je	.Lhrdbfw_2860
	subl	$1, %eax
	leaq	1(%r11,%rax), %rax
	.p2align 4,,10
.Lhrdbfw_2874:
	movb	$42, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	jne	.Lhrdbfw_2874
	jmp	.Lhrdbfw_2860
	.p2align 4,,15
	.globl	hrv_arith
hrv_arith:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r13
	pushq	%r12
	movq	%r9, %r12
	pushq	%rdi
	pushq	%rsi
	movl	%ecx, %esi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$96, %rsp
	movdqu	(%rdx), %xmm1
	leaq	32(%rsp), %rbx
	movdqu	(%r8), %xmm3
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.Lhrdbfw_2910
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.Lhrdbfw_2910
	leal	-43(%rsi), %edi
	andl	$-3, %edi
	je	.Lhrdbfw_2944
	cmpl	$42, %esi
	je	.Lhrdbfw_2944
	cmpl	$47, %esi
	je	.Lhrdbfw_2955
	cmpl	$37, %esi
	je	.Lhrdbfw_2946
	cmpl	$94, %esi
	movl	$1, %edx
	je	.Lhrdbfw_2946
.Lhrdbfw_2910:
	leaq	-40(%rbp), %rsp
	movl	%edx, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_2944:
	leaq	80(%rsp), %r13
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	movq	%r13, %rdx
	call	hrv_i64
	testl	%eax, %eax
	je	.Lhrdbfw_2956
.Lhrdbfw_2918:
	leaq	64(%rsp), %r8
	movq	%r13, %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.Lhrdbfw_2910
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	leaq	72(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.Lhrdbfw_2910
	cmpl	$43, %esi
	movsd	88(%rsp), %xmm0
	je	.Lhrdbfw_2957
	testl	%edi, %edi
	je	.Lhrdbfw_2958
	cmpl	$42, %esi
	je	.Lhrdbfw_2959
	ucomisd	.Lhrdbfw_C61(%rip), %xmm0
	jp	.Lhrdbfw_2945
	jne	.Lhrdbfw_2945
	movl	$5, %edx
	jmp	.Lhrdbfw_2910
	.p2align 4,,10
.Lhrdbfw_2956:
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.Lhrdbfw_2918
	cmpl	$43, %esi
	movq	$0, (%r12)
	movq	80(%rsp), %rax
	movq	88(%rsp), %rcx
	je	.Lhrdbfw_2960
	testl	%edi, %edi
	je	.Lhrdbfw_2961
	imulq	%rcx, %rax
	movq	%rax, 8(%r12)
	jmp	.Lhrdbfw_2910
	.p2align 4,,10
.Lhrdbfw_2955:
	leaq	80(%rsp), %r13
	jmp	.Lhrdbfw_2918
	.p2align 4,,10
.Lhrdbfw_2946:
	leaq	56(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	leaq	48(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.Lhrdbfw_2910
	leaq	64(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	leaq	52(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.Lhrdbfw_2910
	cmpl	$37, %esi
	movsd	64(%rsp), %xmm0
	jne	.Lhrdbfw_2928
	ucomisd	.Lhrdbfw_C61(%rip), %xmm0
	jp	.Lhrdbfw_2929
	jne	.Lhrdbfw_2929
	movq	$0, (%r12)
	movq	$0, 8(%r12)
	jmp	.Lhrdbfw_2910
	.p2align 4,,10
.Lhrdbfw_2959:
	movl	72(%rsp), %eax
	movl	$255, %r8d
	addl	64(%rsp), %eax
	mulsd	80(%rsp), %xmm0
	cmpl	$255, %eax
	cmova	%r8, %rax
	salq	$8, %rax
	movq	%xmm0, %rcx
	orq	$5, %rax
	.p2align 4,,10
.Lhrdbfw_2922:
	movq	%rax, (%r12)
	movq	%rcx, 8(%r12)
	jmp	.Lhrdbfw_2910
	.p2align 4,,10
.Lhrdbfw_2945:
	movsd	80(%rsp), %xmm1
	movl	$517, %eax
	divsd	%xmm0, %xmm1
	movq	%xmm1, %rcx
	jmp	.Lhrdbfw_2922
	.p2align 4,,10
.Lhrdbfw_2957:
	addsd	80(%rsp), %xmm0
	movq	%xmm0, %rcx
.Lhrdbfw_2954:
	movl	64(%rsp), %eax
	cmpl	%eax, 72(%rsp)
	cmovnb	72(%rsp), %eax
	movl	%eax, %eax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbfw_2922
	.p2align 4,,10
.Lhrdbfw_2958:
	movsd	80(%rsp), %xmm1
	subsd	%xmm0, %xmm1
	movq	%xmm1, %rcx
	jmp	.Lhrdbfw_2954
.Lhrdbfw_2960:
	addq	%rcx, %rax
	movq	%rax, 8(%r12)
	jmp	.Lhrdbfw_2910
.Lhrdbfw_2928:
	movq	56(%rsp), %r8
	movq	%xmm0, %r9
	movabs	$9223372036854775807, %rax
	movq	%r8, %r10
	andq	%rax, %r10
	andq	%r9, %rax
	testq	%r8, %r8
	js	.Lhrdbfw_2962
	testq	%r10, %r10
	je	.Lhrdbfw_2933
	movq	%r8, 72(%rsp)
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
	movq	88(%rsp), %rcx
.Lhrdbfw_2931:
	movq	$517, (%r12)
	movq	%rcx, 8(%r12)
	jmp	.Lhrdbfw_2910
.Lhrdbfw_2961:
	subq	%rcx, %rax
	movq	%rax, 8(%r12)
	jmp	.Lhrdbfw_2910
.Lhrdbfw_2929:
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
	movq	88(%rsp), %rcx
	jmp	.Lhrdbfw_2931
.Lhrdbfw_2962:
	testq	%r10, %r10
	je	.Lhrdbfw_2933
	movabs	$4841369599423283199, %rcx
	movq	%rax, %xmm1
	cmpq	%rcx, %rax
	ja	.Lhrdbfw_2934
	cvttsd2siq	%xmm1, %rcx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rcx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.Lhrdbfw_2941
	jne	.Lhrdbfw_2941
.Lhrdbfw_2934:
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
	movabs	$4841369599423283199, %r8
	movq	88(%rsp), %rcx
	cmpq	%r8, %rax
	ja	.Lhrdbfw_2931
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.Lhrdbfw_2931
	movq	%rcx, %xmm4
	pxor	%xmm0, %xmm0
	subsd	%xmm4, %xmm0
	movq	%xmm0, %rcx
	jmp	.Lhrdbfw_2931
	.p2align 4,,10
.Lhrdbfw_2933:
	movabs	$4607182418800017408, %rcx
	testq	%rax, %rax
	je	.Lhrdbfw_2931
	testq	%r9, %r9
	movl	$0, %ecx
	movabs	$9218868437227405312, %rax
	cmovs	%rax, %rcx
	jmp	.Lhrdbfw_2931
.Lhrdbfw_2941:
	movl	$4095, %ecx
	salq	$51, %rcx
	jmp	.Lhrdbfw_2931
	.section .rdata,"dr"
.Lhrdbfw_C126:

.byte 68,66,70,32,117,110,107,110,111,119,110,32,118,97,108,117,101,32,101,114,114,111,114,0
.Lhrdbfw_C127:

.byte 111,107,0
	.align 8
.Lhrdbfw_C128:

.byte 68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,0
	.align 8
.Lhrdbfw_C129:

.byte 68,66,70,32,118,97,108,117,101,32,111,117,116,112,117,116,32,98,117,102,102,101,114,32,116,111,111,32,115,104,111,114,116,0
	.align 8
.Lhrdbfw_C130:

.byte 68,66,70,32,118,97,108,117,101,32,116,97,103,32,111,114,32,109,101,116,97,100,97,116,97,32,105,110,118,97,108,105,100,0
	.align 8
.Lhrdbfw_C131:

.byte 68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,0
	.align 8
.Lhrdbfw_C132:

.byte 68,66,70,32,118,97,108,117,101,32,116,121,112,101,32,111,117,116,115,105,100,101,32,97,100,109,105,116,116,101,100,32,111,112,101,114,97,116,105,111,110,0
	.text
	.p2align 4,,15
	.globl	hrv_error_name
hrv_error_name:
	leaq	.Lhrdbfw_C128(%rip), %rax
	cmpl	$2, %ecx
	je	.Lhrdbfw_2963
	jbe	.Lhrdbfw_2975
	leaq	.Lhrdbfw_C130(%rip), %rax
	cmpl	$4, %ecx
	je	.Lhrdbfw_2963
	leaq	.Lhrdbfw_C129(%rip), %rax
	jb	.Lhrdbfw_2963
	leaq	.Lhrdbfw_C131(%rip), %rax
	cmpl	$5, %ecx
	leaq	.Lhrdbfw_C126(%rip), %rdx
	cmovne	%rdx, %rax
.Lhrdbfw_2963:
	ret
	.p2align 4,,10
.Lhrdbfw_2975:
	leaq	.Lhrdbfw_C127(%rip), %rax
	testl	%ecx, %ecx
	je	.Lhrdbfw_2963
	leaq	.Lhrdbfw_C126(%rip), %rdx
	cmpl	$1, %ecx
	leaq	.Lhrdbfw_C132(%rip), %rax
	cmovne	%rdx, %rax
	ret
	.p2align 4,,15
	.globl	hrdbf_fmt_fixed
hrdbf_fmt_fixed:
	cmpl	$32, %r9d
	ja	.Lhrdbfw_3093
	pushq	%rbp
	movq	%xmm2, %rax
	movq	%rsp, %rbp
	pushq	%r15
	movq	%xmm2, %r15
	pushq	%r14
	shrq	$52, %r15
	pushq	%r13
	andl	$2047, %r15d
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%xmm2, %rsi
	pushq	%rbx
	shrq	$63, %rsi
	andq	$-16, %rsp
	subq	$912, %rsp
	cmpq	$2047, %r15
	movq	%rsi, 40(%rsp)
	je	.Lhrdbfw_2979
	movabs	$4503599627370495, %r8
	andq	%r8, %rax
	testq	%r15, %r15
	je	.Lhrdbfw_3094
	btsq	$52, %rax
	subl	$1075, %r15d
	movl	$2, %r12d
	movq	%rax, 256(%rsp)
.Lhrdbfw_2983:
	testl	%r9d, %r9d
	movl	%r12d, 544(%rsp)
	leaq	256(%rsp), %rbx
	je	.Lhrdbfw_2990
	leaq	256(%rsp), %rbx
	xorl	%esi, %esi
	xorl	%r14d, %r14d
	.p2align 4,,10
.Lhrdbfw_2989:
	leal	-1(%r12), %eax
	movq	%rbx, %r11
	leaq	4(%rbx), %r10
	leaq	(%r10,%rax,4), %rdi
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2991
	.p2align 4,,10
.Lhrdbfw_3095:
	addq	$4, %r10
.Lhrdbfw_2991:
	movl	(%r11), %r8d
	leaq	(%r8,%r8,4), %r8
	addq	%r8, %rax
	movl	%eax, (%r11)
	shrq	$32, %rax
	cmpq	%r10, %rdi
	movq	%r10, %r11
	jne	.Lhrdbfw_3095
	testq	%rax, %rax
	je	.Lhrdbfw_2992
	movl	%r12d, %r8d
	movl	$1, %esi
	addl	$1, %r12d
	movl	%eax, 256(%rsp,%r8,4)
.Lhrdbfw_2992:
	addl	$1, %r14d
	cmpl	%r14d, %r9d
	jne	.Lhrdbfw_2989
	testb	%sil, %sil
	je	.Lhrdbfw_2990
	movl	%r12d, 544(%rsp)
.Lhrdbfw_2990:
	movl	%edx, 32(%rsp)
	movl	%r15d, %edx
	movl	%r9d, %esi
	movq	%rcx, %r13
	addl	%r9d, %edx
	js	.Lhrdbfw_2995
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shl
	movl	544(%rsp), %r11d
.Lhrdbfw_2996:
	movabs	$19342813113834067, %r10
	xorl	%edi, %edi
	cmpl	$1, %r11d
	leal	-1(%r11), %eax
	movl	%edi, %ecx
	je	.Lhrdbfw_3096
	.p2align 4,,10
.Lhrdbfw_3007:
	cmpl	$48, %ecx
	je	.Lhrdbfw_3092
	testl	%r11d, %r11d
	movl	%eax, %r9d
	je	.Lhrdbfw_3097
.Lhrdbfw_3029:
	movl	%r9d, %r12d
	xorl	%ecx, %ecx
	leaq	(%rbx,%r12,4), %r8
	jmp	.Lhrdbfw_3004
	.p2align 4,,10
.Lhrdbfw_3035:
	movq	%rax, %r8
.Lhrdbfw_3004:
	movl	(%r8), %eax
	salq	$32, %rcx
	orq	%rax, %rcx
	movq	%rcx, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%r10
	leaq	-4(%r8), %rax
	shrq	$11, %rdx
	movl	%edx, (%r8)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %rcx
	cmpq	%rbx, %r8
	jne	.Lhrdbfw_3035
	cmpl	$1, %r11d
	je	.Lhrdbfw_3036
	movl	256(%rsp,%r12,4), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_3006
	jmp	.Lhrdbfw_3098
	.p2align 4,,10
.Lhrdbfw_3099:
	leal	-1(%r9), %edx
	movq	%rdx, %rax
	movl	256(%rsp,%rdx,4), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_3005
	movl	%eax, %r9d
.Lhrdbfw_3006:
	cmpl	$1, %r9d
	jne	.Lhrdbfw_3099
.Lhrdbfw_3005:
	movl	%ecx, 64(%rsp,%rdi,4)
	movl	%r9d, %r11d
	addq	$1, %rdi
.Lhrdbfw_3105:
	leal	-1(%r11), %eax
	cmpl	$1, %r11d
	movl	%edi, %ecx
	jne	.Lhrdbfw_3007
.Lhrdbfw_3096:
	movl	256(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3100
	cmpl	$48, %edi
	je	.Lhrdbfw_3092
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_3029
.Lhrdbfw_3094:
	testq	%rax, %rax
	jne	.Lhrdbfw_3101
	cmpq	$0, 40(%rsp)
	jne	.Lhrdbfw_3102
	xorl	%r8d, %r8d
.Lhrdbfw_2984:
	testl	%r9d, %r9d
	je	.Lhrdbfw_2985
	leal	2(%r8,%r9), %r10d
	cmpl	%r10d, %edx
	jb	.Lhrdbfw_2979
	leal	1(%r8), %edx
	movl	%r8d, %eax
	movb	$48, (%rcx,%rax)
	leal	2(%r8), %eax
	movb	$46, (%rcx,%rdx)
	movl	%eax, %edx
.Lhrdbfw_2987:
	movl	%edx, %r8d
	addl	$1, %edx
	cmpl	%r10d, %edx
	movb	$48, (%rcx,%r8)
	jne	.Lhrdbfw_2987
	addl	%r9d, %eax
	jmp	.Lhrdbfw_2976
.Lhrdbfw_2979:
	xorl	%eax, %eax
.Lhrdbfw_2976:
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
.Lhrdbfw_3093:
	xorl	%eax, %eax
	ret
.Lhrdbfw_3102:
	testl	%edx, %edx
	je	.Lhrdbfw_2979
	movb	$45, (%rcx)
	movl	$1, %r8d
	jmp	.Lhrdbfw_2984
.Lhrdbfw_2995:
	negl	%edx
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shr_round
	movl	544(%rsp), %r11d
	cmpl	$3, %eax
	je	.Lhrdbfw_3103
	cmpl	$2, %eax
	jne	.Lhrdbfw_2996
	movl	256(%rsp), %edx
	movl	%edx, %ecx
	andl	$1, %ecx
	je	.Lhrdbfw_2996
	testl	%r11d, %r11d
	je	.Lhrdbfw_3034
.Lhrdbfw_2999:
	movq	%rbx, %rcx
	movl	$1, %eax
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_3001
.Lhrdbfw_3104:
	movl	(%rcx), %edx
.Lhrdbfw_3001:
	addq	%rdx, %rax
	addl	$1, %r8d
	addq	$4, %rcx
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpl	%r11d, %r8d
	jb	.Lhrdbfw_3104
	testq	%rax, %rax
	je	.Lhrdbfw_2996
	movl	%r11d, %eax
	addl	$1, %r11d
.Lhrdbfw_2998:
	movl	%r11d, 544(%rsp)
	movl	$1, 256(%rsp,%rax,4)
	jmp	.Lhrdbfw_2996
	.p2align 4,,10
.Lhrdbfw_3097:
	movl	$0, 64(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%edi, %ecx
	jmp	.Lhrdbfw_3007
.Lhrdbfw_3098:
	movl	%r11d, %r9d
	movl	%ecx, 64(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%r9d, %r11d
	jmp	.Lhrdbfw_3105
.Lhrdbfw_3092:
	movl	252(%rsp), %ecx
	movl	$47, 36(%rsp)
.Lhrdbfw_3011:
	leaq	54(%rsp), %r8
	movl	$1, %r9d
	movl	$-858993459, %r10d
	subl	%r8d, %r9d
	jmp	.Lhrdbfw_3013
	.p2align 4,,10
.Lhrdbfw_3039:
	movl	%edx, %ecx
.Lhrdbfw_3013:
	leal	(%r9,%r8), %r12d
	movl	%ecx, %eax
	movl	%ecx, %edi
	mull	%r10d
	addq	$1, %r8
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %edi
	movl	%edi, %eax
	addl	$48, %eax
	movb	%al, -1(%r8)
	cmpl	$9, %ecx
	ja	.Lhrdbfw_3039
	leaq	560(%rsp), %r14
	movl	%r12d, %ecx
	leal	-1(%r12,%r14), %r8d
	addq	%r14, %rcx
	movq	%r14, %rdx
	jmp	.Lhrdbfw_3015
	.p2align 4,,10
.Lhrdbfw_3106:
	movl	%r8d, %eax
	subl	%edx, %eax
	movzbl	54(%rsp,%rax), %eax
.Lhrdbfw_3015:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_3106
	movl	36(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3016
	leaq	64(%rsp), %r15
	subl	$1, %eax
	movl	$-858993459, %ecx
	leaq	(%r15,%rax,4), %rbx
	leal	-1(%r12), %r11d
	.p2align 4,,10
.Lhrdbfw_3018:
	movl	(%rbx), %r8d
	leal	9(%r11), %edi
	movl	%edi, %r9d
	.p2align 4,,10
.Lhrdbfw_3017:
	movl	%r8d, %eax
	movl	%r9d, %r10d
	subl	$1, %r9d
	mull	%ecx
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r8d
	addl	$48, %r8d
	cmpl	%r9d, %r11d
	movb	%r8b, 560(%rsp,%r10)
	movl	%edx, %r8d
	jne	.Lhrdbfw_3017
	leaq	-4(%rbx), %rax
	cmpq	%rbx, %r15
	movl	%edi, %r11d
	je	.Lhrdbfw_3107
	movq	%rax, %rbx
	jmp	.Lhrdbfw_3018
.Lhrdbfw_3107:
	movl	36(%rsp), %eax
	leal	(%rax,%rax,8), %eax
	addl	%eax, %r12d
.Lhrdbfw_3016:
	movl	%r12d, %eax
	movq	40(%rsp), %rdi
	movl	$1, %edx
	movl	$0, %ecx
	subl	%esi, %eax
	cmpl	%r12d, %esi
	cmovnb	%edx, %eax
	testl	%esi, %esi
	leal	1(%rsi), %edx
	cmovne	%edx, %ecx
	leal	(%rax,%rdi), %edx
	addl	%ecx, %edx
	cmpl	%edx, 32(%rsp)
	jb	.Lhrdbfw_2979
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbfw_3021
	movb	$45, 0(%r13)
	movl	$1, %edx
.Lhrdbfw_3021:
	cmpl	%r12d, %esi
	jnb	.Lhrdbfw_3022
	testl	%eax, %eax
	je	.Lhrdbfw_3044
	addl	%edx, %eax
	.p2align 4,,10
.Lhrdbfw_3024:
	movzbl	(%r14), %r8d
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	cmpl	%eax, %edx
	movb	%r8b, 0(%r13,%rcx)
	jne	.Lhrdbfw_3024
.Lhrdbfw_3023:
	testl	%esi, %esi
	je	.Lhrdbfw_2976
.Lhrdbfw_3025:
	cmpl	%r12d, %esi
	movl	%r12d, %r9d
	movl	%eax, %edx
	cmovbe	%esi, %r9d
	movb	$46, 0(%r13,%rdx)
	leal	1(%rax), %ecx
	subl	%r9d, %esi
	je	.Lhrdbfw_3026
	leal	1(%rsi,%rax), %r8d
	movl	%ecx, %eax
	.p2align 4,,10
.Lhrdbfw_3027:
	movl	%eax, %edx
	addl	$1, %eax
	cmpl	%eax, %r8d
	movb	$48, 0(%r13,%rdx)
	jne	.Lhrdbfw_3027
	addl	%esi, %ecx
.Lhrdbfw_3026:
	leal	(%r9,%rcx), %eax
	movl	%r12d, %edx
	subl	%r9d, %edx
	subl	%ecx, %edx
	.p2align 4,,10
.Lhrdbfw_3028:
	leal	(%rdx,%rcx), %r9d
	movl	%ecx, %r8d
	addl	$1, %ecx
	movzbl	560(%rsp,%r9), %r9d
	cmpl	%eax, %ecx
	movb	%r9b, 0(%r13,%r8)
	jne	.Lhrdbfw_3028
	jmp	.Lhrdbfw_2976
.Lhrdbfw_3101:
	movq	%rax, 256(%rsp)
	shrq	$32, %rax
	movl	$-1074, %r15d
	cmpq	$1, %rax
	sbbl	%r12d, %r12d
	addl	$2, %r12d
	jmp	.Lhrdbfw_2983
.Lhrdbfw_3100:
	testl	%edi, %edi
	jne	.Lhrdbfw_3108
	movl	$0, 64(%rsp)
	movl	$0, 36(%rsp)
	jmp	.Lhrdbfw_3011
.Lhrdbfw_2985:
	leal	1(%r8), %eax
	cmpl	%edx, %eax
	ja	.Lhrdbfw_2979
	movb	$48, (%rcx,%r8)
	jmp	.Lhrdbfw_2976
.Lhrdbfw_3022:
	leal	1(%rdx), %eax
	movb	$48, 0(%r13,%rdx)
	jmp	.Lhrdbfw_3025
.Lhrdbfw_3103:
	testl	%r11d, %r11d
	je	.Lhrdbfw_3033
	movl	256(%rsp), %edx
	jmp	.Lhrdbfw_2999
.Lhrdbfw_3044:
	movl	%edx, %eax
	jmp	.Lhrdbfw_3023
.Lhrdbfw_3033:
	xorl	%eax, %eax
	movl	$1, %r11d
	jmp	.Lhrdbfw_2998
.Lhrdbfw_3108:
	leal	-1(%rdi), %eax
	movl	%eax, 36(%rsp)
	movl	64(%rsp,%rax,4), %ecx
	jmp	.Lhrdbfw_3011
	.p2align 4,,10
.Lhrdbfw_3034:
	xorl	%eax, %eax
	movl	%ecx, %r11d
	jmp	.Lhrdbfw_2998
.Lhrdbfw_3036:
	movl	$1, %r9d
	jmp	.Lhrdbfw_3005
	.p2align 4,,15
	.globl	hrdbf_fmt_harbour
hrdbf_fmt_harbour:
	cmpl	$32, %r9d
	ja	.Lhrdbfw_3110
	jmp	hrdbf_fmt_harbour.part.42
	.p2align 4,,10
.Lhrdbfw_3110:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_char
hrdbf_write_char:
	cmpb	$67, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_3111
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	movzbl	12(%rdx), %eax
	cmpq	%r9, %rax
	cmovbe	%rax, %r9
	testq	%r9, %r9
	je	.Lhrdbfw_3113
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_3114:
	movzbl	(%r8,%rax), %r10d
	movb	%r10b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.Lhrdbfw_3114
	movzbl	12(%rdx), %eax
.Lhrdbfw_3113:
	cmpq	%rax, %r9
	jnb	.Lhrdbfw_3116
	.p2align 4,,10
.Lhrdbfw_3115:
	movb	$32, (%rcx,%r9)
	movzbl	12(%rdx), %eax
	addq	$1, %r9
	cmpq	%r9, %rax
	ja	.Lhrdbfw_3115
.Lhrdbfw_3116:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_3111:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_number_scaled
hrdbf_write_number_scaled:
	pushq	%rbp
	movl	$3, %eax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$144, %rsp
	movzbl	11(%rdx), %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.Lhrdbfw_3124
	movzbl	13(%rsi), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.Lhrdbfw_3124
	cmpl	$17, %r9d
	movzbl	12(%rsi), %edi
	ja	.Lhrdbfw_3151
	cmpb	%dil, %r14b
	jnb	.Lhrdbfw_3151
	xorl	%ebx, %ebx
	testq	%r8, %r8
	jns	.Lhrdbfw_3126
	negq	%r8
	movl	$1, %ebx
.Lhrdbfw_3126:
	movzbl	%r14b, %r13d
	cmpl	%r9d, %r13d
	jb	.Lhrdbfw_3179
	jbe	.Lhrdbfw_3130
	movl	%r13d, %eax
	subl	%r9d, %eax
	movl	%eax, %r9d
	je	.Lhrdbfw_3130
	movabs	$1844674407370955161, %rdx
	cmpq	%rdx, %r8
	ja	.Lhrdbfw_3131
	xorl	%eax, %eax
	jmp	.Lhrdbfw_3132
	.p2align 4,,10
.Lhrdbfw_3134:
	cmpq	%rdx, %r8
	ja	.Lhrdbfw_3131
.Lhrdbfw_3132:
	leaq	(%r8,%r8,4), %r8
	addl	$1, %eax
	addq	%r8, %r8
	cmpl	%eax, %r9d
	jne	.Lhrdbfw_3134
	jmp	.Lhrdbfw_3130
	.p2align 4,,10
.Lhrdbfw_3151:
	movl	$4, %eax
.Lhrdbfw_3124:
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
.Lhrdbfw_3179:
	subl	%r13d, %r9d
	je	.Lhrdbfw_3128
	movl	$1, %r10d
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_3129:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%eax, %r9d
	jne	.Lhrdbfw_3129
	movq	%r8, %rax
	xorl	%edx, %edx
	divq	%r10
	shrq $1, %r10
	movq	%rax, %r8
	cmpq	%rdx, %r10
	ja	.Lhrdbfw_3130
.Lhrdbfw_3128:
	addq	$1, %r8
.Lhrdbfw_3130:
	leaq	32(%rsp), %r9
	xorl	%r11d, %r11d
	movabs	$-3689348814741910323, %r12
	jmp	.Lhrdbfw_3135
	.p2align 4,,10
.Lhrdbfw_3153:
	movq	%rdx, %r8
	movl	%r10d, %r11d
.Lhrdbfw_3135:
	movq	%r8, %rax
	movq	%r8, %r15
	addq	$1, %r9
	mulq	%r12
	leal	1(%r11), %r10d
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %r15
	movq	%r15, %rax
	addl	$48, %eax
	movb	%al, -1(%r9)
	cmpq	$9, %r8
	ja	.Lhrdbfw_3153
	movl	%r10d, %r9d
	movl	$1, %edx
	movl	$0, %r8d
	subl	%r13d, %r9d
	cmpl	%r10d, %r13d
	cmovnb	%edx, %r9d
	testb	%r14b, %r14b
	leal	1(%r13), %edx
	cmove	%r8d, %edx
	leal	(%rbx,%r9), %r8d
	addl	%r8d, %edx
	cmpl	%edx, %edi
	jb	.Lhrdbfw_3180
	testl	%ebx, %ebx
	je	.Lhrdbfw_3141
	movb	$45, 80(%rsp)
.Lhrdbfw_3141:
	cmpl	%r10d, %r13d
	jnb	.Lhrdbfw_3142
	testl	%r9d, %r9d
	je	.Lhrdbfw_3156
	movl	%r8d, %r9d
	addl	%ebx, %r11d
	jmp	.Lhrdbfw_3144
	.p2align 4,,10
.Lhrdbfw_3181:
	movl	%r11d, %eax
	movl	%edx, %ebx
	subl	%edx, %eax
	movzbl	32(%rsp,%rax), %eax
.Lhrdbfw_3144:
	leal	1(%rbx), %edx
	movb	%al, 80(%rsp,%rbx)
	cmpl	%edx, %r8d
	jne	.Lhrdbfw_3181
.Lhrdbfw_3143:
	testb	%r14b, %r14b
	je	.Lhrdbfw_3145
	leal	1(%r9), %eax
	cmpl	%r10d, %r13d
	movl	%r9d, %edx
	cmovbe	%r13d, %r10d
	movb	$46, 80(%rsp,%rdx)
	subl	%r10d, %r13d
	je	.Lhrdbfw_3146
	leal	1(%r9,%r13), %r9d
	movl	%eax, %edx
	.p2align 4,,10
.Lhrdbfw_3147:
	movl	%edx, %r8d
	addl	$1, %edx
	cmpl	%edx, %r9d
	movb	$48, 80(%rsp,%r8)
	jne	.Lhrdbfw_3147
	addl	%r13d, %eax
.Lhrdbfw_3146:
	leal	(%r10,%rax), %r9d
	leal	-1(%r10,%rax), %r10d
	.p2align 4,,10
.Lhrdbfw_3148:
	movl	%r10d, %r8d
	movl	%eax, %edx
	subl	%eax, %r8d
	addl	$1, %eax
	movzbl	32(%rsp,%r8), %r8d
	cmpl	%r9d, %eax
	movb	%r8b, 80(%rsp,%rdx)
	jne	.Lhrdbfw_3148
.Lhrdbfw_3145:
	leaq	80(%rsp), %r8
	movq	%rsi, %rdx
	call	hrdbfw_local_put_number
	jmp	.Lhrdbfw_3124
	.p2align 4,,10
.Lhrdbfw_3180:
	movzwl	14(%rsi), %edx
	xorl	%eax, %eax
	addq	%rcx, %rdx
	.p2align 4,,10
.Lhrdbfw_3139:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.Lhrdbfw_3139
	xorl	%eax, %eax
	jmp	.Lhrdbfw_3124
	.p2align 4,,10
.Lhrdbfw_3142:
	leal	1(%rbx), %r9d
	movb	$48, 80(%rsp,%rbx)
	jmp	.Lhrdbfw_3143
	.p2align 4,,10
.Lhrdbfw_3131:
	movzwl	14(%rsi), %edx
	xorl	%eax, %eax
	addq	%rcx, %rdx
	.p2align 4,,10
.Lhrdbfw_3133:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.Lhrdbfw_3133
	xorl	%eax, %eax
	jmp	.Lhrdbfw_3124
.Lhrdbfw_3156:
	movl	%ebx, %r9d
	jmp	.Lhrdbfw_3143
	.p2align 4,,15
hrdbf_total_store:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	testl	%r9d, %r9d
	movq	128(%rsp), %rbp
	je	.Lhrdbfw_3183
	movq	%r8, %rdi
	movq	%rdx, %rbx
	movq	%rcx, %rsi
	leal	-1(%r9), %r12d
	xorl	%r14d, %r14d
	jmp	.Lhrdbfw_3185
	.p2align 4,,10
.Lhrdbfw_3193:
	movzwl	62(%r13), %eax
	cmpb	$42, (%rsi,%rax)
	je	.Lhrdbfw_3187
	leaq	1(%r14), %rax
	cmpq	%r14, %r12
	je	.Lhrdbfw_3183
	movq	%rax, %r14
.Lhrdbfw_3185:
	movzwl	(%rdi,%r14,2), %r13d
	movq	%rsi, %rcx
	movq	0(%rbp,%r14,8), %r8
	movq	%r13, %rax
	salq	$4, %r13
	movzwl	%ax, %edx
	addq	%rbx, %r13
	subl	$1, %edx
	movzbl	61(%r13), %r9d
	movslq	%edx, %rdx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rbx, %rdx
	call	hrdbf_write_number_scaled
	testl	%eax, %eax
	je	.Lhrdbfw_3193
.Lhrdbfw_3187:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
.Lhrdbfw_3183:
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,15
	.globl	hrdbf_write_number_double
hrdbf_write_number_double:
	movzbl	11(%rdx), %r8d
	movl	$3, %eax
	andl	$-9, %r8d
	cmpb	$70, %r8b
	jne	.Lhrdbfw_3205
	movzbl	13(%rdx), %r9d
	movl	$4, %eax
	cmpb	$17, %r9b
	ja	.Lhrdbfw_3205
	cmpb	12(%rdx), %r9b
	jnb	.Lhrdbfw_3205
	cmpl	$32, %r9d
	ja	.Lhrdbfw_3208
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	movq	%rdx, %rbx
	movl	$400, %edx
	andq	$-16, %rsp
	subq	$432, %rsp
	leaq	32(%rsp), %rdi
	movq	%rdi, %rcx
	call	hrdbf_fmt_harbour.part.42
	testl	%eax, %eax
	je	.Lhrdbfw_3197
	movq	%rdi, %r8
	movq	%rbx, %rdx
	movq	%rsi, %rcx
	movl	%eax, %r9d
	call	hrdbfw_local_put_number
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_3208:
	movl	$5, %eax
.Lhrdbfw_3205:
	ret
	.p2align 4,,10
.Lhrdbfw_3197:
	leaq	-24(%rbp), %rsp
	movl	$5, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,15
	.globl	hrdbf_write_date
hrdbf_write_date:
	cmpb	$68, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_3229
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	testl	%r8d, %r8d
	je	.Lhrdbfw_3231
	pushq	%rsi
	movl	%r8d, %eax
	movl	$1374389535, %esi
	movl	%r8d, %r11d
	mull	%esi
	pushq	%rbx
	shrl	$5, %edx
	movl	%edx, %eax
	movl	%edx, %r9d
	mull	%esi
	movl	%r9d, %eax
	imull	$100, %r9d, %r9d
	shrl	$5, %edx
	imull	$100, %edx, %r10d
	subl	%r9d, %r11d
	subl	%r10d, %eax
	movl	%eax, %r10d
	leal	-1(%rax), %eax
	cmpl	$11, %eax
	movl	$5, %eax
	ja	.Lhrdbfw_3209
	cmpl	$9999, %r8d
	jbe	.Lhrdbfw_3209
	testl	%r11d, %r11d
	je	.Lhrdbfw_3209
	movl	$-776530087, %edx
	movl	%r8d, %eax
	mull	%edx
	movl	%edx, %ebx
	shrl	$13, %ebx
	cmpl	$2, %r10d
	je	.Lhrdbfw_3213
	movl	%r10d, %eax
	movl	$30, %r9d
	andl	$-3, %eax
	cmpl	$4, %eax
	je	.Lhrdbfw_3215
	xorl	%r9d, %r9d
	cmpl	$9, %eax
	setne	%r9b
	addl	$30, %r9d
.Lhrdbfw_3215:
	cmpl	%r11d, %r9d
	movl	$5, %eax
	jb	.Lhrdbfw_3209
	movl	%r8d, %eax
	movl	$1801439851, %edx
	movl	$-858993459, %r9d
	mull	%edx
	movl	%edx, %esi
	shrl	$22, %esi
	movl	%esi, %eax
	mull	%r9d
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	movl	$1125899907, %edx
	addl	%eax, %eax
	subl	%eax, %esi
	movl	%r8d, %eax
	shrl	$5, %r8d
	mull	%edx
	addl	$48, %esi
	movb	%sil, (%rcx)
	movl	%edx, %esi
	shrl	$18, %esi
	movl	%esi, %eax
	mull	%r9d
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	movl	$175921861, %edx
	addl	%eax, %eax
	subl	%eax, %esi
	movl	%r8d, %eax
	mull	%edx
	addl	$48, %esi
	movb	%sil, 1(%rcx)
	movl	%edx, %r8d
	shrl	$7, %r8d
	movl	%r8d, %eax
	mull	%r9d
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r8d
	movl	%ebx, %eax
	mull	%r9d
	addl	$48, %r8d
	movb	%r8b, 2(%rcx)
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %ebx
	movl	%r10d, %eax
	mull	%r9d
	addl	$48, %ebx
	movb	%bl, 3(%rcx)
	shrl	$3, %edx
	leal	48(%rdx), %eax
	movb	%al, 4(%rcx)
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r10d
	movl	%r11d, %eax
	addl	$48, %r10d
	mull	%r9d
	movb	%r10b, 5(%rcx)
	shrl	$3, %edx
	leal	48(%rdx), %eax
	movb	%al, 6(%rcx)
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r11d
	xorl	%eax, %eax
	addl	$48, %r11d
	movb	%r11b, 7(%rcx)
.Lhrdbfw_3209:
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_3231:
	leaq	8(%rcx), %rax
	.p2align 4,,10
.Lhrdbfw_3212:
	movb	$32, (%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_3212
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_3229:
	ret
	.p2align 4,,10
.Lhrdbfw_3213:
	testb	$3, %bl
	movl	$28, %r9d
	jne	.Lhrdbfw_3215
	movl	%ebx, %eax
	movl	$29, %r9d
	mull	%esi
	movl	%edx, %eax
	shrl	$5, %eax
	imull	$100, %eax, %eax
	cmpl	%eax, %ebx
	jne	.Lhrdbfw_3215
	shrl	$7, %edx
	xorl	%r9d, %r9d
	imull	$400, %edx, %eax
	cmpl	%eax, %ebx
	sete	%r9b
	addl	$28, %r9d
	jmp	.Lhrdbfw_3215
	.p2align 4,,15
	.globl	hrdbf_write_logical
hrdbf_write_logical:
	cmpb	$76, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_3232
	cmpb	$1, %r8b
	movzwl	14(%rdx), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	xorl	%eax, %eax
.Lhrdbfw_3232:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_blank
hrdbf_write_blank:
	movzbl	11(%rdx), %eax
	movq	%rcx, %r9
	movzwl	14(%rdx), %r8d
	leal	-64(%rax), %ecx
	movl	$3, %eax
	cmpb	$20, %cl
	ja	.Lhrdbfw_3237
	movl	$1069661, %r10d
	btq	%rcx, %r10
	jnc	.Lhrdbfw_3237
	movl	$1049093, %eax
	movzbl	12(%rdx), %r10d
	shrq	%cl, %rax
	testb	$1, %al
	sete	%cl
	sall	$5, %ecx
	testl	%r10d, %r10d
	je	.Lhrdbfw_3242
	leaq	1(%r9,%r8), %rdx
	leaq	(%r9,%r8), %rax
	leal	-1(%r10), %r8d
	addq	%r8, %rdx
	.p2align 4,,10
.Lhrdbfw_3241:
	movb	%cl, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_3241
.Lhrdbfw_3242:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_3237:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_ts
hrdbf_write_ts:
	movzwl	14(%rdx), %eax
	movq	%r8, %r9
	movzbl	11(%rdx), %edx
	shrq	$32, %r9
	addq	%rax, %rcx
	cmpb	$64, %dl
	je	.Lhrdbfw_3252
	cmpb	$84, %dl
	movl	$3, %eax
	jne	.Lhrdbfw_3247
.Lhrdbfw_3252:
	leaq	4(%rcx), %rdx
	movq	%rcx, %rax
.Lhrdbfw_3250:
	movb	%r9b, (%rax)
	addq	$1, %rax
	shrq	$8, %r9
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_3250
	movl	%r8d, 4(%rcx)
	xorl	%eax, %eax
.Lhrdbfw_3247:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_double_raw
hrdbf_write_double_raw:
	cmpb	$66, 11(%rdx)
	movq	%xmm2, %r9
	movl	$3, %eax
	jne	.Lhrdbfw_3257
	cmpb	$8, 12(%rdx)
	jne	.Lhrdbfw_3257
	movzwl	14(%rdx), %r8d
	xorl	%eax, %eax
	addq	%rcx, %r8
	.p2align 4,,10
.Lhrdbfw_3259:
	leal	0(,%rax,8), %ecx
	movq	%r9, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_3259
	xorl	%eax, %eax
.Lhrdbfw_3257:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int64_scaled
hrdbf_write_int64_scaled:
	cmpb	$73, 11(%rdx)
	jne	.Lhrdbfw_3266
	cmpb	$8, 12(%rdx)
	jne	.Lhrdbfw_3266
	cmpl	$17, %r9d
	ja	.Lhrdbfw_3267
	jmp	hrdbf_write_int64_scaled.part.43
	.p2align 4,,10
.Lhrdbfw_3266:
	movl	$3, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_3267:
	movl	$4, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int64_double
hrdbf_write_int64_double:
	cmpb	$73, 11(%rdx)
	jne	.Lhrdbfw_3268
	cmpb	$8, 12(%rdx)
	jne	.Lhrdbfw_3268
	jmp	hrdbf_write_int64_double.part.44
	.p2align 4,,10
.Lhrdbfw_3268:
	movl	$3, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int32_scaled
hrdbf_write_int32_scaled:
	cmpb	$73, 11(%rdx)
	jne	.Lhrdbfw_3272
	cmpb	$4, 12(%rdx)
	jne	.Lhrdbfw_3272
	jmp	hrdbf_write_int32_scaled.part.45
	.p2align 4,,10
.Lhrdbfw_3272:
	movl	$3, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int32_double
hrdbf_write_int32_double:
	cmpb	$73, 11(%rdx)
	jne	.Lhrdbfw_3276
	cmpb	$4, 12(%rdx)
	jne	.Lhrdbfw_3276
	jmp	hrdbf_write_int32_double.part.46
	.p2align 4,,10
.Lhrdbfw_3276:
	movl	$3, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_memo_ptr
hrdbf_write_memo_ptr:
	cmpb	$77, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_3296
	movzwl	14(%rdx), %r9d
	movzbl	12(%rdx), %edx
	addq	%r9, %rcx
	cmpb	$4, %dl
	je	.Lhrdbfw_3300
	cmpb	$10, %dl
	jne	.Lhrdbfw_3296
	leaq	10(%rcx), %rdx
	movq	%rcx, %rax
	.p2align 4,,10
.Lhrdbfw_3284:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_3284
	testl	%r8d, %r8d
	je	.Lhrdbfw_3297
	pushq	%rbx
	movl	$10, %r9d
	movl	$-858993459, %r11d
	.p2align 4,,10
.Lhrdbfw_3286:
	leal	-1(%r9), %r10d
	movl	%r8d, %eax
	movl	%r8d, %ebx
	mull	%r11d
	movq	%r10, %r9
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %ebx
	movl	%ebx, %eax
	addl	$48, %eax
	cmpl	$9, %r8d
	movl	%edx, %r8d
	movb	%al, (%rcx,%r10)
	seta	%r10b
	testl	%r9d, %r9d
	setne	%al
	testb	%al, %r10b
	jne	.Lhrdbfw_3286
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_3300:
	leaq	4(%rcx), %rax
.Lhrdbfw_3283:
	movb	%r8b, (%rcx)
	addq	$1, %rcx
	shrl	$8, %r8d
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_3283
.Lhrdbfw_3297:
	xorl	%eax, %eax
.Lhrdbfw_3296:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_deleted
hrdbf_write_deleted:
	cmpb	$1, %dl
	sbbl	%eax, %eax
	andl	$-10, %eax
	addl	$42, %eax
	movb	%al, (%rcx)
	ret
	.p2align 4,,15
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
	movl	$0, 34020(%rcx)
	movq	$0, 34024(%rcx)
	movl	$0, 32992(%rcx)
	movq	34032(%rcx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3307
	movq	$0, 34032(%rbx)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_3323
.Lhrdbfw_3307:
	xorl	%esi, %esi
.Lhrdbfw_3306:
	movq	32976(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3308
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	jne	.Lhrdbfw_3324
	movl	$7, %esi
.Lhrdbfw_3308:
	movq	34040(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3309
	movq	$0, 34040(%rbx)
	call CloseHandle
	testl	%eax, %eax
	movl	$7, %eax
	cmove	%eax, %esi
.Lhrdbfw_3309:
	movq	32960(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3304
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_3312
	movq	$0, 32960(%rbx)
	movq	$0, 32968(%rbx)
.Lhrdbfw_3304:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_3324:
	movq	$0, 32976(%rbx)
	movq	$0, 32984(%rbx)
	jmp	.Lhrdbfw_3308
	.p2align 4,,10
.Lhrdbfw_3323:
	movl	$7, %esi
	jmp	.Lhrdbfw_3306
	.p2align 4,,10
.Lhrdbfw_3312:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C133:

.byte 72,82,86,70,80,32,114,101,113,117,105,114,101,115,32,97,32,102,114,101,101,32,48,120,51,48,32,116,97,98,108,101,32,119,105,116,104,111,117,116,32,105,110,100,101,120,101,115,32,111,114,32,109,101,109,111,115,0
	.align 8
.Lhrdbfw_C134:

.byte 86,105,115,117,97,108,32,70,111,120,80,114,111,32,105,115,32,114,101,97,100,45,111,110,108,121,32,105,110,32,86,48,48,54,49,66,0
	.align 8
.Lhrdbfw_C135:

.byte 115,104,97,114,101,100,32,119,114,105,116,101,32,114,101,106,101,99,116,115,32,117,110,115,117,112,112,111,114,116,101,100,32,68,66,70,32,104,101,97,100,101,114,32,102,108,97,103,115,0
.Lhrdbfw_C136:

.byte 109,101,109,111,32,112,97,116,104,32,116,111,111,32,108,111,110,103,0
	.text
	.p2align 4,,15
hrdbf_file_open.part.47:
	pushq	%rbp
	leaq	34040(%rcx), %r9
	movq	%rsp, %rbp
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	leaq	32960(%rcx), %rdx
	pushq	%rdi
	movl	%r8d, %edi
	pushq	%rsi
	leaq	32968(%rcx), %r8
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$336, %rsp
	cmpl	$4, %edi
	movb	$0, 34048(%rcx)
	movb	$0, hrdbfw_local_fsink(%rip)
	movl	$0, hrdbfw_local_fsink_len(%rip)
	je	.Lhrdbfw_3384
	movl	%edi, %eax
	movl	%edi, 34020(%rcx)
	andl	$-3, %eax
	cmpl	$1, %eax
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 34028(%rcx)
	movq	%r13, %rcx
	movl	$1, 56(%rsp)
	movl	%edi, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	$33, 32(%rsp)
	call	hrdbfw_snapshot_ex
	movl	hrdbfw_snapshot_conflict(%rip), %esi
	testl	%eax, %eax
	movl	%eax, %r14d
	jne	.Lhrdbfw_3330
	movl	34028(%rbx), %eax
	movq	32960(%rbx), %rdx
	testl	%eax, %eax
	jne	.Lhrdbfw_3385
.Lhrdbfw_3331:
	cmpl	$3, %edi
	jne	.Lhrdbfw_3386
	movzbl	28(%rdx), %eax
	testb	$-2, %al
	jne	.Lhrdbfw_3332
	movzbl	(%rdx), %eax
	movl	$3, %r12d
.Lhrdbfw_3333:
	cmpb	$-125, %al
	je	.Lhrdbfw_3339
	cmpb	$-11, %al
	je	.Lhrdbfw_3339
	subl	$48, %eax
	cmpb	$2, %al
	jbe	.Lhrdbfw_3329
	.p2align 4,,10
.Lhrdbfw_3338:
	movq	32984(%rbx), %rax
	movq	%rbx, %rcx
	movq	32976(%rbx), %r9
	movq	32968(%rbx), %r8
	movq	%rax, 32(%rsp)
	call	hrdbf_open_memo
	testl	%eax, %eax
	movl	%eax, %r14d
	sete	%al
	cmpl	$4, %edi
	jne	.Lhrdbfw_3351
	testb	%al, %al
	je	.Lhrdbfw_3351
	movl	$4, 34020(%rbx)
	cmpl	$1, %r12d
	movl	$0, 34028(%rbx)
	jle	.Lhrdbfw_3354
.Lhrdbfw_3352:
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.Lhrdbfw_3354
	movq	%rbx, %rcx
	movl	$7, %r14d
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_3325
	movl	%esi, hrdbf_open_conflict(%rip)
	movl	%r14d, %eax
.Lhrdbfw_3325:
	leaq	-48(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_3332:
	leaq	.Lhrdbfw_C135(%rip), %rcx
	movl	$3, %r14d
	call	hrdbfw_local_fset
.Lhrdbfw_3330:
	movzbl	hrdbfw_local_fsink(%rip), %ecx
	leaq	34048(%rbx), %rdx
	testb	%cl, %cl
	je	.Lhrdbfw_3348
	leaq	hrdbfw_local_fsink(%rip), %rax
	leaq	159(%rax), %r8
	.p2align 4,,10
.Lhrdbfw_3349:
	addq	$1, %rax
	movb	%cl, (%rdx)
	addq	$1, %rdx
	cmpq	%r8, %rax
	je	.Lhrdbfw_3348
	movzbl	(%rax), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_3349
.Lhrdbfw_3348:
	movb	$0, (%rdx)
.Lhrdbfw_3350:
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_3325
	movl	%esi, hrdbf_open_conflict(%rip)
	movl	%r14d, %eax
	jmp	.Lhrdbfw_3325
	.p2align 4,,10
.Lhrdbfw_3384:
	movl	$1, 34020(%rcx)
	movl	$1, 34028(%rcx)
	movq	%r13, %rcx
	movl	$1, 56(%rsp)
	movl	$1, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	$33, 32(%rsp)
	call	hrdbfw_snapshot_ex
	movl	hrdbfw_snapshot_conflict(%rip), %esi
	testl	%eax, %eax
	movl	%eax, %r14d
	jne	.Lhrdbfw_3330
	movq	32960(%rbx), %rdx
	cmpb	$48, (%rdx)
	jne	.Lhrdbfw_3328
	cmpb	$0, 28(%rdx)
	jne	.Lhrdbfw_3328
	movl	$1, %r12d
.Lhrdbfw_3329:
	testb	$2, 28(%rdx)
	je	.Lhrdbfw_3338
.Lhrdbfw_3339:
	movzbl	0(%r13), %r11d
	xorl	%r9d, %r9d
	movl	$4, %eax
	leaq	64(%rsp), %rcx
	testb	%r11b, %r11b
	je	.Lhrdbfw_3337
	movl	%r11d, %eax
	xorl	%r10d, %r10d
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	movl	$1, %r14d
	jmp	.Lhrdbfw_3336
	.p2align 4,,10
.Lhrdbfw_3388:
	leaq	1(%rcx), %r8
	cmpb	$46, %al
	movzbl	1(%r13,%rcx), %eax
	cmove	%rcx, %r9
	cmove	%r14d, %r10d
	testb	%al, %al
	je	.Lhrdbfw_3387
.Lhrdbfw_3361:
	movq	%r8, %rcx
.Lhrdbfw_3336:
	cmpb	$47, %al
	je	.Lhrdbfw_3360
	cmpb	$92, %al
	jne	.Lhrdbfw_3388
.Lhrdbfw_3360:
	movzbl	1(%r13,%rcx), %eax
	leaq	1(%rcx), %r8
	xorl	%r10d, %r10d
	testb	%al, %al
	jne	.Lhrdbfw_3361
.Lhrdbfw_3387:
	testl	%r10d, %r10d
	je	.Lhrdbfw_3341
	leaq	4(%r9), %rax
	cmpq	$259, %rax
	ja	.Lhrdbfw_3342
	testq	%r9, %r9
	je	.Lhrdbfw_3389
.Lhrdbfw_3344:
	leaq	64(%rsp), %rcx
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_3345
	.p2align 4,,10
.Lhrdbfw_3390:
	movzbl	0(%r13,%r8), %r11d
.Lhrdbfw_3345:
	movb	%r11b, (%rcx,%r8)
	addq	$1, %r8
	cmpq	%r9, %r8
	jne	.Lhrdbfw_3390
.Lhrdbfw_3337:
	movb	$46, 64(%rsp,%r9)
	movzbl	(%rdx), %r8d
	leal	-48(%r8), %r10d
	cmpb	$2, %r10b
	jbe	.Lhrdbfw_3362
	cmpb	$-11, %r8b
	je	.Lhrdbfw_3362
	movl	$100, %r8d
.Lhrdbfw_3346:
	movb	%r8b, 65(%rsp,%r9)
	movzbl	(%rdx), %edx
	leal	-48(%rdx), %r8d
	cmpb	$2, %r8b
	jbe	.Lhrdbfw_3363
	cmpb	$-11, %dl
	je	.Lhrdbfw_3363
	movl	$98, %edx
.Lhrdbfw_3347:
	movb	%dl, 66(%rsp,%r9)
	leaq	32984(%rbx), %r8
	movb	$116, 67(%rsp,%r9)
	leaq	32976(%rbx), %rdx
	movb	$0, 64(%rsp,%rax)
	leaq	34032(%rbx), %r9
	movl	$0, 56(%rsp)
	movl	%r12d, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	$512, 32(%rsp)
	call	hrdbfw_snapshot_ex
	testl	%eax, %eax
	movl	%eax, %r14d
	jne	.Lhrdbfw_3330
	movq	32960(%rbx), %rdx
	jmp	.Lhrdbfw_3338
	.p2align 4,,10
.Lhrdbfw_3385:
	movzbl	(%rdx), %eax
	subl	$48, %eax
	cmpb	$2, %al
	ja	.Lhrdbfw_3331
	leaq	.Lhrdbfw_C134(%rip), %rcx
	movl	$3, %r14d
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_3330
	.p2align 4,,10
.Lhrdbfw_3328:
	leaq	.Lhrdbfw_C133(%rip), %rcx
	movl	$3, %r14d
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_3330
	.p2align 4,,10
.Lhrdbfw_3341:
	leaq	5(%rcx), %rax
	movq	%r8, %r9
	cmpq	$259, %rax
	jbe	.Lhrdbfw_3344
.Lhrdbfw_3342:
	leaq	.Lhrdbfw_C136(%rip), %rcx
	movl	$4, %r14d
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_3330
.Lhrdbfw_3351:
	cmpl	$1, %r12d
	jle	.Lhrdbfw_3365
	testb	%al, %al
	jne	.Lhrdbfw_3352
.Lhrdbfw_3365:
	testl	%r14d, %r14d
	jne	.Lhrdbfw_3350
.Lhrdbfw_3354:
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
.Lhrdbfw_3363:
	movl	$112, %edx
	jmp	.Lhrdbfw_3347
	.p2align 4,,10
.Lhrdbfw_3362:
	movl	$102, %r8d
	jmp	.Lhrdbfw_3346
.Lhrdbfw_3386:
	movzbl	(%rdx), %eax
	movl	%edi, %r12d
	jmp	.Lhrdbfw_3333
.Lhrdbfw_3389:
	leaq	64(%rsp), %rcx
	jmp	.Lhrdbfw_3337
	.p2align 4,,15
hrdbf_app_exit:
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab+49632(%rip), %rsi
	pushq	%rbx
	leaq	1011456(%rsi), %rdi
	subq	$32, %rsp
	.p2align 4,,10
.Lhrdbfw_3392:
	leaq	-15424(%rsi), %rbx
	.p2align 4,,10
.Lhrdbfw_3393:
	movq	%rbx, %rcx
	addq	$1928, %rbx
	call	hrntx_file_close
	cmpq	%rsi, %rbx
	jne	.Lhrdbfw_3393
	leaq	-49632(%rbx), %rcx
	call	hrdbf_file_close
	leaq	126432(%rbx), %rsi
	cmpq	%rdi, %rsi
	jne	.Lhrdbfw_3392
	movl	$1, %ecx
	call ExitProcess
	.p2align 4,,15
hrdbf_app_fail:
	subq	$40, %rsp
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C137:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,111,114,32,110,101,115,116,101,100,32,68,66,70,32,99,97,108,108,98,97,99,107,10,0
	.align 8
.Lhrdbfw_C138:

.byte 104,98,99,58,32,68,66,70,32,99,97,108,108,98,97,99,107,32,99,104,97,110,103,101,100,32,105,116,115,32,99,117,114,114,101,110,116,32,114,101,99,111,114,100,32,111,114,32,97,114,101,97,10,0
	.text
	.p2align 4,,15
hrdbf_app_call_block:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$192, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	movaps	%xmm6, 32(%rsp)
	movaps	%xmm7, 48(%rsp)
	movaps	%xmm8, 64(%rsp)
	imulq	$126432, %rbx, %rax
	movq	%rbx, %rbp
	movaps	%xmm9, 80(%rsp)
	leaq	hrdbf_wa_tab(%rip), %rbx
	movaps	%xmm10, 96(%rsp)
	movaps	%xmm11, 112(%rsp)
	movaps	%xmm12, 128(%rsp)
	movaps	%xmm13, 144(%rsp)
	movaps	%xmm14, 160(%rsp)
	addq	%rax, %rbx
	testq	%rcx, %rcx
	movaps	%xmm15, 176(%rsp)
	movq	24(%rbx), %r12
	je	.Lhrdbfw_3400
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_3400
	movl	%edx, hrdbf_callback_mode(%rip)
	call	*%rcx
	cmpl	%ebp, hrdbf_wa_cur(%rip)
	movl	$0, hrdbf_callback_mode(%rip)
	jne	.Lhrdbfw_3402
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_3402
	cmpq	%r12, 24(%rbx)
	jne	.Lhrdbfw_3402
	movaps	32(%rsp), %xmm6
	movaps	48(%rsp), %xmm7
	movaps	64(%rsp), %xmm8
	movaps	80(%rsp), %xmm9
	movaps	96(%rsp), %xmm10
	movaps	112(%rsp), %xmm11
	movaps	128(%rsp), %xmm12
	movaps	144(%rsp), %xmm13
	movaps	160(%rsp), %xmm14
	movaps	176(%rsp), %xmm15
	addq	$192, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_3402:
	leaq	.Lhrdbfw_C138(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3400:
	leaq	.Lhrdbfw_C137(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C139:

.byte 104,98,99,58,32,68,66,70,32,109,97,120,105,109,117,109,32,56,32,105,110,100,101,120,32,98,97,103,115,32,112,101,114,32,97,114,101,97,10,0
	.text
	.p2align 4,,15
hrdbf_app_new_order:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %rdx, %r8
	leaq	(%r9,%r8), %rdx
	movl	119268(%rdx), %ecx
	cmpl	$8, %ecx
	je	.Lhrdbfw_3415
	leal	1(%rcx), %eax
	movl	%ecx, 119264(%rdx)
	imulq	$8704, %rcx, %rcx
	movl	%eax, 119268(%rdx)
	leaq	hrdbf_wa_tab+8704(%rip), %rdx
	addq	%r8, %rdx
	leaq	(%rcx,%r8), %rax
	addq	%rcx, %rdx
	addq	%r9, %rax
	.p2align 4,,10
.Lhrdbfw_3410:
	movl	$0, 49648(%rax)
	addq	$1088, %rax
	movl	$0, 49104(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_3410
	ret
.Lhrdbfw_3415:
	leaq	.Lhrdbfw_C139(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C140:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbfw_C141:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbfw_C142:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.text
	.p2align 4,,15
hrdbf_app_struct_check:
	leaq	hrdbf_wa_tab(%rip), %rdx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	121864(%rdx,%rax), %eax
	cmpl	$2, %eax
	je	.Lhrdbfw_3421
	cmpl	$3, %eax
	je	.Lhrdbfw_3422
	cmpl	$4, %eax
	je	.Lhrdbfw_3423
	addq	$40, %rsp
	ret
.Lhrdbfw_3421:
	leaq	.Lhrdbfw_C140(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3423:
	leaq	.Lhrdbfw_C142(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3422:
	leaq	.Lhrdbfw_C141(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C143:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,99,104,97,114,97,99,116,101,114,32,98,111,117,110,100,32,114,101,113,117,105,114,101,115,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,97,110,100,32,97,116,32,109,111,115,116,32,50,53,53,32,98,121,116,101,115,10,0
	.align 8
.Lhrdbfw_C144:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,99,111,100,101,112,97,103,101,32,99,111,110,118,101,114,115,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C145:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,83,112,97,110,105,115,104,32,115,99,111,112,101,32,107,101,121,10,0
	.align 8
.Lhrdbfw_C146:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,110,117,109,101,114,105,99,32,105,110,100,101,120,32,114,101,113,117,105,114,101,115,32,110,117,109,101,114,105,99,32,98,111,117,110,100,10,0
	.align 8
.Lhrdbfw_C149:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,110,111,110,102,105,110,105,116,101,32,110,117,109,101,114,105,99,32,98,111,117,110,100,10,0
	.align 8
.Lhrdbfw_C150:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,110,117,109,101,114,105,99,32,98,111,117,110,100,32,111,117,116,115,105,100,101,32,78,84,88,32,119,105,100,116,104,10,0
	.align 8
.Lhrdbfw_C151:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,98,111,117,110,100,32,116,121,112,101,32,105,110,99,111,109,112,97,116,105,98,108,101,32,119,105,116,104,32,99,117,114,114,101,110,116,32,105,110,100,101,120,10,0
	.text
	.p2align 4,,15
hrdbf_app_scope_encode:
	pushq	%rbp
	leaq	hrdbf_wa_tab(%rip), %r9
	movzbl	%dl, %r11d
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
	subq	$80, %rsp
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$126432, %r10, %rcx
	movl	119264(%r9,%rcx), %r13d
	imulq	$1928, %r13, %rax
	addq	%rcx, %rax
	leal	-2(%r11), %ecx
	addq	%r9, %rax
	movzwl	34236(%rax), %esi
	andl	$-3, %ecx
	movzwl	34238(%rax), %r14d
	movq	%rdx, (%rbx)
	movq	%r8, 8(%rbx)
	movl	34336(%rax), %r12d
	movl	$0, 24(%rbx)
	movl	%esi, 20(%rbx)
	jne	.Lhrdbfw_3425
	testq	%r8, %r8
	movq	%rsi, %rdi
	je	.Lhrdbfw_3426
	cmpl	$8, %r12d
	movq	-8(%r8), %r11
	je	.Lhrdbfw_3427
	testl	%r12d, %r12d
	jne	.Lhrdbfw_3428
	imulq	$7902, %r10, %rax
	leaq	4(%r14,%rax), %rax
	salq	$4, %rax
	cmpb	$67, 11(%r9,%rax)
	jne	.Lhrdbfw_3428
.Lhrdbfw_3427:
	cmpq	$255, %r11
	ja	.Lhrdbfw_3428
	cmpq	%r11, %rdi
	movl	%r11d, 24(%rbx)
	cmova	%r11d, %esi
	testq	%r11, %r11
	movl	%esi, 20(%rbx)
	je	.Lhrdbfw_3431
	movq	%rbx, %rdi
	addq	%r8, %r11
	movq	%r8, %rax
	subq	%r8, %rdi
	.p2align 4,,10
.Lhrdbfw_3432:
	movzbl	(%rax), %edx
	movb	%dl, 283(%rdi,%rax)
	addq	$1, %rax
	cmpq	%r11, %rax
	jne	.Lhrdbfw_3432
.Lhrdbfw_3431:
	imulq	$126432, %r10, %rax
	movl	121872(%r9,%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_3433
	testl	%esi, %esi
	je	.Lhrdbfw_3435
	leal	-1(%rsi), %eax
	movq	%rbx, %rdx
	leaq	1(%r8,%rax), %rcx
	subq	%r8, %rdx
	.p2align 4,,10
.Lhrdbfw_3453:
	movzbl	(%r8), %eax
	movb	%al, 28(%rdx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_3453
.Lhrdbfw_3435:
	cmpl	$8, %r12d
	je	.Lhrdbfw_3570
.Lhrdbfw_3454:
	movq	$4, (%rbx)
	movq	$0, 8(%rbx)
.Lhrdbfw_3458:
	movl	$1, 16(%rbx)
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
.Lhrdbfw_3425:
	cmpl	$7, %r12d
	je	.Lhrdbfw_3512
	cmpl	$2, %r12d
	je	.Lhrdbfw_3512
	cmpl	$11, %r11d
	jne	.Lhrdbfw_3482
	cmpl	$3, %r12d
	je	.Lhrdbfw_3483
	testl	%r12d, %r12d
	jne	.Lhrdbfw_3482
	imulq	$7902, %r10, %r10
	leaq	4(%r14,%r10), %rax
	salq	$4, %rax
	cmpb	$68, 11(%r9,%rax)
	jne	.Lhrdbfw_3482
	testq	%r8, %r8
	jne	.Lhrdbfw_3491
	movabs	$2314885530818453536, %rax
	movq	%rax, 28(%rbx)
	jmp	.Lhrdbfw_3458
	.p2align 4,,10
.Lhrdbfw_3426:
	cmpl	$8, %r12d
	je	.Lhrdbfw_3493
	testl	%r12d, %r12d
	jne	.Lhrdbfw_3428
	imulq	$7902, %r10, %rax
	leaq	4(%r14,%rax), %rax
	salq	$4, %rax
	cmpb	$67, 11(%r9,%rax)
	jne	.Lhrdbfw_3428
.Lhrdbfw_3493:
	imulq	$126432, %r10, %rax
	testw	%di, %di
	movl	$0, 20(%rbx)
	movl	121872(%r9,%rax), %edx
	jne	.Lhrdbfw_3494
	xorl	%esi, %esi
	testl	%edx, %edx
	je	.Lhrdbfw_3435
.Lhrdbfw_3433:
	imulq	$126432, %r10, %rax
	addq	%r9, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_3436
	movq	(%rax), %r11
	testq	%r11, %r11
	je	.Lhrdbfw_3436
	cmpq	$31, 8(%rax)
	jbe	.Lhrdbfw_3436
	movzbl	29(%r11), %eax
	cmpl	$1, %eax
	je	.Lhrdbfw_3571
	cmpl	$2, %eax
	je	.Lhrdbfw_3572
	cmpl	$3, %eax
	jne	.Lhrdbfw_3436
	cmpl	$437, %edx
	je	.Lhrdbfw_3501
	cmpl	$850, %edx
	je	.Lhrdbfw_3502
	leaq	hrdbf_cp1252(%rip), %rax
	cmpl	$1252, %edx
	movq	%rax, 40(%rsp)
	jne	.Lhrdbfw_3436
.Lhrdbfw_3441:
	leaq	hrdbf_cp1252(%rip), %r12
.Lhrdbfw_3440:
	testq	%r8, %r8
	movl	%esi, %esi
	jne	.Lhrdbfw_3511
	testq	%rsi, %rsi
	jne	.Lhrdbfw_3436
.Lhrdbfw_3511:
	leaq	(%r8,%rsi), %r14
	movq	%rbx, %r15
	subq	%r8, %r15
.Lhrdbfw_3443:
	testq	%rsi, %rsi
	movq	%r8, %rdi
	jne	.Lhrdbfw_3450
	jmp	.Lhrdbfw_3452
	.p2align 4,,10
.Lhrdbfw_3445:
	movzwl	%dx, %r11d
.Lhrdbfw_3447:
	testl	%ecx, %ecx
	je	.Lhrdbfw_3449
	movb	%r11b, 28(%r15,%rdi)
.Lhrdbfw_3449:
	addq	$1, %rdi
	cmpq	%r14, %rdi
	je	.Lhrdbfw_3452
.Lhrdbfw_3450:
	movzbl	(%rdi), %edx
	testb	%dl, %dl
	jns	.Lhrdbfw_3445
	movq	40(%rsp), %rax
	movzwl	-256(%rax,%rdx,2), %edx
	cmpw	$-1, %dx
	je	.Lhrdbfw_3436
	cmpw	$127, %dx
	movl	$128, %eax
	jbe	.Lhrdbfw_3445
	.p2align 4,,10
.Lhrdbfw_3446:
	cmpw	-256(%r12,%rax,2), %dx
	movl	%eax, %r11d
	je	.Lhrdbfw_3447
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.Lhrdbfw_3446
	.p2align 4,,10
.Lhrdbfw_3436:
	leaq	.Lhrdbfw_C144(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_3512:
	testl	%r11d, %r11d
	sete	%cl
	cmpl	$9, %r11d
	sete	%al
	orb	%al, %cl
	je	.Lhrdbfw_3461
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%r8, %xmm2
.Lhrdbfw_3462:
	movsd	.Lhrdbfw_C147(%rip), %xmm0
	comisd	%xmm2, %xmm0
	jb	.Lhrdbfw_3467
	comisd	.Lhrdbfw_C148(%rip), %xmm2
	jb	.Lhrdbfw_3467
	cmpl	$2, %r12d
	je	.Lhrdbfw_3573
	imulq	$7902, %r10, %r10
	leaq	4(%r14,%r10), %rax
	salq	$4, %rax
	addq	%rax, %r9
	movq	(%r9), %rax
	movq	%rax, 48(%rsp)
	movq	8(%r9), %rax
	movq	%rax, 56(%rsp)
	xorl	%eax, %eax
	testb	%cl, %cl
	movw	%ax, 62(%rsp)
	jne	.Lhrdbfw_3574
	cmpl	$12, %r11d
	je	.Lhrdbfw_3575
	leaq	48(%rsp), %rsi
	leaq	64(%rsp), %rdi
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	call	hrdbf_write_number_double
.Lhrdbfw_3478:
	testl	%eax, %eax
	jne	.Lhrdbfw_3481
	leaq	28(%rbx), %r8
	movq	%rdi, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_local_nxnum_record
	testl	%eax, %eax
	jne	.Lhrdbfw_3458
.Lhrdbfw_3481:
	leaq	.Lhrdbfw_C150(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_3461:
	cmpl	$12, %r11d
	je	.Lhrdbfw_3576
	cmpl	$5, %r11d
	jne	.Lhrdbfw_3465
	testq	%rdx, %rdx
	movq	%r8, %rax
	js	.Lhrdbfw_3577
.Lhrdbfw_3466:
	movq	%rdx, %rsi
	movq	%rax, %xmm2
	movq	%rax, 8(%rbx)
	btrq	$63, %rsi
	movq	%rsi, (%rbx)
	jmp	.Lhrdbfw_3462
	.p2align 4,,10
.Lhrdbfw_3483:
	movl	%r8d, %ecx
	call	hrdbfw_local_cxjulian
	movabs	$-9223372036854775808, %r8
	testl	%eax, %eax
	je	.Lhrdbfw_3489
	movl	%eax, %eax
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rax, %xmm1
	movq	%xmm1, %rax
	movq	%xmm1, %r8
	testq	%rax, %rax
	notq	%r8
	js	.Lhrdbfw_3489
	btcq	$63, %rax
	movq	%rax, %r8
	.p2align 4,,10
.Lhrdbfw_3489:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 4,,10
.Lhrdbfw_3490:
	movq	%r8, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.Lhrdbfw_3490
	jmp	.Lhrdbfw_3458
	.p2align 4,,10
.Lhrdbfw_3494:
	testl	%edx, %edx
	je	.Lhrdbfw_3435
	xorl	%esi, %esi
	jmp	.Lhrdbfw_3433
	.p2align 4,,10
.Lhrdbfw_3570:
	imulq	$1928, %r13, %r13
	imulq	$126432, %r10, %r10
	addq	%r13, %r10
	addq	%r10, %r9
	cmpl	$1, 34356(%r9)
	jne	.Lhrdbfw_3454
	movzbl	34364(%r9), %eax
	cmpb	$2, %al
	jbe	.Lhrdbfw_3454
	subl	$3, %eax
	cmpl	$2, %eax
	ja	.Lhrdbfw_3455
	movl	20(%rbx), %r8d
	testq	%r8, %r8
	je	.Lhrdbfw_3454
	movzbl	28(%rbx), %edx
	leaq	hrdbf_es1_ranks(%rip), %rcx
	salq	$8, %rax
	addq	%rax, %rcx
	movzbl	(%rcx,%rdx), %edx
	cmpb	$-1, %dl
	je	.Lhrdbfw_3455
	leaq	28(%rbx), %rax
	leaq	27(%rbx,%r8), %r8
	.p2align 4,,10
.Lhrdbfw_3456:
	cmpq	%r8, %rax
	movb	%dl, (%rax)
	je	.Lhrdbfw_3454
	addq	$1, %rax
	movzbl	(%rax), %edx
	movzbl	(%rcx,%rdx), %edx
	cmpb	$-1, %dl
	jne	.Lhrdbfw_3456
.Lhrdbfw_3455:
	leaq	.Lhrdbfw_C145(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_3573:
	ucomisd	.Lhrdbfw_C61(%rip), %xmm2
	jp	.Lhrdbfw_3514
	movabs	$-9223372036854775808, %r8
	jne	.Lhrdbfw_3514
.Lhrdbfw_3474:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 4,,10
.Lhrdbfw_3475:
	movq	%r8, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.Lhrdbfw_3475
	jmp	.Lhrdbfw_3458
	.p2align 4,,10
.Lhrdbfw_3491:
	leaq	35(%rbx), %rcx
	movl	$-858993459, %r9d
	leaq	27(%rbx), %r10
	.p2align 4,,10
.Lhrdbfw_3492:
	movl	%r8d, %eax
	subq	$1, %rcx
	mull	%r9d
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %r8d
	addl	$48, %r8d
	movb	%r8b, 1(%rcx)
	cmpq	%rcx, %r10
	movl	%edx, %r8d
	jne	.Lhrdbfw_3492
	jmp	.Lhrdbfw_3458
	.p2align 4,,10
.Lhrdbfw_3574:
	leaq	48(%rsp), %rsi
	xorl	%r9d, %r9d
	leaq	64(%rsp), %rdi
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	call	hrdbf_write_number_scaled
	jmp	.Lhrdbfw_3478
.Lhrdbfw_3514:
	movq	%xmm2, %rax
	movq	%xmm2, %r8
	testq	%rax, %rax
	notq	%r8
	js	.Lhrdbfw_3474
	btcq	$63, %rax
	movq	%rax, %r8
	jmp	.Lhrdbfw_3474
.Lhrdbfw_3577:
	movq	(%r8), %rax
	jmp	.Lhrdbfw_3466
.Lhrdbfw_3576:
	movzbl	%dh, %esi
	pxor	%xmm2, %xmm2
	leal	-1(%rsi), %eax
	testl	%esi, %esi
	cvtsi2sdq	%r8, %xmm2
	je	.Lhrdbfw_3462
	movsd	.Lhrdbfw_C1(%rip), %xmm0
	.p2align 4,,10
.Lhrdbfw_3464:
	divsd	%xmm0, %xmm2
	subl	$1, %eax
	cmpl	$-1, %eax
	jne	.Lhrdbfw_3464
	jmp	.Lhrdbfw_3462
.Lhrdbfw_3575:
	leaq	48(%rsp), %rsi
	movzbl	%dh, %eax
	leaq	64(%rsp), %rdi
	movl	%eax, %r9d
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	call	hrdbf_write_number_scaled
	jmp	.Lhrdbfw_3478
.Lhrdbfw_3452:
	cmpl	$1, %ecx
	jne	.Lhrdbfw_3505
	imulq	$1928, %r13, %rax
	imulq	$126432, %r10, %rdx
	addq	%rdx, %rax
	movl	34336(%r9,%rax), %r12d
	jmp	.Lhrdbfw_3435
.Lhrdbfw_3571:
	cmpl	$437, %edx
	je	.Lhrdbfw_3495
	cmpl	$850, %edx
	je	.Lhrdbfw_3496
	leaq	hrdbf_cp1252(%rip), %rax
	cmpl	$1252, %edx
	movq	%rax, 40(%rsp)
	jne	.Lhrdbfw_3436
.Lhrdbfw_3438:
	leaq	hrdbf_cp437(%rip), %r12
	jmp	.Lhrdbfw_3440
.Lhrdbfw_3572:
	leaq	hrdbf_cp850(%rip), %r12
	cmpl	$437, %edx
	je	.Lhrdbfw_3498
	cmpl	$850, %edx
	je	.Lhrdbfw_3499
	leaq	hrdbf_cp1252(%rip), %rax
	cmpl	$1252, %edx
	movq	%rax, 40(%rsp)
	je	.Lhrdbfw_3440
	jmp	.Lhrdbfw_3436
.Lhrdbfw_3495:
	leaq	hrdbf_cp437(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.Lhrdbfw_3438
.Lhrdbfw_3498:
	leaq	hrdbf_cp437(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.Lhrdbfw_3440
.Lhrdbfw_3496:
	leaq	hrdbf_cp850(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.Lhrdbfw_3438
.Lhrdbfw_3499:
	movq	%r12, 40(%rsp)
	jmp	.Lhrdbfw_3440
.Lhrdbfw_3501:
	leaq	hrdbf_cp437(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.Lhrdbfw_3441
.Lhrdbfw_3502:
	leaq	hrdbf_cp850(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.Lhrdbfw_3441
.Lhrdbfw_3428:
	leaq	.Lhrdbfw_C143(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3482:
	leaq	.Lhrdbfw_C151(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3465:
	leaq	.Lhrdbfw_C146(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3505:
	movl	$1, %ecx
	jmp	.Lhrdbfw_3443
.Lhrdbfw_3467:
	leaq	.Lhrdbfw_C149(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C152:

.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C153:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C154:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C155:

.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C156:

.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,111,100,101,112,97,103,101,32,114,101,97,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbfw_app_get_ord:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r12
	pushq	%rdi
	leaq	hrdbf_wa_tab(%rip), %rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$368, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rcx
	addq	%rdi, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_3645
	testq	%rdx, %rdx
	movq	%rdx, %rsi
	jle	.Lhrdbfw_3580
	movzwl	36(%rcx), %eax
	cmpq	%rdx, %rax
	jge	.Lhrdbfw_3581
.Lhrdbfw_3580:
	movq	$1, (%rbx)
	movq	$0, 8(%rbx)
.Lhrdbfw_3578:
	leaq	-32(%rbp), %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_3581:
	movq	%r8, %r12
	leaq	32(%rsp), %r8
	call	hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbfw_3646
	movzbl	32(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbfw_3647
	cmpb	$77, %al
	je	.Lhrdbfw_3648
	cmpb	$66, %al
	je	.Lhrdbfw_3649
	leal	-66(%rax), %edx
	cmpb	$23, %dl
	ja	.Lhrdbfw_3606
	movl	$8392849, %ecx
	btq	%rdx, %rcx
	jc	.Lhrdbfw_3650
	cmpb	$68, %al
	jne	.Lhrdbfw_3606
	movl	72(%rsp), %eax
	movq	$11, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_3578
	.p2align 4,,10
.Lhrdbfw_3648:
	movq	40(%rsp), %rcx
	leaq	112(%rsp), %rax
	movb	$0, 112(%rsp)
	movq	96(%rsp), %rdx
	testq	%rcx, %rcx
	cmove	%rax, %rcx
	call	*%r12
	testq	%rax, %rax
	je	.Lhrdbfw_3651
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbfw_3593
	movl	hrdbf_wa_cur(%rip), %edx
	sall	$5, %esi
	imulq	$126432, %rdx, %rdx
	addq	%rdx, %rdi
	movq	(%rdi), %rcx
	leal	18(%rsi), %edx
	testb	$4, (%rcx,%rdx)
	jne	.Lhrdbfw_3593
	movl	121872(%rdi), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_3593
	movq	96(%rsp), %r11
	testq	%r11, %r11
	je	.Lhrdbfw_3593
	cmpb	$0, 40(%rdi)
	je	.Lhrdbfw_3594
	testq	%rcx, %rcx
	je	.Lhrdbfw_3594
	cmpq	$31, 8(%rdi)
	jbe	.Lhrdbfw_3594
	movzbl	29(%rcx), %ecx
	cmpl	$1, %ecx
	je	.Lhrdbfw_3612
	cmpl	$2, %ecx
	je	.Lhrdbfw_3613
	cmpl	$3, %ecx
	je	.Lhrdbfw_3652
	.p2align 4,,10
.Lhrdbfw_3594:
	leaq	.Lhrdbfw_C156(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_3647:
	movq	40(%rsp), %rcx
	movzbl	33(%rsp), %edx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3653
.Lhrdbfw_3585:
	call	*%r12
	testq	%rax, %rax
	je	.Lhrdbfw_3654
.Lhrdbfw_3593:
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	leaq	-32(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_3649:
	movzbl	34(%rsp), %eax
	salq	$8, %rax
	cmpb	$0, 56(%rsp)
	movq	%rax, %rdx
	jne	.Lhrdbfw_3655
.Lhrdbfw_3605:
	movzbl	33(%rsp), %eax
	salq	$16, %rax
	orq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, (%rbx)
	movq	48(%rsp), %rax
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_3578
	.p2align 4,,10
.Lhrdbfw_3655:
	orq	$5, %rax
	movq	%rax, (%rbx)
	movq	64(%rsp), %rax
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_3578
	.p2align 4,,10
.Lhrdbfw_3650:
	movzbl	34(%rsp), %eax
	salq	$8, %rax
	movq	%rax, %rdx
	jmp	.Lhrdbfw_3605
	.p2align 4,,10
.Lhrdbfw_3653:
	leaq	112(%rsp), %rcx
	testq	%rdx, %rdx
	leaq	(%rcx,%rdx), %r8
	movq	%rcx, %rax
	je	.Lhrdbfw_3588
	.p2align 4,,10
.Lhrdbfw_3587:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.Lhrdbfw_3587
.Lhrdbfw_3588:
	movq	%rcx, 40(%rsp)
	jmp	.Lhrdbfw_3585
	.p2align 4,,10
.Lhrdbfw_3606:
	subl	$61, %eax
	cmpb	$23, %al
	ja	.Lhrdbfw_3608
	movl	$8388617, %edx
	btq	%rax, %rdx
	jnc	.Lhrdbfw_3608
	movq	80(%rsp), %rax
	movq	$17, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_3578
	.p2align 4,,10
.Lhrdbfw_3608:
	movzbl	88(%rsp), %eax
	movq	$3, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_3578
.Lhrdbfw_3645:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3612:
	leaq	hrdbf_cp437(%rip), %r12
.Lhrdbfw_3595:
	cmpl	$437, %edx
	je	.Lhrdbfw_3616
	leaq	hrdbf_cp850(%rip), %r10
	cmpl	$850, %edx
	je	.Lhrdbfw_3609
	leaq	hrdbf_cp1252(%rip), %r10
	cmpl	$1252, %edx
	jne	.Lhrdbfw_3594
.Lhrdbfw_3609:
	movq	40(%rsp), %rsi
	xorl	%edi, %edi
	testq	%rsi, %rsi
	je	.Lhrdbfw_3594
.Lhrdbfw_3596:
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_3603
	.p2align 4,,10
.Lhrdbfw_3598:
	movzwl	%cx, %r8d
.Lhrdbfw_3600:
	testl	%edi, %edi
	je	.Lhrdbfw_3602
	movb	%r8b, (%rax,%r9)
.Lhrdbfw_3602:
	addq	$1, %r9
	cmpq	%r9, %r11
	je	.Lhrdbfw_3656
.Lhrdbfw_3603:
	movzbl	(%rsi,%r9), %ecx
	testb	%cl, %cl
	jns	.Lhrdbfw_3598
	movzwl	-256(%r12,%rcx,2), %ecx
	cmpw	$-1, %cx
	je	.Lhrdbfw_3594
	cmpw	$127, %cx
	movl	$128, %edx
	ja	.Lhrdbfw_3599
	jmp	.Lhrdbfw_3598
	.p2align 4,,10
.Lhrdbfw_3601:
	addq	$1, %rdx
	cmpq	$256, %rdx
	je	.Lhrdbfw_3594
.Lhrdbfw_3599:
	cmpw	-256(%r10,%rdx,2), %cx
	movl	%edx, %r8d
	jne	.Lhrdbfw_3601
	jmp	.Lhrdbfw_3600
.Lhrdbfw_3616:
	leaq	hrdbf_cp437(%rip), %r10
	jmp	.Lhrdbfw_3609
.Lhrdbfw_3656:
	cmpl	$1, %edi
	je	.Lhrdbfw_3593
	movl	$1, %edi
	jmp	.Lhrdbfw_3596
.Lhrdbfw_3613:
	leaq	hrdbf_cp850(%rip), %r12
	jmp	.Lhrdbfw_3595
.Lhrdbfw_3652:
	leaq	hrdbf_cp1252(%rip), %r12
	jmp	.Lhrdbfw_3595
.Lhrdbfw_3646:
	leaq	.Lhrdbfw_C153(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3651:
	leaq	.Lhrdbfw_C155(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3654:
	leaq	.Lhrdbfw_C154(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C157:

.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,109,117,116,97,116,105,111,110,47,109,97,105,110,116,101,110,97,110,99,101,32,119,105,116,104,32,99,117,115,116,111,109,32,116,97,103,115,32,105,115,32,110,111,116,32,121,101,116,32,115,117,112,112,111,114,116,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_guard_custom_write:
	movl	hrdbf_wa_cur(%rip), %r11d
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %r11, %rax
	movl	119268(%rcx,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_3669
	leaq	36136(%rcx), %r11
	leaq	34208(%rcx,%rax), %r10
	addq	%rax, %r11
	leal	-1(%rdx), %eax
	imulq	$1928, %rax, %rax
	addq	%rax, %r11
	.p2align 4,,10
.Lhrdbfw_3670:
	movl	1924(%r10), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3675
	subq	$40, %rsp
.Lhrdbfw_3672:
	movq	%r10, %rcx
	call	hrntx_file_has_custom.part.20
	testl	%eax, %eax
	jne	.Lhrdbfw_3676
	addq	$1928, %r10
	cmpq	%r11, %r10
	je	.Lhrdbfw_3677
.Lhrdbfw_3660:
	movl	1924(%r10), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_3672
	addq	$1928, %r10
	cmpq	%r11, %r10
	jne	.Lhrdbfw_3660
.Lhrdbfw_3677:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_3675:
	addq	$1928, %r10
	cmpq	%r11, %r10
	jne	.Lhrdbfw_3670
	ret
.Lhrdbfw_3669:
	ret
.Lhrdbfw_3676:
	leaq	.Lhrdbfw_C157(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C158:

.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,109,117,116,97,116,105,111,110,32,111,110,32,97,32,116,97,98,108,101,32,119,105,116,104,32,97,32,109,111,100,105,102,105,99,97,116,105,111,110,32,115,116,97,109,112,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.align 8
.Lhrdbfw_C159:

.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,109,117,116,97,116,105,111,110,32,111,110,32,97,32,116,97,98,108,101,32,119,105,116,104,32,97,32,102,111,117,114,45,98,121,116,101,32,109,101,109,111,32,112,111,105,110,116,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.text
	.p2align 4,,15
hrdbf_app_guard_record_layout:
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %r10, %rdx
	addq	%r9, %rdx
	movzwl	36(%rdx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3695
	subq	$40, %rsp
	movzbl	75(%rdx), %ecx
	cmpb	$61, %cl
	je	.Lhrdbfw_3680
	imulq	$7902, %r10, %r8
	subl	$1, %eax
	addq	%rax, %r8
	movq	%rdx, %rax
	salq	$4, %r8
	addq	%r9, %r8
	jmp	.Lhrdbfw_3682
	.p2align 4,,10
.Lhrdbfw_3683:
	addq	$16, %rax
	cmpb	$61, 75(%rax)
	je	.Lhrdbfw_3680
.Lhrdbfw_3682:
	cmpq	%r8, %rax
	jne	.Lhrdbfw_3683
	imulq	$126432, %r10, %r10
	addq	%r10, %r9
	jmp	.Lhrdbfw_3685
	.p2align 4,,10
.Lhrdbfw_3684:
	cmpq	%rax, %rdx
	je	.Lhrdbfw_3678
	movzbl	91(%rdx), %ecx
	addq	$16, %rdx
.Lhrdbfw_3685:
	cmpb	$77, %cl
	jne	.Lhrdbfw_3684
	cmpb	$4, 76(%rdx)
	jne	.Lhrdbfw_3684
	movq	(%r9), %rcx
	cmpb	$-11, (%rcx)
	je	.Lhrdbfw_3684
	leaq	.Lhrdbfw_C159(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_3678:
	addq	$40, %rsp
	ret
.Lhrdbfw_3695:
	ret
.Lhrdbfw_3680:
	leaq	.Lhrdbfw_C158(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C160:

.byte 104,98,99,58,32,68,66,70,32,112,114,101,100,105,99,97,116,101,32,99,97,110,110,111,116,32,119,114,105,116,101,32,97,32,114,101,99,111,114,100,10,0
	.align 8
.Lhrdbfw_C161:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C162:

.byte 104,98,99,58,32,68,66,70,32,112,114,111,100,117,99,116,105,111,110,32,105,110,100,101,120,32,109,105,115,115,105,110,103,10,0
	.align 8
.Lhrdbfw_C163:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,119,114,105,116,101,115,32,114,101,113,117,105,114,101,32,70,76,111,99,107,10,0
	.align 8
.Lhrdbfw_C164:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,68,66,70,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,82,76,111,99,107,47,70,76,111,99,107,10,0
	.text
	.p2align 4,,15
hrdbf_app_require_writable:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbfw_3714
	movl	hrdbf_wa_cur(%rip), %esi
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rsi, %rbp
	leaq	(%rdi,%rbp), %rbx
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_3715
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_3716
	call	hrdbf_app_struct_check
	call	hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.Lhrdbfw_3702
	cmpl	$1, 121864(%rbx)
	jne	.Lhrdbfw_3717
	cmpl	$3, 34020(%rbx)
	jne	.Lhrdbfw_3704
.Lhrdbfw_3709:
	imulq	$126432, %rsi, %rsi
	movl	34024(%rdi,%rsi), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_3704
	leaq	.Lhrdbfw_C163(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_3702:
	cmpl	$3, 34020(%rbx)
	je	.Lhrdbfw_3718
.Lhrdbfw_3704:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	jmp	hrdbf_app_guard_record_layout
	.p2align 4,,10
.Lhrdbfw_3718:
	cmpl	$1, 121864(%rbx)
	movl	34024(%rbx), %eax
	je	.Lhrdbfw_3709
	testl	%eax, %eax
	jne	.Lhrdbfw_3704
	movl	32992(%rbx), %edx
	movq	24(%rbx), %rcx
	testl	%edx, %edx
	je	.Lhrdbfw_3706
	movl	32996(%rbx), %eax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_3704
	imulq	$31608, %rsi, %rsi
	subl	$1, %edx
	leaq	33000(%rdi,%rbp), %rax
	addq	%rdx, %rsi
	leaq	hrdbf_wa_tab+33000(%rip), %rdx
	leaq	(%rdx,%rsi,4), %r8
	jmp	.Lhrdbfw_3707
	.p2align 4,,10
.Lhrdbfw_3708:
	movl	(%rax), %edx
	addq	$4, %rax
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_3704
.Lhrdbfw_3707:
	cmpq	%r8, %rax
	jne	.Lhrdbfw_3708
.Lhrdbfw_3706:
	leaq	.Lhrdbfw_C164(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3716:
	leaq	.Lhrdbfw_C161(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3715:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3714:
	leaq	.Lhrdbfw_C160(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3717:
	leaq	.Lhrdbfw_C162(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C165:

.byte 104,98,99,58,32,68,66,70,32,105,109,112,111,114,116,32,115,110,97,112,115,104,111,116,32,114,101,108,101,97,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_transfer_release.isra.61:
	subq	$40, %rsp
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_3722
	addq	$40, %rsp
	ret
.Lhrdbfw_3722:
	leaq	.Lhrdbfw_C165(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
hrdbf_csv_reserve:
	movq	8(%rcx), %rax
	movl	$1073741824, %r8d
	subq	%rax, %r8
	cmpq	%rdx, %r8
	jb	.Lhrdbfw_3746
	pushq	%rdi
	addq	%rax, %rdx
	movl	$1, %eax
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movq	16(%rcx), %rbx
	cmpq	%rdx, %rbx
	jnb	.Lhrdbfw_3723
	testq	%rbx, %rbx
	jne	.Lhrdbfw_3728
	cmpq	$4096, %rdx
	movl	$4096, %ebx
	jbe	.Lhrdbfw_3727
	.p2align 4,,10
.Lhrdbfw_3728:
	addq	%rbx, %rbx
	cmpq	%rbx, %rdx
	ja	.Lhrdbfw_3728
.Lhrdbfw_3727:
	movq	%rcx, %rsi
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%rbx, %rdx
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %rdi
	je	.Lhrdbfw_3729
	cmpq	$0, 8(%rsi)
	je	.Lhrdbfw_3730
	xorl	%edx, %edx
	.p2align 4,,10
.Lhrdbfw_3731:
	movq	(%rsi), %rcx
	movzbl	(%rcx,%rdx), %ecx
	movb	%cl, (%rdi,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, 8(%rsi)
	ja	.Lhrdbfw_3731
.Lhrdbfw_3730:
	movq	(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3732
	call	hrdbf_transfer_release.isra.61
.Lhrdbfw_3732:
	movq	%rdi, (%rsi)
	movl	$1, %eax
	movq	%rbx, 16(%rsi)
.Lhrdbfw_3723:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_3729:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_3746:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
hrdbf_csv_add:
	pushq	%rdi
	movq	%r8, %rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	movq	%rdx, %rbx
	movq	%r8, %rdx
	subq	$32, %rsp
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.Lhrdbfw_3747
	leaq	(%rbx,%rdi), %r9
	testq	%rdi, %rdi
	movq	%rbx, %rdx
	je	.Lhrdbfw_3751
	.p2align 4,,10
.Lhrdbfw_3750:
	movq	8(%rsi), %rax
	addq	$1, %rdx
	movq	(%rsi), %rcx
	leaq	1(%rax), %r8
	movq	%r8, 8(%rsi)
	movzbl	-1(%rdx), %r8d
	cmpq	%r9, %rdx
	movb	%r8b, (%rcx,%rax)
	jne	.Lhrdbfw_3750
.Lhrdbfw_3751:
	movl	$1, %eax
.Lhrdbfw_3747:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C166:

.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.text
	.p2align 4,,15
hrdbf_app_require_flag_writable:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbfw_3774
	movl	hrdbf_wa_cur(%rip), %esi
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rsi, %rbp
	leaq	(%rdi,%rbp), %rbx
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_3775
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_3776
	call	hrdbf_app_struct_check
	call	hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.Lhrdbfw_3762
	cmpl	$1, 121864(%rbx)
	jne	.Lhrdbfw_3777
	cmpl	$3, 34020(%rbx)
	jne	.Lhrdbfw_3758
.Lhrdbfw_3769:
	imulq	$126432, %rsi, %rsi
	movl	34024(%rdi,%rsi), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_3758
	leaq	.Lhrdbfw_C163(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_3762:
	cmpl	$3, 34020(%rbx)
	je	.Lhrdbfw_3778
.Lhrdbfw_3758:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_3778:
	cmpl	$1, 121864(%rbx)
	movl	34024(%rbx), %eax
	je	.Lhrdbfw_3769
	testl	%eax, %eax
	jne	.Lhrdbfw_3758
	movl	32992(%rbx), %edx
	movq	24(%rbx), %rcx
	testl	%edx, %edx
	je	.Lhrdbfw_3766
	movl	32996(%rbx), %eax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_3758
	imulq	$31608, %rsi, %rsi
	subl	$1, %edx
	leaq	33000(%rdi,%rbp), %rax
	addq	%rdx, %rsi
	leaq	hrdbf_wa_tab+33000(%rip), %rdx
	leaq	(%rdx,%rsi,4), %r8
	jmp	.Lhrdbfw_3767
	.p2align 4,,10
.Lhrdbfw_3768:
	movl	(%rax), %edx
	addq	$4, %rax
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_3758
.Lhrdbfw_3767:
	cmpq	%r8, %rax
	jne	.Lhrdbfw_3768
.Lhrdbfw_3766:
	leaq	.Lhrdbfw_C164(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3776:
	leaq	.Lhrdbfw_C166(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3775:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3774:
	leaq	.Lhrdbfw_C160(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3777:
	leaq	.Lhrdbfw_C162(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C167:

.byte 104,98,99,58,32,68,66,70,32,99,111,109,109,105,116,32,103,117,97,114,100,32,102,97,105,108,101,100,10,0
.Lhrdbfw_C168:

.byte 104,98,99,58,32,68,66,70,32,99,111,109,109,105,116,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_commit_current:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$126432, %rbp, %rsi
	addq	%rbx, %rsi
	cmpb	$0, 40(%rsi)
	je	.Lhrdbfw_3779
	movl	34028(%rsi), %edi
	movq	%rbp, %rax
	movl	34020(%rsi), %edx
	testl	%edi, %edi
	jne	.Lhrdbfw_3781
	cmpl	$4, %edx
	jne	.Lhrdbfw_3779
.Lhrdbfw_3782:
	imulq	$126432, %rax, %rdx
	movl	$1, %r12d
	movl	119268(%rbx,%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_3784
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	.p2align 4,,10
.Lhrdbfw_3786:
	imulq	$126432, %rax, %rax
	movl	%r14d, %ecx
	imulq	$260, %rcx, %rdx
	imulq	$1928, %rcx, %rcx
	leaq	119784(%rax,%rdx), %rdx
	leaq	34208(%rax,%rcx), %rcx
	addq	%rbx, %rdx
	addq	%rbx, %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	movl	hrdbf_wa_cur(%rip), %eax
	cmovne	%r13d, %r12d
	addl	$1, %r14d
	imulq	$126432, %rax, %rdx
	cmpl	%r14d, 119268(%rbx,%rdx)
	ja	.Lhrdbfw_3786
.Lhrdbfw_3784:
	imulq	$126432, %rbp, %rax
	leaq FlushFileBuffers(%rip), %r13
	movq	34032(%rbx,%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3787
	call	*%r13
	testl	%eax, %eax
	movl	$0, %eax
	cmove	%eax, %r12d
.Lhrdbfw_3787:
	imulq	$126432, %rbp, %rbp
	movq	34040(%rbx,%rbp), %rcx
	call	*%r13
	testl	%eax, %eax
	movl	$0, %eax
	cmove	%eax, %r12d
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	movq	%rax, %r8
	movl	119268(%rbx,%rdx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_3789
	xorl	%ebp, %ebp
	.p2align 4,,10
.Lhrdbfw_3791:
	imulq	$126432, %rax, %rax
	movl	%ebp, %edx
	imulq	$1928, %rdx, %rcx
	leaq	34208(%rax,%rcx), %rcx
	addq	%rbx, %rcx
	cmpq	$0, 1880(%rcx)
	je	.Lhrdbfw_3790
	imulq	$260, %rdx, %rdx
	addq	$1912, %rcx
	leaq	119784(%rax,%rdx), %rdx
	addq	%rbx, %rdx
	call	hrntx_file_sync.isra.38.part.39
	movl	hrdbf_wa_cur(%rip), %r8d
	testl	%eax, %eax
	movl	$0, %eax
	cmovne	%eax, %r12d
.Lhrdbfw_3790:
	movl	%r8d, %eax
	addl	$1, %ebp
	imulq	$126432, %rax, %rdx
	cmpl	%ebp, 119268(%rbx,%rdx)
	ja	.Lhrdbfw_3791
.Lhrdbfw_3789:
	testl	%edi, %edi
	jne	.Lhrdbfw_3792
.Lhrdbfw_3794:
	testl	%r12d, %r12d
	je	.Lhrdbfw_3793
.Lhrdbfw_3779:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
.Lhrdbfw_3781:
	xorl	%edi, %edi
	cmpl	$3, %edx
	jne	.Lhrdbfw_3782
	movl	34024(%rsi), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_3782
	movl	%ecx, %r8d
	movq	34040(%rsi), %rcx
	movl	$1, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.Lhrdbfw_3783
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, %edi
	jmp	.Lhrdbfw_3782
	.p2align 4,,10
.Lhrdbfw_3792:
	movq	34040(%rsi), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.Lhrdbfw_3794
.Lhrdbfw_3793:
	leaq	.Lhrdbfw_C168(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3783:
	leaq	.Lhrdbfw_C167(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C169:

.byte 104,98,99,58,32,68,66,70,32,110,97,118,105,103,97,116,105,111,110,44,32,97,114,101,97,47,108,111,99,107,32,111,114,32,111,114,100,101,114,32,99,104,97,110,103,101,115,32,105,110,115,105,100,101,32,99,97,108,108,98,97,99,107,32,97,114,101,32,117,110,115,117,112,112,111,114,116,101,100,10,0
	.align 8
.Lhrdbfw_C170:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,114,101,113,117,105,114,101,115,32,101,120,99,108,117,115,105,118,101,32,119,114,105,116,97,98,108,101,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C171:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,99,97,110,110,111,116,32,117,115,101,32,112,114,101,118,105,111,117,115,108,121,32,99,108,111,115,101,100,32,105,110,100,101,120,32,98,97,103,115,59,32,114,101,111,112,101,110,32,97,110,100,32,97,116,116,97,99,104,32,97,108,108,32,105,110,100,101,120,101,115,10,0
	.align 8
.Lhrdbfw_C172:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,114,101,113,117,105,114,101,115,32,99,108,101,97,114,105,110,103,32,97,99,116,105,118,101,32,114,101,108,97,116,105,111,110,115,32,102,105,114,115,116,10,0
	.align 8
.Lhrdbfw_C173:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,115,105,98,108,105,110,103,32,112,97,116,104,32,116,111,111,32,108,111,110,103,10,0
	.align 8
.Lhrdbfw_C174:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,102,111,117,110,100,32,117,110,111,112,101,110,101,100,32,115,105,98,108,105,110,103,32,105,110,100,101,120,10,0
	.text
	.p2align 4,,15
hrdbf_app_maintenance_guard:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_3825
	movl	hrdbf_wa_cur(%rip), %esi
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rsi, %rax
	leaq	(%rdi,%rax), %rbx
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_3826
	movl	34028(%rbx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_3815
	cmpl	$1, 34020(%rbx)
	jne	.Lhrdbfw_3815
	call	hrdbf_app_require_writable
	movl	121868(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_3827
	leaq	hrdbf_wa_tab+1133616(%rip), %rcx
	movq	%rbx, %rax
	leaq	122160(%rdi,%rsi,4), %rdx
	leaq	(%rcx,%rsi,4), %rcx
	.p2align 4,,10
.Lhrdbfw_3820:
	movl	122160(%rax), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_3818
	movl	(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_3818
	addq	$126432, %rdx
	addq	$4, %rax
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_3820
	imulq	$126432, %rsi, %rsi
	movq	119776(%rdi,%rsi), %rax
	addq	$4, %rax
	cmpq	$259, %rax
	ja	.Lhrdbfw_3828
	call	hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	jne	.Lhrdbfw_3829
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.Lhrdbfw_3818:
	leaq	.Lhrdbfw_C172(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3815:
	leaq	.Lhrdbfw_C170(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3827:
	leaq	.Lhrdbfw_C171(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3826:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3825:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3829:
	leaq	.Lhrdbfw_C174(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3828:
	leaq	.Lhrdbfw_C173(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C175:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbfw_C176:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_close_orders:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	leaq	hrdbf_wa_tab(%rip), %rbp
	pushq	%rdi
	movl	%ecx, %edi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rax
	addq	%rbp, %rax
	cmpl	%edi, 119268(%rax)
	jbe	.Lhrdbfw_3831
	movl	$1, 121868(%rax)
	leaq	8704(%rbp), %rsi
	movl	%edi, %ebx
	.p2align 4,,10
.Lhrdbfw_3835:
	imulq	$126432, %rcx, %rcx
	movl	%ebx, %r12d
	imulq	$1928, %r12, %r14
	imulq	$260, %r12, %r13
	leaq	119784(%rcx,%r13), %rdx
	leaq	34208(%r14,%rcx), %rcx
	addq	%rbp, %rdx
	addq	%rbp, %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbfw_3839
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	34208(%r14,%rax), %rcx
	addq	%rbp, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_3840
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$8704, %r12, %r8
	imulq	$126432, %rcx, %rdx
	leaq	0(%r13,%rdx), %rax
	movb	$0, 119784(%rbp,%rax)
	leaq	(%rdx,%r8), %rax
	addq	%rsi, %rdx
	addq	%rbp, %rax
	addq	%r8, %rdx
	.p2align 4,,10
.Lhrdbfw_3834:
	movl	$0, 49648(%rax)
	addq	$1088, %rax
	movl	$0, 49104(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_3834
	imulq	$126432, %rcx, %rax
	addl	$1, %ebx
	cmpl	%ebx, 119268(%rbp,%rax)
	ja	.Lhrdbfw_3835
.Lhrdbfw_3831:
	imulq	$126432, %rcx, %rcx
	addq	%rcx, %rbp
	movl	%edi, 119268(%rbp)
	movl	$0, 119264(%rbp)
	movl	$0, 119284(%rbp)
	movq	$0, 119272(%rbp)
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbfw_3839:
	leaq	.Lhrdbfw_C175(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3840:
	leaq	.Lhrdbfw_C176(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C177:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,112,97,116,104,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbfw_C178:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,110,111,116,32,119,114,105,116,97,98,108,101,10,0
	.text
	.p2align 4,,15
hrdbf_app_maintenance_rebuild.part.67:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$592, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	movl	119268(%rsi,%rdx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_3841
	leaq CreateFileW(%rip), %r12
	leaq	64(%rsp), %rdi
	xorl	%ebx, %ebx
	leaq CloseHandle(%rip), %r13
	.p2align 4,,10
.Lhrdbfw_3846:
	imulq	$126432, %rax, %rax
	movl	%ebx, %edx
	imulq	$260, %rdx, %rdx
	leaq	119784(%rax,%rdx), %rcx
	movq	%rdi, %rdx
	addq	%rsi, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_3852
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%rdi, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1073741824, %edx
	movl	$3, 32(%rsp)
	call	*%r12
	cmpq	$-1, %rax
	je	.Lhrdbfw_3845
	movq	%rax, %rcx
	call	*%r13
	testl	%eax, %eax
	je	.Lhrdbfw_3845
	movl	hrdbf_wa_cur(%rip), %eax
	addl	$1, %ebx
	imulq	$126432, %rax, %rdx
	cmpl	119268(%rsi,%rdx), %ebx
	jb	.Lhrdbfw_3846
.Lhrdbfw_3841:
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%rbp
	ret
.Lhrdbfw_3845:
	leaq	.Lhrdbfw_C178(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3852:
	leaq	.Lhrdbfw_C177(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C179:

.byte 104,98,99,58,32,68,66,70,32,105,109,112,111,114,116,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.text
	.p2align 4,,15
hrdbf_app_import_text_impl:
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
	subq	$1600, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	movl	hrdbf_wa_cur(%rip), %eax
	movq	$0, 232(%rsp)
	movq	$0, 240(%rsp)
	movq	$0, 256(%rsp)
	movq	$0, 264(%rsp)
	testl	%r10d, %r10d
	movq	$0, 272(%rsp)
	jne	.Lhrdbfw_3863
	movl	%eax, %r15d
	movq	%rdx, %rsi
	xorl	%edx, %edx
	movl	%r9d, 220(%rsp)
	imulq	$126432, %r15, %rax
	movq	%rcx, %rbx
	movl	%r8d, %edi
	leaq	hrdbf_wa_tab(%rip), %r14
	leaq	(%r14,%rax), %r13
	movq	%r13, %rcx
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbfw_3863
	movl	34028(%r13), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3863
	cmpl	$1, 34020(%r13)
	jne	.Lhrdbfw_3863
	movl	121864(%r13), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_3863
	movl	119268(%r13), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_3863
	movl	121868(%r13), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_3863
	cmpq	$0, 122320(%r13)
	jne	.Lhrdbfw_3863
	movl	121996(%r13), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_3863
	call	hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	movl	%eax, 140(%rsp)
	jne	.Lhrdbfw_3863
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	1133616(%r14), %r8
	imulq	$126432, %rcx, %rdx
	leaq	122160(%r14,%rcx,4), %rax
	leaq	(%r8,%rcx,4), %rcx
	addq	%r14, %rdx
	.p2align 4,,10
.Lhrdbfw_3857:
	movl	122160(%rdx), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbfw_3863
	movl	(%rax), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_3863
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_3857
	movq	48(%rbp), %rcx
	call	hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.Lhrdbfw_3863
	movq	48(%rbp), %rcx
	leaq	1072(%rsp), %rax
	movq	%r13, %rdx
	movq	%rax, %r8
	movq	%rax, 200(%rsp)
	call	hrdbf_transfer_project
	testl	%eax, %eax
	je	.Lhrdbfw_3863
	movl	220(%rsp), %eax
	movl	%edi, %r8d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	leaq	800(%rsp), %r12
	movq	%r12, %r9
	movl	%eax, 32(%rsp)
	call	hrdbf_text_path
	testl	%eax, %eax
	je	.Lhrdbfw_3863
	movl	1584(%rsp), %eax
	testl	%eax, %eax
	movl	%eax, 216(%rsp)
	jne	.Lhrdbfw_3859
	movzwl	36(%r13), %eax
	movl	%eax, 216(%rsp)
.Lhrdbfw_3859:
	leaq	544(%rsp), %rax
	movq	%r12, %rcx
	movl	$0, 56(%rsp)
	leaq	232(%rsp), %rdx
	movq	%rax, %r9
	movl	$0, 48(%rsp)
	movl	$0, 40(%rsp)
	leaq	240(%rsp), %r8
	movq	$0, 32(%rsp)
	movq	$0, 544(%rsp)
	movq	%rax, 144(%rsp)
	call	hrdbfw_snapshot_ex
	movq	544(%rsp), %rcx
	movl	%eax, %ebx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3860
	call CloseHandle
	movq	232(%rsp), %rcx
	testl	%eax, %eax
	je	.Lhrdbfw_3861
.Lhrdbfw_3860:
	testl	%ebx, %ebx
	movq	232(%rsp), %rcx
	jne	.Lhrdbfw_3861
	movq	240(%rsp), %r12
	cmpq	$2, %r12
	jbe	.Lhrdbfw_3864
	cmpb	$-17, (%rcx)
	je	.Lhrdbfw_4124
.Lhrdbfw_3865:
	cmpb	$26, -1(%rcx,%r12)
	leaq	-1(%r12), %rax
	je	.Lhrdbfw_4125
.Lhrdbfw_3867:
	imulq	$126432, %r15, %rbx
	leaq	(%r14,%rbx), %rsi
	movzwl	34(%rsi), %eax
	movl	16(%rsi), %r8d
	imulq	%rax, %r8
	movzwl	32(%rsi), %eax
	addq	%rax, %r8
	cmpq	%r8, 32968(%rsi)
	jb	.Lhrdbfw_4122
	movq	32960(%rsi), %rdx
	leaq	256(%rsp), %rax
	movq	%rax, %rcx
	movq	%rax, 96(%rsp)
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.Lhrdbfw_4119
	testq	%r12, %r12
	movl	16(%rsi), %eax
	je	.Lhrdbfw_3986
	cmpl	$-1, %eax
	je	.Lhrdbfw_4119
	imulq	$7902, %r15, %rax
	xorl	%esi, %esi
	movq	%r15, 184(%rsp)
	movl	$0, 76(%rsp)
	movq	%rsi, %r15
	movq	$0, 80(%rsp)
	movl	$0, 136(%rsp)
	movq	%rbx, 104(%rsp)
	movq	%rax, 88(%rsp)
	movq	%rax, 208(%rsp)
	leaq	hrdbf_wa_tab+32(%rip), %rax
	addq	%rbx, %rax
	movq	%r12, 176(%rsp)
	movq	%rax, 64(%rsp)
	movq	%r13, 192(%rsp)
.Lhrdbfw_3871:
	movq	104(%rsp), %rax
	movq	96(%rsp), %rcx
	leaq	(%r14,%rax), %rbx
	movzwl	34(%rbx), %eax
	leaq	1(%rax), %rdx
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.Lhrdbfw_4123
	movq	264(%rsp), %rax
	movq	%rbx, %rcx
	addq	256(%rsp), %rax
	movq	%rax, 128(%rsp)
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	128(%rsp), %r8
	je	.Lhrdbfw_3876
	.p2align 4,,10
.Lhrdbfw_3873:
	movb	$32, (%r8,%rax)
	movzwl	34(%rcx), %edx
	addq	$1, %rax
	cmpq	%rax, %rdx
	ja	.Lhrdbfw_3873
.Lhrdbfw_3876:
	movl	216(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_3875
	movl	216(%rsp), %eax
	xorl	%r13d, %r13d
	movq	144(%rsp), %r12
	subl	$1, %eax
	movq	%rax, 152(%rsp)
	movq	88(%rsp), %rax
	addq	$4, %rax
	movq	%rax, 160(%rsp)
	.p2align 4,,10
.Lhrdbfw_3942:
	movl	1584(%rsp), %r9d
	movl	%r13d, %r11d
	movl	%r13d, %ebx
	testl	%r9d, %r9d
	je	.Lhrdbfw_3877
	movq	200(%rsp), %rax
	movzwl	(%rax,%r13,2), %ebx
	subl	$1, %ebx
.Lhrdbfw_3877:
	movq	160(%rsp), %rax
	movl	220(%rsp), %r8d
	movq	232(%rsp), %rdi
	addq	%rbx, %rax
	salq	$4, %rax
	addq	%r14, %rax
	testl	%r8d, %r8d
	movq	%rdi, %rcx
	movq	%rax, 168(%rsp)
	je	.Lhrdbfw_3878
	movq	208(%rsp), %rax
	movq	176(%rsp), %r8
	leaq	4(%rbx,%rax), %rdx
	salq	$4, %rdx
	subq	%r15, %r8
	addq	%r14, %rdx
	movzbl	12(%rdx), %eax
	cmpq	%r8, %rax
	ja	.Lhrdbfw_4005
	testq	%rax, %rax
	je	.Lhrdbfw_3879
	leaq	(%rdi,%r15), %r11
	xorl	%r9d, %r9d
.Lhrdbfw_3880:
	movzbl	(%r11,%r9), %r8d
	cmpl	$31, %r8d
	movl	%r8d, %r10d
	seta	%dl
	cmpl	$9, %r8d
	sete	%sil
	orb	%sil, %dl
	je	.Lhrdbfw_4005
	cmpl	$127, %r8d
	jne	.Lhrdbfw_4126
.Lhrdbfw_3992:
	movq	192(%rsp), %r13
	movl	%edx, %esi
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	movq	184(%rsp), %r15
	xorl	%edi, %edi
	.p2align 4,,10
.Lhrdbfw_3866:
	testq	%rcx, %rcx
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	je	.Lhrdbfw_3959
	call	hrdbf_transfer_release.isra.61
.Lhrdbfw_3959:
	movq	256(%rsp), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3960
	call	hrdbf_transfer_release.isra.61
.Lhrdbfw_3960:
	testb	%sil, %sil
	je	.Lhrdbfw_3961
	testq	%rdi, %rdi
	je	.Lhrdbfw_3962
	movq	%rdi, %rcx
	call	hrdbf_transfer_release.isra.61
.Lhrdbfw_3962:
	movslq	140(%rsp), %rax
	jmp	.Lhrdbfw_3853
	.p2align 4,,10
.Lhrdbfw_3861:
	testq	%rcx, %rcx
	je	.Lhrdbfw_3863
	call	hrdbf_transfer_release.isra.61
	.p2align 4,,10
.Lhrdbfw_3863:
	xorl	%eax, %eax
.Lhrdbfw_3853:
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
.Lhrdbfw_3878:
	cmpq	176(%rsp), %r15
	jnb	.Lhrdbfw_3993
	movzbl	(%rdi,%r15), %r9d
	leaq	1(%r15), %r8
	cmpb	$34, %r9b
	je	.Lhrdbfw_4127
	cmpb	$44, %r9b
	movzbl	%r9b, %edx
	ja	.Lhrdbfw_3973
	movabs	$17592186053632, %rax
	btq	%r9, %rax
	jc	.Lhrdbfw_3995
.Lhrdbfw_3973:
	cmpl	$34, %edx
	je	.Lhrdbfw_4109
	leaq	288(%rsp), %r10
	movq	%r15, %rsi
	movq	%r13, 120(%rsp)
	subq	%r15, %r10
	notq	%rsi
.Lhrdbfw_3895:
	cmpl	$31, %edx
	ja	.Lhrdbfw_3890
	cmpl	$9, %edx
	je	.Lhrdbfw_3890
	cmpl	$13, %edx
	je	.Lhrdbfw_3891
	cmpl	$10, %edx
	je	.Lhrdbfw_3891
.Lhrdbfw_4109:
	leal	1(%r11), %eax
	cmpl	%eax, 216(%rsp)
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	je	.Lhrdbfw_4007
.Lhrdbfw_3981:
	movq	%rdi, %rcx
	.p2align 4,,10
.Lhrdbfw_4007:
	movl	$0, 140(%rsp)
.Lhrdbfw_4122:
	movl	$1, %esi
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	jmp	.Lhrdbfw_3866
	.p2align 4,,10
.Lhrdbfw_4005:
	movq	192(%rsp), %r13
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	movq	184(%rsp), %r15
	movl	$1, %esi
	jmp	.Lhrdbfw_3866
	.p2align 4,,10
.Lhrdbfw_3890:
	cmpl	$127, %edx
	je	.Lhrdbfw_4109
.Lhrdbfw_3891:
	movq	%r8, %rax
	movb	%r9b, -1(%r10,%r8)
	subq	%r15, %rax
	cmpq	176(%rsp), %r8
	je	.Lhrdbfw_4128
	movzbl	(%rdi,%r8), %r9d
	cmpb	$44, %r9b
	jbe	.Lhrdbfw_3896
	addq	$1, %r8
	movzbl	%r9b, %edx
.Lhrdbfw_3897:
	leaq	(%rsi,%r8), %rax
	cmpq	$255, %rax
	sete	%r13b
	cmpl	$34, %edx
	sete	%al
	orb	%al, %r13b
	je	.Lhrdbfw_3895
	jmp	.Lhrdbfw_4109
	.p2align 4,,10
.Lhrdbfw_4126:
	cmpl	$13, %r8d
	sete	%dl
	cmpl	$10, %r8d
	sete	%r8b
	orb	%r8b, %dl
	jne	.Lhrdbfw_3992
	movb	%r10b, 288(%rsp,%r9)
	addq	$1, %r9
	leaq	288(%rsp), %r8
	cmpq	%r9, %rax
	jne	.Lhrdbfw_3880
	movq	208(%rsp), %rsi
	addq	%rax, %r15
	leaq	4(%rbx,%rsi), %rdx
	salq	$4, %rdx
	addq	%r14, %rdx
	movzbl	11(%rdx), %r10d
	cmpb	$67, %r10b
	je	.Lhrdbfw_4129
	.p2align 4,,10
.Lhrdbfw_3979:
	movl	%r10d, %r11d
	andl	$-9, %r11d
	testq	%rax, %rax
	je	.Lhrdbfw_3904
	leaq	288(%rsp), %r8
	xorl	%ecx, %ecx
	cmpb	$32, 288(%rsp)
	movq	%r8, %r9
	jne	.Lhrdbfw_3906
	leaq	1(%r8), %rdx
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_3914
	.p2align 4,,10
.Lhrdbfw_4130:
	addq	$1, %rdx
	cmpb	$32, -1(%rdx)
	jne	.Lhrdbfw_3906
.Lhrdbfw_3914:
	addq	$1, %rcx
	movq	%rdx, %r9
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_4130
	xorl	%edx, %edx
	cmpb	$70, %r11b
	jne	.Lhrdbfw_3918
	movq	208(%rsp), %rax
	xorl	%edx, %edx
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r14,%rax), %ecx
.Lhrdbfw_3967:
	xorl	%eax, %eax
	testq	%rcx, %rcx
	je	.Lhrdbfw_3924
	.p2align 4,,10
.Lhrdbfw_3920:
	cmpq	%rdx, %rax
	movl	$32, %r8d
	jnb	.Lhrdbfw_3923
	movzbl	(%r9,%rax), %r8d
.Lhrdbfw_3923:
	movb	%r8b, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_3920
.Lhrdbfw_3924:
	movq	168(%rsp), %rdx
	leaq	248(%rsp), %r8
	movq	%r12, %rcx
	call	hrdbf_number
	testl	%eax, %eax
	jne	.Lhrdbfw_4121
	movq	208(%rsp), %rax
	movq	128(%rsp), %rsi
	movq	248(%rsp), %r8
	movq	168(%rsp), %rdx
	leaq	4(%rbx,%rax), %rbx
	salq	$4, %rbx
	movq	%rsi, %rcx
	addq	%r14, %rbx
	movzbl	13(%rbx), %r9d
	call	hrdbf_write_number_scaled
	testl	%eax, %eax
	jne	.Lhrdbfw_4121
	movzwl	14(%rbx), %eax
	cmpb	$42, (%rsi,%rax)
	setne	%al
	movzbl	%al, %eax
.Lhrdbfw_3926:
	testl	%eax, %eax
	je	.Lhrdbfw_4123
.Lhrdbfw_3941:
	cmpq	%r13, 152(%rsp)
	leaq	1(%r13), %rax
	je	.Lhrdbfw_3875
	movq	%rax, %r13
	jmp	.Lhrdbfw_3942
	.p2align 4,,10
.Lhrdbfw_3906:
	leaq	-1(%rax), %rdx
	cmpb	$32, 288(%rsp,%rdx)
	je	.Lhrdbfw_3915
	jmp	.Lhrdbfw_4131
	.p2align 4,,10
.Lhrdbfw_4132:
	movq	%rax, %rdx
.Lhrdbfw_3915:
	cmpq	%rcx, %rdx
	jbe	.Lhrdbfw_3916
	cmpb	$32, -1(%r8,%rdx)
	leaq	-1(%rdx), %rax
	je	.Lhrdbfw_4132
.Lhrdbfw_3916:
	subq	%rcx, %rdx
	cmpb	$70, %r11b
	jne	.Lhrdbfw_3918
	movq	208(%rsp), %rax
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r14,%rax), %ecx
	cmpq	%rcx, %rdx
	jbe	.Lhrdbfw_3967
.Lhrdbfw_3919:
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	movq	184(%rsp), %r15
	movl	$1, %esi
	xorl	%edi, %edi
	jmp	.Lhrdbfw_3866
	.p2align 4,,10
.Lhrdbfw_3918:
	cmpb	$68, %r10b
	je	.Lhrdbfw_4133
	cmpb	$76, %r10b
	jne	.Lhrdbfw_3919
	testq	%rdx, %rdx
	je	.Lhrdbfw_3928
	movzbl	(%r9), %eax
	leal	-97(%rax), %r8d
	leal	-32(%rax), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %eax
	cmpq	$1, %rdx
	jne	.Lhrdbfw_3919
	movzbl	%al, %eax
	cmpl	$84, %eax
	setne	%sil
	cmpl	$70, %eax
	setne	%dl
	andb	%dl, %sil
	je	.Lhrdbfw_3938
	cmpl	$63, %eax
	jne	.Lhrdbfw_4134
.Lhrdbfw_3928:
	movq	208(%rsp), %rax
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzwl	14(%r14,%rax), %edx
	movl	$70, %eax
	addq	128(%rsp), %rdx
	movb	%al, (%rdx)
	jmp	.Lhrdbfw_3941
	.p2align 4,,10
.Lhrdbfw_3993:
	xorl	%eax, %eax
.Lhrdbfw_3882:
	cmpq	176(%rsp), %r15
	je	.Lhrdbfw_3893
	movzbl	(%rdi,%r15), %edx
	leaq	1(%r15), %r8
	.p2align 4,,10
.Lhrdbfw_3972:
	cmpl	$44, %edx
	je	.Lhrdbfw_3898
	cmpl	$13, %edx
	je	.Lhrdbfw_4135
	cmpl	$10, %edx
	jne	.Lhrdbfw_4109
	movq	%r8, %r15
.Lhrdbfw_3902:
	addl	$1, %r11d
	cmpl	%r11d, 216(%rsp)
	jne	.Lhrdbfw_3900
.Lhrdbfw_3970:
	movq	208(%rsp), %rsi
	leaq	4(%rbx,%rsi), %rdx
	salq	$4, %rdx
	addq	%r14, %rdx
	movzbl	11(%rdx), %r10d
	cmpb	$67, %r10b
	jne	.Lhrdbfw_3979
	movzbl	12(%rdx), %ecx
	cmpq	%rax, %rcx
	jnb	.Lhrdbfw_3907
	movq	192(%rsp), %r13
	movq	%rdi, %rcx
	movq	184(%rsp), %r15
	jmp	.Lhrdbfw_4007
.Lhrdbfw_3875:
	movl	220(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_3943
	cmpq	176(%rsp), %r15
	je	.Lhrdbfw_3943
	movq	232(%rsp), %rcx
	movzbl	(%rcx,%r15), %eax
	cmpb	$13, %al
	je	.Lhrdbfw_4136
.Lhrdbfw_3944:
	cmpb	$10, %al
	jne	.Lhrdbfw_4005
	addq	$1, %r15
.Lhrdbfw_3943:
	addq	$1, 80(%rsp)
	movq	104(%rsp), %rax
	cmpq	$0, 48(%rbp)
	movl	16(%r14,%rax), %esi
	je	.Lhrdbfw_3945
	movq	48(%rbp), %rax
	movq	32(%rax), %rax
	cmpq	$1, %rax
	je	.Lhrdbfw_4137
	cmpq	$2, %rax
	jne	.Lhrdbfw_3948
	movq	48(%rbp), %rax
	movq	80(%rsp), %rdi
	cmpq	%rdi, 40(%rax)
	je	.Lhrdbfw_3948
.Lhrdbfw_3947:
	cmpq	176(%rsp), %r15
	jnb	.Lhrdbfw_4138
	notl	%esi
	cmpl	136(%rsp), %esi
	jne	.Lhrdbfw_3871
	.p2align 4,,10
.Lhrdbfw_4121:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
.Lhrdbfw_4119:
	movq	232(%rsp), %rcx
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	movl	$1, %esi
	jmp	.Lhrdbfw_3866
	.p2align 4,,10
.Lhrdbfw_3896:
	movabs	$17592186053632, %r13
	leaq	1(%r8), %rdx
	btq	%r9, %r13
	movq	%rdx, 112(%rsp)
	movzbl	%r9b, %edx
	jc	.Lhrdbfw_4139
	movq	112(%rsp), %r8
	jmp	.Lhrdbfw_3897
	.p2align 4,,10
.Lhrdbfw_3864:
	testq	%r12, %r12
	jne	.Lhrdbfw_3865
.Lhrdbfw_4120:
	movl	$1, %esi
	xorl	%ebx, %ebx
	xorl	%edi, %edi
	movl	$1, 140(%rsp)
	jmp	.Lhrdbfw_3866
	.p2align 4,,10
.Lhrdbfw_3961:
	movq	%r12, %r8
	movq	%rdi, %rdx
	movq	%r13, %rcx
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.Lhrdbfw_4140
	imulq	$126432, %r15, %rsi
	addq	%r14, %rsi
	movq	32960(%rsi), %rcx
	call	hrdbf_transfer_release.isra.61
	movl	%ebx, %eax
	movq	%rdi, 32960(%rsi)
	movq	%r12, 32968(%rsi)
	movq	%rax, 24(%r13)
	xorl	%eax, %eax
	movw	%ax, 38(%r13)
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdi, 0(%r13)
	movq	%r12, 8(%r13)
	movl	%ebx, 16(%r13)
	imulq	$126432, %rax, %rax
	movl	$0, 119280(%r14,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_3853
	.p2align 4,,10
.Lhrdbfw_4133:
	testq	$-9, %rdx
	jne	.Lhrdbfw_3919
	testq	%rdx, %rdx
	je	.Lhrdbfw_4000
	movzbl	(%r9), %eax
	leal	-48(%rax), %ecx
	cmpb	$9, %cl
	ja	.Lhrdbfw_4115
	leaq	1(%r9), %rcx
	addq	%r9, %rdx
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_3933
	.p2align 4,,10
.Lhrdbfw_3934:
	movzbl	(%rcx), %eax
	addq	$1, %rcx
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.Lhrdbfw_4115
.Lhrdbfw_3933:
	leal	(%rbx,%rbx,4), %r8d
	cmpq	%rcx, %rdx
	leal	-48(%rax,%r8,2), %ebx
	jne	.Lhrdbfw_3934
	testl	%ebx, %ebx
	jne	.Lhrdbfw_3927
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	movq	184(%rsp), %r15
	movl	$1, %esi
	jmp	.Lhrdbfw_3866
	.p2align 4,,10
.Lhrdbfw_4125:
	testq	%rax, %rax
	je	.Lhrdbfw_3984
	movq	%rax, %r12
	jmp	.Lhrdbfw_3867
	.p2align 4,,10
.Lhrdbfw_3907:
	movzwl	14(%rdx), %ecx
	leaq	288(%rsp), %r8
	addq	128(%rsp), %rcx
	testq	%rax, %rax
	je	.Lhrdbfw_3912
.Lhrdbfw_3908:
	xorl	%edx, %edx
	.p2align 4,,10
.Lhrdbfw_3911:
	movzbl	(%r8,%rdx), %r9d
	movb	%r9b, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_3911
.Lhrdbfw_3912:
	movq	208(%rsp), %rsi
	leaq	4(%rbx,%rsi), %r8
	salq	$4, %r8
	addq	%r14, %r8
	movzbl	12(%r8), %edx
	cmpq	%rax, %rdx
	jbe	.Lhrdbfw_3941
	.p2align 4,,10
.Lhrdbfw_3909:
	movb	$32, (%rcx,%rax)
	movzbl	12(%r8), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbfw_3909
	jmp	.Lhrdbfw_3941
	.p2align 4,,10
.Lhrdbfw_4127:
	movq	176(%rsp), %rsi
	cmpq	%rsi, %r8
	jnb	.Lhrdbfw_4109
	leaq	287(%rsp), %r10
	xorl	%eax, %eax
.Lhrdbfw_3889:
	movzbl	(%rdi,%r8), %edx
	leaq	1(%r8), %r15
	cmpl	$34, %edx
	movl	%edx, %r9d
	je	.Lhrdbfw_4141
	cmpq	$255, %rax
	je	.Lhrdbfw_4109
	cmpl	$31, %edx
	ja	.Lhrdbfw_3888
	cmpl	$9, %edx
	je	.Lhrdbfw_3888
	cmpl	$13, %edx
	je	.Lhrdbfw_3994
	cmpl	$10, %edx
	jne	.Lhrdbfw_4109
.Lhrdbfw_3994:
	movq	%r15, %r8
.Lhrdbfw_3887:
	addq	$1, %rax
	cmpq	%rsi, %r8
	movb	%r9b, (%r10,%rax)
	jb	.Lhrdbfw_3889
	jmp	.Lhrdbfw_4109
	.p2align 4,,10
.Lhrdbfw_4141:
	cmpq	%rsi, %r15
	jnb	.Lhrdbfw_3882
	movzbl	(%rdi,%r15), %edx
	cmpb	$34, %dl
	jne	.Lhrdbfw_3886
	cmpq	$255, %rax
	je	.Lhrdbfw_4109
	addq	$2, %r8
	jmp	.Lhrdbfw_3887
	.p2align 4,,10
.Lhrdbfw_4124:
	cmpb	$-69, 1(%rcx)
	jne	.Lhrdbfw_3865
	cmpb	$-65, 2(%rcx)
	jne	.Lhrdbfw_3865
	jmp	.Lhrdbfw_4122
	.p2align 4,,10
.Lhrdbfw_3904:
	cmpb	$70, %r11b
	jne	.Lhrdbfw_4142
	movq	208(%rsp), %rax
	xorl	%edx, %edx
	leaq	288(%rsp), %r9
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r14,%rax), %ecx
	jmp	.Lhrdbfw_3967
.Lhrdbfw_4115:
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	movq	184(%rsp), %r15
	movl	$1, %esi
	xorl	%edi, %edi
	jmp	.Lhrdbfw_3866
.Lhrdbfw_3995:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_3972
.Lhrdbfw_3888:
	cmpl	$127, %edx
	je	.Lhrdbfw_4109
	jmp	.Lhrdbfw_3994
	.p2align 4,,10
.Lhrdbfw_4139:
	leaq	1(%r8), %rsi
	movq	%r8, %r15
	movq	120(%rsp), %r13
	movq	%rsi, %r8
	jmp	.Lhrdbfw_3972
.Lhrdbfw_3900:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	jmp	.Lhrdbfw_3981
.Lhrdbfw_4142:
	cmpb	$68, %r10b
	je	.Lhrdbfw_4000
	cmpb	$76, %r10b
	jne	.Lhrdbfw_3919
	jmp	.Lhrdbfw_3928
.Lhrdbfw_4131:
	movq	%rax, %rdx
	jmp	.Lhrdbfw_3916
.Lhrdbfw_4144:
	movq	48(%rbp), %rax
	movq	16(%rax), %rcx
	testq	%rcx, %rcx
	jne	.Lhrdbfw_3951
	movq	%r8, (%rbx)
	movq	%r10, 8(%rbx)
	movl	%esi, 16(%rbx)
	movq	%r13, 24(%rbx)
	movb	%r12b, 38(%rbx)
	movb	%dil, 39(%rbx)
.Lhrdbfw_3945:
	movq	104(%rsp), %rax
	addl	$1, 136(%rsp)
	movzwl	34(%r14,%rax), %eax
	addq	%rax, 264(%rsp)
	jmp	.Lhrdbfw_3947
.Lhrdbfw_4135:
	cmpq	176(%rsp), %r8
	je	.Lhrdbfw_3900
	cmpb	$10, (%rdi,%r8)
	jne	.Lhrdbfw_3900
	addq	$2, %r15
	jmp	.Lhrdbfw_3902
.Lhrdbfw_4000:
	xorl	%ebx, %ebx
.Lhrdbfw_3927:
	movq	168(%rsp), %rdx
	movl	%ebx, %r8d
	movq	128(%rsp), %rcx
	call	hrdbf_write_date
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	jmp	.Lhrdbfw_3926
.Lhrdbfw_3938:
	movq	208(%rsp), %rdi
	movl	$70, %ecx
	leaq	4(%rbx,%rdi), %rdx
	salq	$4, %rdx
	movzwl	14(%r14,%rdx), %edx
	addq	128(%rsp), %rdx
	cmpl	$84, %eax
	movl	$84, %eax
	cmovne	%ecx, %eax
	movb	%al, (%rdx)
	jmp	.Lhrdbfw_3941
.Lhrdbfw_3898:
	addl	$1, %r11d
	cmpl	%r11d, 216(%rsp)
	je	.Lhrdbfw_3900
	movq	%r8, %r15
	jmp	.Lhrdbfw_3970
	.p2align 4,,10
.Lhrdbfw_4137:
	movq	48(%rbp), %rax
	movq	80(%rsp), %rdi
	cmpq	%rdi, 40(%rax)
	jb	.Lhrdbfw_3947
.Lhrdbfw_3948:
	cmpl	$1, 76(%rsp)
	je	.Lhrdbfw_3947
	movq	104(%rsp), %rax
	movq	264(%rsp), %rdx
	leaq	(%r14,%rax), %rbx
	movq	48(%rbp), %rax
	movq	(%rbx), %r8
	movq	8(%rbx), %r10
	movq	24(%rbx), %r13
	movq	24(%rax), %rcx
	movzbl	38(%rbx), %r12d
	movzbl	39(%rbx), %edi
	testq	%rcx, %rcx
	je	.Lhrdbfw_4143
	movq	256(%rsp), %rax
	movq	%r10, 152(%rsp)
	movq	%r8, 160(%rsp)
	movq	%rax, (%rbx)
	movzwl	34(%rbx), %eax
	addq	%rdx, %rax
	movl	$1, %edx
	movq	%rax, 8(%rbx)
	movl	136(%rsp), %eax
	leal	1(%rax,%rsi), %r9d
	movq	64(%rsp), %rax
	movl	%r9d, 16(%rbx)
	movq	%r9, 24(%rbx)
	movq	%r9, 168(%rsp)
	movw	$0, 6(%rax)
	call	hrdbf_app_call_block
	movq	168(%rsp), %r9
	movq	64(%rsp), %rcx
	testq	%rax, %rax
	movq	160(%rsp), %r8
	movq	152(%rsp), %r10
	movq	%r9, 24(%rbx)
	movw	$0, 6(%rcx)
	jne	.Lhrdbfw_4144
	movq	%r8, (%rbx)
	movq	%r10, 8(%rbx)
	movl	%esi, 16(%rbx)
	movq	%r13, 24(%rbx)
	movb	%r12b, 38(%rbx)
	movb	%dil, 39(%rbx)
	movl	$1, 76(%rsp)
	jmp	.Lhrdbfw_3947
.Lhrdbfw_3879:
	movzbl	11(%rdx), %r10d
	movl	%r10d, %r11d
	andl	$-9, %r11d
	cmpb	$67, %r10b
	jne	.Lhrdbfw_3904
	movzwl	14(%rdx), %ecx
	addq	128(%rsp), %rcx
	jmp	.Lhrdbfw_3912
.Lhrdbfw_4128:
	movq	120(%rsp), %r13
.Lhrdbfw_3893:
	addl	$1, %r11d
	cmpl	%r11d, 216(%rsp)
	jne	.Lhrdbfw_3900
	movq	176(%rsp), %r15
	jmp	.Lhrdbfw_3970
.Lhrdbfw_4134:
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	movq	184(%rsp), %r15
	xorl	%edi, %edi
	jmp	.Lhrdbfw_3866
.Lhrdbfw_4136:
	addq	$1, %r15
	cmpq	176(%rsp), %r15
	je	.Lhrdbfw_4005
	movzbl	(%rcx,%r15), %eax
	jmp	.Lhrdbfw_3944
.Lhrdbfw_4143:
	movq	16(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_3945
	movq	256(%rsp), %rax
	movq	%rax, (%rbx)
	movzwl	34(%rbx), %eax
	addq	%rdx, %rax
	movq	%rax, 8(%rbx)
	movl	136(%rsp), %eax
	leal	1(%rax,%rsi), %eax
	movl	%eax, 16(%rbx)
	movq	%rax, 24(%rbx)
.Lhrdbfw_3951:
	movq	104(%rsp), %rbx
	leaq	hrdbf_wa_tab+32(%rip), %rax
	movl	$1, %edx
	movq	%r10, 160(%rsp)
	movq	%r8, 168(%rsp)
	movw	$0, 6(%rax,%rbx)
	call	hrdbf_app_call_block
	movq	168(%rsp), %r8
	testq	%rax, %rax
	movq	160(%rsp), %r10
	jne	.Lhrdbfw_3952
	leaq	(%r14,%rbx), %rax
	movq	%r8, (%rax)
	movq	%r10, 8(%rax)
	movl	%esi, 16(%rax)
	movq	%r13, 24(%rax)
	movb	%r12b, 38(%rax)
	movb	%dil, 39(%rax)
	jmp	.Lhrdbfw_3947
.Lhrdbfw_4129:
	movzwl	14(%rdx), %ecx
	addq	128(%rsp), %rcx
	jmp	.Lhrdbfw_3908
.Lhrdbfw_4123:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	movq	232(%rsp), %rcx
	jmp	.Lhrdbfw_4007
.Lhrdbfw_3986:
	movl	$0, 136(%rsp)
.Lhrdbfw_3869:
	imulq	$126432, %r15, %rax
	movl	136(%rsp), %ebx
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	addl	16(%r14,%rax), %ebx
	movq	264(%rsp), %rax
	leaq	1(%rax), %rdx
	movq	%rdx, 264(%rsp)
	movq	256(%rsp), %rdx
	movb	$26, (%rdx,%rax)
	movq	264(%rsp), %r12
	movq	%r12, %rdx
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %rdi
	je	.Lhrdbfw_3956
	xorl	%eax, %eax
	testq	%r12, %r12
	je	.Lhrdbfw_3958
.Lhrdbfw_3955:
	movq	256(%rsp), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.Lhrdbfw_3955
.Lhrdbfw_3958:
	movl	%ebx, %edx
	movq	%rdi, %rcx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.Lhrdbfw_3956
	xorl	%r9d, %r9d
	movq	%r12, %r8
	movq	%rdi, %rdx
	movq	$0, 32(%rsp)
	leaq	hrdbf_maintenance_view(%rip), %rcx
	xorl	%esi, %esi
	call	hrdbf_open_memo
	movq	232(%rsp), %rcx
	testl	%eax, %eax
	sete	%sil
	movl	%esi, 140(%rsp)
	setne	%sil
	cmpl	$0, 136(%rsp)
	sete	%al
	orl	%eax, %esi
	jmp	.Lhrdbfw_3866
.Lhrdbfw_3956:
	movq	232(%rsp), %rcx
	movl	$1, %esi
	jmp	.Lhrdbfw_3866
.Lhrdbfw_3886:
	addq	$2, %r8
	jmp	.Lhrdbfw_3972
.Lhrdbfw_3952:
	movq	104(%rsp), %rax
	addq	%r14, %rax
	movq	%r8, (%rax)
	movq	%r10, 8(%rax)
	movl	%esi, 16(%rax)
	movq	%r13, 24(%rax)
	movb	%r12b, 38(%rax)
	movb	%dil, 39(%rax)
	jmp	.Lhrdbfw_3945
.Lhrdbfw_4138:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	jmp	.Lhrdbfw_3869
.Lhrdbfw_3984:
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_4120
.Lhrdbfw_4140:
	movq	%rdi, %rcx
	call	hrdbf_transfer_release.isra.61
	leaq	.Lhrdbfw_C179(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C180:

.byte 10,0
	.text
	.p2align 4,,15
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
	leaq	hrdbf_app_pre_field(%rip), %rdx
	movq	%rsi, %r9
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
	movq	$0, 32(%rsp)
	leaq	.Lhrdbfw_C180(%rip), %rdx
	movq	%rax, %rcx
	call	*%rbx
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rbx
	imulq	$126432, %rax, %rax
	movl	119264(%rbx,%rax), %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	addq	%rbx, %rcx
	call	hrntx_file_close
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rcx
	addq	%rbx, %rcx
	call	hrdbf_file_close
	movl	$1, %ecx
	call ExitProcess
	.p2align 4,,15
	.globl	hrdbf_file_open
hrdbf_file_open:
	pushq	%rdi
	movl	%r8d, %edi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	movb	$0, 34048(%rcx)
	movl	$0, hrdbf_open_conflict(%rip)
	movb	$0, hrdbfw_local_fsink(%rip)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_4147
	addq	$32, %rsp
	movl	%edi, %r8d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	popq	%rbx
	popq	%rsi
	popq	%rdi
	jmp	hrdbf_file_open.part.47
	.p2align 4,,10
.Lhrdbfw_4147:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,15
	.globl	hrdbf_file_lock
hrdbf_file_lock:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_4164
	movl	34028(%rcx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_4164
	movl	34020(%rcx), %esi
	cmpl	$1, %esi
	je	.Lhrdbfw_4150
	movl	34024(%rcx), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_4156
	cmpl	$3, %esi
	je	.Lhrdbfw_4165
	.p2align 4,,10
.Lhrdbfw_4164:
	xorl	%esi, %esi
.Lhrdbfw_4150:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_4165:
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_4164
	movq	%rcx, %rbx
	movq	34040(%rcx), %rcx
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	je	.Lhrdbfw_4164
	movq	34040(%rbx), %rcx
	xorl	%r8d, %r8d
	movl	$1, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	movl	%eax, %esi
	je	.Lhrdbfw_4166
	movq	%rbx, %rcx
	call	hrdbf_file_refresh_locked
	testl	%eax, %eax
	jne	.Lhrdbfw_4167
	movl	$1, 34024(%rbx)
	movl	$1, %esi
	jmp	.Lhrdbfw_4150
	.p2align 4,,10
.Lhrdbfw_4156:
	movl	$1, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_4166:
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	xorl	%edx, %edx
	call	hrdbf_record_range.isra.30
	jmp	.Lhrdbfw_4150
.Lhrdbfw_4167:
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	xorl	%edx, %edx
	call	hrdbf_record_range.isra.30
	jmp	.Lhrdbfw_4164
	.p2align 4,,15
	.globl	hrdbf_file_rlock_at
hrdbf_file_rlock_at:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_4194
	movl	34028(%rcx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_4194
	leaq	-1(%rdx), %r8
	movl	$4294967294, %eax
	cmpq	%rax, %r8
	ja	.Lhrdbfw_4194
	movl	34020(%rcx), %eax
	cmpl	$1, %eax
	je	.Lhrdbfw_4172
	movl	34024(%rcx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_4172
	cmpl	$3, %eax
	jne	.Lhrdbfw_4194
	movl	32992(%rcx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_4174
	movl	32996(%rcx), %eax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_4182
	leaq	33000(%rcx), %rax
	leal	-1(%r10), %r8d
	leaq	(%rax,%r8,4), %r9
	jmp	.Lhrdbfw_4175
	.p2align 4,,10
.Lhrdbfw_4176:
	movl	(%rax), %r8d
	addq	$4, %rax
	cmpq	%r8, %rdx
	je	.Lhrdbfw_4182
.Lhrdbfw_4175:
	cmpq	%r9, %rax
	jne	.Lhrdbfw_4176
	cmpl	$255, %r10d
	ja	.Lhrdbfw_4194
.Lhrdbfw_4174:
	movq	%rcx, %rbx
	movq	34040(%rcx), %rcx
	xorl	%r8d, %r8d
	movq	%rdx, %rsi
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	je	.Lhrdbfw_4194
	movq	34040(%rbx), %rcx
	xorl	%edx, %edx
	movl	$1, %r8d
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	movl	%eax, %edi
	je	.Lhrdbfw_4195
	movq	%rbx, %rcx
	call	hrdbf_file_refresh_locked
	movq	34040(%rbx), %rcx
	movl	%eax, %edi
	call	hrdbfw_unlock_native
	testl	%edi, %edi
	jne	.Lhrdbfw_4179
	testl	%eax, %eax
	je	.Lhrdbfw_4179
	cmpl	16(%rbx), %esi
	ja	.Lhrdbfw_4179
	movl	32992(%rbx), %eax
	movl	$1, %edi
	leal	1(%rax), %edx
	movl	%edx, 32992(%rbx)
	movl	%esi, 32996(%rbx,%rax,4)
	jmp	.Lhrdbfw_4168
.Lhrdbfw_4179:
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	movl	%esi, %edx
	call	hrdbf_record_range.isra.30
	.p2align 4,,10
.Lhrdbfw_4194:
	xorl	%edi, %edi
.Lhrdbfw_4168:
	addq	$32, %rsp
	movl	%edi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_4172:
	movl	16(%rcx), %eax
	xorl	%edi, %edi
	cmpq	%rdx, %rax
	setnb	%dil
	addq	$32, %rsp
	movl	%edi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_4182:
	movl	$1, %edi
	jmp	.Lhrdbfw_4168
.Lhrdbfw_4195:
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	movl	%esi, %edx
	call	hrdbf_record_range.isra.30
	jmp	.Lhrdbfw_4168
	.p2align 4,,15
	.globl	hrdbf_file_rlock
hrdbf_file_rlock:
	cmpb	$0, 39(%rcx)
	jne	.Lhrdbfw_4196
	movq	24(%rcx), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_4196
	movl	16(%rcx), %eax
	cmpq	%rax, %rdx
	ja	.Lhrdbfw_4196
	jmp	hrdbf_file_rlock_at
	.p2align 4,,10
.Lhrdbfw_4196:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_file_runlock_at
hrdbf_file_runlock_at:
	xorl	%eax, %eax
	cmpl	$3, 34020(%rcx)
	je	.Lhrdbfw_4224
.Lhrdbfw_4221:
	ret
	.p2align 4,,10
.Lhrdbfw_4224:
	movl	34024(%rcx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_4221
	leaq	-1(%rdx), %r9
	movl	$4294967294, %r8d
	cmpq	%r8, %r9
	ja	.Lhrdbfw_4221
	movl	32992(%rcx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_4221
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	32996(%rcx), %eax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_4225
	leal	-1(%r8), %r9d
	movl	$1, %eax
	addq	$1, %r9
	jmp	.Lhrdbfw_4206
	.p2align 4,,10
.Lhrdbfw_4209:
	movl	32996(%rcx,%rax,4), %r8d
	addq	$1, %rax
	cmpq	%r8, %rdx
	je	.Lhrdbfw_4204
.Lhrdbfw_4206:
	cmpq	%r9, %rax
	movl	%eax, %esi
	jne	.Lhrdbfw_4209
	xorl	%eax, %eax
.Lhrdbfw_4202:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_4225:
	xorl	%esi, %esi
	.p2align 4,,10
.Lhrdbfw_4204:
	movq	%rcx, %rbx
	movq	34040(%rcx), %rcx
	movl	$1, %r8d
	call	hrdbf_record_range.isra.30
	movl	%eax, %edx
	movl	$7, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_4202
	movl	32992(%rbx), %r8d
	leal	1(%rsi), %eax
	cmpl	%eax, %r8d
	jbe	.Lhrdbfw_4207
	.p2align 4,,10
.Lhrdbfw_4208:
	movl	32996(%rbx,%rax,4), %ecx
	leal	-1(%rax), %edx
	addq	$1, %rax
	cmpl	%eax, %r8d
	movl	%ecx, 32996(%rbx,%rdx,4)
	ja	.Lhrdbfw_4208
.Lhrdbfw_4207:
	subl	$1, %r8d
	xorl	%eax, %eax
	movl	%r8d, 32992(%rbx)
	jmp	.Lhrdbfw_4202
	.p2align 4,,15
	.globl	hrdbf_file_unlock
hrdbf_file_unlock:
	cmpl	$3, 34020(%rcx)
	je	.Lhrdbfw_4247
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_4247:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	movl	34024(%rcx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_4228
.Lhrdbfw_4233:
	movl	32992(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_4229
	jmp	.Lhrdbfw_4227
	.p2align 4,,10
.Lhrdbfw_4248:
	movl	32992(%rbx), %eax
	subl	$1, %eax
	cmpl	$3, 34020(%rbx)
	movl	%eax, 32992(%rbx)
	jne	.Lhrdbfw_4227
	testl	%eax, %eax
	je	.Lhrdbfw_4227
.Lhrdbfw_4229:
	subl	$1, %eax
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	movl	32996(%rbx,%rax,4), %edx
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	jne	.Lhrdbfw_4248
.Lhrdbfw_4232:
	addq	$32, %rsp
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_4228:
	movq	34040(%rcx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	je	.Lhrdbfw_4232
	movq	34040(%rbx), %rcx
	xorl	%edx, %edx
	movl	$1, %r8d
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	je	.Lhrdbfw_4232
	cmpl	$3, 34020(%rbx)
	movl	$0, 34024(%rbx)
	je	.Lhrdbfw_4233
.Lhrdbfw_4227:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,15
	.globl	hrdbf_file_write_record
hrdbf_file_write_record:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	34028(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_4250
	cmpl	$4, 34020(%rcx)
	movl	$6, %esi
	jne	.Lhrdbfw_4249
.Lhrdbfw_4250:
	movq	34040(%rcx), %r10
	movl	$6, %esi
	testq	%r10, %r10
	je	.Lhrdbfw_4249
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_4249
	movl	34020(%rcx), %r9d
	cmpl	$3, %r9d
	je	.Lhrdbfw_4269
.Lhrdbfw_4252:
	testq	%rdx, %rdx
	movl	$1, %esi
	je	.Lhrdbfw_4249
	movl	16(%rcx), %eax
	cmpq	%rdx, %rax
	jb	.Lhrdbfw_4249
	cmpl	$3, %r9d
	movq	%rdx, %rsi
	movq	%rcx, %rbx
	jne	.Lhrdbfw_4255
	movl	34024(%rcx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_4270
.Lhrdbfw_4255:
	movzwl	34(%rbx), %r9d
	leaq	-1(%rsi), %rdx
	movq	%r10, %rcx
	movzwl	32(%rbx), %eax
	movq	32960(%rbx), %r8
	imulq	%r9, %rdx
	addq	%rax, %rdx
	addq	%rdx, %r8
	call	hrdbfw_local_write_handle
	cmpl	$3, 34020(%rbx)
	movl	%eax, %esi
	je	.Lhrdbfw_4271
.Lhrdbfw_4249:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_4269:
	movl	34024(%rcx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_4252
	movl	32992(%rcx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_4249
	movl	32996(%rcx), %eax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_4252
	leaq	33000(%rcx), %rax
	subl	$1, %r8d
	leaq	(%rax,%r8,4), %r11
	jmp	.Lhrdbfw_4253
	.p2align 4,,10
.Lhrdbfw_4254:
	movl	(%rax), %r8d
	addq	$4, %rax
	cmpq	%r8, %rdx
	je	.Lhrdbfw_4252
.Lhrdbfw_4253:
	cmpq	%rax, %r11
	jne	.Lhrdbfw_4254
	movl	$6, %esi
	jmp	.Lhrdbfw_4249
	.p2align 4,,10
.Lhrdbfw_4271:
	movl	34024(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_4249
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.Lhrdbfw_4249
.Lhrdbfw_4257:
	movl	$7, %esi
	jmp	.Lhrdbfw_4249
	.p2align 4,,10
.Lhrdbfw_4270:
	movl	$1, %r8d
	movl	$1, %edx
	movq	%r10, %rcx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.Lhrdbfw_4257
	movq	34040(%rbx), %r10
	jmp	.Lhrdbfw_4255
	.p2align 4,,15
	.globl	hrdbf_file_append_ex
hrdbf_file_append_ex:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movl	$6, %r12d
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$56, %rsp
	movl	34028(%rcx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_4272
	cmpq	$0, 34040(%rcx)
	je	.Lhrdbfw_4272
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_4272
	cmpl	$3, 34020(%rcx)
	je	.Lhrdbfw_4309
.Lhrdbfw_4274:
	movzwl	34(%rcx), %edi
	movl	$4, %r12d
	movl	16(%rcx), %esi
	movzwl	32(%rcx), %eax
	imulq	%rdi, %rsi
	addq	$1, %rdi
	addq	%rax, %rsi
	leaq	(%rsi,%rdi), %r13
	cmpq	$1073741824, %r13
	ja	.Lhrdbfw_4272
	movq	%rdx, 40(%rsp)
	movl	%r8d, %ebp
	movq	%rcx, %rbx
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %r14
	je	.Lhrdbfw_4293
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.Lhrdbfw_4278
	.p2align 4,,10
.Lhrdbfw_4275:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r14,%rax)
	leal	1(%rdx), %eax
	cmpq	32968(%rbx), %rax
	movq	%rax, %rdx
	jb	.Lhrdbfw_4275
.Lhrdbfw_4278:
	leaq	(%r14,%rsi), %r15
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	je	.Lhrdbfw_4277
	.p2align 4,,10
.Lhrdbfw_4276:
	movb	$32, (%r15,%rax)
	movzwl	34(%rbx), %edx
	addq	$1, %rax
	cmpl	%eax, %edx
	ja	.Lhrdbfw_4276
.Lhrdbfw_4277:
	movq	(%rbx), %rax
	cmpb	$-11, (%rax)
	je	.Lhrdbfw_4310
.Lhrdbfw_4280:
	movzwl	34(%rbx), %eax
	movq	%r14, %rcx
	movb	$26, (%r15,%rax)
	movl	16(%rbx), %eax
	leal	1(%rax), %edx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.Lhrdbfw_4311
	testl	%ebp, %ebp
	jne	.Lhrdbfw_4287
	movb	$0, 28(%r14)
.Lhrdbfw_4287:
	movq	34040(%rbx), %rcx
	movl	$7, %r9d
	movl	$1, %edx
	leaq	1(%r14), %r8
	call	hrdbfw_local_write_handle
	leaq VirtualFree(%rip), %rbp
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.Lhrdbfw_4281
	movq	34040(%rbx), %rcx
	movl	$1, %r9d
	movl	$28, %edx
	leaq	28(%r14), %r8
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.Lhrdbfw_4281
	movq	34040(%rbx), %rcx
	movq	%rdi, %r9
	movq	%r15, %r8
	movq	%rsi, %rdx
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.Lhrdbfw_4281
	xorl	%edx, %edx
	movq	32960(%rbx), %rcx
	movl	$32768, %r8d
	call	*%rbp
	testl	%eax, %eax
	je	.Lhrdbfw_4296
	movl	16(%rbx), %eax
	xorl	%edx, %edx
	movq	%r14, (%rbx)
	movq	%r14, 32960(%rbx)
	movq	%r13, 32968(%rbx)
	movq	%r13, 8(%rbx)
	leal	1(%rax), %edi
	movw	%dx, 38(%rbx)
	movq	%rdi, %rax
	movl	%edi, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movq	40(%rsp), %rdi
	movl	%eax, (%rdi)
.Lhrdbfw_4272:
	addq	$56, %rsp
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
.Lhrdbfw_4309:
	movl	34024(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_4274
	jmp	.Lhrdbfw_4272
	.p2align 4,,10
.Lhrdbfw_4311:
	leaq VirtualFree(%rip), %rbp
.Lhrdbfw_4281:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	call	*%rbp
	jmp	.Lhrdbfw_4272
	.p2align 4,,10
.Lhrdbfw_4310:
	cmpw	$0, 36(%rbx)
	je	.Lhrdbfw_4280
	leaq	75(%rbx), %rax
	xorl	%edx, %edx
	jmp	.Lhrdbfw_4284
	.p2align 4,,10
.Lhrdbfw_4285:
	movzwl	36(%rbx), %ecx
	addl	$1, %edx
	addq	$16, %rax
	cmpl	%ecx, %edx
	jnb	.Lhrdbfw_4280
.Lhrdbfw_4284:
	cmpb	$77, (%rax)
	jne	.Lhrdbfw_4285
	cmpb	$4, 1(%rax)
	jne	.Lhrdbfw_4285
	xorl	%ecx, %ecx
.Lhrdbfw_4286:
	movzwl	3(%rax), %r8d
	addl	%ecx, %r8d
	addl	$1, %ecx
	cmpl	$4, %ecx
	movb	$0, (%r15,%r8)
	jne	.Lhrdbfw_4286
	jmp	.Lhrdbfw_4285
	.p2align 4,,10
.Lhrdbfw_4293:
	movl	$8, %r12d
	jmp	.Lhrdbfw_4272
.Lhrdbfw_4296:
	movl	$7, %r12d
	jmp	.Lhrdbfw_4281
	.p2align 4,,15
	.globl	hrdbf_file_append
hrdbf_file_append:
	xorl	%r8d, %r8d
	jmp	hrdbf_file_append_ex
	.p2align 4,,15
	.globl	hrdbf_file_write_memo
hrdbf_file_write_memo:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movl	$6, %esi
	pushq	%rbx
	subq	$56, %rsp
	movl	34028(%rcx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_4313
	cmpq	$0, 34032(%rcx)
	je	.Lhrdbfw_4313
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_4313
	cmpl	$3, 34020(%rcx)
	movq	%r9, %r12
	movq	%r8, %rbp
	movq	%rdx, %rdi
	movq	%rcx, %rbx
	jne	.Lhrdbfw_4315
	movl	34024(%rcx), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_4315
	movl	32992(%rcx), %edx
	movq	24(%rcx), %r10
	testl	%edx, %edx
	je	.Lhrdbfw_4313
	movl	32996(%rcx), %eax
	cmpq	%rax, %r10
	je	.Lhrdbfw_4317
	leaq	33000(%rcx), %rax
	subl	$1, %edx
	leaq	(%rax,%rdx,4), %r11
	jmp	.Lhrdbfw_4318
	.p2align 4,,10
.Lhrdbfw_4319:
	movl	(%rax), %ecx
	addq	$4, %rax
	cmpq	%rcx, %r10
	je	.Lhrdbfw_4317
.Lhrdbfw_4318:
	cmpq	%rax, %r11
	jne	.Lhrdbfw_4319
	movl	$6, %esi
.Lhrdbfw_4313:
	addq	$56, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.Lhrdbfw_4315:
	movq	%r12, %r9
	movq	%rbp, %r8
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	hrdbf_file_write_memo_locked.part.33
	addq	$56, %rsp
	movl	%eax, %esi
	popq	%rbx
	movl	%esi, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.Lhrdbfw_4317:
	movl	$1, %r8d
	movl	$1, %edx
	movl	$7, %esi
	movq	34040(%rbx), %rcx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.Lhrdbfw_4313
	movq	34032(%rbx), %rcx
	leaq	40(%rsp), %r8
	movl	$512, %edx
	movq	$0, 40(%rsp)
	movq	32976(%rbx), %r13
	call	hrdbf_refresh_bytes
	testq	%rax, %rax
	je	.Lhrdbfw_4320
	movq	40(%rsp), %rdx
	cmpq	%rdx, 32984(%rbx)
	ja	.Lhrdbfw_4343
	movq	%rax, 32976(%rbx)
	movl	$6, %esi
	movq	%rax, 48(%rbx)
	movl	34028(%rbx), %eax
	movq	%rdx, 32984(%rbx)
	movq	%rdx, 56(%rbx)
	testl	%eax, %eax
	je	.Lhrdbfw_4323
	cmpq	$0, 34032(%rbx)
	je	.Lhrdbfw_4323
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_4323
	movq	%r12, %r9
	movq	%rbp, %r8
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	hrdbf_file_write_memo_locked.part.33
	movl	%eax, %esi
.Lhrdbfw_4323:
	testq	%r13, %r13
	je	.Lhrdbfw_4322
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%r13, %rcx
	call VirtualFree
	testl	%eax, %eax
	jne	.Lhrdbfw_4322
.Lhrdbfw_4320:
	movl	$7, %esi
.Lhrdbfw_4322:
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	movl	$7, %eax
	cmove	%eax, %esi
	jmp	.Lhrdbfw_4313
	.p2align 4,,10
.Lhrdbfw_4343:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call VirtualFree
	jmp	.Lhrdbfw_4322
	.p2align 4,,15
	.globl	hrdbfw_create_memo_pair
hrdbfw_create_memo_pair:
	pushq	%rbp
	xorl	%r10d, %r10d
	movl	$98, %r11d
	movl	$112, %eax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	movq	%r8, %rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$560, %rsp
	movzbl	(%rdx), %r13d
	movzwl	(%rcx), %ebx
	cmpb	$-11, %r13b
	cmove	%eax, %r11d
	sete	%r10b
	testw	%bx, %bx
	leal	100(%r10,%r10), %r10d
	je	.Lhrdbfw_4371
	movl	%ebx, %eax
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	xorl	%r12d, %r12d
	movl	$1, %r14d
	jmp	.Lhrdbfw_4346
	.p2align 4,,10
.Lhrdbfw_4373:
	leaq	1(%r12), %rsi
	cmpw	$46, %ax
	cmove	%r12, %r9
	movzwl	(%rcx,%rsi,2), %eax
	cmove	%r14d, %r8d
	testw	%ax, %ax
	je	.Lhrdbfw_4372
.Lhrdbfw_4350:
	cmpq	$259, %rsi
	je	.Lhrdbfw_4370
	movq	%rsi, %r12
.Lhrdbfw_4346:
	cmpw	$92, %ax
	jne	.Lhrdbfw_4373
	leaq	1(%r12), %rsi
	xorl	%r8d, %r8d
	movzwl	(%rcx,%rsi,2), %eax
	testw	%ax, %ax
	jne	.Lhrdbfw_4350
.Lhrdbfw_4372:
	testl	%r8d, %r8d
	je	.Lhrdbfw_4351
	leaq	4(%r9), %r14
	cmpq	$259, %r14
	ja	.Lhrdbfw_4370
	leaq	1(%r9), %r15
	subq	%r9, %rsi
	leaq	2(%r9), %r8
	cmpq	$4, %rsi
	leaq	3(%r9), %rax
	jne	.Lhrdbfw_4353
	movzwl	(%rcx,%r15,2), %esi
	leaq	(%r15,%r15), %r12
	orl	$32, %esi
	cmpw	%r10w, %si
	jne	.Lhrdbfw_4353
	movzwl	2(%rcx,%r12), %esi
	orl	$32, %esi
	cmpw	%r11w, %si
	je	.Lhrdbfw_4374
	.p2align 4,,10
.Lhrdbfw_4353:
	testq	%r9, %r9
	jne	.Lhrdbfw_4355
	movl	$3, %eax
	movl	$2, %r8d
	movl	$1, %r15d
	leaq	32(%rsp), %r12
	movl	$4, %r14d
	.p2align 4,,10
.Lhrdbfw_4347:
	movq	%rdx, %rsi
	movq	%rcx, %rbx
	movl	$46, %edx
	movl	$116, %ecx
	movw	%dx, 32(%rsp,%r9,2)
	movw	%r10w, 32(%rsp,%r15,2)
	leaq	hrdbfw_empty_fpt(%rip), %rdx
	movw	%r11w, 32(%rsp,%r8,2)
	xorl	%r8d, %r8d
	cmpb	$-11, %r13b
	movw	%cx, 32(%rsp,%rax,2)
	leaq	hrdbfw_empty_dbt(%rip), %rax
	movq	%r12, %rcx
	cmovne	%rax, %rdx
	movw	%r8w, 32(%rsp,%r14,2)
	movl	$512, %r8d
	call	hrdbfw_create_new
	cmpl	$1, %eax
	je	.Lhrdbfw_4375
.Lhrdbfw_4370:
	xorl	%eax, %eax
.Lhrdbfw_4344:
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
.Lhrdbfw_4351:
	leaq	5(%r12), %r14
	cmpq	$259, %r14
	ja	.Lhrdbfw_4370
	leaq	2(%r12), %r15
	movq	%rsi, %r9
	leaq	3(%r12), %r8
	leaq	4(%r12), %rax
.Lhrdbfw_4355:
	leaq	32(%rsp), %r12
	xorl	%esi, %esi
	jmp	.Lhrdbfw_4356
	.p2align 4,,10
.Lhrdbfw_4376:
	movzwl	(%rcx,%rsi,2), %ebx
.Lhrdbfw_4356:
	movw	%bx, (%r12,%rsi,2)
	addq	$1, %rsi
	cmpq	%r9, %rsi
	jb	.Lhrdbfw_4376
	jmp	.Lhrdbfw_4347
	.p2align 4,,10
.Lhrdbfw_4375:
	movl	%edi, %r8d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_create_new
	cmpl	$1, %eax
	je	.Lhrdbfw_4344
	movq	%r12, %rcx
	call DeleteFileW
	jmp	.Lhrdbfw_4370
.Lhrdbfw_4371:
	movl	$3, %eax
	movl	$2, %r8d
	movl	$1, %r15d
	leaq	32(%rsp), %r12
	xorl	%r9d, %r9d
	movl	$4, %r14d
	jmp	.Lhrdbfw_4347
.Lhrdbfw_4374:
	movzwl	4(%rcx,%r12), %esi
	orl	$32, %esi
	cmpw	$116, %si
	jne	.Lhrdbfw_4353
	jmp	.Lhrdbfw_4370
	.p2align 4,,15
	.globl	hrntx_find_field
hrntx_find_field:
	leaq	-1(%r8), %rax
	cmpq	$10, %rax
	ja	.Lhrdbfw_4381
	jmp	hrntx_find_field.part.54
	.p2align 4,,10
.Lhrdbfw_4381:
	movzwl	36(%rcx), %eax
	ret
	.p2align 4,,15
	.globl	hrntx_filter_uses
hrntx_filter_uses:
	movl	60(%rcx), %r10d
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_4383:
	cmpl	%eax, %r10d
	jbe	.Lhrdbfw_4395
.Lhrdbfw_4389:
	leal	1(%rax), %r8d
	movl	%eax, %r9d
	movzbl	64(%rcx,%r9), %r9d
	cmpl	$134, %r9d
	je	.Lhrdbfw_4396
	cmpl	$135, %r9d
	je	.Lhrdbfw_4397
	cmpl	$136, %r9d
	je	.Lhrdbfw_4398
	cmpl	%edx, %r9d
	je	.Lhrdbfw_4394
	movl	%r8d, %eax
	cmpl	%eax, %r10d
	ja	.Lhrdbfw_4389
.Lhrdbfw_4395:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_4396:
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.Lhrdbfw_4394
	addl	$11, %eax
	jmp	.Lhrdbfw_4383
	.p2align 4,,10
.Lhrdbfw_4397:
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.Lhrdbfw_4394
	leal	3(%rax), %r8d
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.Lhrdbfw_4394
	addl	$4, %eax
	jmp	.Lhrdbfw_4383
	.p2align 4,,10
.Lhrdbfw_4398:
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.Lhrdbfw_4394
	leal	2(%rax), %r8d
	movzbl	64(%rcx,%r8), %r8d
	leal	3(%rax,%r8), %eax
	jmp	.Lhrdbfw_4383
	.p2align 4,,10
.Lhrdbfw_4394:
	movl	$1, %eax
	ret
	.p2align 4,,15
hrdbf_app_deleted_filter:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %rax, %rax
	movl	119268(%rdx,%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_4405
	pushq	%r12
	leaq	34624(%rdx), %r12
	pushq	%rbp
	movq	$-34416, %rbp
	pushq	%rdi
	leal	-1(%rcx), %edi
	subq	%rdx, %rbp
	imulq	$1928, %rdi, %rcx
	pushq	%rsi
	leaq	36344(%rdx), %rdi
	pushq	%rbx
	leaq	34416(%rdx,%rax), %rsi
	addq	%rdi, %rax
	subq	$32, %rsp
	leaq	(%rcx,%rax), %rdi
.Lhrdbfw_4404:
	movl	1664(%rsi), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_4401
	leaq	0(%rbp,%rsi), %rbx
	subl	$1, %eax
	movq	%rsi, %r11
	imulq	$208, %rax, %rax
	addq	%r12, %rbx
	addq	%rax, %rbx
	.p2align 4,,10
.Lhrdbfw_4402:
	movl	$133, %edx
	movq	%r11, %rcx
	call	hrntx_filter_uses
	testl	%eax, %eax
	jne	.Lhrdbfw_4407
	addq	$208, %r11
	cmpq	%r11, %rbx
	jne	.Lhrdbfw_4402
.Lhrdbfw_4403:
	addq	$1928, %rsi
	cmpq	%rdi, %rsi
	jne	.Lhrdbfw_4404
	xorl	%eax, %eax
	jmp	.Lhrdbfw_4399
	.p2align 4,,10
.Lhrdbfw_4401:
	leaq	-208(%rsi), %rcx
	movl	$133, %edx
	call	hrntx_filter_uses
	testl	%eax, %eax
	je	.Lhrdbfw_4403
	.p2align 4,,10
.Lhrdbfw_4407:
	movl	$1, %eax
.Lhrdbfw_4399:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_4405:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.globl	hrntx_filter_match
hrntx_filter_match:
	movl	44(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_4457
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	leal	-1(%r8), %r15d
	movq	%rcx, %r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	pushq	%rdi
	xorl	%edi, %edi
	pushq	%rsi
	pushq	%rbx
	xorl	%ebx, %ebx
	andq	$-16, %rsp
	subq	$144, %rsp
	movzwl	34(%rdx), %eax
	movl	60(%rcx), %ecx
	imulq	%rax, %r15
	movzwl	32(%rdx), %eax
	addq	%rax, %r15
	addq	(%rdx), %r15
	leaq	64(%rsp), %rax
	movq	%rax, 56(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 40(%rsp)
	.p2align 4,,10
.Lhrdbfw_4417:
	cmpl	%ecx, %ebx
	jnb	.Lhrdbfw_4458
.Lhrdbfw_4442:
	leal	1(%rbx), %edx
	movl	%ebx, %eax
	movzbl	64(%r14,%rax), %esi
	cmpl	$127, %esi
	ja	.Lhrdbfw_4418
	leal	-1(%rsi), %eax
	movl	$1, %r8d
	addq	$4, %rax
	salq	$4, %rax
	movzwl	14(%r13,%rax), %eax
	movzbl	(%r15,%rax), %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.Lhrdbfw_4419
	cmpb	$89, %al
	sete	%r8b
.Lhrdbfw_4419:
	movl	%edx, %ebx
	movl	%edi, %eax
	addl	$1, %edi
	cmpl	%ecx, %ebx
	movb	%r8b, 80(%rsp,%rax)
	jb	.Lhrdbfw_4442
.Lhrdbfw_4458:
	xorl	%eax, %eax
	cmpl	$1, %edi
	je	.Lhrdbfw_4459
.Lhrdbfw_4414:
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
.Lhrdbfw_4418:
	leal	-131(%rsi), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_4460
	cmpl	$133, %esi
	je	.Lhrdbfw_4461
	cmpl	$128, %esi
	je	.Lhrdbfw_4462
	leal	-134(%rsi), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_4463
	cmpl	$136, %esi
	je	.Lhrdbfw_4464
	leal	-1(%rdi), %r8d
	movzbl	80(%rsp,%r8), %ebx
	movq	%r8, %rax
	leal	-2(%rdi), %r8d
	movzbl	80(%rsp,%r8), %r11d
	movl	%ebx, %edi
	orb	%r11b, %dil
	setne	%r10b
	cmpl	$129, %esi
	jne	.Lhrdbfw_4441
	testb	%bl, %bl
	setne	%r10b
	testb	%r11b, %r11b
	setne	%r11b
	andl	%r11d, %r10d
.Lhrdbfw_4441:
	movb	%r10b, 80(%rsp,%r8)
	movl	%eax, %edi
	movl	%edx, %ebx
	jmp	.Lhrdbfw_4417
	.p2align 4,,10
.Lhrdbfw_4460:
	movl	%edi, %eax
	cmpl	$131, %esi
	movl	%edx, %ebx
	sete	80(%rsp,%rax)
	addl	$1, %edi
	jmp	.Lhrdbfw_4417
	.p2align 4,,10
.Lhrdbfw_4461:
	cmpb	$42, (%r15)
	movl	%edi, %eax
	movl	%edx, %ebx
	sete	80(%rsp,%rax)
	addl	$1, %edi
	jmp	.Lhrdbfw_4417
	.p2align 4,,10
.Lhrdbfw_4462:
	leal	-1(%rdi), %eax
	movl	%edx, %ebx
	cmpb	$0, 80(%rsp,%rax)
	sete	80(%rsp,%rax)
	jmp	.Lhrdbfw_4417
	.p2align 4,,10
.Lhrdbfw_4463:
	movzbl	64(%r14,%rdx), %edx
	leal	3(%rbx), %r10d
	movq	56(%rsp), %r8
	leal	2(%rbx), %eax
	movl	%r10d, 52(%rsp)
	movzbl	64(%r14,%rax), %r12d
	subl	$1, %edx
	movslq	%edx, %rdx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	movzwl	14(%rdx), %ecx
	addq	%r15, %rcx
	call	hrdbf_number
	testl	%eax, %eax
	jne	.Lhrdbfw_4425
	movl	52(%rsp), %eax
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	cmpl	$135, %esi
	movq	%rax, %r10
	movzbl	64(%r14,%rax), %eax
	jne	.Lhrdbfw_4426
	movzbl	%al, %edx
	movq	40(%rsp), %r8
	addl	$4, %ebx
	subl	$1, %edx
	movslq	%edx, %rdx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	movzwl	14(%rdx), %ecx
	addq	%r15, %rcx
	call	hrdbf_number
	testl	%eax, %eax
	jne	.Lhrdbfw_4425
	movq	72(%rsp), %rdx
	jmp	.Lhrdbfw_4427
	.p2align 4,,10
.Lhrdbfw_4465:
	movl	%r10d, %eax
	movzbl	64(%r14,%rax), %eax
.Lhrdbfw_4426:
	salq	%cl, %rax
	addl	$8, %ecx
	addl	$1, %r10d
	orq	%rax, %rdx
	cmpl	$64, %ecx
	jne	.Lhrdbfw_4465
	addl	$11, %ebx
.Lhrdbfw_4427:
	cmpl	$6, %r12d
	movq	64(%rsp), %rax
	je	.Lhrdbfw_4451
	testl	%r12d, %r12d
	je	.Lhrdbfw_4451
	cmpl	$1, %r12d
	je	.Lhrdbfw_4466
	cmpl	$2, %r12d
	je	.Lhrdbfw_4467
	cmpl	$3, %r12d
	je	.Lhrdbfw_4468
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setge	%cl
	cmpl	$4, %r12d
	je	.Lhrdbfw_4469
.Lhrdbfw_4431:
	movl	%edi, %eax
	addl	$1, %edi
	movb	%cl, 80(%rsp,%rax)
	movl	60(%r14), %ecx
	jmp	.Lhrdbfw_4417
	.p2align 4,,10
.Lhrdbfw_4464:
	leal	2(%rbx), %eax
	leal	3(%rbx), %r8d
	movzbl	64(%r14,%rax), %ebx
	movzbl	64(%r14,%rdx), %eax
	xorl	%edx, %edx
	movq	%rbx, %r10
	salq	$4, %rax
	addq	%r13, %rax
	cmpb	60(%rax), %bl
	je	.Lhrdbfw_4470
.Lhrdbfw_4437:
	movl	%edi, %eax
	addl	%r8d, %ebx
	addl	$1, %edi
	movb	%dl, 80(%rsp,%rax)
	jmp	.Lhrdbfw_4417
	.p2align 4,,10
.Lhrdbfw_4459:
	cmpb	$0, 80(%rsp)
	je	.Lhrdbfw_4414
	movl	$1, %eax
	jmp	.Lhrdbfw_4414
.Lhrdbfw_4470:
	testq	%rbx, %rbx
	movl	%r8d, %edx
	movzwl	62(%rax), %r11d
	je	.Lhrdbfw_4447
	addq	%r15, %r11
	movzbl	(%r11), %eax
	cmpb	%al, 64(%r14,%rdx)
	jne	.Lhrdbfw_4449
	xorl	%eax, %eax
	addq	%r14, %rdx
	jmp	.Lhrdbfw_4438
	.p2align 4,,10
.Lhrdbfw_4439:
	movzbl	64(%rax,%rdx), %esi
	cmpb	%sil, (%r11,%rax)
	jne	.Lhrdbfw_4449
.Lhrdbfw_4438:
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.Lhrdbfw_4439
.Lhrdbfw_4447:
	movl	$1, %edx
	jmp	.Lhrdbfw_4437
	.p2align 4,,10
.Lhrdbfw_4451:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	sete	%cl
	jmp	.Lhrdbfw_4431
	.p2align 4,,10
.Lhrdbfw_4457:
	movl	$1, %eax
	ret
.Lhrdbfw_4466:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setne	%cl
	jmp	.Lhrdbfw_4431
.Lhrdbfw_4467:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setl	%cl
	jmp	.Lhrdbfw_4431
.Lhrdbfw_4468:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setle	%cl
	jmp	.Lhrdbfw_4431
.Lhrdbfw_4449:
	xorl	%edx, %edx
	jmp	.Lhrdbfw_4437
.Lhrdbfw_4469:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setg	%cl
	jmp	.Lhrdbfw_4431
.Lhrdbfw_4425:
	movl	$-1, %eax
	jmp	.Lhrdbfw_4414
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C181:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,110,117,109,101,114,105,99,32,100,97,116,97,32,105,110,32,68,66,70,32,102,105,108,116,101,114,10,0
	.text
	.p2align 4,,15
hrdbf_app_visible:
	testq	%rcx, %rcx
	je	.Lhrdbfw_4477
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %rdx, %rax
	addq	%r9, %rax
	movl	16(%rax), %r8d
	cmpq	%rcx, %r8
	jb	.Lhrdbfw_4477
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_4473
	movzwl	34(%rax), %r10d
	leaq	-1(%rcx), %r8
	imulq	%r10, %r8
	movzwl	32(%rax), %r10d
	addq	(%rax), %r8
	cmpb	$42, (%r8,%r10)
	je	.Lhrdbfw_4477
.Lhrdbfw_4473:
	imulq	$126432, %rdx, %rdx
	pushq	%rbp
	movq	%rcx, %r8
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	leaq	(%r9,%rdx), %rbx
	movq	122320(%rbx), %rcx
	testq	%rcx, %rcx
	jne	.Lhrdbfw_4481
	leaq	121952(%r9,%rdx), %rcx
	movq	%rbx, %rdx
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.Lhrdbfw_4482
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_4477:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_4481:
	leaq	hrdbf_wa_tab+32(%rip), %rsi
	movq	24(%rbx), %rbp
	xorl	%eax, %eax
	addq	%rdx, %rsi
	movl	$1, %edx
	movzwl	6(%rsi), %edi
	movq	%r8, 24(%rbx)
	movw	%ax, 6(%rsi)
	call	hrdbf_app_call_block
	movq	%rbp, 24(%rbx)
	testq	%rax, %rax
	movw	%di, 6(%rsi)
	setne	%al
	addq	$40, %rsp
	popq	%rbx
	movzbl	%al, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
.Lhrdbfw_4482:
	leaq	.Lhrdbfw_C181(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
hrdbf_app_view_visible:
	pushq	%rbp
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$126432, %rsi, %rdx
	leaq	(%rbx,%rdx), %rax
	movl	119284(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_4493
.Lhrdbfw_4484:
	leaq	1(%rdi), %rcx
.Lhrdbfw_4489:
	call	hrdbf_app_visible
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
.Lhrdbfw_4483:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_4493:
	movl	119264(%rax), %ebp
	imulq	$1928, %rbp, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_4484
	movl	36132(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_4494
	xorl	%r9d, %r9d
	xorl	%eax, %eax
.Lhrdbfw_4485:
	imulq	$126432, %rsi, %rdx
	imulq	$1088, %rax, %rax
	imulq	$8704, %rbp, %rcx
	addq	%rdx, %rax
	addq	%rcx, %rax
	addq	%rbx, %rax
	movl	49648(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_4486
	movl	50192(%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_4487
.Lhrdbfw_4486:
	imulq	$1928, %rbp, %r8
	imulq	$126432, %rsi, %rcx
	leaq	(%r8,%rcx), %rax
	movl	34232(%rbx,%rax), %edx
	xorl	%eax, %eax
	cmpq	%rdx, %rdi
	jnb	.Lhrdbfw_4483
	imulq	$8704, %rbp, %rax
	leaq	49632(%rcx,%rax), %rdx
	leaq	34208(%r8,%rcx), %rcx
	addq	%r9, %rdx
	movq	%rdi, %r8
	addq	%rbx, %rdx
	addq	%rbx, %rcx
	call	hrdbf_app_scope_match.part.22
	testl	%eax, %eax
	je	.Lhrdbfw_4483
.Lhrdbfw_4487:
	imulq	$1928, %rbp, %rbp
	imulq	$126432, %rsi, %rsi
	addq	%rbp, %rsi
	movq	34224(%rbx,%rsi), %rax
	movl	(%rax,%rdi,8), %ecx
	jmp	.Lhrdbfw_4489
	.p2align 4,,10
.Lhrdbfw_4494:
	movl	36084(%rax), %eax
	imulq	$1088, %rax, %r9
	jmp	.Lhrdbfw_4485
	.p2align 4,,15
hrdbf_app_view_edge:
	pushq	%r12
	leaq	hrdbf_wa_tab(%rip), %r8
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %r9
	leaq	(%r8,%r9), %rax
	movl	119284(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_4496
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%r9, %rax
	addq	%r8, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_4496
	movl	34232(%rax), %ebp
	jmp	.Lhrdbfw_4497
	.p2align 4,,10
.Lhrdbfw_4496:
	imulq	$126432, %rdx, %rdx
	movl	16(%r8,%rdx), %ebp
.Lhrdbfw_4497:
	testq	%rbp, %rbp
	je	.Lhrdbfw_4498
	leaq	-1(%rbp), %r12
	movl	%ecx, %edi
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_4501
	.p2align 4,,10
.Lhrdbfw_4500:
	addq	$1, %rbx
	cmpq	%rbp, %rbx
	je	.Lhrdbfw_4498
.Lhrdbfw_4501:
	movq	%r12, %rax
	movq	%rbx, %rsi
	subq	%rbx, %rax
	testl	%edi, %edi
	cmovne	%rax, %rsi
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_4500
	addq	$32, %rsp
	movq	%rsi, %rcx
	xorl	%edx, %edx
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_view_place
	.p2align 4,,10
.Lhrdbfw_4498:
	addq	$32, %rsp
	movq	%rbp, %rcx
	movl	$1, %edx
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_view_place
	.p2align 4,,15
hrdbf_app_raw_top:
	pushq	%rbp
	pushq	%rdi
	leaq	hrdbf_wa_tab(%rip), %rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$126432, %rbx, %rbp
	leaq	(%rdi,%rbp), %rsi
	cmpb	$0, 40(%rsi)
	je	.Lhrdbfw_4524
	movl	$0, 119280(%rsi)
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.Lhrdbfw_4525
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_4526
	movl	119264(%rsi), %eax
	imulq	$1928, %rax, %rax
	addq	%rbp, %rax
	cmpq	$0, 34208(%rdi,%rax)
	je	.Lhrdbfw_4517
	movl	119284(%rsi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_4517
	movq	$0, 119272(%rsi)
	call	hrdbf_app_order_sync
	movl	119264(%rsi), %eax
	imulq	$1928, %rax, %rax
	addq	%rax, %rbp
	movl	34232(%rdi,%rbp), %eax
	testl	%eax, %eax
	sete	38(%rsi)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_4517:
	imulq	$126432, %rbx, %rbx
	addq	%rdi, %rbx
	movl	16(%rbx), %edx
	movq	$1, 24(%rbx)
	testl	%edx, %edx
	sete	%al
	movb	%al, 39(%rbx)
	movb	%al, 38(%rbx)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_4526:
	movl	16(%rsi), %r8d
	testq	%r8, %r8
	je	.Lhrdbfw_4519
	movq	(%rsi), %rax
	movzwl	32(%rsi), %edx
	movzwl	34(%rsi), %r9d
	cmpb	$42, (%rax,%rdx)
	jne	.Lhrdbfw_4520
	leaq	1(%r8), %r11
	addq	%r9, %rdx
	movq	%r9, %r10
	addq	%rdx, %rax
	negq	%r10
	movl	$1, %edx
	jmp	.Lhrdbfw_4515
	.p2align 4,,10
.Lhrdbfw_4528:
	addq	%r9, %rax
	movq	%rcx, %rdx
	cmpb	$42, (%rax,%r10)
	jne	.Lhrdbfw_4527
.Lhrdbfw_4515:
	leaq	1(%rdx), %rcx
	cmpq	%rdx, %r8
	jne	.Lhrdbfw_4528
	movl	$1, %eax
.Lhrdbfw_4514:
	imulq	$126432, %rbx, %rbx
	addq	%rdi, %rbx
	movq	%r11, 24(%rbx)
	movb	%al, 39(%rbx)
	movb	%al, 38(%rbx)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_4525:
	addq	$40, %rsp
	xorl	%ecx, %ecx
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	jmp	hrdbf_app_view_edge
	.p2align 4,,10
.Lhrdbfw_4527:
	cmpq	%rcx, %r8
	movq	%rcx, %r11
	setb	%al
	jmp	.Lhrdbfw_4514
.Lhrdbfw_4519:
	movl	$1, %eax
	movl	$1, %r11d
	jmp	.Lhrdbfw_4514
.Lhrdbfw_4520:
	xorl	%eax, %eax
	movl	$1, %r11d
	jmp	.Lhrdbfw_4514
.Lhrdbfw_4524:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C182:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,112,117,98,108,105,99,97,116,105,111,110,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.text
	.p2align 4,,15
hrdbf_app_maintenance_publish:
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rax
	movl	119268(%rsi,%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_4532
	.p2align 4,,10
.Lhrdbfw_4530:
	imulq	$126432, %rdx, %rcx
	movl	%ebx, %eax
	imulq	$260, %rax, %rdx
	imulq	$1928, %rax, %rax
	leaq	119784(%rcx,%rdx), %rdx
	leaq	34208(%rcx,%rax), %rcx
	addq	%rsi, %rdx
	addq	%rsi, %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbfw_4538
	movl	hrdbf_wa_cur(%rip), %edx
	addl	$1, %ebx
	imulq	$126432, %rdx, %rax
	cmpl	%ebx, 119268(%rsi,%rax)
	ja	.Lhrdbfw_4530
.Lhrdbfw_4532:
	xorl	%ecx, %ecx
	call	hrdbf_app_commit_current
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	$0, 119288(%rsi,%rax)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_raw_top
.Lhrdbfw_4538:
	leaq	.Lhrdbfw_C182(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C183:

.byte 44,0
	.align 8
.Lhrdbfw_C184:

.byte 104,98,99,58,32,116,101,120,116,32,101,120,112,111,114,116,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,105,110,99,111,109,112,108,101,116,101,32,110,101,119,32,112,97,116,104,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
.Lhrdbfw_C185:

.byte 13,10,0
	.text
	.p2align 4,,15
hrdbf_app_export_text_impl:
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
	subq	$1872, %rsp
	movl	hrdbf_callback_mode(%rip), %edi
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	$0, 176(%rsp)
	movq	$0, 184(%rsp)
	movq	$0, 192(%rsp)
	testl	%edi, %edi
	jne	.Lhrdbfw_4747
	imulq	$126432, %rbx, %r10
	leaq	hrdbf_wa_tab(%rip), %rdi
	leaq	(%rdi,%r10), %r15
	movl	121876(%r15), %esi
	testl	%esi, %esi
	jne	.Lhrdbfw_4747
	movq	%rdx, %r13
	movq	%rcx, %r12
	movl	$1, %edx
	movq	%r15, %rcx
	movl	%r9d, %esi
	movl	%r8d, %r14d
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbfw_4747
	cmpl	$1, 121864(%r15)
	ja	.Lhrdbfw_4747
	leaq	1133616(%rdi), %rcx
	movq	%r15, %rdx
	leaq	122160(%rdi,%rbx,4), %rax
	leaq	(%rcx,%rbx,4), %rcx
	.p2align 4,,10
.Lhrdbfw_4543:
	movl	122160(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_4747
	movl	(%rax), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_4747
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_4543
	movq	48(%rbp), %rcx
	call	hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.Lhrdbfw_4747
	movq	48(%rbp), %rcx
	leaq	816(%rsp), %r8
	movq	%r15, %rdx
	call	hrdbf_transfer_project
	testl	%eax, %eax
	jne	.Lhrdbfw_4748
	.p2align 4,,10
.Lhrdbfw_4747:
	xorl	%eax, %eax
.Lhrdbfw_4539:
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
.Lhrdbfw_4748:
	movl	%esi, 32(%rsp)
	movl	%r14d, %r8d
	movq	%r13, %rdx
	movq	%r12, %rcx
	leaq	544(%rsp), %r10
	movq	%r10, %r9
	movq	%r10, 136(%rsp)
	call	hrdbf_text_path
	testl	%eax, %eax
	je	.Lhrdbfw_4747
	movq	136(%rsp), %r10
	leaq	1344(%rsp), %rax
	movq	%rax, %rdx
	movq	%rax, 56(%rsp)
	movq	%r10, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_4747
	leaq	176(%rsp), %rax
	movl	$1, %edx
	movq	%rax, %rcx
	movq	%rax, 104(%rsp)
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.Lhrdbfw_4747
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %r9
	leaq	(%rdi,%r9), %rcx
	movl	119284(%rcx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_4544
	movl	119264(%rcx), %ecx
	imulq	$1928, %rcx, %r8
	addq	%r9, %r8
	cmpq	$0, 34208(%rdi,%r8)
	je	.Lhrdbfw_4544
	imulq	$1928, %rcx, %rcx
	addq	%r9, %rcx
	movl	34232(%rdi,%rcx), %ecx
	movq	%rcx, 120(%rsp)
.Lhrdbfw_4545:
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_4621
	movq	48(%rbp), %rcx
	movq	32(%rcx), %rcx
	movq	%rcx, %r8
	andq	$-3, %r8
	cmpq	$1, %r8
	je	.Lhrdbfw_4547
	movq	48(%rbp), %r11
	cmpq	$0, 24(%r11)
	je	.Lhrdbfw_4621
	testq	%rcx, %rcx
	je	.Lhrdbfw_4547
.Lhrdbfw_4621:
	xorl	%r12d, %r12d
.Lhrdbfw_4546:
	cmpq	%r12, 120(%rsp)
	jbe	.Lhrdbfw_4555
.Lhrdbfw_4557:
	imulq	$7902, %rbx, %rcx
	movq	%rbx, 136(%rsp)
	movq	$0, 96(%rsp)
	imulq	$126432, %rbx, %r11
	movl	%esi, %ebx
	movq	%rcx, 88(%rsp)
	leaq	288(%rsp), %rcx
	movq	%rcx, 64(%rsp)
	leaq	hrdbf_wa_tab+32(%rip), %rcx
	addq	%r11, %rcx
	movq	%r11, 128(%rsp)
	movq	%rcx, 80(%rsp)
	jmp	.Lhrdbfw_4612
	.p2align 4,,10
.Lhrdbfw_4751:
	imulq	$126432, %rax, %rdx
	movl	119264(%rdi,%rdx), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_4558
	movq	34224(%rax), %rax
	movl	(%rax,%r12,8), %esi
.Lhrdbfw_4559:
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_4560
	movq	48(%rbp), %rax
	movq	32(%rax), %rax
	cmpq	$1, %rax
	je	.Lhrdbfw_4749
	cmpq	$2, %rax
	je	.Lhrdbfw_4750
.Lhrdbfw_4562:
	movq	%r12, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_4563
	movq	48(%rbp), %rax
	movq	24(%rax), %rcx
	movq	128(%rsp), %rax
	testq	%rcx, %rcx
	leaq	(%rdi,%rax), %r8
	movq	24(%r8), %rax
	movzbl	38(%r8), %r13d
	movzbl	39(%r8), %r14d
	movq	%rax, 112(%rsp)
	je	.Lhrdbfw_4564
	movq	80(%rsp), %rdx
	xorl	%r9d, %r9d
	movq	%rsi, 24(%r8)
	movq	%r8, 72(%rsp)
	movw	%r9w, 6(%rdx)
	movl	$1, %edx
	call	hrdbf_app_call_block
	movq	72(%rsp), %r8
	movq	112(%rsp), %rcx
	testq	%rax, %rax
	movb	%r13b, 38(%r8)
	movq	%rcx, 24(%r8)
	movb	%r14b, 39(%r8)
	je	.Lhrdbfw_4555
.Lhrdbfw_4564:
	movq	48(%rbp), %rax
	addq	$1, 96(%rsp)
	movq	16(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_4616
	movq	128(%rsp), %rax
	movl	$1, %edx
	leaq	(%rdi,%rax), %r8
	movq	80(%rsp), %rax
	movq	%rsi, 24(%r8)
	movq	%r8, 72(%rsp)
	xorl	%r8d, %r8d
	movw	%r8w, 6(%rax)
	call	hrdbf_app_call_block
	movq	72(%rsp), %r8
	movq	112(%rsp), %rcx
	testq	%rax, %rax
	movb	%r13b, 38(%r8)
	movq	%rcx, 24(%r8)
	movb	%r14b, 39(%r8)
	jne	.Lhrdbfw_4616
.Lhrdbfw_4565:
	movq	48(%rbp), %rax
	cmpq	$2, 32(%rax)
	je	.Lhrdbfw_4555
.Lhrdbfw_4563:
	addq	$1, %r12
	cmpq	120(%rsp), %r12
	jnb	.Lhrdbfw_4555
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	movl	119284(%rdi,%rdx), %edx
.Lhrdbfw_4612:
	testl	%edx, %edx
	jne	.Lhrdbfw_4751
.Lhrdbfw_4558:
	leaq	1(%r12), %rsi
	jmp	.Lhrdbfw_4559
	.p2align 4,,10
.Lhrdbfw_4560:
	movq	%r12, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_4563
	movq	128(%rsp), %rax
	addq	$1, 96(%rsp)
	movq	24(%rdi,%rax), %rax
	movq	%rax, 112(%rsp)
.Lhrdbfw_4616:
	testq	%rsi, %rsi
	je	.Lhrdbfw_4614
	movq	128(%rsp), %rax
	addq	%rdi, %rax
	movl	16(%rax), %edx
	cmpq	%rdx, %rsi
	ja	.Lhrdbfw_4614
	movq	64(%rsp), %r14
	movl	$1, %r13d
	movq	%rsi, 24(%rax)
	movq	%r12, 72(%rsp)
	movl	%r13d, %esi
	movq	%rax, %r13
	.p2align 4,,10
.Lhrdbfw_4567:
	movl	1328(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_4609
	movzwl	36(%r15), %eax
	cmpl	%eax, %esi
	ja	.Lhrdbfw_4746
	movl	%esi, %r12d
.Lhrdbfw_4610:
	testl	%ebx, %ebx
	jne	.Lhrdbfw_4752
	cmpl	$1, %esi
	jbe	.Lhrdbfw_4587
	movq	104(%rsp), %rcx
	movl	$1, %r8d
	leaq	.Lhrdbfw_C183(%rip), %rdx
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.Lhrdbfw_4743
.Lhrdbfw_4587:
	movq	%r14, %r8
	movl	%r12d, %edx
	movq	%r15, %rcx
	call	hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbfw_4743
	movzbl	288(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbfw_4753
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbfw_4754
	cmpb	$68, %al
	je	.Lhrdbfw_4755
	cmpb	$76, %al
	je	.Lhrdbfw_4756
	.p2align 4,,10
.Lhrdbfw_4743:
	movq	136(%rsp), %rbx
	movq	112(%rsp), %rax
	imulq	$126432, %rbx, %rbx
	movq	%rax, 24(%rdi,%rbx)
.Lhrdbfw_4614:
	movq	176(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	xorl	%eax, %eax
	jmp	.Lhrdbfw_4539
	.p2align 4,,10
.Lhrdbfw_4609:
	cmpl	%esi, %eax
	jb	.Lhrdbfw_4746
	leal	-1(%rsi), %eax
	movzwl	816(%rsp,%rax,2), %r12d
	jmp	.Lhrdbfw_4610
	.p2align 4,,10
.Lhrdbfw_4752:
	movq	88(%rsp), %rcx
	leal	-1(%r12), %eax
	leaq	208(%rsp), %r8
	leaq	4(%rax,%rcx), %rax
	movq	%r15, %rcx
	salq	$4, %rax
	addq	%rdi, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rax
	movq	%rdx, 160(%rsp)
	xorl	%edx, %edx
	movq	%rax, 168(%rsp)
	movw	%dx, 174(%rsp)
	movl	%r12d, %edx
	call	hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbfw_4743
	movzbl	208(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbfw_4757
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbfw_4758
	cmpb	$68, %al
	je	.Lhrdbfw_4759
	cmpb	$76, %al
	jne	.Lhrdbfw_4743
	cmpb	$76, 171(%rsp)
	jne	.Lhrdbfw_4743
	cmpb	$1, 264(%rsp)
	movzwl	174(%rsp), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 288(%rsp,%rdx)
.Lhrdbfw_4579:
	movzbl	172(%rsp), %r8d
	movq	%r14, %rdx
	movq	104(%rsp), %rcx
	call	hrdbf_csv_add
	testl	%eax, %eax
	sete	%al
.Lhrdbfw_4583:
	testb	%al, %al
	jne	.Lhrdbfw_4743
.Lhrdbfw_4599:
	addl	$1, %esi
	jmp	.Lhrdbfw_4567
	.p2align 4,,10
.Lhrdbfw_4750:
	movq	48(%rbp), %rax
	cmpq	%rsi, 40(%rax)
	je	.Lhrdbfw_4562
	jmp	.Lhrdbfw_4563
	.p2align 4,,10
.Lhrdbfw_4749:
	movq	48(%rbp), %rax
	movq	96(%rsp), %rcx
	cmpq	%rcx, 40(%rax)
	ja	.Lhrdbfw_4562
.Lhrdbfw_4555:
	movl	184(%rsp), %r8d
	movq	176(%rsp), %rdx
	movq	56(%rsp), %rcx
	call	hrdbfw_create_new
	movq	176(%rsp), %rcx
	movl	%eax, %ebx
	call	hrdbf_transfer_release.isra.61
	testl	%ebx, %ebx
	jns	.Lhrdbfw_4760
	leaq	.Lhrdbfw_C184(%rip), %rcx
	call	hrdbf_app_write
	jmp	.Lhrdbfw_4747
	.p2align 4,,10
.Lhrdbfw_4753:
	movzbl	289(%rsp), %edx
	testq	%rdx, %rdx
	movq	%rdx, 160(%rsp)
	je	.Lhrdbfw_4592
	movq	296(%rsp), %rcx
	leaq	-1(%rdx), %rax
	cmpb	$32, -1(%rcx,%rdx)
	je	.Lhrdbfw_4593
	jmp	.Lhrdbfw_4761
	.p2align 4,,10
.Lhrdbfw_4762:
	cmpb	$32, -1(%rcx,%rax)
	leaq	-1(%rax), %rdx
	jne	.Lhrdbfw_4591
	movq	%rdx, %rax
.Lhrdbfw_4593:
	testq	%rax, %rax
	movq	%rax, 160(%rsp)
	jne	.Lhrdbfw_4762
.Lhrdbfw_4592:
	movl	$2, %edx
.Lhrdbfw_4590:
	movq	104(%rsp), %rcx
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.Lhrdbfw_4743
	movq	184(%rsp), %rax
	leaq	1(%rax), %rdx
	movq	%rdx, 184(%rsp)
	movq	176(%rsp), %rdx
	movb	$34, (%rdx,%rax)
	xorl	%eax, %eax
	cmpq	$0, 160(%rsp)
	je	.Lhrdbfw_4601
.Lhrdbfw_4598:
	movq	184(%rsp), %rdx
	movq	296(%rsp), %rcx
	leaq	1(%rdx), %r8
	addq	%rax, %rcx
	movq	%r8, 184(%rsp)
	movzbl	(%rcx), %r8d
	movq	176(%rsp), %rcx
	movb	%r8b, (%rcx,%rdx)
	movq	296(%rsp), %rdx
	cmpb	$34, (%rdx,%rax)
	jne	.Lhrdbfw_4600
	movq	184(%rsp), %rdx
	leaq	1(%rdx), %rcx
	movq	%rcx, 184(%rsp)
	movq	176(%rsp), %rcx
	movb	$34, (%rcx,%rdx)
.Lhrdbfw_4600:
	addq	$1, %rax
	cmpq	160(%rsp), %rax
	jb	.Lhrdbfw_4598
.Lhrdbfw_4601:
	movq	184(%rsp), %rax
	leaq	1(%rax), %rdx
	movq	%rdx, 184(%rsp)
	movq	176(%rsp), %rdx
	movb	$34, (%rdx,%rax)
	jmp	.Lhrdbfw_4599
	.p2align 4,,10
.Lhrdbfw_4757:
	movzbl	209(%rsp), %eax
	movq	216(%rsp), %rdx
	testl	%eax, %eax
	movq	%rax, %r8
	je	.Lhrdbfw_4622
	subl	$1, %eax
	movq	%rdx, %rcx
	leaq	1(%rdx,%rax), %r11
.Lhrdbfw_4576:
	movzbl	(%rcx), %eax
	cmpl	$31, %eax
	movl	%eax, %r9d
	ja	.Lhrdbfw_4573
	cmpl	$9, %eax
	je	.Lhrdbfw_4573
	cmpl	$13, %eax
	je	.Lhrdbfw_4574
	cmpl	$10, %eax
	jne	.Lhrdbfw_4743
.Lhrdbfw_4574:
	cmpb	$10, %r9b
	je	.Lhrdbfw_4743
	cmpb	$13, %r9b
	je	.Lhrdbfw_4743
	addq	$1, %rcx
	cmpq	%r11, %rcx
	jne	.Lhrdbfw_4576
.Lhrdbfw_4745:
	movq	104(%rsp), %rcx
	call	hrdbf_csv_add
.Lhrdbfw_4605:
	testl	%eax, %eax
	sete	%al
	jmp	.Lhrdbfw_4583
.Lhrdbfw_4573:
	cmpl	$127, %eax
	je	.Lhrdbfw_4743
	jmp	.Lhrdbfw_4574
.Lhrdbfw_4754:
	movzbl	290(%rsp), %eax
	leaq	208(%rsp), %r12
	movl	$32, %r8d
	leaq	144(%rsp), %rcx
	movq	%r12, %rdx
	leaq	160(%rsp), %r9
	salq	$8, %rax
	orq	$2097164, %rax
	movq	%rax, 144(%rsp)
	movq	304(%rsp), %rax
	movq	%rax, 152(%rsp)
	call	hrv_render
	testl	%eax, %eax
	jne	.Lhrdbfw_4743
	movq	160(%rsp), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_4743
	movzbl	208(%rsp), %edx
	xorl	%eax, %eax
	cmpb	$32, %dl
	jne	.Lhrdbfw_4603
	.p2align 4,,10
.Lhrdbfw_4604:
	addq	$1, %rax
	cmpq	%r8, %rax
	je	.Lhrdbfw_4743
	movzbl	(%r12,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbfw_4604
.Lhrdbfw_4603:
	cmpb	$42, %dl
	je	.Lhrdbfw_4743
	movq	104(%rsp), %rcx
	leaq	(%r12,%rax), %rdx
	subq	%rax, %r8
	call	hrdbf_csv_add
	jmp	.Lhrdbfw_4605
.Lhrdbfw_4746:
	movq	128(%rsp), %rax
	movl	$2, %r8d
	movq	112(%rsp), %rsi
	leaq	.Lhrdbfw_C185(%rip), %rdx
	movq	104(%rsp), %rcx
	movq	72(%rsp), %r12
	movq	%rsi, 24(%rdi,%rax)
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.Lhrdbfw_4614
	cmpq	$0, 48(%rbp)
	jne	.Lhrdbfw_4565
	jmp	.Lhrdbfw_4563
.Lhrdbfw_4761:
	movq	%rdx, %rax
.Lhrdbfw_4591:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
.Lhrdbfw_4597:
	movzbl	(%rcx,%r8), %edx
	cmpl	$31, %edx
	ja	.Lhrdbfw_4594
	cmpl	$9, %edx
	je	.Lhrdbfw_4594
	cmpl	$13, %edx
	je	.Lhrdbfw_4595
	cmpl	$10, %edx
	jne	.Lhrdbfw_4743
.Lhrdbfw_4595:
	addq	$1, %r8
	cmpq	%rax, %r8
	jb	.Lhrdbfw_4597
	leaq	2(%r9,%rax), %rdx
	jmp	.Lhrdbfw_4590
	.p2align 4,,10
.Lhrdbfw_4594:
	cmpl	$127, %edx
	je	.Lhrdbfw_4743
	cmpl	$34, %edx
	sete	%dl
	movzbl	%dl, %edx
	addq	%rdx, %r9
	jmp	.Lhrdbfw_4595
.Lhrdbfw_4758:
	movzbl	210(%rsp), %r9d
	leaq	160(%rsp), %rdx
	movq	%r14, %rcx
	movq	224(%rsp), %r8
	call	hrdbf_write_number_scaled
	testl	%eax, %eax
	jne	.Lhrdbfw_4743
	cmpb	$42, 288(%rsp)
	jne	.Lhrdbfw_4579
	jmp	.Lhrdbfw_4743
.Lhrdbfw_4755:
	movl	328(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_4599
	movq	24(%r13), %rax
	movl	$8, %r8d
	movq	88(%rsp), %rcx
	leaq	-1(%rax), %rdx
	movzwl	34(%r13), %eax
	imulq	%rax, %rdx
	movzwl	32(%r13), %eax
	addq	%rax, %rdx
	leal	-1(%r12), %eax
	leaq	4(%rax,%rcx), %rax
	movq	104(%rsp), %rcx
	salq	$4, %rax
	movzwl	14(%rdi,%rax), %eax
	addq	%rax, %rdx
	addq	0(%r13), %rdx
	call	hrdbf_csv_add
	jmp	.Lhrdbfw_4605
.Lhrdbfw_4544:
	imulq	$126432, %rax, %rcx
	movl	16(%rdi,%rcx), %ecx
	movq	%rcx, 120(%rsp)
	jmp	.Lhrdbfw_4545
.Lhrdbfw_4759:
	movl	248(%rsp), %r8d
	leaq	160(%rsp), %rdx
	movq	%r14, %rcx
	call	hrdbf_write_date
	testl	%eax, %eax
	je	.Lhrdbfw_4579
	jmp	.Lhrdbfw_4743
.Lhrdbfw_4756:
	cmpb	$1, 344(%rsp)
	leaq	208(%rsp), %rdx
	movl	$1, %r8d
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 208(%rsp)
	jmp	.Lhrdbfw_4745
.Lhrdbfw_4547:
	imulq	$126432, %rbx, %r8
	addq	%rdi, %r8
	cmpb	$0, 39(%r8)
	jne	.Lhrdbfw_4555
	testl	%edx, %edx
	je	.Lhrdbfw_4551
	imulq	$126432, %rax, %r11
	leaq	(%rdi,%r11), %r9
	movl	119264(%r9), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%r11, %rcx
	addq	%rdi, %rcx
	cmpq	$0, 34208(%rcx)
	je	.Lhrdbfw_4551
	cmpl	$0, 119288(%r9)
	jne	.Lhrdbfw_4614
	movq	119272(%r9), %r12
	cmpq	120(%rsp), %r12
	jnb	.Lhrdbfw_4614
	movq	34224(%rcx), %rcx
	movl	(%rcx,%r12,8), %ecx
	cmpq	%rcx, 24(%r8)
	jne	.Lhrdbfw_4614
	jmp	.Lhrdbfw_4557
.Lhrdbfw_4551:
	imulq	$126432, %rbx, %rcx
	movq	24(%rdi,%rcx), %r12
	testq	%r12, %r12
	je	.Lhrdbfw_4555
	subq	$1, %r12
	jmp	.Lhrdbfw_4546
.Lhrdbfw_4622:
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_4745
.Lhrdbfw_4760:
	xorl	%eax, %eax
	subl	$1, %ebx
	sete	%al
	jmp	.Lhrdbfw_4539
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C186:

.byte 104,98,99,58,32,83,79,82,84,47,84,79,84,65,76,32,102,97,105,108,101,100,59,32,105,110,99,111,109,112,108,101,116,101,32,110,101,119,32,112,97,116,104,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_sort_total_impl:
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
	subq	$1984, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, 204(%rsp)
	testl	%r11d, %r11d
	jne	.Lhrdbfw_4993
	leaq	hrdbf_wa_tab(%rip), %r14
	movl	%eax, %r15d
	imulq	$126432, %r15, %rbx
	addq	%r14, %rbx
	movl	121876(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_4993
	movq	%rdx, %r11
	movq	%rcx, %r13
	movl	$1, %edx
	movq	%rbx, %rcx
	movq	%r9, %rsi
	movq	%r8, %rdi
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbfw_4993
	cmpl	$1, 121864(%rbx)
	ja	.Lhrdbfw_4993
	leaq	1133616(%r14), %rcx
	movq	%rbx, %rdx
	leaq	122160(%r14,%r15,4), %rax
	leaq	(%rcx,%r15,4), %rcx
	.p2align 4,,10
.Lhrdbfw_4767:
	movl	122160(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_4993
	movl	(%rax), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbfw_4993
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_4767
	leaq	-1(%r11), %rax
	cmpq	$258, %rax
	ja	.Lhrdbfw_4993
	movq	%r11, %r8
	xorl	%eax, %eax
	jmp	.Lhrdbfw_4769
	.p2align 4,,10
.Lhrdbfw_4997:
	cmpl	$46, %edx
	cmove	%rax, %r8
.Lhrdbfw_4768:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %r11
	je	.Lhrdbfw_4996
	movq	%rdx, %rax
.Lhrdbfw_4769:
	movzbl	0(%r13,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_4993
	cmpl	$47, %edx
	movb	%dl, 672(%rsp,%rax)
	leaq	672(%rsp), %r9
	je	.Lhrdbfw_4882
	cmpl	$92, %edx
	jne	.Lhrdbfw_4997
.Lhrdbfw_4882:
	movq	%r11, %r8
	jmp	.Lhrdbfw_4768
.Lhrdbfw_5001:
	imulq	$126432, %r15, %rax
	movq	%rsi, 120(%rsp)
	movq	184(%rsp), %rbx
	movq	176(%rsp), %rdi
	addq	%r14, %rax
	movzwl	32(%rax), %edx
	movzwl	34(%rax), %ecx
	movl	$1073741823, %eax
	subl	%edx, %eax
	movq	%rdx, %r8
	xorl	%edx, %edx
	divq	%rcx
	cmpq	%rsi, %rax
	jnb	.Lhrdbfw_4816
.Lhrdbfw_4992:
	movq	136(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	.p2align 4,,10
.Lhrdbfw_4993:
	xorl	%eax, %eax
.Lhrdbfw_4763:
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
.Lhrdbfw_4996:
	movzbl	-1(%r13,%r11), %edx
	movq	%r9, 176(%rsp)
	cmpb	$47, %dl
	je	.Lhrdbfw_4993
	cmpb	$92, %dl
	je	.Lhrdbfw_4993
	cmpq	%r8, %r11
	je	.Lhrdbfw_4998
	movq	%r11, %rax
	subq	%r8, %rax
	cmpq	$4, %rax
	jne	.Lhrdbfw_4993
	movzbl	1(%r13,%r8), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.Lhrdbfw_4993
	movzbl	2(%r13,%r8), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.Lhrdbfw_4993
	movzbl	3(%r13,%r8), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.Lhrdbfw_4993
	movq	%r11, %rdx
.Lhrdbfw_4771:
	leaq	-1(%rsi), %rax
	movb	$0, 672(%rsp,%rdx)
	cmpq	$4095, %rax
	ja	.Lhrdbfw_4993
	leaq	1456(%rsp), %rax
	xorl	%ecx, %ecx
	movq	%r15, 184(%rsp)
	movq	%rax, 160(%rsp)
	imulq	$7902, %r15, %rax
	movq	%rcx, %r15
	leaq	416(%rsp), %r13
	movl	%r12d, 168(%rsp)
	movq	$0, 1456(%rsp)
	movq	%rax, 152(%rsp)
.Lhrdbfw_4799:
	movq	160(%rsp), %r9
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	movq	%rsi, %r8
	movl	%r15d, %r12d
	call	hrdbf_sort_field
	testl	%eax, %eax
	sete	%cl
	cmpl	$64, %r15d
	sete	%dl
	orb	%dl, %cl
	jne	.Lhrdbfw_4993
	testl	%r15d, %r15d
	je	.Lhrdbfw_4777
	movzwl	416(%rsp), %edx
	cmpl	%edx, %eax
	je	.Lhrdbfw_4993
	leaq	4(%r13), %rdx
	leal	-1(%r15), %r8d
	leaq	(%rdx,%r8,4), %r9
	jmp	.Lhrdbfw_4779
	.p2align 4,,10
.Lhrdbfw_4780:
	movzwl	(%rdx), %r8d
	addq	$4, %rdx
	cmpl	%r8d, %eax
	je	.Lhrdbfw_4993
.Lhrdbfw_4779:
	cmpq	%rdx, %r9
	jne	.Lhrdbfw_4780
.Lhrdbfw_4777:
	movq	1456(%rsp), %rdx
	movl	%eax, %r10d
	cmpq	%rdx, %rsi
	jbe	.Lhrdbfw_4781
	movzbl	(%rdi,%rdx), %r8d
	cmpb	$9, %r8b
	je	.Lhrdbfw_4897
	cmpb	$32, %r8b
	jne	.Lhrdbfw_4782
.Lhrdbfw_4897:
	addq	$1, %rdx
	jmp	.Lhrdbfw_4785
	.p2align 4,,10
.Lhrdbfw_5000:
	movzbl	(%rdi,%rdx), %r8d
	leaq	1(%rdx), %r9
	cmpb	$32, %r8b
	je	.Lhrdbfw_4884
	cmpb	$9, %r8b
	jne	.Lhrdbfw_4999
.Lhrdbfw_4884:
	movq	%r9, %rdx
.Lhrdbfw_4785:
	cmpq	%rsi, %rdx
	jne	.Lhrdbfw_5000
	movl	48(%rbp), %r8d
	movq	%r15, %rcx
	movl	%r12d, 152(%rsp)
	movq	184(%rsp), %r15
	movq	%rdx, 1456(%rsp)
	movl	168(%rsp), %r12d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_4993
	movl	152(%rsp), %eax
	leaq	416(%rsp), %rdi
	movw	%r10w, (%rdi,%rcx,4)
	movq	%rdi, 96(%rsp)
	movb	$0, 418(%rsp,%rcx,4)
	addl	$1, %eax
	movb	$0, 419(%rsp,%rcx,4)
	movl	%eax, 108(%rsp)
.Lhrdbfw_4873:
	movq	160(%rsp), %rdx
	movq	176(%rsp), %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_4993
	imulq	$126432, %r15, %rdx
	leaq	(%r14,%rdx), %rax
	movl	119284(%rax), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_4808
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%r14, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_4808
	movl	34232(%rax), %esi
.Lhrdbfw_4809:
	cmpq	$268435456, %rsi
	ja	.Lhrdbfw_4993
	testq	%rsi, %rsi
	je	.Lhrdbfw_4810
	leaq	0(,%rsi,4), %rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	leaq VirtualAlloc(%rip), %rdi
	movq	%rax, 168(%rsp)
	movl	$12288, %r8d
	movq	%rax, %rdx
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 136(%rsp)
	je	.Lhrdbfw_4993
	xorl	%r13d, %r13d
	xorl	%ecx, %ecx
	movq	%rbx, 184(%rsp)
	movq	%rax, %rbx
	movq	%rdi, 176(%rsp)
	movq	%r13, %rdi
	movq	%rsi, %r13
	movq	%rcx, %rsi
	jmp	.Lhrdbfw_4811
	.p2align 4,,10
.Lhrdbfw_5002:
	movl	119264(%rcx), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rax
	addq	%r14, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_4814
	movq	34224(%rax), %rax
	movl	-8(%rax,%rdi,8), %eax
.Lhrdbfw_4815:
	movl	%eax, (%rbx,%rsi,4)
	addq	$1, %rsi
.Lhrdbfw_4813:
	cmpq	%rdi, %r13
	je	.Lhrdbfw_5001
.Lhrdbfw_4811:
	movq	%rdi, %rcx
	addq	$1, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_4813
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	(%r14,%rax), %rcx
	movl	119284(%rcx), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_5002
.Lhrdbfw_4814:
	movl	%edi, %eax
	jmp	.Lhrdbfw_4815
	.p2align 4,,10
.Lhrdbfw_4999:
	movq	%rdx, 1456(%rsp)
.Lhrdbfw_4782:
	movl	48(%rbp), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_5003
.Lhrdbfw_4980:
	movq	%r15, %rcx
	xorl	%r9d, %r9d
	cmpq	%rdx, %rsi
	movl	%r12d, 152(%rsp)
	leaq	416(%rsp), %rax
	movq	184(%rsp), %r15
	movq	%rax, 96(%rsp)
	leaq	(%rax,%rcx,4), %rax
	movw	%r10w, (%rax)
	movw	%r9w, 2(%rax)
	je	.Lhrdbfw_4993
	cmpb	$124, (%rdi,%rdx)
	leaq	1(%rdx), %rax
	movq	%rax, 1456(%rsp)
	jne	.Lhrdbfw_4993
	imulq	$7902, %r15, %r13
	xorl	%r11d, %r11d
	leaq	288(%rsp), %r10
	movq	%r13, %r12
	movq	%r10, %r13
	movq	%r15, %r10
	movq	%rbx, %r15
	movq	%r11, %rbx
.Lhrdbfw_4798:
	movq	160(%rsp), %r9
	movq	%rsi, %r8
	movq	%rdi, %rdx
	movq	%r15, %rcx
	movq	%r10, 184(%rsp)
	call	hrdbf_sort_field
	movl	%ebx, %r8d
	testl	%eax, %eax
	je	.Lhrdbfw_4993
	cmpl	$64, %ebx
	je	.Lhrdbfw_4993
	movzwl	416(%rsp), %edx
	cmpl	%edx, %eax
	je	.Lhrdbfw_4993
	leal	-1(%rax), %edx
	leaq	4(%rdx,%r12), %rdx
	salq	$4, %rdx
	movzbl	11(%r14,%rdx), %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.Lhrdbfw_4993
	testl	%ebx, %ebx
	movq	184(%rsp), %r10
	je	.Lhrdbfw_4800
	movzwl	288(%rsp), %edx
	cmpl	%edx, %eax
	je	.Lhrdbfw_4993
	leal	-1(%rbx), %ecx
	leaq	2(%r13), %rdx
	addq	%rcx, %rcx
	addq	%rdx, %rcx
	jmp	.Lhrdbfw_4801
.Lhrdbfw_4802:
	movzwl	(%rdx), %r9d
	addq	$2, %rdx
	cmpl	%r9d, %eax
	je	.Lhrdbfw_4993
.Lhrdbfw_4801:
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_4802
.Lhrdbfw_4800:
	movw	%ax, 0(%r13,%rbx,2)
	movq	1456(%rsp), %rax
	addl	$1, %r8d
	cmpq	%rax, %rsi
	jbe	.Lhrdbfw_4803
	movzbl	(%rdi,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbfw_4900
	cmpb	$9, %dl
	jne	.Lhrdbfw_4991
.Lhrdbfw_4900:
	addq	$1, %rax
	jmp	.Lhrdbfw_4807
.Lhrdbfw_5004:
	movzbl	(%rdi,%rax), %ecx
	leaq	1(%rax), %rdx
	cmpb	$32, %cl
	je	.Lhrdbfw_4889
	cmpb	$9, %cl
	jne	.Lhrdbfw_4876
.Lhrdbfw_4889:
	movq	%rdx, %rax
.Lhrdbfw_4807:
	cmpq	%rax, %rsi
	jne	.Lhrdbfw_5004
.Lhrdbfw_4983:
	movl	152(%rsp), %eax
	movq	%r15, %rbx
	movl	%r8d, %r12d
	movq	%r10, %r15
	addl	$1, %eax
	movl	%eax, 108(%rsp)
	jmp	.Lhrdbfw_4873
	.p2align 4,,10
.Lhrdbfw_4998:
	leaq	5(%rax), %rdx
	cmpq	$259, %rdx
	ja	.Lhrdbfw_4993
	movb	$46, 672(%rsp,%r11)
	movb	$100, 674(%rsp,%rax)
	movb	$98, 675(%rsp,%rax)
	movb	$102, 676(%rsp,%rax)
	jmp	.Lhrdbfw_4771
.Lhrdbfw_4808:
	imulq	$126432, %r15, %rax
	movl	16(%r14,%rax), %esi
	jmp	.Lhrdbfw_4809
.Lhrdbfw_5003:
	movq	152(%rsp), %r9
	leal	-1(%rax), %r8d
	xorl	%r10d, %r10d
	movq	%r15, 144(%rsp)
	movl	%r12d, 128(%rsp)
	xorl	%r11d, %r11d
	xorl	%r12d, %r12d
	movl	%eax, 136(%rsp)
	leaq	4(%r8,%r9), %r8
	salq	$4, %r8
	leaq	(%r14,%r8), %r9
	movq	%r9, %r15
	.p2align 4,,10
.Lhrdbfw_4786:
	cmpq	%rdx, %rsi
	jbe	.Lhrdbfw_4795
	movzbl	(%rdi,%rdx), %r8d
	leaq	1(%rdx), %rcx
	cmpb	$47, %r8b
	jne	.Lhrdbfw_5005
	cmpq	%rcx, %rsi
	je	.Lhrdbfw_4993
	movzbl	(%rdi,%rcx), %eax
	leaq	2(%rdx), %r8
	leal	-97(%rax), %r9d
	leal	-32(%rax), %ecx
	cmpb	$26, %r9b
	cmovb	%ecx, %eax
	movzbl	%al, %eax
	cmpl	$68, %eax
	sete	%cl
	cmpl	$65, %eax
	je	.Lhrdbfw_4898
	testb	%cl, %cl
	jne	.Lhrdbfw_4898
	cmpl	$67, %eax
	jne	.Lhrdbfw_4993
	testb	%r11b, %r11b
	jne	.Lhrdbfw_4993
	cmpb	$67, 11(%r15)
	jne	.Lhrdbfw_4993
	movl	$1, %r11d
.Lhrdbfw_4791:
	cmpq	%r8, %rsi
	jbe	.Lhrdbfw_4887
	movzbl	(%rdi,%r8), %eax
	cmpb	$9, %al
	je	.Lhrdbfw_4899
	cmpb	$32, %al
	jne	.Lhrdbfw_4887
.Lhrdbfw_4899:
	addq	$3, %rdx
	jmp	.Lhrdbfw_4794
	.p2align 4,,10
.Lhrdbfw_5006:
	movzbl	(%rdi,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmpb	$32, %al
	je	.Lhrdbfw_4888
	cmpb	$9, %al
	jne	.Lhrdbfw_4792
.Lhrdbfw_4888:
	movq	%rcx, %rdx
.Lhrdbfw_4794:
	cmpq	%rsi, %rdx
	jne	.Lhrdbfw_5006
.Lhrdbfw_4792:
	movl	$1, %ecx
	jmp	.Lhrdbfw_4786
	.p2align 4,,10
.Lhrdbfw_4898:
	testl	%r10d, %r10d
	jne	.Lhrdbfw_4993
	movl	%ecx, %r12d
	movl	$1, %r10d
	jmp	.Lhrdbfw_4791
.Lhrdbfw_4887:
	movq	%r8, %rdx
	jmp	.Lhrdbfw_4792
.Lhrdbfw_4810:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	leaq VirtualAlloc(%rip), %rdi
	movl	$4, %edx
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 136(%rsp)
	je	.Lhrdbfw_4993
	movq	$0, 120(%rsp)
	imulq	$126432, %r15, %rax
	movq	$4, 168(%rsp)
	addq	%r14, %rax
	movzwl	32(%rax), %r8d
	movzwl	34(%rax), %ecx
.Lhrdbfw_4816:
	imulq	120(%rsp), %rcx
	movl	$4, %r9d
	leaq	1(%rcx,%r8), %rdx
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 144(%rsp)
	je	.Lhrdbfw_4992
	imulq	$126432, %r15, %rcx
	xorl	%eax, %eax
	movq	144(%rsp), %r8
	addq	%r14, %rcx
	cmpw	$0, 32(%rcx)
	movq	%rcx, %rdx
	je	.Lhrdbfw_4822
	.p2align 4,,10
.Lhrdbfw_4819:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r8,%rax)
	movzwl	32(%rdx), %ecx
	addq	$1, %rax
	cmpq	%rax, %rcx
	ja	.Lhrdbfw_4819
.Lhrdbfw_4822:
	movq	144(%rsp), %rax
	movl	48(%rbp), %r9d
	movb	$0, 28(%rax)
	imulq	$126432, %r15, %rax
	testl	%r9d, %r9d
	leaq	(%r14,%rax), %rdx
	movzwl	32(%rdx), %eax
	movq	%rax, 112(%rsp)
	je	.Lhrdbfw_5007
	cmpq	$0, 120(%rsp)
	je	.Lhrdbfw_4891
	leaq	944(%rsp), %rdi
	movq	%rdx, %r13
	movl	$0, 128(%rsp)
	leal	-1(%r12), %eax
	movl	$0, 80(%rsp)
	leaq	8(%rdi,%rax,8), %rax
	movl	%r12d, 176(%rsp)
	movq	%rax, 88(%rsp)
	movq	$0, 152(%rsp)
	movq	%rbx, 168(%rsp)
	movq	%r15, 72(%rsp)
	.p2align 4,,10
.Lhrdbfw_4841:
	movl	128(%rsp), %r8d
	movq	136(%rsp), %rax
	movq	152(%rsp), %rsi
	testl	%r8d, %r8d
	movl	(%rax,%rsi,4), %ebx
	jne	.Lhrdbfw_5008
	movl	204(%rsp), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_4879
	movzwl	34(%r13), %eax
.Lhrdbfw_4868:
	leal	-1(%rbx), %edx
	movq	144(%rsp), %r8
	imulq	%rax, %rdx
	addq	112(%rsp), %r8
	movzwl	32(%r13), %eax
	movq	0(%r13), %rcx
	movb	$32, (%r8)
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpw	$1, 34(%r13)
	leaq	(%rcx,%rdx), %r9
	jbe	.Lhrdbfw_4831
	.p2align 4,,10
.Lhrdbfw_4828:
	movzbl	1(%r9,%rax), %edx
	movb	%dl, 1(%r8,%rax)
	movzwl	34(%r13), %ecx
	addq	$1, %rax
	leal	1(%rax), %edx
	cmpl	%edx, %ecx
	ja	.Lhrdbfw_4828
.Lhrdbfw_4831:
	movl	176(%rsp), %ecx
	movq	%rdi, %rax
	movl	204(%rsp), %edx
	testl	%ecx, %ecx
	je	.Lhrdbfw_5009
	movq	88(%rsp), %rcx
	.p2align 4,,10
.Lhrdbfw_4829:
	movq	$0, (%rax)
	addq	$8, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_4829
	testl	%edx, %edx
	je	.Lhrdbfw_4879
	movl	%ebx, 128(%rsp)
.Lhrdbfw_4840:
	leaq	208(%rsp), %rax
	movq	24(%r13), %r12
	xorl	%esi, %esi
	leaq	288(%rsp), %r15
	movq	%rax, 184(%rsp)
	jmp	.Lhrdbfw_4837
	.p2align 4,,10
.Lhrdbfw_5010:
	movabs	$9223372036854775807, %rcx
	subq	%rax, %rcx
	cmpq	%rdx, %rcx
	jl	.Lhrdbfw_4879
.Lhrdbfw_4836:
	addq	%rdx, %rax
	movq	%rax, (%rdi,%rsi,8)
	addq	$1, %rsi
	cmpl	%esi, 176(%rsp)
	jbe	.Lhrdbfw_4838
.Lhrdbfw_4837:
	movzwl	(%r15,%rsi,2), %edx
	movq	%rbx, 24(%r13)
	movq	184(%rsp), %r8
	movq	168(%rsp), %rcx
	call	hrdbf_get
	movq	%r12, 24(%r13)
	testl	%eax, %eax
	jne	.Lhrdbfw_4879
	movq	224(%rsp), %rax
	movq	(%rdi,%rsi,8), %rdx
	testq	%rax, %rax
	jg	.Lhrdbfw_5010
	je	.Lhrdbfw_4836
	movabs	$-9223372036854775808, %rcx
	subq	%rax, %rcx
	cmpq	%rdx, %rcx
	jle	.Lhrdbfw_4836
	.p2align 4,,10
.Lhrdbfw_4879:
	movq	144(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	jmp	.Lhrdbfw_4992
.Lhrdbfw_5009:
	testl	%edx, %edx
	je	.Lhrdbfw_4879
	movl	%ebx, 128(%rsp)
.Lhrdbfw_4838:
	addq	$1, 152(%rsp)
	movq	152(%rsp), %rax
	cmpq	120(%rsp), %rax
	jne	.Lhrdbfw_4841
	cmpl	$0, 128(%rsp)
	movl	176(%rsp), %r12d
	movq	168(%rsp), %rbx
	movq	72(%rsp), %r15
	jne	.Lhrdbfw_5011
.Lhrdbfw_4823:
	movq	112(%rsp), %rax
	movq	144(%rsp), %rdi
	movl	80(%rsp), %edx
	leaq	1(%rax), %rbx
	movb	$26, (%rdi,%rax)
	movq	%rdi, %rcx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.Lhrdbfw_4879
	movq	144(%rsp), %rdx
	leaq	hrdbf_maintenance_view(%rip), %rcx
	xorl	%r9d, %r9d
	movq	%rbx, %r8
	movq	$0, 32(%rsp)
	call	hrdbf_open_memo
	testl	%eax, %eax
	jne	.Lhrdbfw_4879
	movq	144(%rsp), %rdi
	movl	%ebx, %r8d
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	160(%rsp), %rcx
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	%rdi, %rdx
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	call	hrdbfw_create_new
	movq	%rdi, %rcx
	movl	%eax, %ebx
	call	hrdbf_transfer_release.isra.61
.Lhrdbfw_4881:
	xorl	%eax, %eax
	cmpl	$1, %ebx
	sete	%al
.Lhrdbfw_4865:
	movq	136(%rsp), %rcx
	movq	%rax, 184(%rsp)
	call	hrdbf_transfer_release.isra.61
	testl	%ebx, %ebx
	movq	184(%rsp), %rax
	jns	.Lhrdbfw_4763
	leaq	.Lhrdbfw_C186(%rip), %rcx
	call	hrdbf_app_write
	movq	184(%rsp), %rax
	jmp	.Lhrdbfw_4763
.Lhrdbfw_5008:
	leaq	204(%rsp), %rax
	movq	96(%rsp), %r9
	movl	%ebx, %r8d
	movq	%rax, 40(%rsp)
	movl	108(%rsp), %eax
	movl	128(%rsp), %edx
	movq	168(%rsp), %rcx
	movl	%eax, 32(%rsp)
	call	hrdbf_sort_compare
	testl	%eax, %eax
	je	.Lhrdbfw_5012
	movl	204(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_4879
	movq	144(%rsp), %rcx
	movq	%rdi, 32(%rsp)
	leaq	288(%rsp), %r8
	movq	112(%rsp), %rsi
	movl	176(%rsp), %r9d
	movq	168(%rsp), %rdx
	addq	%rsi, %rcx
	call	hrdbf_total_store
	testl	%eax, %eax
	je	.Lhrdbfw_4879
	movzwl	34(%r13), %eax
	addl	$1, 80(%rsp)
	addq	%rax, %rsi
	movq	%rsi, 112(%rsp)
	jmp	.Lhrdbfw_4868
.Lhrdbfw_5012:
	movl	204(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_4879
	movl	176(%rsp), %r15d
	testl	%r15d, %r15d
	jne	.Lhrdbfw_4840
	jmp	.Lhrdbfw_4838
	.p2align 4,,10
.Lhrdbfw_5005:
	movq	144(%rsp), %r15
	movb	%r12b, 144(%rsp)
	movl	136(%rsp), %eax
	movb	%r12b, 2(%r13,%r15,4)
	movw	%ax, 0(%r13,%r15,4)
	movb	%r11b, 3(%r13,%r15,4)
	.p2align 4,,10
.Lhrdbfw_4875:
	addq	$1, %r15
	cmpb	$44, %r8b
	movq	%rcx, 1456(%rsp)
	je	.Lhrdbfw_4799
	jmp	.Lhrdbfw_4993
.Lhrdbfw_4781:
	movl	48(%rbp), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_4980
	movb	$0, 144(%rsp)
	xorl	%r11d, %r11d
.Lhrdbfw_4878:
	movw	%ax, 0(%r13,%r15,4)
	movzbl	144(%rsp), %eax
	cmpq	%rdx, %rsi
	leal	1(%r12), %ecx
	movb	%r11b, 3(%r13,%r15,4)
	movb	%al, 2(%r13,%r15,4)
	je	.Lhrdbfw_5013
	movzbl	(%rdi,%rdx), %r8d
	leaq	1(%rdx), %rcx
	jmp	.Lhrdbfw_4875
.Lhrdbfw_5007:
	movq	136(%rsp), %rsi
	movq	$0, 152(%rsp)
	cmpq	$1, 120(%rsp)
	movq	%rsi, 128(%rsp)
	ja	.Lhrdbfw_5014
.Lhrdbfw_4845:
	imulq	$126432, %r15, %r8
	movq	112(%rsp), %rsi
	xorl	%edx, %edx
	addq	%r14, %r8
.Lhrdbfw_4858:
	movq	144(%rsp), %rax
	cmpq	120(%rsp), %rdx
	leaq	(%rax,%rsi), %r11
	je	.Lhrdbfw_5015
	movq	128(%rsp), %rax
	movq	(%r8), %r10
	movl	(%rax,%rdx,4), %eax
	leal	-1(%rax), %r9d
	movzwl	34(%r8), %eax
	imulq	%rax, %r9
	movzwl	32(%r8), %eax
	movb	$32, (%r11)
	movzwl	34(%r8), %ecx
	addq	%rax, %r9
	cmpw	$1, %cx
	jbe	.Lhrdbfw_4859
	leaq	(%r10,%r9), %rbx
	xorl	%eax, %eax
.Lhrdbfw_4860:
	movzbl	1(%rbx,%rax), %ecx
	movb	%cl, 1(%r11,%rax)
	movzwl	34(%r8), %r10d
	addq	$1, %rax
	leal	1(%rax), %r9d
	cmpl	%r9d, %r10d
	movq	%r10, %rcx
	ja	.Lhrdbfw_4860
.Lhrdbfw_4859:
	addq	%rcx, %rsi
	addq	$1, %rdx
	jmp	.Lhrdbfw_4858
.Lhrdbfw_5014:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	168(%rsp), %rdx
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 152(%rsp)
	je	.Lhrdbfw_4879
	movq	%rax, 128(%rsp)
	leaq	204(%rsp), %rax
	movq	%r15, 48(%rsp)
	movq	%rsi, %r15
	movq	$1, 88(%rsp)
	movq	%rax, 80(%rsp)
	movq	%rbx, 72(%rsp)
.Lhrdbfw_4847:
	movq	88(%rsp), %rax
	xorl	%edi, %edi
	movq	%r15, %r10
	addq	%rax, %rax
	movq	%rax, 56(%rsp)
.Lhrdbfw_4849:
	movq	88(%rsp), %rax
	leaq	1(%rdi), %rbx
	leaq	(%rdi,%rax), %r15
	leaq	(%r15,%rax), %rsi
	movq	120(%rsp), %rax
	movq	%rsi, 64(%rsp)
	cmpq	%rax, %r15
	movq	%rax, %r12
	cmova	%rax, %r15
	cmpq	%rax, %rsi
	cmovbe	%rsi, %r12
	movq	%r15, %rsi
	cmpq	%r12, %rdi
	jnb	.Lhrdbfw_4857
	movq	%r15, 184(%rsp)
	movq	128(%rsp), %r11
	movq	%r10, %r15
	jmp	.Lhrdbfw_4856
	.p2align 4,,10
.Lhrdbfw_5018:
	cmpq	%rdi, 184(%rsp)
	leaq	(%r15,%rsi,4), %r13
	movl	0(%r13), %r8d
	ja	.Lhrdbfw_5016
.Lhrdbfw_4853:
	addq	$1, %rsi
	movl	%r8d, -4(%r11,%rbx,4)
.Lhrdbfw_4854:
	movl	204(%rsp), %r13d
	testl	%r13d, %r13d
	je	.Lhrdbfw_4855
	leaq	1(%rbx), %rax
	cmpq	%r12, %rbx
	jnb	.Lhrdbfw_5017
	movq	%rax, %rbx
.Lhrdbfw_4856:
	leaq	(%r15,%rdi,4), %r10
	cmpq	%r12, %rsi
	jne	.Lhrdbfw_5018
.Lhrdbfw_4852:
	movl	(%r10), %eax
	addq	$1, %rdi
	movl	%eax, -4(%r11,%rbx,4)
	jmp	.Lhrdbfw_4854
.Lhrdbfw_5016:
	movq	80(%rsp), %rax
	leaq	(%r15,%rdi,4), %r10
	movq	%r11, 168(%rsp)
	movq	96(%rsp), %r9
	movq	%r10, 176(%rsp)
	movq	72(%rsp), %rcx
	movq	%rax, 40(%rsp)
	movl	108(%rsp), %eax
	movl	%eax, 32(%rsp)
	movl	(%r10), %edx
	call	hrdbf_sort_compare
	movq	176(%rsp), %r10
	testl	%eax, %eax
	movq	168(%rsp), %r11
	jle	.Lhrdbfw_4852
	movl	0(%r13), %r8d
	jmp	.Lhrdbfw_4853
.Lhrdbfw_5017:
	movq	%r15, %r10
.Lhrdbfw_4857:
	movq	64(%rsp), %rdi
	cmpq	120(%rsp), %rdi
	jb	.Lhrdbfw_4849
	movq	56(%rsp), %rax
	movq	120(%rsp), %rdi
	movq	%rax, 88(%rsp)
	cmpq	%rdi, %rax
	jnb	.Lhrdbfw_4988
	movq	128(%rsp), %r15
	movq	%r10, 128(%rsp)
	jmp	.Lhrdbfw_4847
.Lhrdbfw_4855:
	movq	144(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	movq	152(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	jmp	.Lhrdbfw_4992
.Lhrdbfw_4803:
	je	.Lhrdbfw_4983
.Lhrdbfw_4991:
	leaq	1(%rax), %rdx
.Lhrdbfw_4876:
	addq	$1, %rbx
	cmpb	$44, (%rdi,%rax)
	movq	%rdx, 1456(%rsp)
	je	.Lhrdbfw_4798
	jmp	.Lhrdbfw_4993
.Lhrdbfw_5015:
	movb	$26, (%r11)
	movq	%rax, %rcx
	movq	%rsi, 112(%rsp)
	call	hrdbf_file_stamp
	testl	%eax, %eax
	je	.Lhrdbfw_5019
.Lhrdbfw_4863:
	movq	144(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	movq	152(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbfw_4992
	movq	%rax, %rcx
	call	hrdbf_transfer_release.isra.61
	movq	136(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	xorl	%eax, %eax
	jmp	.Lhrdbfw_4763
.Lhrdbfw_5011:
	movq	112(%rsp), %rsi
	movq	%rdi, 32(%rsp)
	movl	%r12d, %r9d
	movq	%rbx, %rdx
	movq	144(%rsp), %rcx
	leaq	288(%rsp), %r8
	addq	%rsi, %rcx
	call	hrdbf_total_store
	testl	%eax, %eax
	je	.Lhrdbfw_4879
	addl	$1, 80(%rsp)
	imulq	$126432, %r15, %rax
	movzwl	34(%r14,%rax), %eax
	addq	%rax, %rsi
	movq	%rsi, 112(%rsp)
	jmp	.Lhrdbfw_4823
.Lhrdbfw_4891:
	movl	$0, 80(%rsp)
	jmp	.Lhrdbfw_4823
.Lhrdbfw_4988:
	movq	48(%rsp), %r15
	jmp	.Lhrdbfw_4845
.Lhrdbfw_4795:
	testb	%cl, %cl
	movq	144(%rsp), %r15
	movb	%r12b, 144(%rsp)
	movl	136(%rsp), %eax
	movl	128(%rsp), %r12d
	je	.Lhrdbfw_4878
	movq	%rdx, 1456(%rsp)
	jmp	.Lhrdbfw_4878
.Lhrdbfw_5013:
	movl	168(%rsp), %r12d
	movl	%ecx, 108(%rsp)
	movq	184(%rsp), %r15
	movq	%r13, 96(%rsp)
	jmp	.Lhrdbfw_4873
.Lhrdbfw_5019:
	movq	112(%rsp), %rbx
	xorl	%r9d, %r9d
	movq	$0, 32(%rsp)
	movq	144(%rsp), %rdi
	leaq	hrdbf_maintenance_view(%rip), %rcx
	addq	$1, %rbx
	movq	%rbx, %r8
	movq	%rdi, %rdx
	call	hrdbf_open_memo
	testl	%eax, %eax
	jne	.Lhrdbfw_4863
	movq	160(%rsp), %rcx
	movl	%ebx, %r8d
	movq	%rdi, %rdx
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	call	hrdbfw_create_new
	movq	%rdi, %rcx
	movl	%eax, %ebx
	call	hrdbf_transfer_release.isra.61
	cmpq	$0, 152(%rsp)
	je	.Lhrdbfw_4881
	movq	152(%rsp), %rcx
	xorl	%eax, %eax
	cmpl	$1, %ebx
	sete	%al
	movq	%rax, 184(%rsp)
	call	hrdbf_transfer_release.isra.61
	movq	184(%rsp), %rax
	jmp	.Lhrdbfw_4865
	.p2align 4,,15
	.globl	hrntx_filter_compile
hrntx_filter_compile:
	testq	%r9, %r9
	movl	$0, 44(%rcx)
	movl	$1, %eax
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	je	.Lhrdbfw_5040
	cmpq	$200, %r9
	ja	.Lhrdbfw_5029
	testq	%r8, %r8
	je	.Lhrdbfw_5029
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r12
	pushq	%rdi
	movq	%r8, %rdi
	pushq	%rsi
	movq	%r9, %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	leaq	32(%rsp), %r12
	movq	%rcx, 64(%rsp)
	movq	%r12, %rcx
	movq	%r8, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	movl	$0, 56(%rsp)
	movq	%rdx, 72(%rsp)
	call	hrdbfw_local_cxand
	testl	%eax, %eax
	je	.Lhrdbfw_5024
	movq	%r12, %rcx
	call	hrdbfw_local_cxor.part.56
	testl	%eax, %eax
	je	.Lhrdbfw_5024
	movq	48(%rsp), %rax
	movq	40(%rsp), %r8
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_5025
	movq	32(%rsp), %r9
	movzbl	(%r9,%rax), %edx
	cmpb	$9, %dl
	je	.Lhrdbfw_5031
	cmpb	$32, %dl
	jne	.Lhrdbfw_5025
.Lhrdbfw_5031:
	addq	$1, %rax
	jmp	.Lhrdbfw_5027
	.p2align 4,,10
.Lhrdbfw_5043:
	movzbl	(%r9,%rax), %edx
	leaq	1(%rax), %rcx
	cmpb	$32, %dl
	je	.Lhrdbfw_5030
	cmpb	$9, %dl
	jne	.Lhrdbfw_5025
.Lhrdbfw_5030:
	movq	%rcx, %rax
.Lhrdbfw_5027:
	cmpq	%rax, %r8
	movq	%rax, 48(%rsp)
	jne	.Lhrdbfw_5043
.Lhrdbfw_5025:
	cmpq	%rax, %rsi
	jne	.Lhrdbfw_5024
	movl	$1, 44(%rbx)
	movl	$1, %eax
	movq	%rdi, 48(%rbx)
	movl	%esi, 56(%rbx)
	leaq	-32(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5029:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_5024:
	leaq	-32(%rbp), %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5040:
	ret
	.p2align 4,,15
	.globl	hrntx_key_compile
hrntx_key_compile:
	movq	$0, 136(%rcx)
	xorl	%eax, %eax
	movw	%ax, 28(%rcx)
	leaq	-1(%r9), %rax
	cmpq	$199, %rax
	movq	$0, 144(%rcx)
	ja	.Lhrdbfw_5053
	testq	%r8, %r8
	jne	.Lhrdbfw_5068
.Lhrdbfw_5053:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_5068:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r12
	movq	%r8, %r12
	pushq	%rdi
	movq	%r9, %rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movl	48(%rbp), %eax
	movq	%r8, 32(%rsp)
	leaq	32(%rsp), %rbx
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	movq	%rcx, 64(%rsp)
	movq	%rdx, 56(%rsp)
	movl	%eax, 72(%rsp)
	jmp	.Lhrdbfw_5067
	.p2align 4,,10
.Lhrdbfw_5046:
	movl	$43, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_nxkchar
	testl	%eax, %eax
	je	.Lhrdbfw_5069
	cmpb	$2, 156(%rsi)
	ja	.Lhrdbfw_5048
.Lhrdbfw_5067:
	movq	%rbx, %rcx
	call	hrdbfw_local_nxkcomponent
	testl	%eax, %eax
	jne	.Lhrdbfw_5046
.Lhrdbfw_5048:
	xorl	%eax, %eax
.Lhrdbfw_5044:
	leaq	-32(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5069:
	movq	48(%rsp), %rax
	movq	40(%rsp), %r8
	cmpq	%rax, %r8
	jbe	.Lhrdbfw_5050
	movq	32(%rsp), %r9
	movzbl	(%r9,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbfw_5055
	cmpb	$9, %dl
	jne	.Lhrdbfw_5050
.Lhrdbfw_5055:
	addq	$1, %rax
	jmp	.Lhrdbfw_5052
	.p2align 4,,10
.Lhrdbfw_5070:
	movzbl	(%r9,%rax), %edx
	leaq	1(%rax), %rcx
	cmpb	$32, %dl
	je	.Lhrdbfw_5054
	cmpb	$9, %dl
	jne	.Lhrdbfw_5050
.Lhrdbfw_5054:
	movq	%rcx, %rax
.Lhrdbfw_5052:
	cmpq	%rax, %r8
	movq	%rax, 48(%rsp)
	jne	.Lhrdbfw_5070
.Lhrdbfw_5050:
	cmpq	%rax, %rdi
	jne	.Lhrdbfw_5048
	cmpw	$0, 28(%rsi)
	je	.Lhrdbfw_5048
	movq	%r12, 136(%rsi)
	movl	$1, %eax
	movl	%edi, 144(%rsi)
	movl	$8, 128(%rsi)
	jmp	.Lhrdbfw_5044
	.p2align 4,,15
hrdbfw_local_nxshape:
	pushq	%rbp
	leaq	-1(%r9), %rax
	movq	%r8, %rbp
	pushq	%rdi
	movq	%r9, %rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$56, %rsp
	cmpq	$10, %rax
	ja	.Lhrdbfw_5089
	movq	%rbx, %rcx
	movq	%r9, %r8
	movq	%rbp, %rdx
	call	hrntx_find_field.part.54
	movq	$0, 136(%rsi)
	movq	$0, 144(%rsi)
	movl	%eax, %ecx
	movzwl	36(%rbx), %eax
	movl	$0, 128(%rsi)
	cmpl	%ecx, %eax
	jbe	.Lhrdbfw_5073
	movl	%ecx, %edx
	salq	$4, %rdx
	addq	%rdx, %rbx
	movzbl	75(%rbx), %edx
	movzbl	76(%rbx), %r9d
	cmpl	$78, %edx
	movl	%r9d, %r8d
	je	.Lhrdbfw_5090
	cmpl	$64, %edx
	je	.Lhrdbfw_5082
	cmpl	$84, %edx
	je	.Lhrdbfw_5082
	xorl	%eax, %eax
	cmpl	$68, %edx
	je	.Lhrdbfw_5091
	cmpl	$67, %edx
	jne	.Lhrdbfw_5071
	xorl	%eax, %eax
	testl	%r9d, %r9d
	setne	%al
	jmp	.Lhrdbfw_5078
	.p2align 4,,10
.Lhrdbfw_5082:
	movl	$1, %eax
	movl	$17, %r8d
.Lhrdbfw_5078:
	movw	%cx, 30(%rsi)
	movw	%r8w, 28(%rsi)
.Lhrdbfw_5071:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5089:
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	movl	$0, 128(%rcx)
.Lhrdbfw_5073:
	movl	$255, 32(%rsp)
	movq	%rdi, %r9
	movq	%rbp, %r8
	movq	%rbx, %rdx
	movq	%rsi, %rcx
	call	hrntx_key_compile
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5090:
	xorl	%eax, %eax
	cmpl	$16, %r9d
	ja	.Lhrdbfw_5071
	movzbl	77(%rbx), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_5077
	addl	$2, %edx
	cmpl	%r9d, %edx
	ja	.Lhrdbfw_5071
.Lhrdbfw_5077:
	movl	$7, 128(%rsi)
	xorl	%eax, %eax
	testl	%r9d, %r9d
	setne	%al
	jmp	.Lhrdbfw_5078
	.p2align 4,,10
.Lhrdbfw_5091:
	cmpl	$8, %r9d
	jne	.Lhrdbfw_5071
	movl	$1, %eax
	movl	$8, %r8d
	jmp	.Lhrdbfw_5078
	.p2align 4,,15
hrdbfw_local_cxshape:
	pushq	%rbp
	leaq	-1(%r9), %rax
	movq	%r8, %rbp
	pushq	%rdi
	movq	%r9, %rdi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$56, %rsp
	cmpq	$10, %rax
	ja	.Lhrdbfw_5102
	movq	%rbp, %rdx
	movq	%r9, %r8
	movq	%rsi, %rcx
	call	hrntx_find_field.part.54
	movzwl	36(%rsi), %edx
	movq	$0, 136(%rbx)
	movq	$0, 144(%rbx)
	movl	$0, 128(%rbx)
	cmpl	%eax, %edx
	jbe	.Lhrdbfw_5094
	movw	%ax, 30(%rbx)
	movl	%eax, %eax
	salq	$4, %rax
	addq	%rax, %rsi
	movzbl	75(%rsi), %edx
	cmpb	$67, %dl
	je	.Lhrdbfw_5103
	xorl	%eax, %eax
	cmpb	$78, %dl
	je	.Lhrdbfw_5104
	cmpb	$68, %dl
	je	.Lhrdbfw_5105
.Lhrdbfw_5092:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5104:
	cmpb	$16, 76(%rsi)
	ja	.Lhrdbfw_5092
	movl	$8, %edx
	movl	$1, %eax
	movl	$2, 128(%rbx)
	movw	%dx, 28(%rbx)
	jmp	.Lhrdbfw_5092
	.p2align 4,,10
.Lhrdbfw_5102:
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	movl	$0, 128(%rcx)
.Lhrdbfw_5094:
	movl	$240, 32(%rsp)
	movq	%rdi, %r9
	movq	%rbp, %r8
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrntx_key_compile
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5103:
	movzbl	76(%rsi), %eax
	movw	%ax, 28(%rbx)
	subl	$1, %eax
	cmpw	$239, %ax
	setbe	%al
	addq	$56, %rsp
	popq	%rbx
	movzbl	%al, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5105:
	movl	$3, 128(%rbx)
	movl	$8, %eax
	movw	%ax, 28(%rbx)
	addq	$56, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,15
	.globl	hrntx_key_encode
hrntx_key_encode:
	pushq	%r13
	leal	-1(%r8), %r13d
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzwl	34(%rdx), %eax
	movq	(%rdx), %r12
	imulq	%rax, %r13
	movzwl	32(%rdx), %eax
	addq	%rax, %r13
	movl	148(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5106
	movzwl	152(%rcx), %eax
	addq	$4, %rax
	salq	$4, %rax
	movzwl	14(%rdx,%rax), %edi
	movzbl	154(%rcx), %eax
	addq	%rax, %rdi
	movzbl	156(%rcx), %eax
	addq	%r13, %rdi
	addq	%r12, %rdi
	cmpb	$2, %al
	ja	.Lhrdbfw_5120
	leaq	155(%rcx), %r11
	xorl	%r8d, %r8d
	xorl	%ebp, %ebp
	.p2align 4,,10
.Lhrdbfw_5109:
	xorl	%r10d, %r10d
	cmpb	$0, (%r11)
	jne	.Lhrdbfw_5110
	jmp	.Lhrdbfw_5111
	.p2align 4,,10
.Lhrdbfw_5116:
	cmpb	$2, %bl
	jne	.Lhrdbfw_5118
	leal	32(%rax), %ebx
	subl	$65, %esi
	cmpl	$26, %esi
	cmovb	%ebx, %eax
.Lhrdbfw_5118:
	movb	%al, (%r9,%r8)
	movzbl	(%r11), %eax
	addq	$1, %r10
	leal	1(%r8), %ebx
	movl	%ebx, %r8d
	cmpl	%r10d, %eax
	jbe	.Lhrdbfw_5111
.Lhrdbfw_5110:
	movzbl	1(%r11), %ebx
	movzbl	(%rdi,%r10), %esi
	cmpb	$1, %bl
	movl	%esi, %eax
	jne	.Lhrdbfw_5116
	leal	-97(%rsi), %esi
	leal	-32(%rax), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %eax
	jmp	.Lhrdbfw_5118
	.p2align 4,,10
.Lhrdbfw_5111:
	addl	$1, %ebp
	cmpl	%ebp, 148(%rcx)
	jbe	.Lhrdbfw_5106
	movzwl	3(%r11), %eax
	addq	$6, %r11
	addq	$4, %rax
	salq	$4, %rax
	movzwl	14(%rdx,%rax), %edi
	movzbl	-1(%r11), %eax
	addq	%r13, %rax
	addq	%rax, %rdi
	movzbl	1(%r11), %eax
	addq	%r12, %rdi
	cmpb	$2, %al
	jbe	.Lhrdbfw_5109
.Lhrdbfw_5108:
	subl	$3, %eax
	cmpl	$2, %eax
	ja	.Lhrdbfw_5106
	leaq	0(%rbp,%rbp,2), %rdx
	movzbl	155(%rcx,%rdx,2), %r8d
	testq	%r8, %r8
	je	.Lhrdbfw_5106
	movzbl	(%rdi), %ecx
	leaq	hrdbf_es1_ranks(%rip), %rdx
	salq	$8, %rax
	addq	%rdx, %rax
	movzbl	(%rax,%rcx), %ecx
	cmpb	$-1, %cl
	je	.Lhrdbfw_5106
	xorl	%edx, %edx
	jmp	.Lhrdbfw_5113
	.p2align 4,,10
.Lhrdbfw_5115:
	movzbl	(%rdi,%rdx), %ecx
	movzbl	(%rax,%rcx), %ecx
	cmpb	$-1, %cl
	je	.Lhrdbfw_5106
.Lhrdbfw_5113:
	testq	%r9, %r9
	je	.Lhrdbfw_5114
	movb	%cl, (%r9,%rdx)
.Lhrdbfw_5114:
	addq	$1, %rdx
	cmpq	%rdx, %r8
	jne	.Lhrdbfw_5115
.Lhrdbfw_5106:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.Lhrdbfw_5120:
	xorl	%ebp, %ebp
	jmp	.Lhrdbfw_5108
	.p2align 4,,15
hrdbfw_local_nxrecord_key:
	pushq	%rbx
	leal	-1(%r8), %r10d
	subq	$32, %rsp
	movzwl	34(%rdx), %ebx
	movzwl	30(%rcx), %r11d
	imulq	%rbx, %r10
	movzwl	32(%rdx), %ebx
	movq	%r11, %rax
	salq	$4, %rax
	addq	%rdx, %rax
	addq	%rbx, %r10
	movzwl	78(%rax), %ebx
	addq	%rbx, %r10
	addq	(%rdx), %r10
	cmpl	$8, 128(%rcx)
	je	.Lhrdbfw_5148
	movzbl	75(%rax), %eax
	cmpb	$78, %al
	je	.Lhrdbfw_5149
	cmpb	$64, %al
	je	.Lhrdbfw_5141
	cmpb	$84, %al
	je	.Lhrdbfw_5141
	xorl	%eax, %eax
	cmpw	$0, 28(%rcx)
	je	.Lhrdbfw_5137
	.p2align 4,,10
.Lhrdbfw_5142:
	movzbl	(%r10,%rax), %edx
	movb	%dl, (%r9,%rax)
	movzwl	28(%rcx), %edx
	addq	$1, %rax
	cmpl	%eax, %edx
	ja	.Lhrdbfw_5142
.Lhrdbfw_5137:
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_5141:
	movl	4(%r10), %edx
	movq	%r9, %r8
	movl	(%r10), %ecx
	call	hrntx_ts_key
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_5148:
	call	hrntx_key_encode
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_5149:
	leaq	4(%r11), %rcx
	addq	$32, %rsp
	movq	%r9, %r8
	popq	%rbx
	salq	$4, %rcx
	leaq	(%rdx,%rcx), %rcx
	movq	%r10, %rdx
	jmp	hrdbfw_local_nxnum_record
	.p2align 4,,15
hrdbfw_local_nxvisit:
	cmpl	$63, %r8d
	ja	.Lhrdbfw_5226
	testl	%edx, %edx
	je	.Lhrdbfw_5226
	testl	$1023, %edx
	jne	.Lhrdbfw_5226
	pushq	%rbp
	movl	%edx, %r9d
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
	subq	$368, %rsp
	movq	(%rcx), %r10
	movq	8(%r10), %rax
	subq	$1024, %rax
	cmpq	%rax, %r9
	ja	.Lhrdbfw_5154
	movl	%edx, %ecx
	movl	$1, %eax
	shrl	$10, %ecx
	andl	$7, %ecx
	sall	%cl, %eax
	movl	%eax, %ecx
	movl	%edx, %eax
	shrl	$13, %eax
	addq	16(%rbx), %rax
	movzbl	(%rax), %r11d
	testb	%cl, %r11b
	jne	.Lhrdbfw_5154
	movq	(%r10), %r14
	orl	%r11d, %ecx
	movb	%cl, (%rax)
	leaq	(%r14,%r9), %r13
	movzbl	1(%r13), %r12d
	movzbl	0(%r13), %eax
	sall	$8, %r12d
	orl	%eax, %r12d
	movzwl	32(%rbx), %eax
	cmpw	%r12w, %ax
	jb	.Lhrdbfw_5154
	testw	%r12w, %r12w
	jne	.Lhrdbfw_5190
	testl	%r8d, %r8d
	je	.Lhrdbfw_5190
	.p2align 4,,10
.Lhrdbfw_5154:
	movl	$1, %eax
.Lhrdbfw_5150:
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
.Lhrdbfw_5226:
	movl	$1, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_5190:
	leal	4(%rax,%rax), %eax
	xorl	%edi, %edi
	movl	%eax, 104(%rsp)
	leaq	4(%r13), %rax
	movq	%rax, 96(%rsp)
.Lhrdbfw_5159:
	leaq	(%rdi,%rdi), %rax
	andl	$131070, %eax
	leaq	2(%r13,%rax), %r9
	movzbl	1(%r9), %eax
	sall	$8, %eax
	movl	%eax, %ecx
	movzbl	(%r9), %eax
	orl	%ecx, %eax
	movzwl	%ax, %r10d
	cmpl	104(%rsp), %r10d
	jl	.Lhrdbfw_5154
	movzwl	34(%rbx), %ecx
	movzwl	%ax, %eax
	addq	%rcx, %rax
	movq	%rcx, %r9
	cmpq	$1024, %rax
	ja	.Lhrdbfw_5154
	testw	%di, %di
	je	.Lhrdbfw_5156
	movq	96(%rsp), %rsi
	leal	-1(%rdi), %eax
	leaq	2(%r13), %rcx
	movzwl	%ax, %eax
	leaq	(%rsi,%rax,2), %r11
	leal	(%r10,%r9), %esi
	.p2align 4,,10
.Lhrdbfw_5158:
	movzbl	1(%rcx), %eax
	sall	$8, %eax
	movl	%eax, %r15d
	movzbl	(%rcx), %eax
	orl	%r15d, %eax
	movzwl	%ax, %eax
	leal	(%rax,%r9), %r15d
	cmpl	%r15d, %r10d
	jge	.Lhrdbfw_5157
	cmpl	%esi, %eax
	jl	.Lhrdbfw_5154
.Lhrdbfw_5157:
	addq	$2, %rcx
	cmpq	%r11, %rcx
	jne	.Lhrdbfw_5158
.Lhrdbfw_5156:
	addl	$1, %edi
	cmpw	%r12w, %di
	jbe	.Lhrdbfw_5159
	movzbl	3(%r13), %eax
	sall	$8, %eax
	movl	%eax, %ecx
	movzbl	2(%r13), %eax
	orl	%ecx, %eax
	movzwl	%ax, %eax
	movl	0(%r13,%rax), %eax
	testl	%eax, %eax
	movl	%eax, 96(%rsp)
	jne	.Lhrdbfw_5160
	movl	40(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbfw_5231
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_5154
.Lhrdbfw_5160:
	movl	%edx, 56(%rsp)
	movl	96(%rsp), %edx
	movzwl	%r12w, %eax
	movq	%rbx, %r15
	movq	%r13, 104(%rsp)
	leaq	112(%rsp), %rbx
	testl	%edx, %edx
	setne	87(%rsp)
	addq	%rax, %rax
	leaq	2(%r13,%rax), %rdi
	addq	%r13, %rax
	movq	%rax, 88(%rsp)
	leal	1(%r8), %eax
	movq	%rdi, 64(%rsp)
	movl	%eax, 60(%rsp)
.Lhrdbfw_5172:
	movq	104(%rsp), %rdi
	movzbl	3(%rdi), %r12d
	movl	%r12d, %eax
	movzbl	2(%rdi), %r12d
	sall	$8, %eax
	orl	%eax, %r12d
	movzwl	%r12w, %esi
	movl	0(%r13,%rsi), %edx
	testl	%edx, %edx
	setne	%al
	cmpb	87(%rsp), %al
	jne	.Lhrdbfw_5154
	movl	96(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_5162
.Lhrdbfw_5164:
	movq	88(%rsp), %rdi
	cmpq	%rdi, 104(%rsp)
	je	.Lhrdbfw_5188
	movl	4(%r13,%rsi), %esi
	testl	%esi, %esi
	je	.Lhrdbfw_5167
	movq	8(%r15), %rax
	movl	16(%rax), %eax
	cmpl	%esi, %eax
	jb	.Lhrdbfw_5167
	cmpl	36(%r15), %eax
	jbe	.Lhrdbfw_5167
	leal	-1(%rsi), %eax
	movl	$1, %edx
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	24(%r15), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.Lhrdbfw_5167
	orl	%ecx, %edx
	movl	%esi, %r8d
	movb	%dl, (%rax)
	movq	8(%r15), %rdx
	movq	(%r15), %rcx
	call	hrntx_filter_match
	cmpl	$1, %eax
	movl	%eax, %edi
	jne	.Lhrdbfw_5167
	movq	8(%r15), %rdx
	movq	%rbx, %r9
	movl	%esi, %r8d
	movq	(%r15), %rcx
	call	hrdbfw_local_nxrecord_key
	testl	%eax, %eax
	je	.Lhrdbfw_5167
	movl	56(%rsp), %eax
	movzwl	%r12w, %r12d
	movq	(%r15), %r8
	leal	8(%rax,%r12), %eax
	movl	%eax, %edx
	movzwl	28(%r8), %eax
	movl	%edx, 52(%rsp)
	movq	%rdx, 72(%rsp)
	testq	%rax, %rax
	je	.Lhrdbfw_5168
	leaq	(%r14,%rdx), %rcx
	movzbl	(%rcx), %edx
	cmpb	%dl, 112(%rsp)
	jne	.Lhrdbfw_5167
	xorl	%edx, %edx
	jmp	.Lhrdbfw_5169
	.p2align 4,,10
.Lhrdbfw_5170:
	movzbl	(%rbx,%rdx), %r11d
	cmpb	%r11b, (%rcx,%rdx)
	jne	.Lhrdbfw_5167
.Lhrdbfw_5169:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_5170
.Lhrdbfw_5168:
	movl	36(%r15), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_5171
	movq	16(%r8), %r12
.Lhrdbfw_5182:
	movl	52(%rsp), %edi
	movl	%edx, %eax
	addl	$1, %edx
	addq	$2, 104(%rsp)
	leaq	(%r12,%rax,8), %rax
	movl	%esi, (%rax)
	movl	%edi, 4(%rax)
	movq	104(%rsp), %rax
	cmpq	64(%rsp), %rax
	movl	%edx, 36(%r15)
	jne	.Lhrdbfw_5172
.Lhrdbfw_5188:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5150
	.p2align 4,,10
.Lhrdbfw_5167:
	movl	$4, %eax
	jmp	.Lhrdbfw_5150
.Lhrdbfw_5162:
	movl	60(%rsp), %r8d
	movq	%r15, %rcx
	call	hrdbfw_local_nxvisit
	testl	%eax, %eax
	je	.Lhrdbfw_5164
	jmp	.Lhrdbfw_5150
	.p2align 4,,10
.Lhrdbfw_5231:
	movl	%r8d, 40(%rbx)
	jmp	.Lhrdbfw_5160
.Lhrdbfw_5171:
	movq	16(%r8), %r12
	leal	-1(%rdx), %ecx
	testq	%rax, %rax
	leaq	(%r12,%rcx,8), %rcx
	movl	(%rcx), %r11d
	movl	4(%rcx), %r9d
	movl	%r11d, 80(%rsp)
	je	.Lhrdbfw_5173
	movq	72(%rsp), %rcx
	movzbl	(%r14,%r9), %r11d
	movzbl	(%r14,%rcx), %r10d
	cmpb	%r11b, %r10b
	jne	.Lhrdbfw_5174
	leaq	1(%r14,%r9), %rcx
	addq	%r14, %rax
	addq	%r9, %rax
	movq	%rax, 40(%rsp)
	jmp	.Lhrdbfw_5176
.Lhrdbfw_5178:
	movq	72(%rsp), %rax
	addq	$1, %rcx
	movzbl	-1(%rcx), %r11d
	movq	%rcx, %r10
	subq	%r9, %r10
	movzbl	-1(%r10,%rax), %r10d
	cmpb	%r10b, %r11b
	jne	.Lhrdbfw_5174
.Lhrdbfw_5176:
	cmpq	40(%rsp), %rcx
	jne	.Lhrdbfw_5178
.Lhrdbfw_5173:
	cmpl	$0, 36(%r8)
	jne	.Lhrdbfw_5167
	xorl	%edi, %edi
	cmpl	$0, 44(%r15)
	jle	.Lhrdbfw_5187
.Lhrdbfw_5186:
	andb	$1, %dil
	jne	.Lhrdbfw_5182
.Lhrdbfw_5230:
	cmpl	80(%rsp), %esi
	ja	.Lhrdbfw_5182
	jmp	.Lhrdbfw_5154
.Lhrdbfw_5174:
	cmpb	%r10b, %r11b
	movl	$-1, %eax
	cmovb	%eax, %edi
	cmpl	$0, 44(%r15)
	jns	.Lhrdbfw_5185
	xorl	%eax, %eax
	testl	%edi, %edi
	setg	%al
	movl	%eax, 44(%r15)
.Lhrdbfw_5185:
	cmpl	$0, 44(%r15)
	jle	.Lhrdbfw_5180
	cmpl	$-1, %edi
	jne	.Lhrdbfw_5186
	jmp	.Lhrdbfw_5154
.Lhrdbfw_5180:
	cmpl	$1, %edi
	je	.Lhrdbfw_5154
.Lhrdbfw_5187:
	testl	%edi, %edi
	je	.Lhrdbfw_5230
	jmp	.Lhrdbfw_5182
	.p2align 4,,15
hrdbfw_local_cxencode:
	movzwl	34(%rdx), %r11d
	leal	-1(%r8), %eax
	movzwl	30(%rcx), %r10d
	imulq	%r11, %rax
	movzwl	32(%rdx), %r11d
	salq	$4, %r10
	addq	%rdx, %r10
	addq	%r11, %rax
	movzwl	78(%r10), %r11d
	addq	%r11, %rax
	movl	128(%rcx), %r11d
	addq	(%rdx), %rax
	cmpl	$8, %r11d
	je	.Lhrdbfw_5279
	cmpl	$2, %r11d
	je	.Lhrdbfw_5280
	cmpl	$3, %r11d
	je	.Lhrdbfw_5244
	xorl	%edx, %edx
	cmpw	$0, 28(%rcx)
	je	.Lhrdbfw_5281
	.p2align 4,,10
.Lhrdbfw_5245:
	movzbl	(%rax,%rdx), %r8d
	movb	%r8b, (%r9,%rdx)
	movzwl	28(%rcx), %r8d
	addq	$1, %rdx
	cmpl	%edx, %r8d
	ja	.Lhrdbfw_5245
	ret
	.p2align 4,,10
.Lhrdbfw_5281:
	ret
	.p2align 4,,10
.Lhrdbfw_5280:
	movzbl	76(%r10), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_5275
	subl	$1, %edx
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	movsd	.Lhrdbfw_C187(%rip), %xmm3
	leaq	1(%rax,%rdx), %rcx
	pxor	%xmm4, %xmm4
	pxor	%xmm0, %xmm0
	movsd	.Lhrdbfw_C1(%rip), %xmm2
	jmp	.Lhrdbfw_5237
	.p2align 4,,10
.Lhrdbfw_5283:
	cmpl	$46, %edx
	je	.Lhrdbfw_5257
	subl	$48, %edx
	cmpl	$9, %edx
	ja	.Lhrdbfw_5236
	movapd	%xmm0, %xmm1
	pxor	%xmm0, %xmm0
	testl	%r10d, %r10d
	mulsd	%xmm2, %xmm1
	cvtsi2sd	%edx, %xmm0
	addsd	%xmm1, %xmm0
	je	.Lhrdbfw_5236
	mulsd	%xmm2, %xmm3
	.p2align 4,,10
.Lhrdbfw_5236:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_5282
.Lhrdbfw_5237:
	movzbl	(%rax), %edx
	cmpl	$45, %edx
	jne	.Lhrdbfw_5283
	addq	$1, %rax
	movl	$1, %r8d
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_5237
.Lhrdbfw_5282:
	testl	%r8d, %r8d
	je	.Lhrdbfw_5238
	xorpd	.Lhrdbfw_C188(%rip), %xmm0
.Lhrdbfw_5238:
	divsd	%xmm3, %xmm0
	ucomisd	%xmm4, %xmm0
	jp	.Lhrdbfw_5261
	je	.Lhrdbfw_5275
.Lhrdbfw_5261:
	movq	%xmm0, %rax
	movq	%xmm0, %rdx
	testq	%rax, %rax
	notq	%rdx
	jns	.Lhrdbfw_5284
.Lhrdbfw_5241:
	movl	$56, %ecx
	.p2align 4,,10
.Lhrdbfw_5242:
	movq	%rdx, %rax
	addq	$1, %r9
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r9)
	cmpl	$-8, %ecx
	jne	.Lhrdbfw_5242
	ret
	.p2align 4,,10
.Lhrdbfw_5257:
	movl	$1, %r10d
	jmp	.Lhrdbfw_5236
	.p2align 4,,10
.Lhrdbfw_5244:
	pushq	%rbp
	leaq	8(%rax), %r10
	xorl	%ecx, %ecx
	movq	%rsp, %rbp
	pushq	%rbx
	andq	$-16, %rsp
	subq	$32, %rsp
	.p2align 4,,10
.Lhrdbfw_5248:
	movzbl	(%rax), %edx
	leal	-48(%rdx), %r8d
	cmpb	$9, %r8b
	ja	.Lhrdbfw_5247
	leal	(%rcx,%rcx,4), %ecx
	leal	-48(%rdx,%rcx,2), %ecx
.Lhrdbfw_5247:
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.Lhrdbfw_5248
	movq	%r9, %rbx
	call	hrdbfw_local_cxjulian
	movabs	$-9223372036854775808, %rdx
	testl	%eax, %eax
	je	.Lhrdbfw_5253
	movl	%eax, %eax
	pxor	%xmm5, %xmm5
	cvtsi2sdq	%rax, %xmm5
	movq	%xmm5, %rax
	movq	%xmm5, %rdx
	testq	%rax, %rax
	notq	%rdx
	jns	.Lhrdbfw_5285
.Lhrdbfw_5253:
	movq	%rbx, %r9
	movl	$56, %ecx
	.p2align 4,,10
.Lhrdbfw_5254:
	movq	%rdx, %rax
	addq	$1, %r9
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r9)
	cmpl	$-8, %ecx
	jne	.Lhrdbfw_5254
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_5279:
	jmp	hrntx_key_encode
	.p2align 4,,10
.Lhrdbfw_5275:
	movabs	$-9223372036854775808, %rdx
	jmp	.Lhrdbfw_5241
.Lhrdbfw_5284:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.Lhrdbfw_5241
.Lhrdbfw_5285:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.Lhrdbfw_5253
	.p2align 4,,15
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
	subq	$672, %rsp
	cmpl	$64, %r8d
	movq	$512, 120(%rsp)
	je	.Lhrdbfw_5289
	cmpl	$1023, %edx
	ja	.Lhrdbfw_5352
.Lhrdbfw_5289:
	movl	$1, %eax
.Lhrdbfw_5286:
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
.Lhrdbfw_5352:
	testl	$511, %edx
	jne	.Lhrdbfw_5289
	movq	8(%rcx), %rax
	movl	%edx, %esi
	movq	%rcx, %rbx
	subq	$512, %rax
	cmpq	%rsi, %rax
	jb	.Lhrdbfw_5289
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
	jne	.Lhrdbfw_5289
	orl	%r9d, %ecx
	xorl	%r9d, %r9d
	movb	%cl, (%rax)
	addq	(%rbx), %rsi
	movzbl	1(%rsi), %eax
	movzbl	(%rsi), %ecx
	sall	$8, %eax
	orl	%ecx, %eax
	testl	%r8d, %r8d
	movzwl	%ax, %ecx
	sete	%r9b
	cmpl	%ecx, %r9d
	je	.Lhrdbfw_5290
	addl	$2, %r9d
	cmpl	%ecx, %r9d
	jne	.Lhrdbfw_5289
.Lhrdbfw_5290:
	movl	%r8d, %ecx
	movl	4(%rsi), %r10d
	leaq	(%rbx,%rcx,4), %rcx
	movl	64(%rcx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_5353
	cmpl	%r10d, %r9d
	jne	.Lhrdbfw_5289
	cmpl	%edx, 320(%rcx)
	jne	.Lhrdbfw_5289
.Lhrdbfw_5319:
	movl	8(%rsi), %r9d
	cmpl	$-1, %r9d
	je	.Lhrdbfw_5294
	cmpl	$1023, %r9d
	jbe	.Lhrdbfw_5289
	testl	$511, %r9d
	jne	.Lhrdbfw_5289
	movq	8(%rbx), %rdi
	movl	%r9d, %r11d
	leaq	-512(%rdi), %r10
	cmpq	%r10, %r11
	ja	.Lhrdbfw_5289
.Lhrdbfw_5294:
	movzbl	3(%rsi), %edi
	sall	$8, %edi
	movl	%edi, %r10d
	movzbl	2(%rsi), %edi
	movl	%edx, 64(%rcx)
	movl	%r9d, 320(%rcx)
	orl	%r10d, %edi
	testb	$2, %al
	movzwl	%di, %r15d
	je	.Lhrdbfw_5295
	movl	60(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbfw_5354
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_5289
.Lhrdbfw_5297:
	movq	24(%rbx), %rax
	leaq	128(%rsp), %r8
	movq	%rsi, %rcx
	movq	%r8, 96(%rsp)
	movzwl	28(%rax), %edx
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_5286
	testw	%di, %di
	je	.Lhrdbfw_5313
	leaq	116(%rsp), %rax
	movq	24(%rbx), %r9
	movl	$0, 108(%rsp)
	movq	%rax, 80(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 72(%rsp)
	leaq	416(%rsp), %rax
	leaq	160(%rsp), %r14
	movq	%rax, 88(%rsp)
.Lhrdbfw_5298:
	movq	80(%rsp), %rax
	movq	%rsi, %rcx
	movzwl	28(%r9), %r9d
	movq	%r14, 32(%rsp)
	movl	108(%rsp), %r8d
	movq	96(%rsp), %rdx
	movq	%rax, 48(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_5286
	movl	116(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5300
	movq	16(%rbx), %rdx
	movl	16(%rdx), %edx
	cmpl	%edx, %eax
	ja	.Lhrdbfw_5300
	cmpl	56(%rbx), %edx
	jbe	.Lhrdbfw_5300
	subl	$1, %eax
	movl	$1, %edx
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	40(%rbx), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movl	%edx, %ecx
	movzbl	(%rax), %edx
	testb	%cl, %dl
	jne	.Lhrdbfw_5300
	orl	%ecx, %edx
	movb	%dl, (%rax)
	movq	16(%rbx), %rdx
	movq	24(%rbx), %rcx
	movl	116(%rsp), %r8d
	call	hrntx_filter_match
	cmpl	$1, %eax
	jne	.Lhrdbfw_5300
	movq	16(%rbx), %rdx
	movq	24(%rbx), %rcx
	movl	116(%rsp), %r13d
	movq	88(%rsp), %r9
	movzwl	32(%rdx), %eax
	movl	%r13d, %r8d
	movw	%ax, 106(%rsp)
	movzwl	34(%rdx), %eax
	movw	%ax, 104(%rsp)
	movzwl	30(%rcx), %eax
	addq	$4, %rax
	salq	$4, %rax
	movzwl	14(%rdx,%rax), %r12d
	call	hrdbfw_local_cxencode
	movq	24(%rbx), %r9
	movzwl	28(%r9), %r10d
	testq	%r10, %r10
	movq	%r10, %r11
	je	.Lhrdbfw_5301
	movzbl	416(%rsp), %eax
	cmpb	%al, 160(%rsp)
	jne	.Lhrdbfw_5300
	movq	88(%rsp), %rcx
	leaq	1(%r14), %rax
	addq	%r14, %r10
	leaq	1(%rcx), %rdx
	jmp	.Lhrdbfw_5302
.Lhrdbfw_5303:
	movzbl	(%rax), %r8d
	addq	$1, %rdx
	addq	$1, %rax
	movzbl	-1(%rdx), %ecx
	cmpb	%cl, %r8b
	jne	.Lhrdbfw_5300
.Lhrdbfw_5302:
	cmpq	%rax, %r10
	jne	.Lhrdbfw_5303
	cmpq	$0, 48(%rbx)
	jne	.Lhrdbfw_5355
.Lhrdbfw_5304:
	movzwl	104(%rsp), %edx
	leal	-1(%r13), %eax
	imull	%edx, %eax
	movzwl	106(%rsp), %edx
	addl	%edx, %eax
	addl	%r12d, %eax
.Lhrdbfw_5307:
	movl	56(%rbx), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_5356
.Lhrdbfw_5308:
	movq	16(%r9), %rcx
	movl	%edx, %r8d
	addl	$1, %edx
	addl	$1, 108(%rsp)
	leaq	(%rcx,%r8,8), %rcx
	movl	116(%rsp), %r8d
	movl	%eax, 4(%rcx)
	movl	108(%rsp), %eax
	movl	%r8d, (%rcx)
	cmpl	%eax, %r15d
	movl	%edx, 56(%rbx)
	jne	.Lhrdbfw_5298
.Lhrdbfw_5313:
	movl	144(%rsp), %edx
	movzwl	%di, %edi
	movq	120(%rsp), %rax
	imulq	%rdi, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	130(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%al
	movzbl	%al, %eax
	jmp	.Lhrdbfw_5286
	.p2align 4,,10
.Lhrdbfw_5353:
	cmpl	$-1, %r10d
	jne	.Lhrdbfw_5289
	jmp	.Lhrdbfw_5319
.Lhrdbfw_5295:
	testw	%di, %di
	je	.Lhrdbfw_5289
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %r10d
	movl	$500, %eax
	leal	8(%r10), %r9d
	movq	%r10, %rcx
	divl	%r9d
	cmpl	%r15d, %eax
	jb	.Lhrdbfw_5289
	movl	56(%rbx), %r9d
	leal	1(%r8), %edi
	xorl	%r14d, %r14d
.Lhrdbfw_5317:
	leal	8(%r10), %eax
	movl	%edi, %r8d
	movl	%r9d, %r13d
	imull	%r14d, %eax
	leal	12(%rax), %r12d
	addq	%rsi, %r12
	movl	4(%r12,%rcx), %edx
	movq	%rbx, %rcx
	bswap	%edx
	call	hrdbfw_local_cxvisit
	testl	%eax, %eax
	jne	.Lhrdbfw_5286
	movl	56(%rbx), %r9d
	cmpl	%r13d, %r9d
	je	.Lhrdbfw_5289
	movq	24(%rbx), %r8
	leal	-1(%r9), %edx
	movq	16(%r8), %rcx
	leaq	(%rcx,%rdx,8), %r13
	movzwl	28(%r8), %ecx
	movl	4(%r13), %edx
	movl	(%r12,%rcx), %r11d
	movq	%rcx, %r10
	bswap	%r11d
	cmpl	0(%r13), %r11d
	jne	.Lhrdbfw_5289
	testq	%rcx, %rcx
	movq	(%r8), %r8
	je	.Lhrdbfw_5314
	addq	%rdx, %r8
	movzbl	(%r12), %edx
	cmpb	%dl, (%r8)
	jne	.Lhrdbfw_5289
	xorl	%edx, %edx
	jmp	.Lhrdbfw_5315
	.p2align 4,,10
.Lhrdbfw_5316:
	movzbl	(%r8,%rdx), %r11d
	cmpb	%r11b, (%r12,%rdx)
	jne	.Lhrdbfw_5289
.Lhrdbfw_5315:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_5316
.Lhrdbfw_5314:
	addl	$1, %r14d
	cmpl	%r14d, %r15d
	jne	.Lhrdbfw_5317
	jmp	.Lhrdbfw_5286
	.p2align 4,,10
.Lhrdbfw_5354:
	movl	%r8d, 60(%rbx)
	jmp	.Lhrdbfw_5297
.Lhrdbfw_5300:
	movl	$4, %eax
	jmp	.Lhrdbfw_5286
.Lhrdbfw_5355:
	movl	56(%rbx), %edx
	movl	%r11d, %eax
	imull	%edx, %eax
	testl	%r11d, %r11d
	je	.Lhrdbfw_5305
	xorl	%edx, %edx
.Lhrdbfw_5306:
	movzbl	(%r14,%rdx), %r9d
	leal	(%rax,%rdx), %ecx
	addq	$1, %rdx
	movq	48(%rbx), %r8
	movb	%r9b, (%r8,%rcx)
	movq	24(%rbx), %r9
	movzwl	28(%r9), %ecx
	cmpl	%edx, %ecx
	ja	.Lhrdbfw_5306
	jmp	.Lhrdbfw_5307
.Lhrdbfw_5301:
	cmpq	$0, 48(%rbx)
	je	.Lhrdbfw_5304
	movl	56(%rbx), %edx
.Lhrdbfw_5305:
	testl	%edx, %edx
	jne	.Lhrdbfw_5320
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5308
.Lhrdbfw_5356:
	movq	16(%r9), %r8
	leal	-1(%rdx), %ecx
	movzwl	28(%r9), %r13d
	movq	(%r9), %r11
	leaq	(%r8,%rcx,8), %rcx
	testq	%r13, %r13
	movl	(%rcx), %r12d
	movl	4(%rcx), %ecx
	je	.Lhrdbfw_5309
	movzbl	160(%rsp), %r8d
	addq	%rcx, %r11
	movzbl	(%r11), %r10d
	cmpb	%r8b, %r10b
	jne	.Lhrdbfw_5310
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_5311
.Lhrdbfw_5312:
	movzbl	(%r11,%rcx), %r10d
	movzbl	(%r14,%rcx), %r8d
	cmpb	%r8b, %r10b
	jne	.Lhrdbfw_5310
.Lhrdbfw_5311:
	addq	$1, %rcx
	cmpq	%rcx, %r13
	jne	.Lhrdbfw_5312
.Lhrdbfw_5309:
	cmpl	$0, 36(%r9)
	jne	.Lhrdbfw_5289
	cmpl	%r12d, 116(%rsp)
	ja	.Lhrdbfw_5308
	jmp	.Lhrdbfw_5289
.Lhrdbfw_5310:
	cmpb	%r8b, %r10b
	jb	.Lhrdbfw_5308
	jmp	.Lhrdbfw_5289
.Lhrdbfw_5320:
	movq	16(%r9), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %r12d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5309
	.p2align 4,,15
hrcdx_build_tree:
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
	subq	$192, %rsp
	testq	%rcx, %rcx
	movq	%rcx, 16(%rbp)
	movq	%rdx, 24(%rbp)
	movq	%r8, 32(%rbp)
	je	.Lhrdbfw_5360
	movq	48(%rbp), %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_5360
	movzwl	28(%r9), %esi
	movq	%r9, %r12
	testw	%si, %si
	movw	%si, 176(%rsp)
	je	.Lhrdbfw_5360
	cmpq	$0, 56(%rbp)
	je	.Lhrdbfw_5360
	movl	16(%rax), %r10d
	movl	128(%r9), %ecx
	movq	%r10, %r8
	movl	%r10d, 184(%rsp)
	salq	$4, %r8
	testl	%ecx, %ecx
	movq	%r8, %rax
	jne	.Lhrdbfw_5491
.Lhrdbfw_5361:
	cmpq	%rax, 64(%rbp)
	jb	.Lhrdbfw_5360
	movl	$1, %eax
	testq	%r10, %r10
	movl	$1, %edx
	cmovne	184(%rsp), %edx
	movl	$1, %r9d
	movl	%eax, %ecx
	jmp	.Lhrdbfw_5363
	.p2align 4,,10
.Lhrdbfw_5365:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbfw_5484
.Lhrdbfw_5363:
	movl	%r9d, %r11d
	sall	%cl, %r11d
	subl	$1, %r11d
	cmpl	%r11d, %edx
	ja	.Lhrdbfw_5365
	movl	%ecx, %eax
	cmpl	$16, %ecx
	movl	$16, %edx
	cmovb	%edx, %eax
.Lhrdbfw_5364:
	movzwl	176(%rsp), %r13d
	movl	$3, %edi
	movl	$1, %edx
	movl	$1, %ebx
.Lhrdbfw_5421:
	movl	$1, %esi
	movl	%esi, %ecx
	jmp	.Lhrdbfw_5366
	.p2align 4,,10
.Lhrdbfw_5368:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbfw_5367
.Lhrdbfw_5366:
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	%r13d, %r9d
	jb	.Lhrdbfw_5368
	movl	%ecx, %esi
	leal	0(,%rdi,4), %ecx
	subl	%esi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	setbe	%r9b
	cmpl	%ecx, %eax
	setbe	%r11b
	andb	%r11b, %r9b
	je	.Lhrdbfw_5367
	movq	%rbx, %r11
	salq	%cl, %r11
	subq	$1, %r11
	cmpq	%r10, %r11
	jnb	.Lhrdbfw_5492
.Lhrdbfw_5367:
	cmpl	$6, %edi
	je	.Lhrdbfw_5360
	addl	$1, %edi
	jmp	.Lhrdbfw_5421
	.p2align 4,,10
.Lhrdbfw_5360:
	movq	$0, 176(%rsp)
.Lhrdbfw_5357:
	movq	176(%rsp), %rax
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
.Lhrdbfw_5491:
	movzwl	%si, %eax
	imulq	%r10, %rax
	addq	%r8, %rax
	jmp	.Lhrdbfw_5361
.Lhrdbfw_5484:
	movl	%ecx, %eax
	jmp	.Lhrdbfw_5364
.Lhrdbfw_5492:
	movzwl	176(%rsp), %eax
	movl	%edi, %ebx
	xorl	%edx, %edx
	movl	%ecx, %r11d
	movb	%r9b, 136(%rsp)
	leaq	8(%rax), %r14
	movq	%rax, 160(%rsp)
	leaq	(%rax,%rbx), %rcx
	movl	$500, %eax
	divq	%r14
	cmpq	$500, %r14
	movq	%rax, 168(%rsp)
	seta	%dl
	cmpq	$1, %rax
	movq	%rcx, 88(%rsp)
	setbe	%al
	orb	%al, %dl
	jne	.Lhrdbfw_5360
	cmpq	$488, %rcx
	ja	.Lhrdbfw_5360
	movl	40(%r12), %eax
	movzwl	30(%r12), %edx
	testl	%eax, %eax
	je	.Lhrdbfw_5370
	movl	24(%r12), %ecx
	cmpl	%ecx, 184(%rsp)
	jb	.Lhrdbfw_5360
	testl	%ecx, %ecx
	je	.Lhrdbfw_5370
	cmpq	$0, 16(%r12)
	je	.Lhrdbfw_5360
.Lhrdbfw_5370:
	movq	56(%rbp), %rcx
	addq	$4, %rdx
	movl	%esi, 120(%rsp)
	xorl	%r15d, %r15d
	movq	%r14, 144(%rsp)
	movl	%edi, 116(%rsp)
	movq	48(%rbp), %rdi
	movq	%rbx, 96(%rsp)
	movq	%r10, %rbx
	addq	%r8, %rcx
	xorl	%r8d, %r8d
	movl	%r13d, 104(%rsp)
	movq	%rdx, 152(%rsp)
	movq	%rcx, %r14
	movq	%r8, %rsi
	movl	%r11d, 128(%rsp)
	jmp	.Lhrdbfw_5372
.Lhrdbfw_5494:
	movl	24(%r12), %eax
	cmpq	%rax, %rsi
	jnb	.Lhrdbfw_5490
	movq	16(%r12), %rax
	movl	(%rax,%rsi,8), %r13d
	testl	%r13d, %r13d
	je	.Lhrdbfw_5360
.Lhrdbfw_5373:
	cmpl	%r13d, 184(%rsp)
	jb	.Lhrdbfw_5360
	movl	%r13d, %r8d
	movq	%rdi, %rdx
	movq	%r12, %rcx
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.Lhrdbfw_5360
	je	.Lhrdbfw_5374
	movq	%r15, %rax
	movl	128(%r12), %edx
	salq	$4, %rax
	addq	56(%rbp), %rax
	testl	%edx, %edx
	movl	%r13d, (%rax)
	jne	.Lhrdbfw_5493
	movq	152(%rsp), %r8
	leal	-1(%r13), %edx
	movzwl	34(%rdi), %ecx
	salq	$4, %r8
	imulq	%rcx, %rdx
	movzwl	14(%rdi,%r8), %r8d
	movzwl	32(%rdi), %ecx
	addq	%r8, %rcx
	addq	%rcx, %rdx
	addq	(%rdi), %rdx
	movq	%rdx, 8(%rax)
.Lhrdbfw_5376:
	addq	$1, %r15
.Lhrdbfw_5374:
	movl	40(%r12), %eax
	addq	$1, %rsi
	addq	160(%rsp), %r14
.Lhrdbfw_5372:
	testl	%eax, %eax
	jne	.Lhrdbfw_5494
	cmpq	%rbx, %rsi
	jnb	.Lhrdbfw_5490
	leal	1(%rsi), %r13d
	jmp	.Lhrdbfw_5373
.Lhrdbfw_5493:
	movq	%r14, %r9
	movl	%r13d, %r8d
	movq	%rdi, %rdx
	movq	%rax, 80(%rsp)
	movq	%r12, %rcx
	call	hrdbfw_local_cxencode
	movq	80(%rsp), %rax
	movq	%r14, 8(%rax)
	jmp	.Lhrdbfw_5376
.Lhrdbfw_5490:
	movq	%r15, %rax
	movq	144(%rsp), %r14
	shrq $1, %rax
	movl	128(%rsp), %r11d
	movl	120(%rsp), %esi
	movl	116(%rsp), %edi
	movl	104(%rsp), %r13d
	movq	96(%rsp), %rbx
	je	.Lhrdbfw_5379
	movq	%r12, 40(%rbp)
	movl	%edi, %r12d
	movl	%esi, %edi
	movl	%r11d, %esi
	movq	%rbx, 184(%rsp)
	movq	%rax, %rbx
.Lhrdbfw_5380:
	movq	56(%rbp), %rcx
	subq	$1, %rbx
	movl	%r13d, %r9d
	movq	%r15, %r8
	movq	%rbx, %rdx
	call	hrdbfw_local_cxsort_sift
	testq	%rbx, %rbx
	jne	.Lhrdbfw_5380
	movq	%r15, %rax
	movq	184(%rsp), %rbx
	movl	%esi, %r11d
	movl	%edi, %esi
	salq	$4, %rax
	addq	56(%rbp), %rax
	movl	%r12d, 184(%rsp)
	movl	%r11d, %edi
	movl	%esi, %r12d
	movq	%r15, %rsi
	movq	%rbx, 152(%rsp)
	movq	%rax, %r10
	movq	%r10, %rbx
.Lhrdbfw_5381:
	movq	56(%rbp), %rax
	subq	$1, %rsi
	movl	%r13d, %r9d
	subq	$16, %rbx
	movdqu	(%rbx), %xmm0
	movq	%rsi, %r8
	movl	(%rax), %ecx
	movq	8(%rax), %rdx
	movups	%xmm0, (%rax)
	movl	%ecx, (%rbx)
	movq	%rax, %rcx
	movq	%rdx, 8(%rbx)
	xorl	%edx, %edx
	call	hrdbfw_local_cxsort_sift
	cmpq	$1, %rsi
	jne	.Lhrdbfw_5381
	movl	%edi, %r11d
	movl	%r12d, %esi
	movq	40(%rbp), %r12
	movl	184(%rsp), %edi
	movq	152(%rsp), %rbx
.Lhrdbfw_5379:
	xorl	%edx, %edx
	movl	$488, %eax
	divq	88(%rsp)
	movq	%rax, 144(%rsp)
	movq	%rax, 88(%rsp)
	movl	36(%r12), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5383
	testq	%r15, %r15
	je	.Lhrdbfw_5390
	movq	56(%rbp), %r9
	salq	$4, %r15
	movq	%r15, %r10
	xorl	%r15d, %r15d
	addq	%r9, %r10
	jmp	.Lhrdbfw_5389
.Lhrdbfw_5386:
	addq	56(%rbp), %rax
	addq	$1, %r15
	movl	(%r9), %edx
	movq	%rcx, 8(%rax)
	movl	%edx, (%rax)
.Lhrdbfw_5388:
	addq	$16, %r9
	cmpq	%r9, %r10
	je	.Lhrdbfw_5383
.Lhrdbfw_5389:
	movq	%r15, %rax
	movq	8(%r9), %rcx
	salq	$4, %rax
	testq	%r15, %r15
	je	.Lhrdbfw_5386
	movq	56(%rbp), %rdx
	movq	-8(%rdx,%rax), %r8
	xorl	%edx, %edx
.Lhrdbfw_5387:
	movzbl	(%rcx,%rdx), %r12d
	cmpb	%r12b, (%r8,%rdx)
	jne	.Lhrdbfw_5386
	addq	$1, %rdx
	cmpq	%rdx, 160(%rsp)
	ja	.Lhrdbfw_5387
	jmp	.Lhrdbfw_5388
.Lhrdbfw_5390:
	movq	$512, 120(%rsp)
	movl	$1, %r12d
	xorl	%r15d, %r15d
	movq	$0, 152(%rsp)
.Lhrdbfw_5385:
	movl	%r11d, %ecx
	movl	$1, %eax
	movb	%sil, 114(%rsp)
	salq	%cl, %rax
	movb	%dil, 113(%rsp)
	subl	$1, %eax
	movq	%r14, 48(%rsp)
	movzbl	%ah, %ecx
	movl	%eax, %edx
	movb	%al, 104(%rsp)
	shrl	$24, %eax
	movl	%ecx, 96(%rsp)
	movl	%esi, %ecx
	movq	32(%rbp), %rsi
	shrl	$16, %edx
	movl	%eax, 72(%rsp)
	movl	$1, %eax
	sall	%cl, %eax
	movb	%dl, 80(%rsp)
	subl	$1, %eax
	movq	%r15, 40(%rsp)
	movb	%al, 116(%rsp)
	movzwl	176(%rsp), %eax
	movq	%rsi, 184(%rsp)
	movq	%r15, 176(%rsp)
	movb	%r11b, 115(%rsp)
	movq	$0, 128(%rsp)
	addl	%edi, %eax
	xorl	%edi, %edi
	movw	%ax, 70(%rsp)
	movq	16(%rbp), %rax
	movq	%rdi, %r15
	leaq	512(%rax,%rsi), %rdx
	movq	16(%rbp), %rax
	movq	160(%rsp), %rsi
	addq	$512, %rax
	subq	%rsi, %rax
	movq	%rsi, %r14
	movq	%rax, 56(%rsp)
.Lhrdbfw_5399:
	cmpq	152(%rsp), %r15
	leaq	-512(%rdx), %r10
	movq	144(%rsp), %rax
	movq	%r10, %rcx
	cmove	176(%rsp), %rax
	.p2align 4,,10
.Lhrdbfw_5393:
	movb	$0, (%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_5393
	movl	%eax, %ecx
	movl	%eax, %r11d
	movl	%eax, %r8d
	shrw	$8, %cx
	testq	%r15, %r15
	jne	.Lhrdbfw_5433
	cmpb	$0, 136(%rsp)
	je	.Lhrdbfw_5433
	movb	%cl, -509(%rdx)
	movl	$-1, %ecx
	movb	$3, -512(%rdx)
	movl	%ecx, %r8d
	movl	%ecx, %esi
	movl	%ecx, %r9d
	movb	$0, -511(%rdx)
	movb	%al, -510(%rdx)
.Lhrdbfw_5396:
	movb	%r9b, -508(%rdx)
	movb	%sil, -507(%rdx)
	movb	%r8b, -506(%rdx)
	movb	%cl, -505(%rdx)
	cmpq	152(%rsp), %r15
	je	.Lhrdbfw_5428
	movl	184(%rsp), %esi
	leal	512(%rsi), %ecx
	movl	%ecx, %r8d
	movl	%ecx, %r9d
	movzbl	%ch, %esi
	shrl	$16, %r8d
	shrl	$24, %ecx
.Lhrdbfw_5397:
	movb	%cl, -501(%rdx)
	movl	$488, %ecx
	movb	%r9b, -504(%rdx)
	movb	%sil, -503(%rdx)
	movb	%r8b, -502(%rdx)
	imulw	70(%rsp), %r11w
	subl	%r11d, %ecx
	movb	%cl, -500(%rdx)
	shrw	$8, %cx
	testq	%rax, %rax
	movb	%cl, -499(%rdx)
	movzbl	104(%rsp), %esi
	movb	%sil, -498(%rdx)
	movzbl	96(%rsp), %esi
	movb	%sil, -497(%rdx)
	movzbl	80(%rsp), %esi
	movb	%sil, -496(%rdx)
	movzbl	72(%rsp), %esi
	movb	%sil, -495(%rdx)
	movzbl	116(%rsp), %esi
	movb	%sil, -494(%rdx)
	movb	%sil, -493(%rdx)
	movzbl	115(%rsp), %esi
	movb	%sil, -492(%rdx)
	movzbl	114(%rsp), %esi
	movb	%sil, -491(%rdx)
	movb	%sil, -490(%rdx)
	movzbl	113(%rsp), %esi
	movb	%sil, -489(%rdx)
	je	.Lhrdbfw_5404
	movq	128(%rsp), %rsi
	movq	56(%rsp), %r9
	addq	184(%rsp), %r9
	movq	%rsi, %r8
	addq	%rax, %rsi
	salq	$4, %r8
	salq	$4, %rsi
	addq	56(%rbp), %r8
	addq	56(%rbp), %rsi
	.p2align 4,,10
.Lhrdbfw_5403:
	movl	(%r8), %r11d
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_5401:
	leal	0(,%rax,8), %ecx
	movq	%r11, %rdi
	shrq	%cl, %rdi
	movb	%dil, 24(%r10,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_5401
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_5402:
	movq	8(%r8), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r9,%rax)
	addq	$1, %rax
	cmpl	%eax, %r13d
	ja	.Lhrdbfw_5402
	addq	$16, %r8
	subq	%r14, %r9
	addq	%rbx, %r10
	cmpq	%r8, %rsi
	jne	.Lhrdbfw_5403
.Lhrdbfw_5404:
	addq	$1, %r15
	movq	144(%rsp), %rsi
	addq	$512, %rdx
	addq	%rsi, 128(%rsp)
	subq	%rsi, 176(%rsp)
	addq	$512, 184(%rsp)
	cmpq	%r12, %r15
	jb	.Lhrdbfw_5399
	movq	120(%rsp), %rsi
	addq	32(%rbp), %rsi
	cmpq	$1, %r12
	movq	48(%rsp), %r14
	movq	40(%rsp), %r15
	movq	%rsi, 176(%rsp)
	jbe	.Lhrdbfw_5391
	movq	168(%rsp), %rdi
	xorl	%edx, %edx
	movq	88(%rsp), %r11
	leaq	-1(%rdi), %rax
	movl	%edi, 116(%rsp)
	movq	%rax, 72(%rsp)
	movq	%r15, %rax
	divq	%rdi
	movq	%rax, 80(%rsp)
	movq	32(%rbp), %rax
	movq	%rsi, 32(%rbp)
	movq	56(%rbp), %rsi
	movq	%rax, 104(%rsp)
	movq	160(%rsp), %rax
	movq	%r12, 160(%rsp)
	subq	$512, %rax
	movq	%rax, 96(%rsp)
.Lhrdbfw_5416:
	movq	160(%rsp), %rcx
	xorl	%edx, %edx
	addq	72(%rsp), %rcx
	movq	168(%rsp), %rbx
	movq	%rcx, %rax
	divq	%rbx
	movq	%rax, 152(%rsp)
	movq	%rax, %rdi
	salq	$9, %rax
	addq	%rax, 176(%rsp)
	cmpq	%rbx, %rcx
	jb	.Lhrdbfw_5405
	cmpq	$1, %rdi
	movq	16(%rbp), %rax
	sete	120(%rsp)
	movq	%r11, 136(%rsp)
	imulq	%r11, %rbx
	movl	$0, 144(%rsp)
	movq	$0, 184(%rsp)
	movq	%rbx, 128(%rsp)
	movq	32(%rbp), %rbx
	leaq	512(%rax,%rbx), %rcx
	movl	32(%rbp), %eax
	subl	$512, %eax
	subl	%ecx, %eax
	movl	%eax, 88(%rsp)
.Lhrdbfw_5410:
	movq	168(%rsp), %rdi
	leaq	-512(%rcx), %r8
	movq	160(%rsp), %rax
	movq	%r8, %rdx
	cmpq	%rax, %rdi
	cmovbe	%rdi, %rax
	.p2align 4,,10
.Lhrdbfw_5406:
	movb	$0, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_5406
	movzbl	120(%rsp), %ebx
	movb	$0, -511(%rcx)
	movb	%al, -510(%rcx)
	movb	$0, -509(%rcx)
	movb	%bl, -512(%rcx)
	cmpq	$0, 184(%rsp)
	je	.Lhrdbfw_5429
	movl	88(%rsp), %ebx
	leal	(%rbx,%rcx), %edx
	movl	%edx, %r9d
	movl	%edx, %r10d
	movzbl	%dh, %ebx
	shrl	$16, %r9d
	shrl	$24, %edx
.Lhrdbfw_5407:
	movb	%r10b, -508(%rcx)
	movb	%bl, -507(%rcx)
	movb	%r9b, -506(%rcx)
	movb	%dl, -505(%rcx)
	addq	$1, 184(%rsp)
	movq	184(%rsp), %rdi
	cmpq	152(%rsp), %rdi
	jnb	.Lhrdbfw_5430
	movl	%edi, %edx
	sall	$9, %edx
	addl	32(%rbp), %edx
	movl	%edx, %r9d
	movl	%edx, %r10d
	movzbl	%dh, %ebx
	shrl	$16, %r9d
	shrl	$24, %edx
.Lhrdbfw_5408:
	testq	%rax, %rax
	movb	%r10b, -504(%rcx)
	movb	%bl, -503(%rcx)
	movb	%r9b, -502(%rcx)
	movb	%dl, -501(%rcx)
	je	.Lhrdbfw_5414
	movq	96(%rsp), %rdi
	movq	104(%rsp), %rdx
	leaq	(%rdi,%rcx), %r10
	movl	144(%rsp), %edi
	movl	%edi, %ebx
	addl	%edi, %eax
	movq	136(%rsp), %rdi
	sall	$9, %ebx
	sall	$9, %eax
	leal	(%rax,%rdx), %r12d
	addl	%edx, %ebx
	.p2align 4,,10
.Lhrdbfw_5413:
	cmpq	%rdi, %r15
	movq	%rdi, %rax
	cmovbe	%r15, %rax
	salq	$4, %rax
	leaq	-16(%rsi,%rax), %r9
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_5412:
	movq	8(%r9), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 12(%r8,%rax)
	addq	$1, %rax
	cmpl	%eax, %r13d
	ja	.Lhrdbfw_5412
	movl	(%r9), %eax
	movb	%bl, 19(%r10)
	addq	%r11, %rdi
	addq	%r14, %r8
	movl	%eax, %edx
	movb	%al, 15(%r10)
	shrl	$24, %edx
	movb	%dl, 12(%r10)
	movl	%eax, %edx
	shrl	$16, %edx
	movb	%dl, 13(%r10)
	movzbl	%ah, %edx
	movl	%ebx, %eax
	shrl	$24, %eax
	movb	%dl, 14(%r10)
	movb	%al, 16(%r10)
	movl	%ebx, %eax
	shrl	$16, %eax
	movb	%al, 17(%r10)
	movzbl	%bh, %eax
	addl	$512, %ebx
	movb	%al, 18(%r10)
	addq	%r14, %r10
	cmpl	%ebx, %r12d
	jne	.Lhrdbfw_5413
.Lhrdbfw_5414:
	movq	168(%rsp), %rdi
	addq	$512, %rcx
	subq	%rdi, 160(%rsp)
	movq	128(%rsp), %rbx
	movl	116(%rsp), %edi
	addq	%rbx, 136(%rsp)
	addl	%edi, 144(%rsp)
	movq	152(%rsp), %rbx
	cmpq	%rbx, 184(%rsp)
	jb	.Lhrdbfw_5410
	cmpq	80(%rsp), %r11
	jbe	.Lhrdbfw_5420
	movq	%r15, %r11
.Lhrdbfw_5415:
	movq	152(%rsp), %rax
	movq	32(%rbp), %rbx
	cmpq	$1, %rax
	movq	%rax, 160(%rsp)
	movq	%rbx, 104(%rsp)
	jbe	.Lhrdbfw_5391
	movq	176(%rsp), %rax
	movq	%rax, 32(%rbp)
	jmp	.Lhrdbfw_5416
.Lhrdbfw_5430:
	movl	$-1, %edx
	movl	%edx, %r9d
	movl	%edx, %ebx
	movl	%edx, %r10d
	jmp	.Lhrdbfw_5408
.Lhrdbfw_5429:
	movl	$-1, %edx
	movl	%edx, %r9d
	movl	%edx, %ebx
	movl	%edx, %r10d
	jmp	.Lhrdbfw_5407
.Lhrdbfw_5433:
	testq	%r15, %r15
	movb	$2, -512(%rdx)
	movb	$0, -511(%rdx)
	movb	%r8b, -510(%rdx)
	movb	%cl, -509(%rdx)
	je	.Lhrdbfw_5427
	movl	184(%rsp), %esi
	leal	-512(%rsi), %ecx
	movl	%ecx, %r8d
	movl	%ecx, %r9d
	movzbl	%ch, %esi
	shrl	$16, %r8d
	shrl	$24, %ecx
	jmp	.Lhrdbfw_5396
.Lhrdbfw_5405:
	cmpq	80(%rsp), %r11
	ja	.Lhrdbfw_5391
.Lhrdbfw_5420:
	imulq	168(%rsp), %r11
	jmp	.Lhrdbfw_5415
.Lhrdbfw_5428:
	movl	$-1, %ecx
	movl	%ecx, %r8d
	movl	%ecx, %esi
	movl	%ecx, %r9d
	jmp	.Lhrdbfw_5397
.Lhrdbfw_5425:
	movq	32(%rbp), %rax
	movq	%rax, 176(%rsp)
.Lhrdbfw_5391:
	movq	16(%rbp), %rax
	movq	24(%rbp), %rsi
	movl	32(%rbp), %ebx
	movl	%ebx, (%rax,%rsi)
	jmp	.Lhrdbfw_5357
.Lhrdbfw_5383:
	testq	%r15, %r15
	je	.Lhrdbfw_5390
	movq	144(%rsp), %r10
	xorl	%edx, %edx
	leaq	-1(%r15,%r10), %rcx
	movq	%rcx, %rax
	divq	%r10
	cmpq	%r10, %rcx
	movq	%rax, %r12
	jb	.Lhrdbfw_5425
	leaq	-1(%rax), %rax
	cmpq	$1, %r12
	sete	136(%rsp)
	movq	%rax, 152(%rsp)
	movq	%r12, %rax
	salq	$9, %rax
	movq	%rax, 120(%rsp)
	jmp	.Lhrdbfw_5385
.Lhrdbfw_5427:
	movl	$-1, %ecx
	movl	%ecx, %r8d
	movl	%ecx, %esi
	movl	%ecx, %r9d
	jmp	.Lhrdbfw_5396
	.p2align 4,,15
hrdbf_app_cursor_replant:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	andq	$-16, %rsp
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$126432, %r12, %rdx
	leaq	(%rbx,%rdx), %rax
	movl	119264(%rax), %r13d
	movl	$0, 119288(%rax)
	imulq	$1928, %r13, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	movl	34232(%rax), %edi
	testl	%edi, %edi
	je	.Lhrdbfw_5521
	movq	34224(%rax), %r10
	movl	(%r10), %eax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_5542
	leal	-1(%rdi), %r9d
	movl	$1, %eax
	addq	$1, %r9
	jmp	.Lhrdbfw_5499
	.p2align 4,,10
.Lhrdbfw_5501:
	movl	(%r10,%rax,8), %edx
	leaq	1(%rax), %r8
	cmpq	%rcx, %rdx
	je	.Lhrdbfw_5497
	movq	%r8, %rax
.Lhrdbfw_5499:
	cmpq	%rax, %r9
	jne	.Lhrdbfw_5501
	movl	%edi, %eax
.Lhrdbfw_5496:
	imulq	$126432, %r12, %rdx
	movq	%rax, 119272(%rbx,%rdx)
	imulq	$1928, %r13, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	movl	34252(%rax), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_5502
	movl	34244(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_5543
.Lhrdbfw_5502:
	testq	%rcx, %rcx
	je	.Lhrdbfw_5495
	imulq	$126432, %r12, %rax
	leaq	(%rbx,%rax), %rdx
	movl	16(%rdx), %r8d
	cmpq	%rcx, %r8
	jb	.Lhrdbfw_5495
	imulq	$1928, %r13, %r8
	movq	%rcx, %r14
	movq	%rcx, 48(%rsp)
	leaq	80(%rsp), %rsi
	movq	%rsi, %r9
	leaq	34208(%rax,%r8), %rcx
	addq	%r8, %rax
	movl	36132(%rbx,%rax), %r8d
	addq	%rbx, %rcx
	testl	%r8d, %r8d
	je	.Lhrdbfw_5503
	movl	%r14d, %r8d
	call	hrdbfw_local_cxencode
.Lhrdbfw_5506:
	xorl	%r11d, %r11d
	testl	%edi, %edi
	je	.Lhrdbfw_5505
	imulq	$126432, %r12, %rdx
	movzbl	80(%rsp), %r14d
	xorl	%r11d, %r11d
	movq	%r12, 40(%rsp)
	imulq	$1928, %r13, %rax
	movq	%rdx, 72(%rsp)
	leaq	(%rbx,%rdx), %r13
	addq	%rdx, %rax
	addq	%rbx, %rax
	movq	34208(%rax), %rcx
	movq	%rax, 56(%rsp)
	movzwl	34236(%rax), %r9d
	movq	34224(%rax), %r15
	movq	%rcx, 64(%rsp)
	.p2align 4,,10
.Lhrdbfw_5520:
	movl	%edi, %r10d
	subl	%r11d, %r10d
	shrl $1, %r10d
	testq	%r9, %r9
	leal	(%r10,%r11), %eax
	leaq	(%r15,%rax,8), %r12
	movq	%rax, %r10
	movl	4(%r12), %r8d
	je	.Lhrdbfw_5507
	addq	64(%rsp), %r8
	movzbl	(%r8), %edx
	cmpb	%r14b, %dl
	jne	.Lhrdbfw_5524
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5509
	.p2align 4,,10
.Lhrdbfw_5515:
	movzbl	(%r8,%rax), %edx
	movzbl	(%rsi,%rax), %ecx
	cmpb	%cl, %dl
	jne	.Lhrdbfw_5508
.Lhrdbfw_5509:
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.Lhrdbfw_5515
.Lhrdbfw_5507:
	movl	119264(%r13), %eax
	movl	(%r12), %edx
	imulq	$1928, %rax, %rax
	addq	72(%rsp), %rax
	movl	36132(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5516
	movq	56(%rsp), %rax
	cmpq	%rdx, 48(%rsp)
	movl	34412(%rax), %eax
	jbe	.Lhrdbfw_5517
	testl	%eax, %eax
	je	.Lhrdbfw_5519
	.p2align 4,,10
.Lhrdbfw_5528:
	movl	%r10d, %edi
.Lhrdbfw_5518:
	cmpl	%edi, %r11d
	jb	.Lhrdbfw_5520
	movq	40(%rsp), %r12
.Lhrdbfw_5505:
	imulq	$126432, %r12, %r12
	addq	%r12, %rbx
	movq	%r11, 119272(%rbx)
	movl	$1, 119288(%rbx)
.Lhrdbfw_5495:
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
.Lhrdbfw_5542:
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_5497:
	imulq	$126432, %r12, %r12
	movq	%rax, 119272(%rbx,%r12)
	jmp	.Lhrdbfw_5495
	.p2align 4,,10
.Lhrdbfw_5543:
	movl	34248(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_5495
	jmp	.Lhrdbfw_5502
.Lhrdbfw_5524:
	movl	%r14d, %ecx
	.p2align 4,,10
.Lhrdbfw_5508:
	movq	56(%rsp), %r8
	cmpb	%dl, %cl
	movl	34412(%r8), %r8d
	jbe	.Lhrdbfw_5539
	testl	%r8d, %r8d
	jne	.Lhrdbfw_5528
.Lhrdbfw_5519:
	leal	1(%r10), %r11d
	jmp	.Lhrdbfw_5518
	.p2align 4,,10
.Lhrdbfw_5539:
	testl	%r8d, %r8d
	je	.Lhrdbfw_5528
	jmp	.Lhrdbfw_5519
	.p2align 4,,10
.Lhrdbfw_5516:
	cmpq	%rdx, 48(%rsp)
	ja	.Lhrdbfw_5519
	jmp	.Lhrdbfw_5528
	.p2align 4,,10
.Lhrdbfw_5517:
	testl	%eax, %eax
	je	.Lhrdbfw_5528
	jmp	.Lhrdbfw_5519
.Lhrdbfw_5503:
	movl	48(%rsp), %r8d
	call	hrdbfw_local_nxrecord_key
	testl	%eax, %eax
	jne	.Lhrdbfw_5506
	jmp	.Lhrdbfw_5495
.Lhrdbfw_5521:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5496
	.p2align 4,,15
	.globl	hrntx_key_uses
hrntx_key_uses:
	cmpl	$8, 128(%rcx)
	jne	.Lhrdbfw_5545
	movl	148(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5549
	movzwl	152(%rcx), %r8d
	cmpl	%edx, %r8d
	je	.Lhrdbfw_5551
	subl	$1, %eax
	addq	$158, %rcx
	leaq	(%rax,%rax,2), %rax
	leaq	(%rcx,%rax,2), %r8
	jmp	.Lhrdbfw_5547
	.p2align 4,,10
.Lhrdbfw_5548:
	movzwl	(%rcx), %eax
	addq	$6, %rcx
	cmpl	%eax, %edx
	je	.Lhrdbfw_5551
.Lhrdbfw_5547:
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_5548
.Lhrdbfw_5549:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_5545:
	movzwl	30(%rcx), %eax
	cmpl	%edx, %eax
	sete	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_5551:
	movl	$1, %eax
	ret
	.p2align 4,,15
	.globl	hrntx_close
hrntx_close:
	xorl	%eax, %eax
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movw	%ax, 32(%rcx)
	movq	$0, 200(%rcx)
	movl	$0, 128(%rcx)
	movl	$0, 36(%rcx)
	movq	$0, 40(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	ret
	.p2align 4,,15
	.globl	hrntx_open
hrntx_open:
	pushq	%rbp
	xorl	%eax, %eax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	movl	$1, %edi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$336, %rsp
	movw	%ax, 32(%rcx)
	leaq	-2048(%r8), %rax
	movq	$0, (%rcx)
	cmpq	$67106816, %rax
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	$0, 200(%rcx)
	movl	$0, 128(%rcx)
	movl	$0, 36(%rcx)
	movq	$0, 40(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	ja	.Lhrdbfw_5553
	testq	%rdx, %rdx
	je	.Lhrdbfw_5553
	testl	$1023, %r8d
	jne	.Lhrdbfw_5553
	testq	%r9, %r9
	je	.Lhrdbfw_5553
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_5553
	movzbl	1(%rdx), %eax
	sall	$8, %eax
	movl	%eax, %r10d
	movzbl	(%rdx), %eax
	orl	%r10d, %eax
	subl	$6, %eax
	cmpw	$1, %ax
	ja	.Lhrdbfw_5556
	movzbl	279(%rdx), %eax
	sall	$8, %eax
	movl	%eax, %r10d
	movzbl	278(%rdx), %eax
	orl	%r10d, %eax
	cmpw	$1, %ax
	ja	.Lhrdbfw_5556
	movzbl	281(%rdx), %r10d
	movl	%r10d, %r11d
	movzbl	280(%rdx), %r10d
	sall	$8, %r11d
	orl	%r11d, %r10d
	cmpw	$1, %r10w
	ja	.Lhrdbfw_5556
	cwtl
	movq	%rdx, %rbx
	movq	%r9, %r12
	movl	%eax, 36(%rcx)
	movzbl	1(%rdx), %eax
	movq	%r8, %rsi
	movq	%rcx, %r13
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	(%rbx), %eax
	orl	%edx, %eax
	cmpw	$7, %ax
	je	.Lhrdbfw_5648
	leaq	282(%rbx), %rax
	leaq	538(%rbx), %rdx
	jmp	.Lhrdbfw_5565
	.p2align 4,,10
.Lhrdbfw_5649:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_5564
.Lhrdbfw_5565:
	cmpb	$0, (%rax)
	je	.Lhrdbfw_5649
.Lhrdbfw_5556:
	movl	$2, %edi
.Lhrdbfw_5553:
	leaq	-56(%rbp), %rsp
	movl	%edi, %eax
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
.Lhrdbfw_5648:
	xorl	%edi, %edi
	jmp	.Lhrdbfw_5557
	.p2align 4,,10
.Lhrdbfw_5559:
	addq	$1, %rdi
	cmpq	$256, %rdi
	je	.Lhrdbfw_5556
.Lhrdbfw_5557:
	cmpb	$0, 282(%rbx,%rdi)
	jne	.Lhrdbfw_5559
	testq	%rdi, %rdi
	je	.Lhrdbfw_5556
	movq	%rdi, %r9
	movq	%r12, %rdx
	movq	%r13, %rcx
	leaq	282(%rbx), %r8
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbfw_5556
	cmpq	$255, %rdi
	je	.Lhrdbfw_5564
	cmpb	$0, 283(%rbx,%rdi)
	jne	.Lhrdbfw_5556
	leaq	284(%rbx,%rdi), %rax
	leaq	538(%rbx), %rdx
	jmp	.Lhrdbfw_5562
	.p2align 4,,10
.Lhrdbfw_5563:
	addq	$1, %rax
	cmpb	$0, -1(%rax)
	jne	.Lhrdbfw_5556
.Lhrdbfw_5562:
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_5563
.Lhrdbfw_5564:
	leaq	550(%rbx), %rax
	leaq	1024(%rbx), %rdx
	jmp	.Lhrdbfw_5561
	.p2align 4,,10
.Lhrdbfw_5651:
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_5650
.Lhrdbfw_5561:
	cmpb	$0, (%rax)
	je	.Lhrdbfw_5651
	jmp	.Lhrdbfw_5556
.Lhrdbfw_5650:
	movzbl	15(%rbx), %eax
	movl	$1, %edi
	movzbl	14(%rbx), %r14d
	sall	$8, %eax
	orl	%eax, %r14d
	leal	-1(%r14), %eax
	cmpw	$254, %ax
	ja	.Lhrdbfw_5553
	movzbl	13(%rbx), %edx
	movzwl	%r14w, %eax
	addl	$8, %eax
	sall	$8, %edx
	movl	%edx, %ecx
	movzbl	12(%rbx), %edx
	orl	%ecx, %edx
	movzwl	%dx, %edx
	cmpl	%eax, %edx
	jne	.Lhrdbfw_5553
	movzbl	19(%rbx), %eax
	movzbl	18(%rbx), %r15d
	sall	$8, %eax
	orl	%eax, %r15d
	leal	-1(%r15), %eax
	cmpw	$509, %ax
	ja	.Lhrdbfw_5553
	movzbl	21(%rbx), %eax
	movl	%r15d, %r8d
	shrw $1, %r8w
	sall	$8, %eax
	movl	%eax, %ecx
	movzbl	20(%rbx), %eax
	orl	%ecx, %eax
	cmpw	%ax, %r8w
	jne	.Lhrdbfw_5553
	movzwl	%r15w, %eax
	addl	$1, %eax
	leal	(%rax,%rax), %ecx
	cltq
	imulq	%rdx, %rax
	movslq	%ecx, %rcx
	leaq	2(%rcx,%rax), %rax
	cmpq	$1024, %rax
	ja	.Lhrdbfw_5553
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_5566
	.p2align 4,,10
.Lhrdbfw_5567:
	addq	$1, %r9
	cmpq	$256, %r9
	je	.Lhrdbfw_5556
.Lhrdbfw_5566:
	cmpb	$0, 22(%rbx,%r9)
	jne	.Lhrdbfw_5567
	testq	%r9, %r9
	je	.Lhrdbfw_5556
	leaq	22(%rbx), %r8
	movq	%r12, %rdx
	movq	%r13, %rcx
	call	hrdbfw_local_nxshape
	testl	%eax, %eax
	je	.Lhrdbfw_5556
	cmpw	%r14w, 28(%r13)
	jne	.Lhrdbfw_5556
	movzbl	17(%rbx), %eax
	movzwl	30(%r13), %ecx
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	16(%rbx), %eax
	orl	%edx, %eax
	xorl	%edx, %edx
	cmpl	$7, 128(%r13)
	movzwl	%ax, %eax
	jne	.Lhrdbfw_5568
	movzwl	%cx, %edx
	addq	$4, %rdx
	salq	$4, %rdx
	movzbl	13(%r12,%rdx), %edx
.Lhrdbfw_5568:
	cmpl	%edx, %eax
	jne	.Lhrdbfw_5556
	movl	16(%r12), %eax
	cmpq	56(%rbp), %rax
	ja	.Lhrdbfw_5610
	testl	%eax, %eax
	je	.Lhrdbfw_5619
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_5610
.Lhrdbfw_5619:
	movq	%rsi, %rdx
	addq	$7, %rax
	shrq	$10, %rdx
	shrq	$3, %rax
	addq	$7, %rdx
	shrq	$3, %rdx
	cmpq	$0, 64(%rbp)
	je	.Lhrdbfw_5610
	addq	%rdx, %rax
	cmpq	72(%rbp), %rax
	ja	.Lhrdbfw_5610
	xorl	%r8d, %r8d
.Lhrdbfw_5570:
	movq	64(%rbp), %rdi
	movb	$0, (%rdi,%r8)
	addq	$1, %r8
	cmpq	%r8, %rax
	jne	.Lhrdbfw_5570
	movq	48(%rbp), %rax
	movw	%r14w, 28(%r13)
	xorl	%r8d, %r8d
	addl	$8, %r14d
	movw	%cx, 30(%r13)
	leaq	32(%rsp), %rcx
	movq	%rbx, 0(%r13)
	movq	%rsi, 8(%r13)
	movq	%rax, 16(%r13)
	movq	%rdx, %rax
	movl	4(%rbx), %edx
	addq	%rdi, %rax
	movq	%rdi, 48(%rsp)
	movq	%r13, 32(%rsp)
	movq	%r12, 40(%rsp)
	movq	%rax, 56(%rsp)
	movw	%r15w, 64(%rsp)
	movw	%r14w, 66(%rsp)
	movl	$0, 68(%rsp)
	movq	$-1, 72(%rsp)
	call	hrdbfw_local_nxvisit
	movl	68(%rsp), %edx
	cmpl	$0, 76(%rsp)
	movl	%eax, %edi
	movl	%edx, 24(%r13)
	js	.Lhrdbfw_5652
	setg	%al
	movzbl	%al, %eax
.Lhrdbfw_5572:
	testl	%edi, %edi
	movl	%eax, 204(%r13)
	je	.Lhrdbfw_5653
.Lhrdbfw_5573:
	movq	$0, 0(%r13)
	movq	$0, 8(%r13)
	movq	$0, 16(%r13)
	movq	$0, 24(%r13)
	movw	$0, 32(%r13)
	movq	$0, 200(%r13)
	movl	$0, 128(%r13)
	movl	$0, 36(%r13)
	movq	$0, 40(%r13)
	movq	$0, 48(%r13)
	movq	$0, 56(%r13)
	movq	$0, 136(%r13)
	movq	$0, 144(%r13)
	jmp	.Lhrdbfw_5553
.Lhrdbfw_5610:
	movl	$3, %edi
	jmp	.Lhrdbfw_5553
.Lhrdbfw_5652:
	movzbl	281(%rbx), %eax
	movzbl	280(%rbx), %ecx
	sall	$8, %eax
	orw	%ax, %cx
	setne	%al
	movzbl	%al, %eax
	jmp	.Lhrdbfw_5572
.Lhrdbfw_5653:
	cmpl	$0, 44(%r13)
	jne	.Lhrdbfw_5613
	cmpl	$0, 36(%r13)
	jne	.Lhrdbfw_5613
	cmpl	16(%r12), %edx
	je	.Lhrdbfw_5613
.Lhrdbfw_5614:
	movl	$4, %edi
	jmp	.Lhrdbfw_5573
.Lhrdbfw_5613:
	leaq	80(%rsp), %rsi
	movl	$1, %ebx
.Lhrdbfw_5594:
	cmpl	$0, 44(%r13)
	jne	.Lhrdbfw_5595
	cmpl	$0, 36(%r13)
	je	.Lhrdbfw_5553
.Lhrdbfw_5595:
	movl	16(%r12), %eax
	cmpq	%rbx, %rax
	jb	.Lhrdbfw_5553
	movl	%ebx, %r8d
	movq	%r12, %rdx
	movq	%r13, %rcx
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.Lhrdbfw_5614
	je	.Lhrdbfw_5646
	movq	56(%rsp), %rdx
	leaq	-1(%rbx), %rax
	shrq	$3, %rax
	movzbl	(%rdx,%rax), %edx
	leal	-1(%rbx), %eax
	andl	$7, %eax
	btl	%eax, %edx
	jc	.Lhrdbfw_5646
	cmpl	$0, 36(%r13)
	je	.Lhrdbfw_5614
	movq	%rsi, %r9
	movl	%ebx, %r8d
	movq	%r12, %rdx
	movl	24(%r13), %r14d
	movq	%r13, %rcx
	call	hrdbfw_local_nxrecord_key
	testl	%eax, %eax
	je	.Lhrdbfw_5614
	movzbl	80(%rsp), %r10d
	xorl	%ecx, %ecx
.Lhrdbfw_5587:
	cmpl	%r14d, %ecx
	jnb	.Lhrdbfw_5654
	movzwl	28(%r13), %r11d
	movl	%r14d, %r8d
	movq	48(%rbp), %rdx
	subl	%ecx, %r8d
	shrl $1, %r8d
	movq	0(%r13), %r9
	leal	(%r8,%rcx), %eax
	testq	%r11, %r11
	movq	%rax, %r8
	movl	4(%rdx,%rax,8), %eax
	je	.Lhrdbfw_5615
	addq	%rax, %r9
	movzbl	(%r9), %eax
	cmpb	%al, %r10b
	jne	.Lhrdbfw_5616
	xorl	%edx, %edx
	jmp	.Lhrdbfw_5583
.Lhrdbfw_5584:
	movzbl	(%r9,%rdx), %eax
	movzbl	(%rsi,%rdx), %r15d
	cmpb	%r15b, %al
	jne	.Lhrdbfw_5582
.Lhrdbfw_5583:
	addq	$1, %rdx
	cmpq	%rdx, %r11
	ja	.Lhrdbfw_5584
.Lhrdbfw_5615:
	xorl	%eax, %eax
.Lhrdbfw_5581:
	cmpl	$0, 204(%r13)
	je	.Lhrdbfw_5585
	testl	%eax, %eax
	setg	%al
.Lhrdbfw_5586:
	testb	%al, %al
	jne	.Lhrdbfw_5655
	movl	%r8d, %r14d
	jmp	.Lhrdbfw_5587
.Lhrdbfw_5654:
	cmpl	24(%r13), %ecx
	je	.Lhrdbfw_5614
	movq	48(%rbp), %rdx
	movl	%ecx, %eax
	movzwl	28(%r13), %r8d
	movl	4(%rdx,%rax,8), %edx
	xorl	%eax, %eax
	addq	0(%r13), %rdx
	jmp	.Lhrdbfw_5590
.Lhrdbfw_5592:
	movzbl	(%rsi,%rax), %ecx
	cmpb	%cl, (%rdx,%rax)
	jne	.Lhrdbfw_5614
	addq	$1, %rax
.Lhrdbfw_5590:
	cmpq	%rax, %r8
	ja	.Lhrdbfw_5592
.Lhrdbfw_5646:
	addq	$1, %rbx
	jmp	.Lhrdbfw_5594
.Lhrdbfw_5616:
	movl	%r10d, %r15d
.Lhrdbfw_5582:
	cmpb	%r15b, %al
	sbbl	%eax, %eax
	orl	$1, %eax
	jmp	.Lhrdbfw_5581
.Lhrdbfw_5585:
	shrl	$31, %eax
	jmp	.Lhrdbfw_5586
.Lhrdbfw_5655:
	leal	1(%r8), %ecx
	jmp	.Lhrdbfw_5587
	.p2align 4,,15
	.globl	hrntx_seek
hrntx_seek:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	104(%rsp), %rbp
	movzwl	28(%rcx), %r10d
	movl	24(%rcx), %edi
	movl	$0, 0(%rbp)
	movl	204(%rcx), %r11d
	cmpq	%r8, %r10
	cmova	%r8, %r10
	testl	%r11d, %r11d
	jle	.Lhrdbfw_5744
	testl	%edi, %edi
	je	.Lhrdbfw_5696
	movq	(%rcx), %r14
	xorl	%eax, %eax
	movq	16(%rcx), %r13
	.p2align 4,,10
.Lhrdbfw_5666:
	movl	%edi, %r12d
	subl	%eax, %r12d
	shrl $1, %r12d
	testq	%r10, %r10
	leal	(%r12,%rax), %r8d
	movq	%r8, %r12
	movl	4(%r13,%r8,8), %esi
	je	.Lhrdbfw_5698
	addq	%r14, %rsi
	movzbl	(%rdx), %ebx
	movzbl	(%rsi), %r11d
	cmpb	%bl, %r11b
	jne	.Lhrdbfw_5662
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_5663
	.p2align 4,,10
.Lhrdbfw_5665:
	movzbl	(%rsi,%r8), %r11d
	movzbl	(%rdx,%r8), %ebx
	cmpb	%r11b, %bl
	jne	.Lhrdbfw_5662
.Lhrdbfw_5663:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.Lhrdbfw_5665
.Lhrdbfw_5698:
	movl	%r12d, %edi
.Lhrdbfw_5661:
	cmpl	%edi, %eax
	jb	.Lhrdbfw_5666
.Lhrdbfw_5660:
	movl	24(%rcx), %ebx
	cmpl	%eax, %ebx
	jbe	.Lhrdbfw_5685
	movq	16(%rcx), %rdi
	movl	%eax, %r8d
	testq	%r10, %r10
	movq	(%rcx), %rsi
	movl	4(%rdi,%r8,8), %r11d
	je	.Lhrdbfw_5668
	addq	%rsi, %r11
	movzbl	(%r11), %r14d
	cmpb	%r14b, (%rdx)
	jne	.Lhrdbfw_5685
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_5669
	.p2align 4,,10
.Lhrdbfw_5670:
	movzbl	(%rdx,%r8), %r14d
	cmpb	%r14b, (%r11,%r8)
	jne	.Lhrdbfw_5685
.Lhrdbfw_5669:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.Lhrdbfw_5670
.Lhrdbfw_5668:
	movl	96(%rsp), %r9d
	movl	$1, 0(%rbp)
	testl	%r9d, %r9d
	je	.Lhrdbfw_5656
	movl	24(%rcx), %ebp
	.p2align 4,,10
.Lhrdbfw_5739:
	cmpl	%eax, %ebp
	jbe	.Lhrdbfw_5689
	movl	%ebp, %ebx
	subl	%eax, %ebx
	shrl $1, %ebx
	testq	%r10, %r10
	leal	(%rbx,%rax), %ecx
	movq	%rcx, %rbx
	movl	4(%rdi,%rcx,8), %r11d
	je	.Lhrdbfw_5673
	addq	%rsi, %r11
	movzbl	(%rdx), %r8d
	movzbl	(%r11), %r9d
	cmpb	%r8b, %r9b
	jne	.Lhrdbfw_5674
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_5675
	.p2align 4,,10
.Lhrdbfw_5677:
	movzbl	(%r11,%rcx), %r9d
	movzbl	(%rdx,%rcx), %r8d
	cmpb	%r8b, %r9b
	jne	.Lhrdbfw_5674
.Lhrdbfw_5675:
	addq	$1, %rcx
	cmpq	%rcx, %r10
	jne	.Lhrdbfw_5677
.Lhrdbfw_5673:
	leal	1(%rbx), %eax
	jmp	.Lhrdbfw_5739
	.p2align 4,,10
.Lhrdbfw_5685:
	testl	%r9d, %r9d
	je	.Lhrdbfw_5703
	movl	96(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_5656
	leal	-1(%rax), %edx
	testl	%eax, %eax
	movl	%ebx, %eax
	cmovne	%edx, %eax
.Lhrdbfw_5656:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
.Lhrdbfw_5662:
	cmpb	%r11b, %bl
	ja	.Lhrdbfw_5698
	leal	1(%r12), %eax
	jmp	.Lhrdbfw_5661
.Lhrdbfw_5703:
	movl	%ebx, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbfw_5744:
	xorl	%eax, %eax
	testl	%edi, %edi
	je	.Lhrdbfw_5659
	movq	(%rcx), %r14
	xorl	%eax, %eax
	movq	16(%rcx), %r13
	.p2align 4,,10
.Lhrdbfw_5684:
	movl	%edi, %r12d
	subl	%eax, %r12d
	shrl $1, %r12d
	testq	%r10, %r10
	leal	(%r12,%rax), %r8d
	movq	%r8, %r12
	movl	4(%r13,%r8,8), %esi
	je	.Lhrdbfw_5702
	addq	%r14, %rsi
	movzbl	(%rdx), %r11d
	movzbl	(%rsi), %ebx
	cmpb	%bl, %r11b
	jne	.Lhrdbfw_5680
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_5681
	.p2align 4,,10
.Lhrdbfw_5683:
	movzbl	(%rsi,%r8), %ebx
	movzbl	(%rdx,%r8), %r11d
	cmpb	%r11b, %bl
	jne	.Lhrdbfw_5680
.Lhrdbfw_5681:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.Lhrdbfw_5683
.Lhrdbfw_5702:
	movl	%r12d, %edi
.Lhrdbfw_5679:
	cmpl	%edi, %eax
	jb	.Lhrdbfw_5684
.Lhrdbfw_5659:
	movl	24(%rcx), %ebx
	cmpl	%eax, %ebx
	jbe	.Lhrdbfw_5685
	movq	16(%rcx), %rdi
	movl	%eax, %r8d
	testq	%r10, %r10
	movq	(%rcx), %rsi
	movl	4(%rdi,%r8,8), %r11d
	je	.Lhrdbfw_5686
	addq	%rsi, %r11
	movzbl	(%r11), %r14d
	cmpb	%r14b, (%rdx)
	jne	.Lhrdbfw_5685
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_5687
	.p2align 4,,10
.Lhrdbfw_5688:
	movzbl	(%rdx,%r8), %r14d
	cmpb	%r14b, (%r11,%r8)
	jne	.Lhrdbfw_5685
.Lhrdbfw_5687:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.Lhrdbfw_5688
.Lhrdbfw_5686:
	movl	96(%rsp), %r8d
	movl	$1, 0(%rbp)
	testl	%r8d, %r8d
	je	.Lhrdbfw_5656
	movl	24(%rcx), %ebp
	.p2align 4,,10
.Lhrdbfw_5740:
	cmpl	%eax, %ebp
	jbe	.Lhrdbfw_5689
	movl	%ebp, %ebx
	subl	%eax, %ebx
	shrl $1, %ebx
	testq	%r10, %r10
	leal	(%rbx,%rax), %ecx
	movq	%rcx, %rbx
	movl	4(%rdi,%rcx,8), %r11d
	je	.Lhrdbfw_5690
	addq	%rsi, %r11
	movzbl	(%rdx), %r8d
	movzbl	(%r11), %r9d
	cmpb	%r9b, %r8b
	jne	.Lhrdbfw_5691
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_5692
	.p2align 4,,10
.Lhrdbfw_5694:
	movzbl	(%r11,%rcx), %r9d
	movzbl	(%rdx,%rcx), %r8d
	cmpb	%r8b, %r9b
	jne	.Lhrdbfw_5691
.Lhrdbfw_5692:
	addq	$1, %rcx
	cmpq	%rcx, %r10
	jne	.Lhrdbfw_5694
.Lhrdbfw_5690:
	leal	1(%rbx), %eax
	jmp	.Lhrdbfw_5740
	.p2align 4,,10
.Lhrdbfw_5680:
	cmpb	%r11b, %bl
	jnb	.Lhrdbfw_5702
	leal	1(%r12), %eax
	jmp	.Lhrdbfw_5679
.Lhrdbfw_5674:
	cmpb	%r8b, %r9b
	jnb	.Lhrdbfw_5673
	movl	%ebx, %ebp
	jmp	.Lhrdbfw_5739
.Lhrdbfw_5691:
	cmpb	%r8b, %r9b
	jb	.Lhrdbfw_5690
	movl	%ebx, %ebp
	jmp	.Lhrdbfw_5740
.Lhrdbfw_5689:
	popq	%rbx
	subl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbfw_5696:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5660
	.p2align 4,,15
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
	subq	$160, %rsp
	testq	%rcx, %rcx
	movzwl	28(%r8), %r12d
	movq	$1, 152(%rsp)
	movl	16(%r9), %eax
	movzwl	30(%r8), %edi
	je	.Lhrdbfw_5749
	testq	%rdx, %rdx
	je	.Lhrdbfw_5749
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_5749
	testw	%r12w, %r12w
	je	.Lhrdbfw_5749
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_5749
	movq	%rax, 136(%rsp)
	salq	$4, %rax
	cmpq	56(%rbp), %rax
	ja	.Lhrdbfw_5749
	movl	128(%r8), %eax
	cmpl	$8, %eax
	movl	%eax, 120(%rsp)
	sete	%r10b
	movzbl	%r10b, %esi
	movl	%esi, 124(%rsp)
	je	.Lhrdbfw_5777
	movzwl	%di, %eax
	addq	$4, %rax
	salq	$4, %rax
	movzbl	11(%r9,%rax), %r11d
	cmpb	$64, %r11b
	sete	%al
	cmpb	$84, %r11b
	sete	%bl
	orl	%ebx, %eax
	cmpb	$78, %r11b
	movzbl	%al, %ebx
	movl	%ebx, 124(%rsp)
	je	.Lhrdbfw_5778
	orl	%eax, %r10d
	movl	%ebx, %eax
	movl	%r10d, %esi
	andl	$1, %esi
	movl	%esi, 124(%rsp)
.Lhrdbfw_5750:
	movl	124(%rsp), %r10d
	movl	$0, 84(%rsp)
	testl	%r10d, %r10d
	jne	.Lhrdbfw_5821
.Lhrdbfw_5752:
	movzbl	19(%rdx), %eax
	movzwl	%r12w, %esi
	leal	8(%rsi), %r11d
	movl	%esi, 80(%rsp)
	movslq	%r11d, %r11
	sall	$8, %eax
	movl	%eax, %r10d
	movzbl	18(%rdx), %eax
	orl	%r10d, %eax
	movzwl	%ax, %r15d
	leal	1(%r15), %eax
	movl	%r15d, 76(%rsp)
	movslq	%eax, %r10
	addl	%eax, %eax
	imulq	%r11, %r10
	cltq
	leaq	2(%r10,%rax), %rax
	cmpq	$1024, %rax
	ja	.Lhrdbfw_5749
	movq	136(%rsp), %r14
	movq	%rcx, 64(%rsp)
	movq	%rdx, %rsi
	movl	%r15d, %edx
	movq	%r9, %rbx
	movq	%r8, 104(%rsp)
	movq	%r14, %rcx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	je	.Lhrdbfw_5749
	testq	%r14, %r14
	je	.Lhrdbfw_5780
	movzwl	%di, %eax
	addq	$4, %rdi
	xorl	%r14d, %r14d
	movq	%rsi, 48(%rsp)
	addq	$4, %rax
	salq	$4, %rdi
	movq	%r14, 112(%rsp)
	salq	$4, %rax
	addq	%rbx, %rdi
	addq	%rbx, %rax
	movq	%rdi, 96(%rsp)
	movq	%rax, 56(%rsp)
	movzwl	%r12w, %eax
	xorl	%r12d, %r12d
	movq	%rax, 88(%rsp)
	movq	64(%rbp), %rax
	movq	%rax, %r14
	jmp	.Lhrdbfw_5760
	.p2align 4,,10
.Lhrdbfw_5758:
	movl	84(%rsp), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_5822
	movq	%r15, 8(%r10)
.Lhrdbfw_5757:
	addq	$1, 112(%rsp)
.Lhrdbfw_5755:
	addq	$1, %r12
	addq	88(%rsp), %r14
	cmpq	%r12, 136(%rsp)
	je	.Lhrdbfw_5823
.Lhrdbfw_5760:
	movzwl	32(%rbx), %eax
	leal	1(%r12), %esi
	movq	%rbx, %rdx
	movq	104(%rsp), %rcx
	movl	%esi, %r8d
	movq	(%rbx), %r15
	movzwl	34(%rbx), %edi
	movw	%ax, 128(%rsp)
	movq	96(%rsp), %rax
	movzwl	14(%rax), %r13d
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.Lhrdbfw_5749
	je	.Lhrdbfw_5755
	movq	112(%rsp), %r10
	salq	$4, %r10
	addq	48(%rbp), %r10
	cmpl	$8, 120(%rsp)
	movl	%esi, (%r10)
	je	.Lhrdbfw_5824
	imulq	%r12, %rdi
	movzwl	128(%rsp), %esi
	movl	124(%rsp), %r8d
	addq	%r13, %rsi
	addq	%rsi, %rdi
	addq	%rdi, %r15
	testl	%r8d, %r8d
	je	.Lhrdbfw_5758
	movq	%r12, %rsi
	movl	4(%r15), %edx
	movq	%r10, 128(%rsp)
	salq	$4, %rsi
	movl	(%r15), %ecx
	addq	%r12, %rsi
	addq	64(%rbp), %rsi
	movq	%rsi, %r8
	call	hrntx_ts_key
	movq	128(%rsp), %r10
	movq	%rsi, 8(%r10)
	jmp	.Lhrdbfw_5757
	.p2align 4,,10
.Lhrdbfw_5821:
	movl	%eax, 124(%rsp)
.Lhrdbfw_5751:
	cmpq	$0, 136(%rsp)
	je	.Lhrdbfw_5752
	cmpq	$0, 64(%rbp)
	jne	.Lhrdbfw_5752
	.p2align 4,,10
.Lhrdbfw_5749:
	xorl	%ebx, %ebx
.Lhrdbfw_5745:
	leaq	-56(%rbp), %rsp
	movq	%rbx, %rax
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
.Lhrdbfw_5777:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5750
.Lhrdbfw_5780:
	xorl	%r14d, %r14d
	.p2align 4,,10
.Lhrdbfw_5754:
	movl	76(%rsp), %edx
	movq	%r14, %rcx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	movq	%rax, %rbx
	je	.Lhrdbfw_5749
	movq	64(%rsp), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_5771:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbfw_5771
	movq	64(%rsp), %rdi
	cmpq	$1024, %rbx
	movl	$0, 8(%rdi)
	leaq	1024(%rdi), %rax
	leaq	(%rdi,%rbx), %rdx
	jbe	.Lhrdbfw_5775
	.p2align 4,,10
.Lhrdbfw_5774:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_5774
.Lhrdbfw_5775:
	leaq	152(%rsp), %rax
	movl	76(%rsp), %r9d
	movq	%r14, %r8
	movq	%rax, 40(%rsp)
	movl	80(%rsp), %eax
	movq	48(%rbp), %rdx
	movq	64(%rsp), %rcx
	movl	%eax, 32(%rsp)
	call	hrdbfw_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbfw_5749
	movq	152(%rsp), %rdx
	salq	$10, %rdx
	cmpq	%rbx, %rdx
	jne	.Lhrdbfw_5749
	movq	64(%rsp), %rdi
	movl	%eax, 4(%rdi)
	jmp	.Lhrdbfw_5745
	.p2align 4,,10
.Lhrdbfw_5824:
	movq	104(%rsp), %rcx
	movq	%r14, %r9
	movl	%esi, %r8d
	movq	%rbx, %rdx
	movq	%r10, 128(%rsp)
	call	hrntx_key_encode
	movq	128(%rsp), %r10
	movq	%r14, 8(%r10)
	jmp	.Lhrdbfw_5757
	.p2align 4,,10
.Lhrdbfw_5822:
	movq	56(%rsp), %rcx
	movq	%r14, %r8
	movq	%r15, %rdx
	movq	%r10, 128(%rsp)
	call	hrdbfw_local_nxnum_record
	testl	%eax, %eax
	je	.Lhrdbfw_5749
	movq	128(%rsp), %r10
	movq	%r14, 8(%r10)
	jmp	.Lhrdbfw_5757
	.p2align 4,,10
.Lhrdbfw_5778:
	movl	$1, 84(%rsp)
	jmp	.Lhrdbfw_5751
	.p2align 4,,10
.Lhrdbfw_5823:
	movq	112(%rsp), %r14
	movq	48(%rsp), %rsi
	movq	%r14, %rbx
	shrq $1, %rbx
	je	.Lhrdbfw_5825
	movq	48(%rbp), %rdi
	movl	80(%rsp), %r12d
	movq	104(%rsp), %r13
	.p2align 4,,10
.Lhrdbfw_5763:
	movl	204(%r13), %eax
	movl	%r12d, %r9d
	movq	%r14, %r8
	movq	%rdi, %rcx
	subq	$1, %rbx
	movq	%rbx, %rdx
	movl	%eax, 32(%rsp)
	call	hrdbfw_local_nxsort_sift
	testq	%rbx, %rbx
	jne	.Lhrdbfw_5763
	movq	%r14, %rbx
	movq	48(%rbp), %r12
	movq	%r14, %rdi
	salq	$4, %rbx
	movl	80(%rsp), %r13d
	addq	48(%rbp), %rbx
	movq	104(%rsp), %r15
	.p2align 4,,10
.Lhrdbfw_5765:
	movq	8(%r12), %rax
	subq	$1, %rdi
	movl	%r13d, %r9d
	movq	%r12, %rcx
	movdqu	-16(%rbx), %xmm0
	movq	%rdi, %r8
	subq	$16, %rbx
	movl	(%r12), %edx
	movups	%xmm0, (%r12)
	movq	%rax, 8(%rbx)
	movl	204(%r15), %eax
	movl	%edx, (%rbx)
	xorl	%edx, %edx
	movl	%eax, 32(%rsp)
	call	hrdbfw_local_nxsort_sift
	cmpq	$1, %rdi
	jne	.Lhrdbfw_5765
	movq	104(%rsp), %rax
	movl	36(%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5754
.Lhrdbfw_5776:
	movq	48(%rbp), %rdx
	salq	$4, %r14
	movq	%r14, %r10
	movq	88(%rsp), %r11
	xorl	%r14d, %r14d
	addq	%rdx, %r10
	movq	%rdx, %rbx
	jmp	.Lhrdbfw_5770
	.p2align 4,,10
.Lhrdbfw_5767:
	leaq	(%rbx,%rcx), %rax
	movl	(%rdx), %ecx
	addq	$1, %r14
	movq	%r8, 8(%rax)
	movl	%ecx, (%rax)
.Lhrdbfw_5769:
	addq	$16, %rdx
	cmpq	%rdx, %r10
	je	.Lhrdbfw_5754
.Lhrdbfw_5770:
	movq	%r14, %rcx
	movq	8(%rdx), %r8
	salq	$4, %rcx
	testq	%r14, %r14
	je	.Lhrdbfw_5767
	movq	-8(%rbx,%rcx), %r9
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_5768:
	movzbl	(%r8,%rax), %edi
	cmpb	%dil, (%r9,%rax)
	jne	.Lhrdbfw_5767
	addq	$1, %rax
	cmpq	%r11, %rax
	jb	.Lhrdbfw_5768
	jmp	.Lhrdbfw_5769
.Lhrdbfw_5825:
	movq	104(%rsp), %rax
	movl	36(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_5754
	testq	%r14, %r14
	je	.Lhrdbfw_5754
	jmp	.Lhrdbfw_5776
	.p2align 4,,15
hrntx_file_create:
	cmpb	$0, 40(%r8)
	movl	$1, %eax
	je	.Lhrdbfw_5910
	movzwl	30(%r9), %r10d
	cmpw	36(%r8), %r10w
	jnb	.Lhrdbfw_5910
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
	subq	$912, %rsp
	movq	56(%rbp), %rax
	subq	$1, %rax
	cmpq	$254, %rax
	ja	.Lhrdbfw_5866
	cmpq	$200, 88(%rbp)
	jbe	.Lhrdbfw_5917
.Lhrdbfw_5866:
	movl	$1, %eax
.Lhrdbfw_5826:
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
.Lhrdbfw_5910:
	ret
	.p2align 4,,10
.Lhrdbfw_5917:
	movzwl	28(%r9), %r14d
	movq	%rcx, 96(%rsp)
	movq	%r9, %rbx
	movq	%r8, %r12
	movq	%rdx, 88(%rsp)
	xorl	%edx, %edx
	addq	$4, %r10
	salq	$4, %r10
	movzbl	11(%r8,%r10), %r15d
	leal	8(%r14), %eax
	movzwl	%ax, %ecx
	movw	%ax, 144(%rsp)
	movl	$1022, %eax
	addl	$2, %ecx
	divl	%ecx
	movl	16(%r8), %ecx
	leal	-1(%rax), %esi
	andl	$-2, %esi
	movzwl	%si, %eax
	movl	%eax, %edx
	movl	%eax, 108(%rsp)
	call	hrntx_tree_capacity
	movq	%rax, %rdi
	movl	$4, %eax
	testq	%rdi, %rdi
	je	.Lhrdbfw_5826
	movl	16(%r12), %r13d
	leaq	1(%r13), %rax
	salq	$4, %rax
	movq	%rax, 128(%rsp)
	movq	%rdi, %rax
	shrq	$10, %rax
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, 120(%rsp)
	leaq	7(%r13), %rax
	shrq	$3, %rax
	cmpl	$8, 128(%rbx)
	movq	%rax, 112(%rsp)
	je	.Lhrdbfw_5913
	cmpl	$64, %r15d
	je	.Lhrdbfw_5873
	cmpl	$84, %r15d
	je	.Lhrdbfw_5873
	movq	$0, 136(%rsp)
	cmpl	$78, %r15d
	je	.Lhrdbfw_5913
.Lhrdbfw_5829:
	leaq VirtualAlloc(%rip), %r10
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%rdi, %rdx
	movl	$12288, %r8d
	movq	%r10, 152(%rsp)
	call	*%r10
	testq	%rax, %rax
	movq	%rax, %r15
	je	.Lhrdbfw_5869
	movq	128(%rsp), %rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	addq	112(%rsp), %rax
	addq	120(%rsp), %rax
	movq	152(%rsp), %r10
	movq	%rax, 80(%rsp)
	addq	136(%rsp), %rax
	movq	%rax, 72(%rsp)
	movq	%rax, %rdx
	call	*%r10
	leaq	(%rdi,%r15), %r11
	movq	%rax, %rcx
	movq	%rax, 152(%rsp)
	movq	%r15, %rax
	testq	%rcx, %rcx
	je	.Lhrdbfw_5918
	.p2align 4,,10
.Lhrdbfw_5833:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%r11, %rax
	jne	.Lhrdbfw_5833
	movl	72(%rbp), %r11d
	testl	%r11d, %r11d
	setne	%r8b
	cmpq	$0, 88(%rbp)
	jne	.Lhrdbfw_5834
	movb	$6, (%r15)
	movb	$1, 2(%r15)
	movb	%r8b, 278(%r15)
	.p2align 4,,10
.Lhrdbfw_5863:
	movzwl	144(%rsp), %eax
	movb	%r14b, 14(%r15)
	movw	%ax, 12(%r15)
	xorl	%eax, %eax
	cmpl	$7, 128(%rbx)
	jne	.Lhrdbfw_5837
	movzwl	30(%rbx), %eax
	addq	$4, %rax
	salq	$4, %rax
	movzbl	13(%r12,%rax), %eax
.Lhrdbfw_5837:
	movb	%al, 16(%r15)
	movl	%esi, %eax
	movq	48(%rbp), %rcx
	shrw $1, %ax
	movw	%si, 18(%r15)
	movb	%al, 20(%r15)
	movl	%esi, %eax
	shrw	$9, %ax
	movb	%al, 21(%r15)
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_5838:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, 22(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, 56(%rbp)
	ja	.Lhrdbfw_5838
	movl	64(%rbp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_5839
	movb	$1, 280(%r15)
.Lhrdbfw_5839:
	movl	108(%rsp), %eax
	movzwl	%si, %esi
	movzwl	144(%rsp), %edi
	leaq	1026(%r15), %rdx
	leaq	1028(%r15,%rsi,2), %r9
	addl	$1, %eax
	cltq
	leaq	2(%rax,%rax), %rcx
	.p2align 4,,10
.Lhrdbfw_5840:
	movq	%rcx, %rax
	movb	%cl, (%rdx)
	addq	$2, %rdx
	addq	%rdi, %rcx
	shrq	$8, %rax
	movb	%al, -1(%rdx)
	cmpq	%r9, %rdx
	jne	.Lhrdbfw_5840
	movl	64(%rbp), %r9d
	movzbl	%r8b, %r8d
	xorl	%eax, %eax
	movq	%r12, %rdx
	movl	%r8d, 36(%rbx)
	movq	80(%rbp), %r8
	movq	%rbx, %rcx
	testl	%r9d, %r9d
	movq	88(%rbp), %r9
	setne	%al
	movl	%eax, 204(%rbx)
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbfw_5914
	movq	80(%rsp), %rax
	xorl	%r14d, %r14d
	movq	%r12, %r9
	movq	%rbx, %r8
	movq	152(%rsp), %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	addq	%rdi, %rax
	movq	%rdi, 32(%rsp)
	cmpq	$0, 136(%rsp)
	cmove	%r14, %rax
	movq	%rax, 48(%rsp)
	movq	128(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	hrntx_build
	testq	%rax, %rax
	movq	%rax, %rsi
	je	.Lhrdbfw_5914
	movq	%r14, %rax
	movl	$26, %ecx
	movq	%r12, %r9
	leaq	176(%rsp), %rdi
	movq	%rsi, %r8
	movq	%r15, %rdx
	rep stosq
	movq	120(%rsp), %rax
	leaq	176(%rsp), %rbx
	addq	112(%rsp), %rax
	movq	%rbx, %rcx
	movq	152(%rsp), %rdi
	movq	%rax, 56(%rsp)
	leaq	(%rdi,%r13,8), %rax
	movq	%rax, 48(%rsp)
	movl	16(%r12), %eax
	movq	%rdi, 32(%rsp)
	movq	%rax, 40(%rsp)
	call	hrntx_open
	testl	%eax, %eax
	jne	.Lhrdbfw_5914
	movq	88(%rsp), %rcx
	leaq	384(%rsp), %rax
	movq	%rax, %rdx
	movq	%rax, 144(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_5853
	movl	96(%rbp), %ecx
	xorl	%eax, %eax
	movq	$0, 48(%rsp)
	movl	$1073741824, %edx
	movl	$128, 40(%rsp)
	testl	%ecx, %ecx
	movq	144(%rsp), %rcx
	sete	%al
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	addl	$1, %eax
	movl	%eax, 32(%rsp)
	call CreateFileW
	cmpq	$-1, %rax
	movq	%rax, %rdi
	je	.Lhrdbfw_5853
	xorl	%r14d, %r14d
	movq	%rbx, 136(%rsp)
	leaq WriteFile(%rip), %r12
	leaq	172(%rsp), %r13
	movq	%r14, %rbx
	movq	%r13, %r14
	movl	%esi, %r13d
	jmp	.Lhrdbfw_5851
	.p2align 4,,10
.Lhrdbfw_5920:
	movl	172(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5848
	addq	%rax, %rbx
	cmpq	%rbx, %rsi
	jbe	.Lhrdbfw_5919
.Lhrdbfw_5851:
	movl	%r13d, %r8d
	movq	%r14, %r9
	movq	%rdi, %rcx
	movl	$0, 172(%rsp)
	movq	$0, 32(%rsp)
	leaq	(%r15,%rbx), %rdx
	subl	%ebx, %r8d
	call	*%r12
	testl	%eax, %eax
	jne	.Lhrdbfw_5920
.Lhrdbfw_5848:
	movq	%rdi, %rcx
	call CloseHandle
	movl	96(%rbp), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_5916
.Lhrdbfw_5853:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r15, %rcx
	leaq VirtualFree(%rip), %rbx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	152(%rsp), %rcx
	call	*%rbx
	movl	$7, %eax
	jmp	.Lhrdbfw_5826
	.p2align 4,,10
.Lhrdbfw_5873:
	movq	%r13, %rax
	salq	$4, %rax
	addq	%r13, %rax
	movq	%rax, 136(%rsp)
	jmp	.Lhrdbfw_5829
	.p2align 4,,10
.Lhrdbfw_5914:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r15, %rcx
	leaq VirtualFree(%rip), %rbx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	152(%rsp), %rcx
	call	*%rbx
	movl	$1, %eax
	jmp	.Lhrdbfw_5826
	.p2align 4,,10
.Lhrdbfw_5913:
	movzwl	%r14w, %eax
	imulq	%r13, %rax
	movq	%rax, 136(%rsp)
	jmp	.Lhrdbfw_5829
	.p2align 4,,10
.Lhrdbfw_5834:
	movq	80(%rbp), %rcx
	movb	$7, (%r15)
	xorl	%eax, %eax
	movb	$1, 2(%r15)
	movb	%r8b, 278(%r15)
	.p2align 4,,10
.Lhrdbfw_5836:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, 282(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, 88(%rbp)
	jne	.Lhrdbfw_5836
	jmp	.Lhrdbfw_5863
	.p2align 4,,10
.Lhrdbfw_5869:
	movl	$8, %eax
	jmp	.Lhrdbfw_5826
.Lhrdbfw_5919:
	movq	%rdi, %rcx
	movq	136(%rsp), %rbx
	leaq CloseHandle(%rip), %rdi
	call	*%rdi
	testl	%eax, %eax
	je	.Lhrdbfw_5921
	movq	96(%rsp), %rax
	movq	1912(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_5854
	movq	$0, 1912(%rax)
	call	*%rdi
.Lhrdbfw_5854:
	movq	96(%rsp), %rax
	movq	1880(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_5855
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_5855:
	movq	96(%rsp), %rax
	movq	1888(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_5856
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_5856:
	movq	96(%rsp), %rax
	movq	152(%rsp), %rdi
	movl	212(%rsp), %edx
	movq	%rsi, 1896(%rax)
	movq	%rax, %rsi
	movq	%rdi, 1888(%rax)
	movq	72(%rsp), %rdi
	movq	%r15, 1880(%rax)
	movq	$0, 1920(%rax)
	movq	%rdi, 1904(%rax)
	movq	176(%rsp), %rax
	movl	%edx, 36(%rsi)
	movq	216(%rsp), %rdx
	movq	%rax, (%rsi)
	movq	184(%rsp), %rax
	movq	%rdx, 40(%rsi)
	movq	224(%rsp), %rdx
	movq	%rax, 8(%rsi)
	movq	192(%rsp), %rax
	movq	%rdx, 48(%rsi)
	movq	232(%rsp), %rdx
	movq	%rax, 16(%rsi)
	movq	200(%rsp), %rax
	movq	%rdx, 56(%rsi)
	movq	%rax, 24(%rsi)
	movzwl	208(%rsp), %eax
	movw	%ax, 32(%rsi)
	movq	376(%rsp), %rax
	movq	%rax, 200(%rsi)
	movl	304(%rsp), %eax
	movl	%eax, 128(%rsi)
	movl	236(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5861
	movq	96(%rsp), %r8
	leal	-1(%rax), %ecx
	movl	$64, %eax
	addq	$65, %rcx
	.p2align 4,,10
.Lhrdbfw_5860:
	movzbl	(%rax,%rbx), %edx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_5860
.Lhrdbfw_5861:
	movq	312(%rsp), %rax
	movq	96(%rsp), %rdi
	movl	324(%rsp), %edx
	movq	%rax, 136(%rdi)
	movq	320(%rsp), %rax
	testl	%edx, %edx
	movq	%rax, 144(%rdi)
	je	.Lhrdbfw_5859
	movq	96(%rsp), %rdi
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %rdx
	leaq	152(%rdi), %rax
	leaq	158(%rdi,%rdx,2), %rcx
	.p2align 4,,10
.Lhrdbfw_5862:
	movzwl	152(%rbx), %edx
	addq	$6, %rax
	addq	$6, %rbx
	movw	%dx, -6(%rax)
	movzbl	148(%rbx), %edx
	movb	%dl, -4(%rax)
	movzbl	149(%rbx), %edx
	movb	%dl, -3(%rax)
	movzbl	150(%rbx), %edx
	movb	%dl, -2(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_5862
.Lhrdbfw_5859:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5826
.Lhrdbfw_5918:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r15, %rcx
	call VirtualFree
	movl	$8, %eax
	jmp	.Lhrdbfw_5826
.Lhrdbfw_5921:
	movl	96(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_5853
.Lhrdbfw_5916:
	movq	144(%rsp), %rcx
	call DeleteFileW
	jmp	.Lhrdbfw_5853
	.p2align 4,,15
	.globl	hrcdx_directory
hrcdx_directory:
	pushq	%rbp
	leaq	-2048(%rdx), %rax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$416, %rsp
	cmpq	$67106816, %rax
	movq	$512, 120(%rsp)
	ja	.Lhrdbfw_5926
	testq	%rcx, %rcx
	je	.Lhrdbfw_5926
	testl	$511, %edx
	jne	.Lhrdbfw_5926
	movzbl	17(%rcx), %eax
	xorl	%r9d, %r9d
	movzbl	16(%rcx), %r10d
	sall	$8, %eax
	orw	%ax, %r10w
	jne	.Lhrdbfw_5927
	movzbl	19(%rcx), %eax
	movzbl	18(%rcx), %r9d
	sall	$8, %eax
	orw	%ax, %r9w
	sete	%r9b
	movzbl	%r9b, %r9d
.Lhrdbfw_5927:
	movq	%r8, %rdi
	movq	%rdx, %rbx
	movl	$1, %r8d
	movl	$224, %edx
	movq	%rcx, %r15
	call	hrdbfw_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbfw_5926
	movzbl	13(%rcx), %eax
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	12(%rcx), %eax
	orl	%edx, %eax
	cmpw	$10, %ax
	jne	.Lhrdbfw_5926
	movzbl	511(%rcx), %eax
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	510(%rcx), %eax
	orl	%edx, %eax
	cmpw	$1, %ax
	jne	.Lhrdbfw_5926
	cmpb	$0, 512(%rcx)
	jne	.Lhrdbfw_5926
	movl	(%rcx), %r12d
	cmpl	$1023, %r12d
	jbe	.Lhrdbfw_5926
	testl	$511, %r12d
	jne	.Lhrdbfw_5926
	leaq	-512(%rbx), %r13
	movl	%r12d, %eax
	cmpq	%r13, %rax
	ja	.Lhrdbfw_5926
	leaq	(%rcx,%rax), %r14
	movzbl	1(%r14), %edx
	movl	%edx, %ecx
	movzbl	(%r14), %edx
	sall	$8, %ecx
	orl	%ecx, %edx
	cmpw	$3, %dx
	jne	.Lhrdbfw_5926
	leaq	2(%r15,%rax), %rcx
	movzbl	1(%rcx), %esi
	sall	$8, %esi
	movl	%esi, %edx
	movzbl	(%rcx), %esi
	orl	%edx, %esi
	movzwl	%si, %esi
	leal	-1(%rsi), %edx
	cmpl	$7, %edx
	ja	.Lhrdbfw_5926
	cmpl	$-1, 4(%r15,%rax)
	jne	.Lhrdbfw_5926
	cmpl	$-1, 8(%r15,%rax)
	jne	.Lhrdbfw_5926
	leaq	128(%rsp), %rax
	movl	$10, %edx
	movq	%r14, %rcx
	movq	%rax, %r8
	movq	%rax, 80(%rsp)
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_5926
	leaq	116(%rsp), %rax
	xorl	%r15d, %r15d
	movq	%rax, 96(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 88(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	-1024(%rbx), %rax
	movq	%rax, 72(%rsp)
.Lhrdbfw_5934:
	movq	96(%rsp), %rax
	movl	%r15d, %r8d
	movq	%r14, %rcx
	movl	%r15d, %ebx
	movq	80(%rsp), %rdx
	movl	$10, %r9d
	movq	%rax, 48(%rsp)
	movq	88(%rsp), %rax
	movq	%rax, 40(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_5926
	movl	116(%rsp), %eax
	cmpl	$1023, %eax
	jbe	.Lhrdbfw_5926
	testl	$511, %eax
	jne	.Lhrdbfw_5926
	movl	%eax, %edx
	cmpq	%rdx, %r13
	jb	.Lhrdbfw_5926
	cmpq	%rdx, 72(%rsp)
	jb	.Lhrdbfw_5926
	cmpl	%r12d, %eax
	je	.Lhrdbfw_5926
	leal	512(%rax), %r8d
	cmpl	%r12d, %r8d
	je	.Lhrdbfw_5926
	cmpb	$32, 160(%rsp)
	je	.Lhrdbfw_5926
	testq	%r15, %r15
	jne	.Lhrdbfw_5943
.Lhrdbfw_5928:
	movq	%r15, %rcx
	xorl	%edx, %edx
	movl	%eax, 68(%rsp)
	salq	$4, %rcx
	leaq	(%rdi,%rcx), %r11
	jmp	.Lhrdbfw_5931
.Lhrdbfw_5945:
	movabs	$-8646911293074243583, %rax
	btq	%r10, %rax
	jnc	.Lhrdbfw_5926
	movb	%r9b, (%r11,%rdx)
	addq	$1, %rdx
	cmpq	$10, %rdx
	je	.Lhrdbfw_5944
.Lhrdbfw_5931:
	movq	104(%rsp), %r10
	movzbl	(%r10,%rdx), %r9d
	leal	-32(%r9), %r10d
	cmpb	$63, %r10b
	jbe	.Lhrdbfw_5945
	.p2align 4,,10
.Lhrdbfw_5926:
	xorl	%esi, %esi
.Lhrdbfw_5922:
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
.Lhrdbfw_5943:
	leal	-1(%r15), %ecx
	xorl	%edx, %edx
	salq	$4, %rcx
	addq	%rdi, %rcx
.Lhrdbfw_5930:
	movq	104(%rsp), %r11
	movzbl	(%r11,%rdx), %r11d
	cmpb	%r11b, (%rcx,%rdx)
	jne	.Lhrdbfw_5946
	addq	$1, %rdx
	cmpq	$10, %rdx
	jne	.Lhrdbfw_5930
	jmp	.Lhrdbfw_5926
.Lhrdbfw_5944:
	movl	68(%rsp), %eax
	xorl	%edx, %edx
	jmp	.Lhrdbfw_5932
.Lhrdbfw_5933:
	movq	%rdx, %r9
	salq	$4, %r9
	movl	12(%rdi,%r9), %r9d
	cmpl	%r9d, %eax
	je	.Lhrdbfw_5926
	leal	512(%r9), %r10d
	addq	$1, %rdx
	cmpl	%eax, %r10d
	je	.Lhrdbfw_5926
	cmpl	%r9d, %r8d
	je	.Lhrdbfw_5926
.Lhrdbfw_5932:
	cmpl	%edx, %ebx
	ja	.Lhrdbfw_5933
	addq	$1, %r15
	movl	%eax, 12(%rdi,%rcx)
	cmpl	%r15d, %esi
	ja	.Lhrdbfw_5934
	movl	144(%rsp), %eax
	movq	120(%rsp), %rdi
	movzwl	130(%rsp), %edx
	imull	%esi, %eax
	addl	$24, %eax
	subq	%rax, %rdi
	cmpq	%rdx, %rdi
	jne	.Lhrdbfw_5926
	jmp	.Lhrdbfw_5922
.Lhrdbfw_5946:
	jb	.Lhrdbfw_5928
	jmp	.Lhrdbfw_5926
	.p2align 4,,15
hrcdx_key_space:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r12
	movl	%r9d, %r12d
	pushq	%rdi
	movl	%r8d, %edi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$160, %rsp
	leaq	32(%rsp), %rsi
	movq	%rsi, %r8
	call	hrcdx_directory
	xorl	%r11d, %r11d
	cmpl	%edi, %eax
	jne	.Lhrdbfw_5947
	testl	%eax, %eax
	je	.Lhrdbfw_5947
	subl	$1, %eax
	movq	%rsi, %r8
	movl	%r12d, %r9d
	salq	$4, %rax
	leaq	16(%rsi,%rax), %rsi
	.p2align 4,,10
.Lhrdbfw_5949:
	movl	12(%r8), %eax
	addq	$16, %r8
	leaq	12(%rbx,%rax), %r10
	movzbl	1(%r10), %edx
	movl	%edx, %ecx
	movzbl	(%r10), %edx
	sall	$8, %ecx
	orl	%ecx, %edx
	movzwl	%dx, %edx
	imulq	%r9, %rdx
	addq	%rdx, %r11
	cmpq	%r8, %rsi
	jne	.Lhrdbfw_5949
.Lhrdbfw_5947:
	leaq	-32(%rbp), %rsp
	movq	%r11, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,15
hrdbf_app_order_name:
	pushq	%rbp
	leaq	hrdbf_wa_tab(%rip), %r11
	movl	%ecx, %ecx
	imulq	$1928, %rcx, %rax
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$160, %rsp
	movl	hrdbf_wa_cur(%rip), %r9d
	imulq	$126432, %r9, %r9
	addq	%r9, %rax
	addq	%r11, %rax
	movl	36132(%rax), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_5955
	imulq	$260, %rcx, %rcx
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	leaq	119784(%r9,%rcx), %r10
	xorl	%r9d, %r9d
	addq	%r11, %r10
	movzbl	(%r10), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_5956
	jmp	.Lhrdbfw_5954
	.p2align 4,,10
.Lhrdbfw_5978:
	cmpb	$46, %dl
	movzbl	(%r10,%rcx), %edx
	cmove	%r9, %rax
	movq	%rcx, %r9
	testb	%dl, %dl
	je	.Lhrdbfw_5977
.Lhrdbfw_5956:
	leaq	1(%r9), %rcx
	cmpb	$47, %dl
	je	.Lhrdbfw_5967
	cmpb	$92, %dl
	jne	.Lhrdbfw_5978
.Lhrdbfw_5967:
	movzbl	(%r10,%rcx), %edx
	xorl	%eax, %eax
	movq	%rcx, %rbx
	movq	%rcx, %r9
	testb	%dl, %dl
	jne	.Lhrdbfw_5956
.Lhrdbfw_5977:
	testq	%rax, %rax
	cmove	%rcx, %rax
	cmpq	%rax, %rbx
	jnb	.Lhrdbfw_5968
	movq	%rbx, %rcx
	subq	%rbx, %r8
	.p2align 4,,10
.Lhrdbfw_5964:
	movzbl	(%r10,%rcx), %edx
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r11b
	cmovb	%r9d, %edx
	movb	%dl, (%r8,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_5964
	subq	%rbx, %rax
.Lhrdbfw_5954:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_5955:
	movl	%edx, %ebx
	movq	36088(%rax), %rcx
	movq	%r8, %rdi
	movq	36104(%rax), %rdx
	leaq	32(%rsp), %rsi
	movq	%rsi, %r8
	call	hrcdx_directory
	movl	%eax, %edx
	xorl	%eax, %eax
	cmpl	%ebx, %edx
	jbe	.Lhrdbfw_5954
	movl	%ebx, %edx
	salq	$4, %rdx
	leaq	(%rsi,%rdx), %rbx
	.p2align 4,,10
.Lhrdbfw_5959:
	movzbl	(%rbx,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbfw_5954
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.Lhrdbfw_5959
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
.Lhrdbfw_5968:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_5954
	.p2align 4,,15
hrdbfw_app_ordnumber.part.69:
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
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	(%rdi,%rax), %r10
	movl	119268(%r10), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_5980
	movq	%rdx, %r15
	xorl	%esi, %esi
	movl	$0, 60(%rsp)
	movq	%rcx, %r13
	leaq	34208(%rax), %rdi
	movq	%rax, 48(%rsp)
	movq	%r10, %r12
	movq	%rdi, 40(%rsp)
	.p2align 4,,10
.Lhrdbfw_5981:
	movl	60(%rsp), %edi
	leaq	hrdbf_wa_tab(%rip), %rax
	xorl	%ebx, %ebx
	leaq	64(%rsp), %r14
	imulq	$1928, %rdi, %rdi
	addq	40(%rsp), %rdi
	addq	%rax, %rdi
	movq	%r13, %rax
	movq	%r14, %r13
	movl	1872(%rdi), %ecx
	movq	%rax, %r14
	movl	1924(%rdi), %edx
	jmp	.Lhrdbfw_5993
	.p2align 4,,10
.Lhrdbfw_6008:
	movl	119284(%r12), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_5983
	movl	119264(%r12), %eax
	leaq	hrdbf_wa_tab(%rip), %r10
	movq	%rax, %r8
	imulq	$1928, %rax, %rax
	addq	48(%rsp), %rax
	addq	%r10, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_5983
	cmpl	60(%rsp), %r8d
	je	.Lhrdbfw_6006
	.p2align 4,,10
.Lhrdbfw_5983:
	addl	$1, %ebx
.Lhrdbfw_5993:
	testl	%edx, %edx
	movl	$1, %eax
	cmovne	%ecx, %eax
	cmpl	%eax, %ebx
	jnb	.Lhrdbfw_6007
	addq	$1, %rsi
	testq	%r15, %r15
	je	.Lhrdbfw_6008
	movl	60(%rsp), %ecx
	movq	%r13, %r8
	movl	%ebx, %edx
	call	hrdbf_app_order_name
	cmpq	%rax, %r15
	je	.Lhrdbfw_5995
.Lhrdbfw_6005:
	movl	1872(%rdi), %ecx
	movl	1924(%rdi), %edx
	jmp	.Lhrdbfw_5983
	.p2align 4,,10
.Lhrdbfw_5995:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_5986
	.p2align 4,,10
.Lhrdbfw_5989:
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jbe	.Lhrdbfw_5987
.Lhrdbfw_5986:
	movzbl	(%r14,%rcx), %edx
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %edx
	cmpb	%dl, 0(%r13,%rcx)
	je	.Lhrdbfw_5989
.Lhrdbfw_5987:
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_6005
.Lhrdbfw_5979:
	leaq	-56(%rbp), %rsp
	movq	%rsi, %rax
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
.Lhrdbfw_6006:
	movl	36132(%rax), %r9d
	xorl	%r8d, %r8d
	testl	%r9d, %r9d
	je	.Lhrdbfw_5984
	movl	36084(%rax), %r8d
.Lhrdbfw_5984:
	cmpl	%r8d, %ebx
	jne	.Lhrdbfw_5983
	jmp	.Lhrdbfw_5979
	.p2align 4,,10
.Lhrdbfw_6007:
	addl	$1, 60(%rsp)
	movq	%r14, %r13
	movl	60(%rsp), %eax
	cmpl	119268(%r12), %eax
	jb	.Lhrdbfw_5981
.Lhrdbfw_5980:
	xorl	%esi, %esi
	jmp	.Lhrdbfw_5979
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C189:

.byte 104,98,99,58,32,111,114,100,101,114,32,115,101,108,101,99,116,111,114,32,109,117,115,116,32,98,101,32,105,110,116,101,103,101,114,32,111,114,32,115,116,114,105,110,103,10,0
	.text
	.p2align 4,,15
hrdbf_app_meta_order:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	subq	$32, %rsp
	movzbl	(%rcx), %edx
	movq	8(%rcx), %rax
	cmpl	$2, %edx
	je	.Lhrdbfw_6010
	ja	.Lhrdbfw_6011
	testl	%edx, %edx
	je	.Lhrdbfw_6012
	cmpl	$1, %edx
	jne	.Lhrdbfw_6014
.Lhrdbfw_6013:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %rax, %rax
	leaq	(%rdx,%rax), %rcx
	movl	119284(%rcx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_6018
	movl	119264(%rcx), %ecx
	movq	%rcx, %r9
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rax
	addq	%rax, %rdx
	cmpq	$0, 34208(%rdx)
	je	.Lhrdbfw_6018
	movl	%r9d, (%rbx)
	movl	36132(%rdx), %r11d
	xorl	%eax, %eax
	testl	%r11d, %r11d
	je	.Lhrdbfw_6048
	movl	36084(%rdx), %eax
.Lhrdbfw_6048:
	movl	%eax, (%r8)
	movq	-8(%rbp), %rbx
	movl	$1, %eax
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_6010:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %rdx, %rdx
	cmpb	$0, 40(%rcx,%rdx)
	je	.Lhrdbfw_6018
	movq	-8(%rax), %rdx
	movq	%rax, %rcx
	movq	%r8, 32(%rbp)
	call	hrdbfw_app_ordnumber.part.69
	movq	32(%rbp), %r8
	testq	%rax, %rax
	je	.Lhrdbfw_6018
.Lhrdbfw_6015:
	testq	%rax, %rax
	js	.Lhrdbfw_6018
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rdx
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rdx, %rcx
	movl	119268(%rcx), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_6049
.Lhrdbfw_6018:
	xorl	%eax, %eax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_6011:
	cmpl	$4, %edx
	je	.Lhrdbfw_6010
	cmpl	$9, %edx
	jne	.Lhrdbfw_6014
.Lhrdbfw_6012:
	testq	%rax, %rax
	je	.Lhrdbfw_6013
	jmp	.Lhrdbfw_6015
	.p2align 4,,10
.Lhrdbfw_6049:
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_6022
	.p2align 4,,10
.Lhrdbfw_6051:
	movl	%edx, %r10d
.Lhrdbfw_6020:
	cmpq	%r10, %rax
	jbe	.Lhrdbfw_6050
	addl	$1, %r9d
	subq	%rdx, %rax
	addq	$1928, %rcx
	cmpl	%r9d, %r11d
	je	.Lhrdbfw_6018
.Lhrdbfw_6022:
	movl	36132(%rcx), %r10d
	movl	36080(%rcx), %edx
	testl	%r10d, %r10d
	jne	.Lhrdbfw_6051
	movl	$1, %r10d
	movl	$1, %edx
	jmp	.Lhrdbfw_6020
	.p2align 4,,10
.Lhrdbfw_6050:
	movl	%r9d, (%rbx)
	subl	$1, %eax
	jmp	.Lhrdbfw_6048
.Lhrdbfw_6014:
	leaq	.Lhrdbfw_C189(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
hrcdx_open_tag.part.65:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	movq	%rcx, %r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	movq	%rbx, %rcx
	subq	$1024, %rsp
	movq	%r8, 32(%rbp)
	movq	32(%rbp), %rdx
	leaq	64(%rsp), %r12
	movq	%r9, 40(%rbp)
	movq	%r12, %r8
	call	hrcdx_directory
	movl	%eax, %edi
	testl	%edi, %edi
	je	.Lhrdbfw_6057
	cmpl	80(%rbp), %edi
	jbe	.Lhrdbfw_6057
	movzbl	17(%rbx), %eax
	xorl	%r9d, %r9d
	movzbl	16(%rbx), %edx
	sall	$8, %eax
	orw	%ax, %dx
	je	.Lhrdbfw_6182
.Lhrdbfw_6056:
	movl	80(%rbp), %eax
	xorl	%r8d, %r8d
	movl	$96, %edx
	salq	$4, %rax
	movl	76(%rsp,%rax), %r15d
	leaq	(%rbx,%r15), %rax
	movq	%rax, %rcx
	movq	%rax, 56(%rsp)
	call	hrdbfw_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbfw_6052
	leaq	510(%rbx,%r15), %rdx
	movzbl	1(%rdx), %esi
	movl	%esi, %eax
	movzbl	(%rdx), %esi
	sall	$8, %eax
	orl	%eax, %esi
	movzwl	%si, %esi
	leaq	-2(%rsi), %rax
	cmpq	$254, %rax
	ja	.Lhrdbfw_6057
	leal	512(%r15), %r11d
	leaq	(%rsi,%r11), %r8
	cmpb	$0, -1(%rbx,%r8)
	jne	.Lhrdbfw_6057
	movl	(%rbx), %eax
	leaq	506(%rbx,%r15), %rdx
	xorl	%r9d, %r9d
	movl	%eax, 52(%rsp)
	movzbl	1(%rdx), %eax
	movzbl	(%rdx), %edx
	sall	$8, %eax
	orl	%eax, %edx
	leal	14(%r15), %eax
	movl	%edx, %r10d
	addq	%rbx, %rax
	movzbl	(%rax), %ecx
	andl	$1, %ecx
	movzbl	%cl, %edx
	movl	%edx, 36(%r14)
	movzbl	(%rax), %edx
	andl	$4, %edx
	setne	%r9b
	movl	%r9d, 40(%r14)
	je	.Lhrdbfw_6058
	testb	%cl, %cl
	jne	.Lhrdbfw_6057
	testb	$8, (%rax)
	jne	.Lhrdbfw_6057
.Lhrdbfw_6058:
	testw	%r10w, %r10w
	je	.Lhrdbfw_6057
	movzwl	%r10w, %r9d
	leaq	(%rsi,%r9), %rdx
	cmpq	$512, %rdx
	ja	.Lhrdbfw_6057
	subq	$1, %r9
	addq	%rbx, %r8
	cmpb	$0, (%r8,%r9)
	jne	.Lhrdbfw_6057
	testb	$8, (%rax)
	je	.Lhrdbfw_6059
	cmpw	$1, %r10w
	movq	%r11, 40(%rsp)
	je	.Lhrdbfw_6057
	movq	40(%rbp), %rdx
	leaq	512(%r15,%rsi), %rax
	movq	%r14, %rcx
	leaq	(%rbx,%rax), %r8
	call	hrntx_filter_compile
	movq	40(%rsp), %r11
	testl	%eax, %eax
	je	.Lhrdbfw_6057
.Lhrdbfw_6061:
	leaq	(%rbx,%r11), %rax
	subq	$1, %rsi
	cmpb	$0, (%rax)
	je	.Lhrdbfw_6057
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_6060
	.p2align 4,,10
.Lhrdbfw_6062:
	cmpb	$0, (%rax,%r9)
	je	.Lhrdbfw_6057
.Lhrdbfw_6060:
	addq	$1, %r9
	cmpq	%rsi, %r9
	jne	.Lhrdbfw_6062
	movq	40(%rbp), %rdx
	leaq	512(%rbx,%r15), %r8
	movq	%r14, %rcx
	call	hrdbfw_local_cxshape
	testl	%eax, %eax
	je	.Lhrdbfw_6057
	leaq	12(%rbx,%r15), %r8
	movzwl	28(%r14), %ecx
	movzbl	1(%r8), %eax
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	(%r8), %eax
	orl	%edx, %eax
	cmpw	%ax, %cx
	jne	.Lhrdbfw_6057
	movq	40(%rbp), %rax
	movl	16(%rax), %r8d
	movl	$3, %eax
	cmpq	56(%rbp), %r8
	ja	.Lhrdbfw_6052
	testl	%r8d, %r8d
	je	.Lhrdbfw_6125
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_6052
.Lhrdbfw_6125:
	movq	32(%rbp), %rax
	leaq	7(%r8), %rdx
	shrq	$3, %rdx
	shrq	$9, %rax
	addq	$7, %rax
	shrq	$3, %rax
	cmpq	$0, 64(%rbp)
	movq	%rax, %r10
	je	.Lhrdbfw_6116
	leaq	(%rax,%rdx), %rsi
	cmpq	72(%rbp), %rsi
	movl	$3, %eax
	ja	.Lhrdbfw_6052
	movl	128(%r14), %r13d
	testl	%r13d, %r13d
	je	.Lhrdbfw_6064
	movq	72(%rbp), %r11
	imulq	%r8, %rcx
	subq	%rdx, %r11
	movq	%r11, %rdx
	subq	%r10, %rdx
	cmpq	%rcx, %rdx
	jb	.Lhrdbfw_6052
.Lhrdbfw_6064:
	movq	64(%rbp), %rax
	movq	%rsi, %rdx
	addq	%rax, %rdx
	testq	%rsi, %rsi
	je	.Lhrdbfw_6069
	.p2align 4,,10
.Lhrdbfw_6065:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_6065
.Lhrdbfw_6069:
	movq	64(%rbp), %rax
	movzbl	(%rax), %eax
	testb	$1, %al
	jne	.Lhrdbfw_6066
	movq	64(%rbp), %rcx
	orl	$1, %eax
	movb	%al, (%rcx)
.Lhrdbfw_6066:
	testb	$2, %al
	jne	.Lhrdbfw_6070
	movq	64(%rbp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.Lhrdbfw_6070:
	movl	52(%rsp), %eax
	movl	$1, %edx
	movl	%eax, %ecx
	shrl	$12, %eax
	addq	64(%rbp), %rax
	shrl	$9, %ecx
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.Lhrdbfw_6071
	orl	%ecx, %edx
	movb	%dl, (%rax)
.Lhrdbfw_6071:
	xorl	%r8d, %r8d
	movl	$1, %r9d
	.p2align 4,,10
.Lhrdbfw_6074:
	movl	12(%r12), %edx
	movl	%r9d, %r11d
	movl	%edx, %eax
	shrl	$12, %edx
	addq	64(%rbp), %rdx
	shrl	$9, %eax
	movl	%eax, %ecx
	andl	$7, %ecx
	sall	%cl, %r11d
	movl	%r11d, %ecx
	movzbl	(%rdx), %r11d
	testb	%cl, %r11b
	jne	.Lhrdbfw_6072
	orl	%r11d, %ecx
	movb	%cl, (%rdx)
.Lhrdbfw_6072:
	addl	$1, %eax
	movl	%r9d, %edx
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	64(%rbp), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.Lhrdbfw_6073
	orl	%ecx, %edx
	movb	%dl, (%rax)
.Lhrdbfw_6073:
	addq	$1, %r8
	addq	$16, %r12
	cmpq	%rdi, %r8
	jb	.Lhrdbfw_6074
	movq	64(%rbp), %rax
	movl	128(%r14), %r11d
	addq	%r10, %rax
	testl	%r11d, %r11d
	je	.Lhrdbfw_6076
	movq	40(%rbp), %rdi
	movq	%rbx, 448(%rsp)
	movzwl	28(%r14), %ecx
	movq	%r14, 472(%rsp)
	addq	64(%rbp), %rsi
	movq	%rax, 488(%rsp)
	movl	16(%rdi), %edx
	movl	$0, 24(%r14)
	movq	48(%rbp), %rdi
	movq	%rsi, (%r14)
	imulq	%rcx, %rdx
	movq	%rdi, 16(%r14)
	movq	32(%rbp), %rdi
	movq	%rdi, 456(%rsp)
	movq	40(%rbp), %rdi
	movq	%rdx, 8(%r14)
	movq	%rdi, 464(%rsp)
	movq	64(%rbp), %rdi
	movq	%rdi, 480(%rsp)
.Lhrdbfw_6077:
	leaq	448(%rsp), %rcx
	movq	%rsi, 496(%rsp)
	movabs	$-4294967296, %rax
	leaq	64(%rcx), %rdi
	movq	%rax, 504(%rsp)
	leaq	320(%rcx), %rdx
	movq	%rdi, %rax
	.p2align 4,,10
.Lhrdbfw_6078:
	movl	$0, 256(%rax)
	addq	$4, %rax
	movl	$0, -4(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_6078
	movq	56(%rsp), %rax
	xorl	%r8d, %r8d
	movl	(%rax), %edx
	call	hrdbfw_local_cxvisit
	movl	40(%r14), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_6079
	leaq	192(%rsp), %r13
	testl	%eax, %eax
	movl	$1, %esi
	jne	.Lhrdbfw_6096
	.p2align 4,,10
.Lhrdbfw_6103:
	movq	40(%rbp), %rax
	movl	16(%rax), %eax
	cmpq	%rsi, %rax
	jb	.Lhrdbfw_6105
	movq	40(%rbp), %rdx
	movl	%esi, %r8d
	movq	%r14, %rcx
	movl	%esi, %r12d
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.Lhrdbfw_6181
	je	.Lhrdbfw_6179
	movq	488(%rsp), %rdx
	leaq	-1(%rsi), %rax
	subl	$1, %r12d
	shrq	$3, %rax
	andl	$7, %r12d
	movzbl	(%rdx,%rax), %eax
	btl	%r12d, %eax
	jc	.Lhrdbfw_6179
	movl	36(%r14), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_6183
.Lhrdbfw_6181:
	movl	$4, %eax
.Lhrdbfw_6096:
	xorl	%edx, %edx
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	movq	$0, 16(%r14)
	movq	$0, 24(%r14)
	movw	%dx, 32(%r14)
	movq	$0, 200(%r14)
	movl	$0, 128(%r14)
	movl	$0, 36(%r14)
	movq	$0, 40(%r14)
	movq	$0, 48(%r14)
	movq	$0, 56(%r14)
	movq	$0, 136(%r14)
	movq	$0, 144(%r14)
	jmp	.Lhrdbfw_6052
	.p2align 4,,10
.Lhrdbfw_6059:
	cmpw	$1, %r10w
	je	.Lhrdbfw_6061
	.p2align 4,,10
.Lhrdbfw_6057:
	movl	$2, %eax
.Lhrdbfw_6052:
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
.Lhrdbfw_6182:
	movzbl	19(%rbx), %eax
	xorl	%r9d, %r9d
	movzbl	18(%rbx), %edx
	sall	$8, %eax
	orw	%ax, %dx
	sete	%r9b
	jmp	.Lhrdbfw_6056
	.p2align 4,,10
.Lhrdbfw_6179:
	movl	40(%r14), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_6105
	addq	$1, %rsi
	jmp	.Lhrdbfw_6103
.Lhrdbfw_6076:
	movq	40(%rbp), %rdi
	movq	%rbx, 448(%rsp)
	xorl	%esi, %esi
	movq	%r14, 472(%rsp)
	movq	%rax, 488(%rsp)
	movq	(%rdi), %rdx
	movq	%rdx, (%r14)
	movq	8(%rdi), %rdx
	movq	48(%rbp), %rdi
	movl	$0, 24(%r14)
	movq	%rdx, 8(%r14)
	movq	%rdi, 16(%r14)
	movq	32(%rbp), %rdi
	movq	%rdi, 456(%rsp)
	movq	40(%rbp), %rdi
	movq	%rdi, 464(%rsp)
	movq	64(%rbp), %rdi
	movq	%rdi, 480(%rsp)
	jmp	.Lhrdbfw_6077
.Lhrdbfw_6183:
	movq	40(%rbp), %rdx
	movq	%r13, %r9
	movl	%esi, %r8d
	movq	%r14, %rcx
	movl	504(%rsp), %r12d
	call	hrdbfw_local_cxencode
	testl	%r12d, %r12d
	je	.Lhrdbfw_6120
	movq	(%r14), %rax
	movq	%r15, 56(%rsp)
	xorl	%r11d, %r11d
	movzbl	192(%rsp), %ecx
	movq	%rbx, 24(%rbp)
	movzwl	28(%r14), %r9d
	movq	%rax, %rbx
	movl	%ecx, %r15d
	.p2align 4,,10
.Lhrdbfw_6094:
	movl	%r12d, %r10d
	movq	48(%rbp), %rcx
	subl	%r11d, %r10d
	shrl $1, %r10d
	testq	%r9, %r9
	leal	(%r10,%r11), %eax
	movq	%rax, %r10
	movl	4(%rcx,%rax,8), %r8d
	je	.Lhrdbfw_6121
	addq	%rbx, %r8
	movzbl	(%r8), %edx
	cmpb	%dl, %r15b
	jne	.Lhrdbfw_6122
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6091
	.p2align 4,,10
.Lhrdbfw_6093:
	movzbl	(%r8,%rax), %edx
	movzbl	0(%r13,%rax), %ecx
	cmpb	%cl, %dl
	jne	.Lhrdbfw_6090
.Lhrdbfw_6091:
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.Lhrdbfw_6093
.Lhrdbfw_6121:
	movl	%r10d, %r12d
.Lhrdbfw_6089:
	cmpl	%r12d, %r11d
	jb	.Lhrdbfw_6094
	movq	56(%rsp), %r15
	movq	24(%rbp), %rbx
.Lhrdbfw_6088:
	cmpl	%r11d, 504(%rsp)
	je	.Lhrdbfw_6181
	movzwl	28(%r14), %ecx
	movq	48(%rbp), %rax
	movq	(%r14), %rdx
	movl	40(%r14), %r8d
	testq	%rcx, %rcx
	movl	4(%rax,%r11,8), %eax
	je	.Lhrdbfw_6174
	addq	%rax, %rdx
	movzbl	(%rdx), %eax
	cmpb	%al, 192(%rsp)
	jne	.Lhrdbfw_6181
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6099
.Lhrdbfw_6101:
	movzbl	0(%r13,%rax), %r10d
	cmpb	%r10b, (%rdx,%rax)
	jne	.Lhrdbfw_6181
.Lhrdbfw_6099:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_6101
.Lhrdbfw_6174:
	addq	$1, %rsi
	testl	%r8d, %r8d
	je	.Lhrdbfw_6103
.Lhrdbfw_6105:
	xorl	%edx, %edx
	jmp	.Lhrdbfw_6107
	.p2align 4,,10
.Lhrdbfw_6184:
	movl	256(%rdi), %ecx
	xorl	%eax, %eax
	cmpl	$-1, %ecx
	setne	%al
	sete	%cl
.Lhrdbfw_6106:
	addq	$1, %rdx
	addq	$4, %rdi
	cmpq	$63, %rdx
	ja	.Lhrdbfw_6126
	testb	%cl, %cl
	je	.Lhrdbfw_6126
.Lhrdbfw_6107:
	movl	(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_6184
	xorl	%eax, %eax
	movl	$1, %ecx
	jmp	.Lhrdbfw_6106
.Lhrdbfw_6122:
	movl	%r15d, %ecx
	.p2align 4,,10
.Lhrdbfw_6090:
	cmpb	%dl, %cl
	jbe	.Lhrdbfw_6121
	leal	1(%r10), %r11d
	jmp	.Lhrdbfw_6089
.Lhrdbfw_6116:
	movl	$3, %eax
	jmp	.Lhrdbfw_6052
.Lhrdbfw_6120:
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_6088
	.p2align 4,,10
.Lhrdbfw_6126:
	testl	%eax, %eax
	jne	.Lhrdbfw_6096
	movl	504(%rsp), %r8d
	leaq	502(%rbx,%r15), %rcx
	movl	%r8d, 24(%r14)
	movzbl	1(%rcx), %eax
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	(%rcx), %eax
	orw	%dx, %ax
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, 204(%r14)
	je	.Lhrdbfw_6111
	movl	%r8d, %eax
	shrl $1, %eax
	movl	%eax, %ecx
	je	.Lhrdbfw_6111
	movq	16(%r14), %rax
	leal	-1(%r8), %edx
	leaq	(%rax,%rdx,8), %rdx
	leaq	(%rax,%rcx,8), %r10
	.p2align 4,,10
.Lhrdbfw_6112:
	movq	(%rdx), %r9
	addq	$8, %rax
	subq	$8, %rdx
	movl	-8(%rax), %r8d
	movl	-4(%rax), %ecx
	movq	%r9, -8(%rax)
	movl	%r8d, 8(%rdx)
	movl	%ecx, 12(%rdx)
	cmpq	%r10, %rax
	jne	.Lhrdbfw_6112
.Lhrdbfw_6111:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6052
.Lhrdbfw_6079:
	testl	%eax, %eax
	je	.Lhrdbfw_6105
	jmp	.Lhrdbfw_6096
	.p2align 4,,15
	.globl	hrcdx_open_tag
hrcdx_open_tag:
	xorl	%eax, %eax
	testq	%r9, %r9
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movw	%ax, 32(%rcx)
	movq	$0, 200(%rcx)
	movl	$0, 128(%rcx)
	movl	$0, 36(%rcx)
	movq	$0, 40(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	je	.Lhrdbfw_6185
	cmpb	$0, 40(%r9)
	jne	.Lhrdbfw_6190
.Lhrdbfw_6185:
	movl	$1, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_6190:
	jmp	hrcdx_open_tag.part.65
	.p2align 4,,15
hrntx_file_read_cdx:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$240, %rsp
	movq	1896(%rcx), %rbx
	movl	1872(%rcx), %r12d
	leaq	112(%rsp), %r9
	movq	1880(%rcx), %rcx
	movq	%r9, %r8
	movq	%r9, 104(%rsp)
	movl	16(%rdx), %edi
	movq	%rbx, %rdx
	call	hrcdx_directory
	movl	%eax, %edx
	cmpl	1872(%rsi), %edx
	movl	$1, %eax
	jne	.Lhrdbfw_6191
	testl	%edx, %edx
	movq	104(%rsp), %r9
	je	.Lhrdbfw_6197
	leaq	0(,%rdi,8), %rax
	shrq	$9, %rbx
	addq	$7, %rdi
	addq	$7, %rbx
	shrq	$3, %rdi
	movq	%rax, 88(%rsp)
	xorl	%r15d, %r15d
	imulq	%rax, %r12
	shrq	$3, %rbx
	leaq	(%rbx,%rdi), %rax
	xorl	%edi, %edi
	movq	%rax, 104(%rsp)
	leaq	12(%r9), %rax
	leaq	208(%rsi), %r14
	movq	%rax, 96(%rsp)
	jmp	.Lhrdbfw_6196
	.p2align 4,,10
.Lhrdbfw_6207:
	addq	$1, %rdi
	addq	88(%rsp), %r15
	addq	$208, %r14
	cmpl	%edi, 1872(%rsi)
	jbe	.Lhrdbfw_6197
.Lhrdbfw_6196:
	movq	96(%rsp), %rbx
	movq	%rdi, %rcx
	movq	%r13, %r9
	salq	$4, %rcx
	movq	1880(%rsi), %rdx
	movl	16(%r13), %eax
	movl	(%rbx,%rcx), %ecx
	leaq	12(%rdx,%rcx), %r8
	movzbl	1(%r8), %ebx
	sall	$8, %ebx
	movl	%ebx, %ecx
	movzbl	(%r8), %ebx
	movl	%edi, 64(%rsp)
	movq	%rax, 40(%rsp)
	orl	%ecx, %ebx
	movq	1888(%rsi), %rcx
	movzwl	%bx, %ebx
	imulq	%rax, %rbx
	addq	104(%rsp), %rbx
	leaq	(%rcx,%r12), %r8
	addq	%r15, %rcx
	movq	%r8, 48(%rsp)
	movq	1896(%rsi), %r8
	movq	%rcx, 32(%rsp)
	movq	%r14, %rcx
	addq	%rbx, %r12
	movq	%rbx, 56(%rsp)
	call	hrcdx_open_tag
	testl	%eax, %eax
	je	.Lhrdbfw_6207
.Lhrdbfw_6191:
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
.Lhrdbfw_6197:
	movl	1876(%rsi), %r9d
	imulq	$208, %r9, %rcx
	leaq	(%rsi,%rcx), %rax
	movq	208(%rax), %rdx
	movq	%rdx, (%rsi)
	movq	216(%rax), %rdx
	movq	%rdx, 8(%rsi)
	movq	224(%rax), %rdx
	movq	%rdx, 16(%rsi)
	movq	232(%rax), %rdx
	movq	%rdx, 24(%rsi)
	movzwl	240(%rax), %edx
	movw	%dx, 32(%rsi)
	movq	408(%rax), %rdx
	movq	%rdx, 200(%rsi)
	movl	336(%rax), %edx
	movl	%edx, 128(%rsi)
	movl	244(%rax), %edx
	movl	%edx, 36(%rsi)
	movq	248(%rax), %rdx
	movq	%rdx, 40(%rsi)
	movq	256(%rax), %r8
	movl	268(%rax), %edx
	movq	%r8, 48(%rsi)
	movq	264(%rax), %rax
	testl	%edx, %edx
	movq	%rax, 56(%rsi)
	je	.Lhrdbfw_6195
	leaq	64(%rsi), %rax
	subl	$1, %edx
	leaq	65(%rsi,%rdx), %r8
	.p2align 4,,10
.Lhrdbfw_6200:
	movzbl	208(%rax,%rcx), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rax, %r8
	jne	.Lhrdbfw_6200
.Lhrdbfw_6195:
	imulq	$208, %r9, %rax
	addq	%rsi, %rax
	movq	344(%rax), %rdx
	movq	%rdx, 136(%rsi)
	movl	356(%rax), %r8d
	movq	352(%rax), %rax
	testl	%r8d, %r8d
	movq	%rax, 144(%rsi)
	je	.Lhrdbfw_6199
	leaq	360(%rsi,%rcx), %rdx
	leal	-1(%r8), %ecx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	152(%rsi), %rax
	leaq	158(%rsi,%rcx,2), %r8
	.p2align 4,,10
.Lhrdbfw_6201:
	movzwl	(%rdx), %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%cx, -6(%rax)
	movzbl	-4(%rdx), %ecx
	movb	%cl, -4(%rax)
	movzbl	-3(%rdx), %ecx
	movb	%cl, -3(%rax)
	movzbl	-2(%rdx), %ecx
	movb	%cl, -2(%rax)
	cmpq	%rax, %r8
	jne	.Lhrdbfw_6201
.Lhrdbfw_6199:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6191
	.p2align 4,,15
hrntx_file_open:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%r8, %r13
	pushq	%r12
	movl	%r9d, %r12d
	pushq	%rdi
	movq	%rdx, %rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$192, %rsp
	call	hrntx_file_close
	testl	%eax, %eax
	movl	%eax, %esi
	jne	.Lhrdbfw_6208
	testl	%r12d, %r12d
	movl	%r12d, 1924(%rbx)
	leaq	1912(%rbx), %r9
	leaq	1896(%rbx), %r8
	leaq	1880(%rbx), %rdx
	jne	.Lhrdbfw_6210
	movl	$0, 56(%rsp)
	movq	%rdi, %rcx
	movl	$0, 48(%rsp)
	movl	$1024, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot_ex
	testl	%eax, %eax
	jne	.Lhrdbfw_6225
	movq	1896(%rbx), %rdi
	movl	16(%r13), %eax
	shrq	$10, %rdi
	leaq	0(,%rax,8), %r14
	addq	$7, %rdi
	shrq	$3, %rdi
	movq	%rdi, %r8
	leaq	7(%rax), %rdi
	shrq	$3, %rdi
	addq	%r8, %rdi
	cmpq	$67108864, %r14
	movq	%rdi, %rdx
	ja	.Lhrdbfw_6216
.Lhrdbfw_6215:
	addq	%r14, %rdx
	cmpq	$67108864, %rdx
	movq	%rdx, 1904(%rbx)
	jbe	.Lhrdbfw_6236
.Lhrdbfw_6216:
	movq	%rbx, %rcx
	movl	$4, %esi
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %esi
.Lhrdbfw_6208:
	movl	%esi, %eax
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
.Lhrdbfw_6210:
	movl	$0, 56(%rsp)
	movq	%rdi, %rcx
	movl	$0, 48(%rsp)
	movl	$512, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot_ex
	testl	%eax, %eax
	je	.Lhrdbfw_6237
.Lhrdbfw_6225:
	movl	%eax, %esi
.Lhrdbfw_6213:
	movq	%rbx, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %esi
	jmp	.Lhrdbfw_6208
	.p2align 4,,10
.Lhrdbfw_6237:
	movq	1896(%rbx), %rdx
	leaq	64(%rsp), %r8
	movq	1880(%rbx), %rcx
	call	hrcdx_directory
	testl	%eax, %eax
	movl	%eax, 1872(%rbx)
	je	.Lhrdbfw_6238
	movl	16(%r13), %ecx
	movl	%eax, %r15d
	movq	%r15, %r14
	imulq	%rcx, %r14
	movq	%rcx, %r9
	salq	$3, %r14
	cmpq	$67108864, %r14
	ja	.Lhrdbfw_6216
	movq	1896(%rbx), %rdx
	movq	%rdx, %rdi
	shrq	$9, %rdi
	addq	$7, %rdi
	shrq	$3, %rdi
	movq	%rdi, %r8
	leaq	7(%rcx), %rdi
	movq	1880(%rbx), %rcx
	shrq	$3, %rdi
	addq	%r8, %rdi
	movl	%eax, %r8d
	imulq	%rdi, %r15
	call	hrcdx_key_space
	leaq	(%r15,%rax), %rdx
	jmp	.Lhrdbfw_6215
	.p2align 4,,10
.Lhrdbfw_6236:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, 1888(%rbx)
	je	.Lhrdbfw_6222
	testl	%r12d, %r12d
	je	.Lhrdbfw_6217
	movq	%r13, %rdx
	movq	%rbx, %rcx
	call	hrntx_file_read_cdx
.Lhrdbfw_6218:
	testl	%eax, %eax
	je	.Lhrdbfw_6208
	xorl	%esi, %esi
	cmpl	$5, %eax
	sete	%sil
	leal	1(%rsi,%rsi), %esi
	jmp	.Lhrdbfw_6213
	.p2align 4,,10
.Lhrdbfw_6217:
	movl	16(%r13), %ecx
	addq	%rax, %r14
	movq	%rdi, 56(%rsp)
	movq	%r13, %r9
	movq	1880(%rbx), %rdx
	movq	%r14, 48(%rsp)
	movq	1896(%rbx), %r8
	movq	%rax, 32(%rsp)
	movq	%rcx, 40(%rsp)
	movq	%rbx, %rcx
	call	hrntx_open
	jmp	.Lhrdbfw_6218
	.p2align 4,,10
.Lhrdbfw_6238:
	movl	$1, %esi
	jmp	.Lhrdbfw_6213
	.p2align 4,,10
.Lhrdbfw_6222:
	movl	$8, %esi
	jmp	.Lhrdbfw_6213
	.section .rdata,"dr"
.Lhrdbfw_C190:

.byte 111,117,116,32,111,102,32,109,101,109,111,114,121,0
	.align 8
.Lhrdbfw_C191:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,116,97,98,108,101,32,118,101,114,115,105,111,110,32,111,114,32,104,101,97,100,101,114,32,102,108,97,103,115,0
.Lhrdbfw_C192:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,102,105,101,108,100,32,116,121,112,101,0
.Lhrdbfw_C193:

.byte 114,101,99,111,114,100,32,99,111,110,116,101,110,116,32,105,110,118,97,108,105,100,0
.Lhrdbfw_C194:

.byte 73,47,79,32,101,114,114,111,114,0
	.align 8
.Lhrdbfw_C195:

.byte 115,105,122,101,32,111,114,32,102,105,101,108,100,45,99,111,117,110,116,32,108,105,109,105,116,32,101,120,99,101,101,100,101,100,0
.Lhrdbfw_C196:

.byte 116,97,98,108,101,32,102,111,114,109,97,116,32,110,111,116,32,115,117,112,112,111,114,116,101,100,0
	.align 8
.Lhrdbfw_C197:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C198:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbfw_C199:

.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C200:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbfw_C201:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
.Lhrdbfw_C202:

.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,114,101,106,101,99,116,101,100,58,32,0
.Lhrdbfw_C203:

.byte 104,98,99,58,32,72,82,86,70,80,32,112,97,116,104,32,116,111,111,32,108,111,110,103,10,0
.Lhrdbfw_C204:

.byte 99,100,120,110,116,120,105,100,120,0
	.align 8
.Lhrdbfw_C205:

.byte 104,98,99,58,32,72,82,86,70,80,32,115,105,98,108,105,110,103,32,105,110,100,101,120,32,102,111,117,110,100,10,0
	.align 8
.Lhrdbfw_C206:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,114,101,113,117,105,114,101,115,32,68,66,70,67,68,88,32,97,110,100,32,97,32,115,105,98,108,105,110,103,32,112,97,116,104,10,0
	.align 8
.Lhrdbfw_C207:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,115,110,97,112,115,104,111,116,32,108,111,99,107,32,99,111,110,102,108,105,99,116,10,0
	.align 8
.Lhrdbfw_C208:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,68,66,70,32,114,101,102,114,101,115,104,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C209:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,119,114,105,116,101,32,119,105,116,104,32,115,105,98,108,105,110,103,32,78,84,88,32,105,115,32,110,111,116,32,115,117,112,112,111,114,116,101,100,10,0
	.align 8
.Lhrdbfw_C210:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,105,110,118,97,108,105,100,32,111,114,32,109,105,115,115,105,110,103,10,0
	.align 8
.Lhrdbfw_C211:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,115,110,97,112,115,104,111,116,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C212:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,67,68,88,32,115,110,97,112,115,104,111,116,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C213:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,119,114,105,116,101,32,119,105,116,104,32,117,110,109,97,114,107,101,100,32,115,105,98,108,105,110,103,32,67,68,88,32,105,115,32,110,111,116,32,115,117,112,112,111,114,116,101,100,10,0
	.align 8
.Lhrdbfw_C214:

.byte 104,98,99,58,32,68,66,70,32,111,110,108,121,32,56,32,119,111,114,107,97,114,101,97,115,32,97,114,101,32,115,117,112,112,111,114,116,101,100,32,40,85,83,69,32,78,69,87,32,119,105,116,104,32,97,108,108,32,111,102,32,116,104,101,109,32,111,112,101,110,41,10,0
	.text
	.p2align 4,,15
hrdbf_app_open_impl:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$384, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	testq	%r8, %r8
	movq	%r8, 32(%rbp)
	movq	%r9, 40(%rbp)
	movq	56(%rbp), %r13
	movl	$0, hrdbf_neterr(%rip)
	movq	64(%rbp), %rdi
	movl	%eax, 36(%rsp)
	je	.Lhrdbfw_6240
	leaq	hrdbf_wa_tab(%rip), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_6242:
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_6241
	addl	$1, %eax
	addq	$126432, %rcx
	cmpl	$8, %eax
	jne	.Lhrdbfw_6242
	leaq	.Lhrdbfw_C214(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_6241:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbfw_6240:
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	ja	.Lhrdbfw_6390
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6244
	.p2align 4,,10
.Lhrdbfw_6319:
	movq	%rbx, %rax
.Lhrdbfw_6244:
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_6391
	leaq	1(%rax), %rbx
	movb	%cl, 112(%rsp,%rax)
	leaq	112(%rsp), %r12
	cmpq	%rbx, %rdx
	jne	.Lhrdbfw_6319
	movq	%rax, 40(%rsp)
	movb	$0, 112(%rsp,%rdx)
	call	hrdbf_app_clear_view
	xorl	%ecx, %ecx
	call	hrdbf_app_close_orders
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab+119280(%rip), %rdx
	leaq	-119280(%rdx), %r14
	movq	40(%rsp), %rax
	imulq	$126432, %rcx, %r9
	movq	$0, (%rdx,%r9)
	leaq	(%r14,%r9), %rdx
	movl	119264(%rdx), %r8d
	movq	$0, 119272(%rdx)
	movl	$0, 121864(%rdx)
	imulq	$260, %r8, %r8
	addq	%r9, %r8
	movb	$0, 119784(%r14,%r8)
	xorl	%r8d, %r8d
	cmpq	$0, 40(%rbp)
	setne	%r8b
	cmpq	$3, 48(%rbp)
	movl	%r8d, 119512(%rdx)
	ja	.Lhrdbfw_6392
	xorl	%r8d, %r8d
	cmpq	$1, 48(%rbp)
	seta	%r8b
	xorl	%r15d, %r15d
	movl	%r8d, 121876(%rdx)
	xorl	%edx, %edx
	jmp	.Lhrdbfw_6249
	.p2align 4,,10
.Lhrdbfw_6247:
	cmpq	%rdx, %rax
	je	.Lhrdbfw_6393
.Lhrdbfw_6320:
	movq	%r9, %rdx
.Lhrdbfw_6249:
	movzbl	(%rsi,%rdx), %r8d
	leaq	1(%rdx), %r9
	cmpb	$47, %r8b
	je	.Lhrdbfw_6334
	cmpb	$92, %r8b
	jne	.Lhrdbfw_6247
.Lhrdbfw_6334:
	cmpq	%rdx, %rax
	movq	%r9, %r15
	jne	.Lhrdbfw_6320
.Lhrdbfw_6393:
	cmpq	%rbx, %r15
	jnb	.Lhrdbfw_6250
	movq	%r15, %rdx
	jmp	.Lhrdbfw_6252
	.p2align 4,,10
.Lhrdbfw_6321:
	movq	%r8, %rdx
.Lhrdbfw_6252:
	cmpb	$46, (%rsi,%rdx)
	leaq	1(%rdx), %r8
	cmove	%rdx, %rbx
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_6321
	imulq	$126432, %rcx, %rax
	addq	%r14, %rax
	testq	%rbx, %rbx
	movq	%rbx, 119776(%rax)
	movl	$0, 121868(%rax)
	je	.Lhrdbfw_6253
.Lhrdbfw_6317:
	imulq	$126432, %rcx, %r9
	imulq	$260, %rcx, %r8
	leaq	hrdbf_app_data_stem(%rip), %rax
	addq	%r14, %r9
	addq	%rax, %r8
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6255
	.p2align 4,,10
.Lhrdbfw_6395:
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %edx
.Lhrdbfw_6254:
	movb	%dl, 119516(%r9,%rax)
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jbe	.Lhrdbfw_6394
.Lhrdbfw_6255:
	movzbl	(%rsi,%rax), %edx
	cmpb	$92, %dl
	jne	.Lhrdbfw_6395
	movl	$47, %edx
	jmp	.Lhrdbfw_6254
	.p2align 4,,10
.Lhrdbfw_6394:
	imulq	$260, %rcx, %rax
	leaq	hrdbf_app_data_stem(%rip), %rdx
	addq	%rdx, %rax
	testq	%r13, %r13
	movb	$0, (%rax,%rbx)
	je	.Lhrdbfw_6396
.Lhrdbfw_6256:
	leaq	47(%rsp), %r8
	xorl	%eax, %eax
	testq	%rdi, %rdi
	jne	.Lhrdbfw_6259
	jmp	.Lhrdbfw_6257
	.p2align 4,,10
.Lhrdbfw_6261:
	cmpq	$63, %rax
	je	.Lhrdbfw_6262
.Lhrdbfw_6259:
	movzbl	0(%r13,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpq	%rax, %rdi
	movb	%dl, (%r8,%rax)
	jne	.Lhrdbfw_6261
.Lhrdbfw_6257:
	movzbl	48(%rsp), %r9d
	leaq	hrdbf_wa_tab(%rip), %rdx
	xorl	%r8d, %r8d
	leaq	48(%rsp), %r10
	jmp	.Lhrdbfw_6269
	.p2align 4,,10
.Lhrdbfw_6265:
	addq	$1, %r8
	addq	$126432, %rdx
	cmpq	$8, %r8
	je	.Lhrdbfw_6397
.Lhrdbfw_6269:
	cmpq	%r8, %rcx
	je	.Lhrdbfw_6265
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_6265
	cmpq	%rdi, 121944(%rdx)
	jne	.Lhrdbfw_6265
	testq	%rdi, %rdi
	je	.Lhrdbfw_6266
	cmpb	%r9b, 121880(%rdx)
	jne	.Lhrdbfw_6265
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6267
	.p2align 4,,10
.Lhrdbfw_6268:
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, 121880(%rdx,%rax)
	jne	.Lhrdbfw_6265
.Lhrdbfw_6267:
	addq	$1, %rax
	cmpq	%rax, %rdi
	jne	.Lhrdbfw_6268
.Lhrdbfw_6266:
	leaq	.Lhrdbfw_C201(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_6397:
	testq	%rdi, %rdi
	je	.Lhrdbfw_6270
	imulq	$126432, %rcx, %rax
	leaq	48(%rsp), %r8
	addq	%rdi, %r8
	leaq	121880(%r14,%rax), %rdx
	leaq	49(%rsp), %rax
	jmp	.Lhrdbfw_6271
	.p2align 4,,10
.Lhrdbfw_6398:
	movzbl	(%rax), %r9d
	addq	$1, %rax
.Lhrdbfw_6271:
	movb	%r9b, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %r8
	jne	.Lhrdbfw_6398
.Lhrdbfw_6270:
	imulq	$126432, %rcx, %rcx
	addq	%r14, %rcx
	cmpq	$3, 40(%rbp)
	movq	%rdi, 121944(%rcx)
	je	.Lhrdbfw_6272
	movl	48(%rbp), %r8d
	movq	%r12, %rdx
	call	hrdbf_file_open
	testl	%eax, %eax
	jne	.Lhrdbfw_6310
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_app_struct_path(%rip), %rsi
	imulq	$260, %rax, %rdx
	cmpq	$1, 48(%rbp)
	movb	$0, (%rsi,%rdx)
	jbe	.Lhrdbfw_6288
	imulq	$126432, %rax, %rdx
	addq	%r14, %rdx
	movq	32960(%rdx), %rcx
	testb	$1, 28(%rcx)
	je	.Lhrdbfw_6288
	movl	119512(%rdx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_6289
	leaq	4(%rbx), %rdi
	cmpq	$259, %rdi
	ja	.Lhrdbfw_6289
	movq	34040(%rdx), %rcx
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.Lhrdbfw_6399
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rcx
	addq	%r14, %rcx
	call	hrdbf_file_refresh_locked
	testl	%eax, %eax
	jne	.Lhrdbfw_6400
	cmpq	$3, 48(%rbp)
	leaq	1(%rbx), %r15
	movb	$46, 112(%rsp,%rbx)
	movb	$110, 112(%rsp,%r15)
	leaq	2(%rbx), %r13
	movb	$116, 112(%rsp,%r13)
	movb	$120, 115(%rsp,%rbx)
	movb	$0, 112(%rsp,%rdi)
	je	.Lhrdbfw_6401
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, %r9d
	movb	$99, 112(%rsp,%r15)
	movb	$100, 112(%rsp,%r13)
	imulq	$126432, %rax, %rax
	leaq	(%r14,%rax), %r8
	movl	119264(%r8), %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	movq	%r12, %rdx
	addq	%r14, %rcx
	call	hrntx_file_open
	testl	%eax, %eax
	je	.Lhrdbfw_6314
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	addq	%rax, %r14
	movq	34040(%r14), %rcx
	movl	$4, 121864(%r14)
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.Lhrdbfw_6388
.Lhrdbfw_6300:
	leaq	.Lhrdbfw_C211(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_6272:
	movl	$4, %r8d
	movq	%r12, %rdx
	call	hrdbf_file_open
	testl	%eax, %eax
	je	.Lhrdbfw_6402
.Lhrdbfw_6310:
	cmpq	$0, 32(%rbp)
	movl	hrdbf_wa_cur(%rip), %edx
	je	.Lhrdbfw_6274
	testb	$1, 72(%rbp)
	je	.Lhrdbfw_6274
	movl	hrdbf_open_conflict(%rip), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_6274
	imulq	$126432, %rdx, %rdx
	movl	36(%rsp), %eax
	movl	$1, hrdbf_neterr(%rip)
	movl	%eax, hrdbf_wa_cur(%rip)
	xorl	%eax, %eax
	addq	%rdx, %r14
	movl	$0, 121876(%r14)
	movq	$0, 121944(%r14)
.Lhrdbfw_6239:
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
.Lhrdbfw_6396:
	cmpq	%rbx, %r15
	jnb	.Lhrdbfw_6323
	leaq	47(%rsp), %r8
	movq	%rbx, %rdi
	xorl	%eax, %eax
	leaq	(%rsi,%r15), %r11
	subq	%r15, %rdi
	jmp	.Lhrdbfw_6258
	.p2align 4,,10
.Lhrdbfw_6264:
	cmpq	$63, %rax
	je	.Lhrdbfw_6262
.Lhrdbfw_6258:
	movzbl	(%r11,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpq	%rdi, %rax
	movb	%dl, (%r8,%rax)
	jne	.Lhrdbfw_6264
	jmp	.Lhrdbfw_6257
	.p2align 4,,10
.Lhrdbfw_6262:
	leaq	.Lhrdbfw_C200(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6402:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_app_struct_path(%rip), %rdx
	imulq	$260, %rax, %rax
	movb	$0, (%rdx,%rax)
	leaq	4(%rbx), %rax
	cmpq	$259, %rax
	ja	.Lhrdbfw_6403
	movb	$46, 112(%rsp,%rbx)
	xorl	%r13d, %r13d
	movl	$99, %edi
	addq	%r12, %rbx
	movb	$0, 112(%rsp,%rax)
	leaq	.Lhrdbfw_C204(%rip), %rsi
.Lhrdbfw_6279:
	movl	%r13d, %r14d
	xorl	%r15d, %r15d
	.p2align 4,,10
.Lhrdbfw_6287:
	xorl	%eax, %eax
	movl	%edi, %edx
	btl	%eax, %r15d
	jnc	.Lhrdbfw_6280
.Lhrdbfw_6405:
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
.Lhrdbfw_6280:
	movb	%dl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	je	.Lhrdbfw_6404
.Lhrdbfw_6282:
	leal	(%r14,%rax), %edx
	btl	%eax, %r15d
	movzbl	(%rsi,%rdx), %edx
	jc	.Lhrdbfw_6405
	movb	%dl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	jne	.Lhrdbfw_6282
.Lhrdbfw_6404:
	movq	%r12, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.Lhrdbfw_6406
	addl	$1, %r15d
	cmpl	$8, %r15d
	jne	.Lhrdbfw_6287
	addq	$3, %r13
	cmpq	$9, %r13
	je	.Lhrdbfw_6388
	movzbl	(%rsi,%r13), %edi
	jmp	.Lhrdbfw_6279
	.p2align 4,,10
.Lhrdbfw_6288:
	cmpq	$3, 48(%rbp)
	je	.Lhrdbfw_6407
	imulq	$126432, %rax, %rdx
	movl	119512(%r14,%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_6388
	leaq	4(%rbx), %rdi
	cmpq	$259, %rdi
	ja	.Lhrdbfw_6388
	leaq	2(%rbx), %r13
	leaq	3(%rbx), %rdx
	leaq	1(%rbx), %r15
.Lhrdbfw_6316:
	imulq	$260, %rax, %rax
	movb	$46, 112(%rsp,%rbx)
	movb	$99, 112(%rsp,%r15)
	movb	$100, 112(%rsp,%r13)
	movb	$120, 112(%rsp,%rdx)
	movb	$0, 112(%rsp,%rdi)
	addq	%rax, %rsi
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6304
	.p2align 4,,10
.Lhrdbfw_6332:
	movq	%rdx, %rax
.Lhrdbfw_6304:
	movzbl	(%r12,%rax), %edx
	cmpq	%rax, %rdi
	movb	%dl, (%rsi,%rax)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_6332
	movq	%r12, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	jne	.Lhrdbfw_6388
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	(%r14,%rax), %r8
	movl	121876(%r8), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_6305
	movl	$4, 121864(%r8)
	.p2align 4,,10
.Lhrdbfw_6388:
	movl	$1, %eax
	jmp	.Lhrdbfw_6239
.Lhrdbfw_6289:
	cmpq	$2, 48(%rbp)
	jne	.Lhrdbfw_6291
	imulq	$126432, %rax, %rax
	movl	$4, 121864(%r14,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_6239
.Lhrdbfw_6250:
	imulq	$126432, %rcx, %rax
	addq	%r14, %rax
	movq	%rbx, 119776(%rax)
	movl	$0, 121868(%rax)
	jmp	.Lhrdbfw_6317
.Lhrdbfw_6253:
	imulq	$260, %rcx, %rax
	testq	%r13, %r13
	leaq	hrdbf_app_data_stem(%rip), %rdx
	movb	$0, (%rdx,%rax)
	jne	.Lhrdbfw_6256
.Lhrdbfw_6323:
	xorl	%edi, %edi
	jmp	.Lhrdbfw_6257
.Lhrdbfw_6407:
	leaq	4(%rbx), %rdi
	movl	$1, %eax
	cmpq	$259, %rdi
	ja	.Lhrdbfw_6239
	leaq	3(%rbx), %rdx
	movq	%r12, %rcx
	movb	$46, 112(%rsp,%rbx)
	leaq	1(%rbx), %r15
	movq	%rdx, 40(%rsp)
	leaq	2(%rbx), %r13
	movb	$110, 112(%rsp,%r15)
	movb	$116, 112(%rsp,%r13)
	movb	$120, 115(%rsp,%rbx)
	movb	$0, 112(%rsp,%rdi)
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.Lhrdbfw_6302
	movq	%r12, %rcx
	movb	$99, 112(%rsp,%r15)
	movb	$100, 112(%rsp,%r13)
	call	hrntx_file_missing
	movq	40(%rsp), %rdx
	testl	%eax, %eax
	je	.Lhrdbfw_6408
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rcx
	movl	119512(%r14,%rcx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_6316
	jmp	.Lhrdbfw_6388
.Lhrdbfw_6305:
	movl	119264(%r8), %edx
	movl	$1, %r9d
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	movq	%r12, %rdx
	addq	%r14, %rcx
	call	hrntx_file_open
	testl	%eax, %eax
	movl	hrdbf_wa_cur(%rip), %eax
	je	.Lhrdbfw_6306
	imulq	$126432, %rax, %rax
	movl	$3, 121864(%r14,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_6239
.Lhrdbfw_6391:
	leaq	.Lhrdbfw_C198(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6314:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %r8
	movl	119264(%r14,%r8), %eax
	imulq	$1928, %rax, %rcx
	addq	%r8, %rcx
	movq	36120(%r14,%rcx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6297
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_6409
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %r8
	movl	119264(%r14,%r8), %eax
	imulq	$1928, %rax, %rcx
	addq	%r8, %rcx
	movq	$0, 36120(%r14,%rcx)
.Lhrdbfw_6297:
	imulq	$260, %rdx, %rcx
	addq	$5, %rbx
	imulq	$126432, %rdx, %r9
	addq	%rcx, %rsi
	imulq	$260, %rax, %rcx
	xorl	%eax, %eax
	addq	%r9, %rcx
	addq	%r14, %rcx
.Lhrdbfw_6299:
	movzbl	(%r12,%rax), %r8d
	movb	%r8b, (%rsi,%rax)
	movb	%r8b, 119784(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rbx, %rax
	jne	.Lhrdbfw_6299
	imulq	$126432, %rdx, %rax
	movq	34040(%r14,%r9), %rcx
	addq	%r14, %rax
	movl	$1, 121864(%rax)
	movl	$1, 119268(%rax)
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.Lhrdbfw_6388
	jmp	.Lhrdbfw_6300
	.p2align 4,,10
.Lhrdbfw_6401:
	movq	%r12, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.Lhrdbfw_6302
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, %r9d
	movb	$99, 112(%rsp,%r15)
	movb	$100, 112(%rsp,%r13)
	imulq	$126432, %rax, %rax
	leaq	(%r14,%rax), %r8
	movl	119264(%r8), %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	movq	%r12, %rdx
	addq	%r14, %rcx
	call	hrntx_file_open
	testl	%eax, %eax
	je	.Lhrdbfw_6314
	leaq	.Lhrdbfw_C210(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_6306:
	imulq	$126432, %rax, %rdx
	leaq	(%r14,%rdx), %rax
	movl	$1, 121864(%rax)
	movl	$1, 119268(%rax)
	movl	119264(%rax), %eax
	imulq	$260, %rax, %rax
	addq	%rdx, %rax
	addq	%rax, %r14
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6307
.Lhrdbfw_6333:
	movq	%rdx, %rax
.Lhrdbfw_6307:
	movzbl	(%r12,%rax), %edx
	cmpq	%rax, %rdi
	movb	%dl, 119784(%r14,%rax)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_6333
	jmp	.Lhrdbfw_6388
.Lhrdbfw_6406:
	leaq	.Lhrdbfw_C205(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6274:
	imulq	$126432, %rdx, %rdx
	cmpb	$0, 34048(%r14,%rdx)
	je	.Lhrdbfw_6276
	leaq	34048(%r14,%rdx), %rbx
.Lhrdbfw_6277:
	cmpb	$0, (%rbx)
	jne	.Lhrdbfw_6278
	leaq	.Lhrdbfw_C194(%rip), %rbx
	cmpl	$7, %eax
	je	.Lhrdbfw_6278
	leaq	.Lhrdbfw_C190(%rip), %rbx
	cmpl	$8, %eax
	je	.Lhrdbfw_6278
	leaq	.Lhrdbfw_C195(%rip), %rbx
	cmpl	$4, %eax
	je	.Lhrdbfw_6278
	leaq	.Lhrdbfw_C191(%rip), %rbx
	cmpl	$2, %eax
	je	.Lhrdbfw_6278
	leaq	.Lhrdbfw_C192(%rip), %rbx
	cmpl	$3, %eax
	je	.Lhrdbfw_6278
	leaq	.Lhrdbfw_C193(%rip), %rbx
	cmpl	$5, %eax
	leaq	.Lhrdbfw_C196(%rip), %rax
	cmovne	%rax, %rbx
.Lhrdbfw_6278:
	leaq	.Lhrdbfw_C202(%rip), %rcx
	call	hrdbf_app_write
	movq	%rbx, %rcx
	call	hrdbf_app_write
	leaq	.Lhrdbfw_C180(%rip), %rcx
	call	hrdbf_app_write
	call	hrdbf_app_exit
.Lhrdbfw_6276:
	leaq	32800(%r14,%rdx), %rbx
	jmp	.Lhrdbfw_6277
.Lhrdbfw_6392:
	leaq	.Lhrdbfw_C199(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6390:
	leaq	.Lhrdbfw_C197(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6291:
	leaq	.Lhrdbfw_C206(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6408:
	leaq	.Lhrdbfw_C213(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6302:
	leaq	.Lhrdbfw_C209(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6409:
	leaq	.Lhrdbfw_C212(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6403:
	leaq	.Lhrdbfw_C203(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6400:
	leaq	.Lhrdbfw_C208(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6399:
	leaq	.Lhrdbfw_C207(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C215:

.byte 104,98,99,58,32,68,66,70,32,100,114,105,118,101,114,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C216:

.byte 104,98,99,58,32,72,114,68,98,84,114,121,85,115,101,65,114,101,97,32,114,101,113,117,105,114,101,115,32,78,69,87,10,0
	.text
	.p2align 4,,15
hrdbf_app_open_staged:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$64, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	movq	128(%rsp), %rsi
	movl	136(%rsp), %r10d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_6430
	movl	hrdbf_app_stage_set(%rip), %eax
	xorl	%ebx, %ebx
	movl	$0, hrdbf_app_stage_set(%rip)
	movq	hrdbf_app_stage_len(%rip), %r11
	movq	$0, hrdbf_app_stage_len(%rip)
	testl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %rax
	cmove	%rbx, %rax
	cmpq	$3, %r9
	ja	.Lhrdbfw_6413
	movl	%r10d, %edi
	andl	$1, %edi
	cmpq	$3, %r9
	je	.Lhrdbfw_6431
	testq	%r8, %r8
	jne	.Lhrdbfw_6417
	testb	%dil, %dil
	jne	.Lhrdbfw_6432
.Lhrdbfw_6417:
	testq	%r11, %r11
	movl	$0, %ebx
	cmove	%rbx, %rax
	movl	hrdbf_default_cdx(%rip), %ebx
	cmpq	$2, %r9
	cmove	%rbx, %r9
.Lhrdbfw_6419:
	movq	%rsi, 32(%rsp)
	movl	%r10d, 56(%rsp)
	movq	%r11, 48(%rsp)
	movq	%rax, 40(%rsp)
	call	hrdbf_app_open_impl
	addq	$64, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_6431:
	cmpq	$1, %rsi
	jne	.Lhrdbfw_6413
	testb	%dil, %dil
	jne	.Lhrdbfw_6413
	testq	%r11, %r11
	cmove	%rbx, %rax
	jmp	.Lhrdbfw_6419
.Lhrdbfw_6432:
	leaq	.Lhrdbfw_C216(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6413:
	leaq	.Lhrdbfw_C215(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6430:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C217:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,67,68,88,32,114,101,108,111,97,100,32,119,105,116,104,32,117,110,112,117,98,108,105,115,104,101,100,32,99,104,97,110,103,101,115,10,0
	.align 8
.Lhrdbfw_C218:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,114,101,108,111,97,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_reload_production:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	(%rbx,%rax), %r8
	cmpl	$1, 121864(%r8)
	jne	.Lhrdbfw_6433
	movl	119264(%r8), %ecx
	imulq	$1928, %rcx, %r9
	leaq	(%r9,%rax), %rdx
	addq	%rbx, %rdx
	movl	36128(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_6456
	imulq	$260, %rcx, %rcx
	movl	36084(%rdx), %esi
	movl	36080(%rdx), %edi
	leaq	119784(%rax,%rcx), %rdx
	leaq	34208(%rax,%r9), %rcx
	addq	%rbx, %rdx
	movl	$1, %r9d
	addq	%rbx, %rcx
	call	hrntx_file_open
	testl	%eax, %eax
	jne	.Lhrdbfw_6437
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$126432, %r8, %rdx
	movl	119264(%rbx,%rdx), %r9d
	imulq	$1928, %r9, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	cmpl	%edi, 36080(%rax)
	jne	.Lhrdbfw_6437
	cmpl	%edi, %esi
	jnb	.Lhrdbfw_6437
	movq	36120(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6440
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_6457
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$126432, %r8, %rdx
	movl	119264(%rbx,%rdx), %r9d
	imulq	$1928, %r9, %rax
	addq	%rdx, %rax
	movq	$0, 36120(%rbx,%rax)
.Lhrdbfw_6440:
	imulq	$1928, %r9, %rbp
	imulq	$126432, %r8, %r11
	leaq	0(%rbp,%r11), %rcx
	leaq	(%rbx,%rcx), %rdx
	movl	36132(%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_6442
	cmpl	$1, 36080(%rdx)
	ja	.Lhrdbfw_6458
.Lhrdbfw_6442:
	imulq	$126432, %r8, %r8
	addq	%r8, %rbx
	movl	119284(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_6459
.Lhrdbfw_6433:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
.Lhrdbfw_6459:
	movq	24(%rbx), %rcx
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
.Lhrdbfw_6458:
	movl	%esi, %eax
	leaq	1(%rax), %r10
	imulq	$208, %r10, %r10
	addq	%r11, %r10
	addq	%rbp, %r10
	addq	%rbx, %r10
	movq	34208(%r10), %rdi
	movq	34216(%r10), %r10
	movq	%rdi, 34208(%rdx)
	imulq	$208, %rax, %rdi
	movq	%r10, 34216(%rdx)
	leaq	(%rdi,%r11), %r10
	leaq	(%rdi,%rbp), %r13
	addq	%rbp, %r10
	addq	%rbx, %r10
	addq	%r11, %r13
	movq	34432(%r10), %r12
	movq	%r12, 34224(%rdx)
	leaq	hrdbf_wa_tab+34432(%rip), %r12
	movq	8(%r12,%r13), %r14
	movq	%r14, -200(%r12,%rcx)
	movzwl	34448(%r10), %r12d
	movw	%r12w, 34240(%rdx)
	leaq	hrdbf_wa_tab+34608(%rip), %r12
	movq	8(%r12,%r13), %r14
	movq	%r14, -200(%r12,%rcx)
	movl	34544(%r10), %r12d
	movl	%r12d, 34336(%rdx)
	movl	34452(%r10), %r12d
	movl	%r12d, 34244(%rdx)
	leaq	hrdbf_wa_tab+34448(%rip), %r12
	movq	8(%r12,%r13), %r14
	movq	%r14, -200(%r12,%rcx)
	movl	34476(%r10), %r12d
	movq	34464(%r10), %r10
	testl	%r12d, %r12d
	movq	%r10, 34256(%rdx)
	leaq	hrdbf_wa_tab+34464(%rip), %r10
	movq	8(%r10,%r13), %r13
	movq	%r13, -200(%r10,%rcx)
	je	.Lhrdbfw_6447
	leaq	hrdbf_wa_tab+1(%rip), %r10
	leal	-1(%r12), %ecx
	addq	%rbp, %r10
	addq	%r11, %r10
	addq	%rcx, %r10
	.p2align 4,,10
.Lhrdbfw_6446:
	movzbl	34480(%rdx,%rdi), %ecx
	addq	$1, %rdx
	movb	%cl, 34271(%rdx)
	cmpq	%r10, %rdx
	jne	.Lhrdbfw_6446
.Lhrdbfw_6447:
	imulq	$126432, %r8, %rbp
	imulq	$208, %rax, %rax
	imulq	$1928, %r9, %rcx
	leaq	(%rax,%rbp), %r10
	leaq	(%rcx,%rbp), %rdi
	addq	%rcx, %r10
	addq	%rax, %rcx
	addq	%rbx, %r10
	addq	%rbp, %rcx
	addq	%rdi, %rax
	movq	34552(%r10), %r11
	leaq	(%rbx,%rdi), %rdx
	addq	%rbx, %rax
	movq	%r11, 34344(%rdx)
	movl	34564(%r10), %r11d
	leaq	hrdbf_wa_tab+34560(%rip), %r10
	movq	(%r10,%rcx), %r10
	leaq	hrdbf_wa_tab+34352(%rip), %rcx
	movq	%r10, (%rcx,%rdi)
	xorl	%ecx, %ecx
	testl	%r11d, %r11d
	je	.Lhrdbfw_6445
	.p2align 4,,10
.Lhrdbfw_6448:
	movzwl	34568(%rax), %r10d
	addl	$1, %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%r10w, 34354(%rdx)
	movzbl	34564(%rax), %r10d
	movb	%r10b, 34356(%rdx)
	movzbl	34565(%rax), %r10d
	movb	%r10b, 34357(%rdx)
	movzbl	34566(%rax), %r10d
	movb	%r10b, 34358(%rdx)
	cmpl	%ecx, %r11d
	jne	.Lhrdbfw_6448
.Lhrdbfw_6445:
	imulq	$1928, %r9, %r9
	imulq	$126432, %r8, %rax
	addq	%rax, %r9
	movl	%esi, 36084(%rbx,%r9)
	jmp	.Lhrdbfw_6442
.Lhrdbfw_6456:
	leaq	.Lhrdbfw_C217(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6437:
	leaq	.Lhrdbfw_C218(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6457:
	leaq	.Lhrdbfw_C212(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
hrntx_file_cdx_replace:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	movq	%rdx, %r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%r9, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$2096, %rsp
	movl	48(%rbp), %eax
	movq	%rcx, 16(%rbp)
	leaq	160(%rsp), %r12
	movq	%r8, 32(%rbp)
	movl	16(%rdx), %edi
	movl	$1928, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	sall	$10, %eax
	leal	1536(%rax), %r13d
	movq	%r13, 152(%rsp)
	call	hrdbfw_crt_memset
	movl	48(%rbp), %ebx
	testq	%rbx, %rbx
	je	.Lhrdbfw_6522
	movzwl	28(%rsi), %edx
	movl	$4, %eax
	leal	-1(%rdx), %ecx
	cmpl	$239, %ecx
	ja	.Lhrdbfw_6460
	leaq	236(%rsi), %r11
	xorl	%r14d, %r14d
.Lhrdbfw_6463:
	movq	%rdi, %rcx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.Lhrdbfw_6527
	movl	$67108864, %edx
	subq	%rax, %rdx
	cmpq	%r13, %rdx
	jb	.Lhrdbfw_6527
	addq	$1, %r14
	addq	%rax, %r13
	cmpq	%rbx, %r14
	je	.Lhrdbfw_6461
	movzwl	(%r11), %edx
	addq	$208, %r11
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	jbe	.Lhrdbfw_6463
.Lhrdbfw_6527:
	movl	$4, %eax
.Lhrdbfw_6460:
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
.Lhrdbfw_6522:
	movq	152(%rsp), %r13
.Lhrdbfw_6461:
	addq	$1, %rdi
	salq	$8, %rdi
	cmpq	$67108864, %r13
	movq	%rdi, 128(%rsp)
	ja	.Lhrdbfw_6527
	cmpq	$67108864, %rdi
	ja	.Lhrdbfw_6527
	leaq VirtualAlloc(%rip), %rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%r13, %rdx
	movl	$12288, %r8d
	movq	%rax, 144(%rsp)
	call	*%rax
	testq	%rax, %rax
	movq	%rax, %r14
	je	.Lhrdbfw_6528
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%rdi, %rdx
	movq	144(%rsp), %rax
	movl	$12288, %r8d
	call	*%rax
	testq	%rax, %rax
	movq	%rax, 136(%rsp)
	je	.Lhrdbfw_6580
	movl	48(%rbp), %eax
	subl	$1, %eax
	cmpl	$7, %eax
	ja	.Lhrdbfw_6578
	cmpq	152(%rsp), %r13
	jb	.Lhrdbfw_6578
	movq	16(%rbp), %rax
	movq	1880(%rax), %rdx
	movq	152(%rsp), %rax
	movzbl	16(%rdx), %ecx
	movzbl	17(%rdx), %r8d
	leaq	(%rax,%r14), %rdx
	movq	%r14, %rax
	.p2align 4,,10
.Lhrdbfw_6469:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_6469
	movzbl	%cl, %eax
	movzwl	30(%rsi), %ecx
	movl	%r8d, %edx
	sall	$8, %edx
	movzwl	28(%rsi), %r8d
	movl	$1024, (%r14)
	movl	$31457290, 12(%r14)
	addq	$4, %rcx
	salq	$4, %rcx
	addq	%r15, %rcx
	orw	%ax, %dx
	movw	%dx, 126(%rsp)
	je	.Lhrdbfw_6470
	movabs	$4776141424326345728, %rax
	movq	%rax, 16(%r14)
.Lhrdbfw_6470:
	movl	$1, %eax
	movq	32(%rbp), %r9
	movl	$65537, 504(%r14)
	movw	%ax, 510(%r14)
	movabs	$-4294901757, %rax
	movq	%rax, 1024(%r14)
	movabs	$-279430572277761, %rax
	movq	%rax, 1032(%r14)
	movabs	$217303149039255552, %rax
	movq	%rax, 1040(%r14)
	movl	$1536, %eax
	movw	%ax, 1048(%r14)
	xorl	%eax, %eax
	movb	$0, 1050(%r14)
	.p2align 4,,10
.Lhrdbfw_6471:
	movzbl	(%r9,%rax), %edx
	movb	%dl, 1526(%r14,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.Lhrdbfw_6471
	cmpw	$0, 126(%rsp)
	movl	$352, %eax
	movl	$2560, 1536(%r14)
	movw	%r8w, 1548(%r14)
	movw	%ax, 1550(%r14)
	je	.Lhrdbfw_6472
	movl	$33555456, 1552(%r14)
.Lhrdbfw_6472:
	movl	$65538, 2040(%r14)
	movl	$2, %edi
	movw	%di, 2046(%r14)
	movzbl	(%rcx), %eax
	leaq	1536(%r14), %rdx
	movb	%al, 2048(%r14)
	leaq	1024(%r14), %rax
	.p2align 4,,10
.Lhrdbfw_6473:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_6473
	movzbl	48(%rbp), %eax
	movl	$3, %r10d
	testq	%rbx, %rbx
	movl	$1284, %r11d
	movw	%r10w, 1024(%r14)
	movq	$-256, 1027(%r14)
	movb	$-1, 1035(%r14)
	movb	%al, 1026(%r14)
	movabs	$297254136800346111, %rax
	movq	%rax, 1038(%r14)
	movw	%r11w, 1046(%r14)
	je	.Lhrdbfw_6474
	movq	%rbx, %rax
	movq	32(%rbp), %r11
	movq	%rsi, 40(%rbp)
	movl	$1536, %r8d
	leaq	512(%r14), %rcx
	salq	$10, %rax
	movq	%r13, 112(%rsp)
	movq	%r8, %r13
	addq	$1536, %rax
	movq	%rbx, 72(%rsp)
	movq	%rcx, %rbx
	movq	%rax, 80(%rsp)
	movq	$-10, %rax
	leaq	1048(%r14), %rdx
	subq	%r14, %rax
	movq	%r14, 104(%rsp)
	leaq	2560(%r14), %rdi
	movq	%r12, 64(%rsp)
	movq	%rsi, %r14
	movq	%r11, %r12
	movq	%rax, 96(%rsp)
	movq	%rdx, %rsi
.Lhrdbfw_6486:
	movzwl	30(%r14), %r8d
	leaq	-1024(%rdi), %rax
	movq	%rax, %rcx
	.p2align 4,,10
.Lhrdbfw_6475:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rax
	jne	.Lhrdbfw_6475
	movl	%r13d, %eax
	movb	$0, (%rsi)
	shrl	$8, %eax
	movb	$0, 2(%rsi)
	movb	%al, 1(%rsi)
	movq	96(%rsp), %rax
	movb	$0, 3(%rsi)
	addq	%rbx, %rax
	movq	%rax, 88(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_6476:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 1014(%rbx,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.Lhrdbfw_6476
	movzwl	%r8w, %edx
	xorl	%eax, %eax
	salq	$4, %rdx
	addq	%r15, %rdx
	.p2align 4,,10
.Lhrdbfw_6477:
	cmpb	$0, 64(%rdx,%rax)
	je	.Lhrdbfw_6478
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_6477
.Lhrdbfw_6478:
	movzwl	28(%r14), %r8d
	movb	%r8b, -1012(%rdi)
	shrw	$8, %r8w
	movb	%r8b, -1011(%rdi)
	movl	204(%r14), %r8d
	movl	200(%r14), %r9d
	movb	$0, -521(%rdi)
	movb	$96, -1010(%rdi)
	movb	$1, -1009(%rdi)
	testl	%r8d, %r8d
	setne	%r8b
	testl	%r9d, %r9d
	setne	%r9b
	xorl	%r9d, %r8d
	movb	%r8b, -522(%rdi)
	cmpw	$0, 126(%rsp)
	je	.Lhrdbfw_6480
	movb	$0, -1008(%rdi)
	movb	$4, -1007(%rdi)
	movb	$0, -1006(%rdi)
	movb	$2, -1005(%rdi)
.Lhrdbfw_6480:
	cmpl	$8, 128(%r14)
	je	.Lhrdbfw_6481
	xorl	%r8d, %r8d
	testq	%rax, %rax
	je	.Lhrdbfw_6577
	.p2align 4,,10
.Lhrdbfw_6482:
	movzbl	64(%rdx,%r8), %r9d
	movb	%r9b, 512(%rcx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rax
	jne	.Lhrdbfw_6482
	leal	1(%r8), %edx
	xorl	%eax, %eax
.Lhrdbfw_6483:
	movb	%dl, -520(%rdi)
	movb	%al, -519(%rdi)
	movb	%dl, -514(%rdi)
	movq	%r14, %rdx
	movb	%al, -513(%rdi)
	movb	$1, -518(%rdi)
	movb	$0, -517(%rdi)
	call	hrcdx_options.isra.17
	movzwl	28(%r14), %edx
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	ja	.Lhrdbfw_6485
	movl	16(%r15), %ecx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.Lhrdbfw_6485
	movq	112(%rsp), %rdx
	movq	152(%rsp), %r8
	subq	%r8, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbfw_6485
	movq	104(%rsp), %rcx
	movq	%r15, 32(%rsp)
	movq	%r14, %r9
	movq	%r13, %rdx
	movq	128(%rsp), %rax
	movq	%rax, 48(%rsp)
	movq	136(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	hrcdx_build_tree
	testq	%rax, %rax
	movq	%rax, 152(%rsp)
	je	.Lhrdbfw_6485
	cmpq	%rax, 112(%rsp)
	jb	.Lhrdbfw_6485
	addq	$208, %r14
	addq	$1024, %r13
	addq	$16, %r12
	subq	$10, %rbx
	addq	$5, %rsi
	addq	$1024, %rdi
	cmpq	80(%rsp), %r13
	jne	.Lhrdbfw_6486
	movzwl	88(%rsp), %edi
	imulw	$5, 48(%rbp), %ax
	movq	104(%rsp), %r14
	movq	72(%rsp), %rbx
	subl	%eax, %edi
	movq	40(%rbp), %rsi
	movq	64(%rsp), %r12
	movl	%edi, %eax
	subl	$24, %eax
	movw	%ax, 1036(%r14)
.Lhrdbfw_6579:
	leaq VirtualFree(%rip), %rax
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	136(%rsp), %rcx
	movq	%rax, 136(%rsp)
	call	*%rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	152(%rsp), %rdx
	movq	144(%rsp), %rax
	call	*%rax
	movq	152(%rsp), %rcx
	movq	%rax, %rdi
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	.Lhrdbfw_6581
	.p2align 4,,10
.Lhrdbfw_6489:
	movzbl	(%r14,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_6489
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%r14, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	16(%r15), %edx
	movq	%rdi, %rcx
	movl	48(%rbp), %r8d
	leaq	7(%rdx), %rax
	movq	%rdx, %r9
	shrq	$3, %rax
	leaq	(%rax,%rdx,8), %r13
	movq	152(%rsp), %rdx
	movq	%rdx, %rax
	shrq	$9, %rax
	addq	$7, %rax
	shrq	$3, %rax
	addq	%rax, %r13
	call	hrcdx_key_space
	imulq	%rbx, %r13
	addq	%rax, %r13
	cmpq	$67108864, %r13
	ja	.Lhrdbfw_6582
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%r13, %rdx
	movq	144(%rsp), %rax
	movl	$12288, %r8d
	call	*%rax
	testq	%rax, %rax
	movq	%rax, 144(%rsp)
	je	.Lhrdbfw_6583
	movq	152(%rsp), %rax
	movq	%r15, %rdx
	movq	%r12, %rcx
	movq	%rdi, 2040(%rsp)
	movq	%r13, 2064(%rsp)
	movq	%rax, 2056(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 2048(%rsp)
	movl	48(%rbp), %eax
	movl	%eax, 2032(%rsp)
	movl	56(%rbp), %eax
	movl	%eax, 2036(%rsp)
	call	hrntx_file_read_cdx
	testl	%eax, %eax
	jne	.Lhrdbfw_6492
	testq	%rbx, %rbx
	je	.Lhrdbfw_6498
	leaq	208(%r12), %rax
	xorl	%r15d, %r15d
	imulq	$208, %rbx, %r14
	movq	%rax, 128(%rsp)
	jmp	.Lhrdbfw_6497
	.p2align 4,,10
.Lhrdbfw_6496:
	addq	$208, %r15
	cmpq	%r14, %r15
	je	.Lhrdbfw_6498
.Lhrdbfw_6497:
	movl	200(%rsi,%r15), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_6496
	movq	128(%rsp), %rax
	movl	$1, %edx
	leaq	(%rax,%r15), %rcx
	call	hrntx_reverse_view
	jmp	.Lhrdbfw_6496
.Lhrdbfw_6485:
	movq	104(%rsp), %r14
.Lhrdbfw_6578:
	leaq VirtualFree(%rip), %rax
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	136(%rsp), %rcx
	movq	%rax, 136(%rsp)
	call	*%rax
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	$4, %eax
	jmp	.Lhrdbfw_6460
.Lhrdbfw_6498:
	movl	56(%rbp), %r9d
	leaq	1(%r9), %rax
	imulq	$208, %rax, %rax
	movq	160(%rsp,%rax), %rdx
	movq	168(%rsp,%rax), %rax
	movq	%rdx, 160(%rsp)
	imulq	$208, %r9, %rdx
	movq	%rax, 168(%rsp)
	movq	384(%rsp,%rdx), %rax
	movl	428(%rsp,%rdx), %ecx
	movq	%rax, 176(%rsp)
	movq	392(%rsp,%rdx), %rax
	testl	%ecx, %ecx
	movq	%rax, 184(%rsp)
	movzwl	400(%rsp,%rdx), %eax
	movw	%ax, 192(%rsp)
	movq	568(%rsp,%rdx), %rax
	movq	%rax, 360(%rsp)
	movl	496(%rsp,%rdx), %eax
	movl	%eax, 288(%rsp)
	movl	404(%rsp,%rdx), %eax
	movl	%eax, 196(%rsp)
	movq	408(%rsp,%rdx), %rax
	movq	%rax, 200(%rsp)
	movq	416(%rsp,%rdx), %rax
	movq	%rax, 208(%rsp)
	movq	424(%rsp,%rdx), %rax
	movq	%rax, 216(%rsp)
	je	.Lhrdbfw_6495
	leaq	64(%r12), %rax
	subl	$1, %ecx
	leaq	65(%r12,%rcx), %r8
	.p2align 4,,10
.Lhrdbfw_6501:
	movzbl	208(%rax,%rdx), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%r8, %rax
	jne	.Lhrdbfw_6501
.Lhrdbfw_6495:
	imulq	$208, %r9, %rax
	movq	504(%rsp,%rax), %rdx
	movl	516(%rsp,%rax), %ecx
	movq	%rdx, 296(%rsp)
	movq	512(%rsp,%rax), %rdx
	testl	%ecx, %ecx
	movq	%rdx, 304(%rsp)
	je	.Lhrdbfw_6500
	subl	$1, %ecx
	addq	%r12, %rax
	movq	%r12, %rdx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	6(%r12,%rcx,2), %r8
	.p2align 4,,10
.Lhrdbfw_6504:
	movzwl	360(%rax), %ecx
	addq	$6, %rdx
	addq	$6, %rax
	movw	%cx, 146(%rdx)
	movzbl	356(%rax), %ecx
	movb	%cl, 148(%rdx)
	movzbl	357(%rax), %ecx
	movb	%cl, 149(%rdx)
	movzbl	358(%rax), %ecx
	movb	%cl, 150(%rdx)
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_6504
.Lhrdbfw_6500:
	movq	16(%rbp), %rax
	movq	1912(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6503
	call CloseHandle
	movq	16(%rbp), %rax
	movq	$0, 1912(%rax)
.Lhrdbfw_6503:
	movq	16(%rbp), %rax
	movq	1880(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6505
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	136(%rsp), %rax
	call	*%rax
.Lhrdbfw_6505:
	movq	16(%rbp), %rax
	movq	1888(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6506
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	136(%rsp), %rax
	call	*%rax
.Lhrdbfw_6506:
	movq	16(%rbp), %rax
	testq	%rbx, %rbx
	movq	152(%rsp), %rsi
	movq	%rdi, 1880(%rax)
	movq	%rsi, 1896(%rax)
	movq	144(%rsp), %rsi
	movq	%r13, 1904(%rax)
	movl	$1, 1920(%rax)
	movq	%rsi, 1888(%rax)
	movl	48(%rbp), %esi
	movl	%esi, 1872(%rax)
	movl	56(%rbp), %esi
	movl	%esi, 1876(%rax)
	je	.Lhrdbfw_6516
	movq	16(%rbp), %rcx
	imulq	$208, %rbx, %rbx
	movq	%r12, %r8
	xorl	%r10d, %r10d
	leaq	366(%rcx), %r11
	.p2align 4,,10
.Lhrdbfw_6515:
	movq	208(%r8), %rax
	movl	268(%r8), %edx
	movq	%rax, 208(%rcx)
	movq	216(%r8), %rax
	movl	%edx, 268(%rcx)
	leal	-1(%rdx), %r9d
	movq	%rax, 216(%rcx)
	movq	224(%r8), %rax
	movq	%rax, 224(%rcx)
	movl	232(%r8), %eax
	movl	%eax, 232(%rcx)
	movzwl	236(%r8), %eax
	movw	%ax, 236(%rcx)
	movzwl	238(%r8), %eax
	movw	%ax, 238(%rcx)
	movzwl	240(%r8), %eax
	movw	%ax, 240(%rcx)
	movl	412(%r8), %eax
	movl	%eax, 412(%rcx)
	movl	408(%r8), %eax
	movl	%eax, 408(%rcx)
	movl	336(%r8), %eax
	movl	%eax, 336(%rcx)
	movl	244(%r8), %eax
	movl	%eax, 244(%rcx)
	movl	248(%r8), %eax
	movl	%eax, 248(%rcx)
	movl	252(%r8), %eax
	movl	%eax, 252(%rcx)
	movq	256(%r8), %rax
	movq	%rax, 256(%rcx)
	movl	264(%r8), %eax
	movl	%eax, 264(%rcx)
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_6513
	jmp	.Lhrdbfw_6514
	.p2align 4,,10
.Lhrdbfw_6532:
	movq	%rdx, %rax
.Lhrdbfw_6513:
	movzbl	272(%r8,%rax), %edx
	cmpq	%rax, %r9
	movb	%dl, 272(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_6532
.Lhrdbfw_6514:
	movq	344(%r8), %rax
	movl	356(%r8), %edx
	movq	%rax, 344(%rcx)
	movl	352(%r8), %eax
	testl	%edx, %edx
	movl	%edx, 356(%rcx)
	movl	%eax, 352(%rcx)
	je	.Lhrdbfw_6512
	leaq	(%r11,%r10), %r9
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%r9,%rdx,2), %rsi
	movq	%r8, %rdx
	leaq	360(%rcx), %rax
	.p2align 4,,10
.Lhrdbfw_6517:
	movzwl	360(%rdx), %r9d
	addq	$6, %rax
	addq	$6, %rdx
	movw	%r9w, -6(%rax)
	movzbl	356(%rdx), %r9d
	movb	%r9b, -4(%rax)
	movzbl	357(%rdx), %r9d
	movb	%r9b, -3(%rax)
	movzbl	358(%rdx), %r9d
	movb	%r9b, -2(%rax)
	cmpq	%rax, %rsi
	jne	.Lhrdbfw_6517
.Lhrdbfw_6512:
	addq	$208, %r10
	addq	$208, %r8
	addq	$208, %rcx
	cmpq	%rbx, %r10
	jne	.Lhrdbfw_6515
.Lhrdbfw_6516:
	movq	16(%rbp), %rsi
	movq	160(%rsp), %rax
	movl	196(%rsp), %edx
	movq	%rax, (%rsi)
	movq	168(%rsp), %rax
	movl	%edx, 36(%rsi)
	movq	200(%rsp), %rdx
	movq	%rax, 8(%rsi)
	movq	176(%rsp), %rax
	movq	%rdx, 40(%rsi)
	movq	208(%rsp), %rdx
	movq	%rax, 16(%rsi)
	movq	184(%rsp), %rax
	movq	%rdx, 48(%rsi)
	movq	216(%rsp), %rdx
	movq	%rax, 24(%rsi)
	movzwl	192(%rsp), %eax
	movq	%rdx, 56(%rsi)
	movw	%ax, 32(%rsi)
	movq	360(%rsp), %rax
	movq	%rax, 200(%rsi)
	movl	288(%rsp), %eax
	movl	%eax, 128(%rsi)
	movl	220(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_6509
	movq	16(%rbp), %r8
	leal	-1(%rax), %ecx
	movl	$64, %eax
	addq	$65, %rcx
	.p2align 4,,10
.Lhrdbfw_6520:
	movzbl	(%rax,%r12), %edx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_6520
.Lhrdbfw_6509:
	movq	296(%rsp), %rax
	movq	16(%rbp), %rsi
	movl	308(%rsp), %ecx
	movq	%rax, 136(%rsi)
	movq	304(%rsp), %rax
	testl	%ecx, %ecx
	movq	%rax, 144(%rsi)
	je	.Lhrdbfw_6519
	movq	16(%rbp), %rax
	subl	$1, %ecx
	movq	%r12, %rdx
	movq	16(%rbp), %rsi
	leaq	(%rcx,%rcx,2), %rcx
	addq	$152, %rax
	leaq	158(%rsi,%rcx,2), %r8
	.p2align 4,,10
.Lhrdbfw_6521:
	movzwl	152(%rdx), %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%cx, -6(%rax)
	movzbl	148(%rdx), %ecx
	movb	%cl, -4(%rax)
	movzbl	149(%rdx), %ecx
	movb	%cl, -3(%rax)
	movzbl	150(%rdx), %ecx
	movb	%cl, -2(%rax)
	cmpq	%rax, %r8
	jne	.Lhrdbfw_6521
.Lhrdbfw_6519:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6460
.Lhrdbfw_6474:
	movzwl	48(%rbp), %eax
	movb	$1, 1037(%r14)
	leal	(%rax,%rax,4), %edx
	movl	$488, %eax
	subl	%edx, %eax
	movb	%al, 1036(%r14)
	jmp	.Lhrdbfw_6579
.Lhrdbfw_6481:
	movl	144(%r14), %edx
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	je	.Lhrdbfw_6530
	.p2align 4,,10
.Lhrdbfw_6484:
	movq	136(%r14), %rax
	movzbl	(%rax,%r8), %eax
	movb	%al, 512(%rcx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_6484
	leal	1(%r8), %eax
	movl	%eax, %edx
	movzbl	%ah, %eax
	jmp	.Lhrdbfw_6483
.Lhrdbfw_6528:
	movl	$8, %eax
	jmp	.Lhrdbfw_6460
.Lhrdbfw_6582:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	$4, %eax
	jmp	.Lhrdbfw_6460
.Lhrdbfw_6530:
	xorl	%eax, %eax
.Lhrdbfw_6577:
	movl	$1, %edx
	jmp	.Lhrdbfw_6483
.Lhrdbfw_6580:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	call VirtualFree
	movl	$8, %eax
	jmp	.Lhrdbfw_6460
.Lhrdbfw_6492:
	movq	136(%rsp), %rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	movq	%rbx, %rax
	call	*%rax
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rbx, %rax
	movq	144(%rsp), %rcx
	call	*%rax
	movl	$1, %eax
	jmp	.Lhrdbfw_6460
.Lhrdbfw_6583:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	$8, %eax
	jmp	.Lhrdbfw_6460
.Lhrdbfw_6581:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	$8, %eax
	jmp	.Lhrdbfw_6460
	.section .rdata,"dr"
.Lhrdbfw_C219:

.byte 46,104,114,45,108,97,115,116,0
	.align 8
.Lhrdbfw_C220:

.byte 104,98,99,58,32,67,68,88,32,114,101,116,105,114,101,109,101,110,116,32,114,111,108,108,98,97,99,107,32,102,97,105,108,101,100,59,32,98,97,99,107,117,112,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbfw_C221:

.byte 104,98,99,58,32,67,68,88,32,114,101,116,105,114,101,109,101,110,116,32,104,101,97,100,101,114,32,114,111,108,108,98,97,99,107,32,102,97,105,108,101,100,59,32,105,110,100,101,120,32,114,101,115,116,111,114,101,100,10,0
	.align 8
.Lhrdbfw_C222:

.byte 104,98,99,58,32,114,101,116,105,114,101,100,32,67,68,88,32,115,110,97,112,115,104,111,116,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C223:

.byte 104,98,99,58,32,114,101,116,105,114,101,100,32,105,110,100,101,120,32,115,110,97,112,115,104,111,116,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_orddestroy_internal:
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
	subq	$3136, %rsp
	movl	hrdbf_callback_mode(%rip), %r12d
	movl	hrdbf_wa_cur(%rip), %eax
	testl	%r12d, %r12d
	jne	.Lhrdbfw_6739
	leaq	hrdbf_wa_tab(%rip), %rdi
	movl	%eax, %r15d
	imulq	$126432, %r15, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_6647
	movl	34028(%rax), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_6647
	movl	121876(%rax), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_6647
	movq	%rcx, %rsi
	movl	119512(%rax), %ecx
	movq	%rdx, %rbx
	testl	%ecx, %ecx
	je	.Lhrdbfw_6740
	leaq	-1(%rdx), %rax
	cmpq	$9, %rax
	ja	.Lhrdbfw_6647
.Lhrdbfw_6666:
	cmpq	$255, %r9
	ja	.Lhrdbfw_6647
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_6591:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbfw_6647
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.Lhrdbfw_6591
	testq	%r9, %r9
	je	.Lhrdbfw_6667
	movzbl	(%r8), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_6647
	leaq	400(%rsp), %r10
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6593
	.p2align 4,,10
.Lhrdbfw_6594:
	movzbl	1(%r8,%rax), %edx
	movq	%r11, %rax
	testb	%dl, %dl
	je	.Lhrdbfw_6647
.Lhrdbfw_6593:
	leaq	1(%rax), %r11
	movb	%dl, (%r10,%rax)
	cmpq	%r11, %r9
	jne	.Lhrdbfw_6594
	movq	%r11, %r13
	xorl	%r14d, %r14d
	xorl	%edx, %edx
	jmp	.Lhrdbfw_6596
	.p2align 4,,10
.Lhrdbfw_6742:
	cmpb	$92, %r8b
	je	.Lhrdbfw_6668
	cmpb	$46, %r8b
	cmove	%rdx, %r13
.Lhrdbfw_6595:
	cmpq	%rax, %rdx
	je	.Lhrdbfw_6741
	movq	%r9, %rdx
.Lhrdbfw_6596:
	movzbl	(%r10,%rdx), %r8d
	leaq	1(%rdx), %r9
	cmpb	$47, %r8b
	jne	.Lhrdbfw_6742
.Lhrdbfw_6668:
	movq	%r11, %r13
	movq	%r9, %r14
	jmp	.Lhrdbfw_6595
.Lhrdbfw_6744:
	cmpl	$1, 72(%rsp)
	movl	60(%rsp), %r12d
	movq	48(%rsp), %r15
	jne	.Lhrdbfw_6647
	movl	68(%rsp), %r14d
	movq	80(%rsp), %rsi
	movl	48(%rbp), %r9d
	imulq	$1928, %r14, %rbx
	leaq	34208(%rbx,%rsi), %r13
	addq	%rdi, %r13
	testl	%r9d, %r9d
	je	.Lhrdbfw_6609
	movl	1924(%r13), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_6678
	cmpl	$1, 1872(%r13)
	jne	.Lhrdbfw_6647
.Lhrdbfw_6678:
	movl	68(%rsp), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_6647
	imulq	$126432, %r15, %rdx
	movq	80(%rsp), %rsi
	leaq	119784(%rdi,%rsi), %rsi
	addq	%rdi, %rdx
	movl	121864(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_6611
	subl	$1, %ecx
	jne	.Lhrdbfw_6647
	subl	$1, %eax
	jne	.Lhrdbfw_6647
	movq	32960(%rdx), %rax
	movzbl	28(%rax), %ebx
	testb	$1, %bl
	je	.Lhrdbfw_6647
	cmpl	$0, 36128(%rdx)
	jne	.Lhrdbfw_6647
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_6672
	leaq	672(%rsp), %r8
	xorl	%edx, %edx
	jmp	.Lhrdbfw_6618
	.p2align 4,,10
.Lhrdbfw_6743:
	cmpq	$259, %rax
	movq	%rax, %rdx
	je	.Lhrdbfw_6647
.Lhrdbfw_6618:
	movb	%cl, (%r8,%rdx)
	movzbl	1(%rsi,%rdx), %ecx
	leaq	1(%rdx), %rax
	testb	%cl, %cl
	jne	.Lhrdbfw_6743
	addq	$10, %rdx
	cmpq	$260, %rdx
	jbe	.Lhrdbfw_6616
	.p2align 4,,10
.Lhrdbfw_6647:
	xorl	%eax, %eax
.Lhrdbfw_6584:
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
.Lhrdbfw_6740:
	movl	48(%rbp), %r14d
	testl	%r14d, %r14d
	je	.Lhrdbfw_6647
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	jbe	.Lhrdbfw_6666
	jmp	.Lhrdbfw_6647
.Lhrdbfw_6741:
	cmpq	%r11, %r14
	je	.Lhrdbfw_6647
	cmpq	%r13, %r14
	je	.Lhrdbfw_6647
	cmpq	%r11, %r13
	jne	.Lhrdbfw_6592
	movb	$46, 400(%rsp,%r11)
	leaq	5(%rdx), %r11
	cmpl	$1, %ecx
	sbbl	%r8d, %r8d
	movb	$120, 404(%rsp,%rdx)
	andl	$11, %r8d
	addl	$99, %r8d
	cmpl	$1, %ecx
	sbbl	%eax, %eax
	movb	%r8b, 402(%rsp,%rdx)
	andl	$16, %eax
	addl	$100, %eax
	movb	%al, 403(%rsp,%rdx)
.Lhrdbfw_6592:
	movb	$0, 400(%rsp,%r11)
	imulq	$126432, %r15, %rcx
	leaq	(%rdi,%rcx), %rax
	movq	%rcx, 80(%rsp)
	movl	119268(%rax), %r13d
	testl	%r13d, %r13d
	je	.Lhrdbfw_6647
	movl	$0, 72(%rsp)
	leaq	128(%rsp), %r14
	xorl	%r13d, %r13d
	movl	$0, 64(%rsp)
	movl	$0, 68(%rsp)
	movq	%rcx, 88(%rsp)
	movq	%rax, 104(%rsp)
	movq	%r11, 96(%rsp)
	movl	%r12d, 60(%rsp)
	movq	%r15, 48(%rsp)
	jmp	.Lhrdbfw_6608
	.p2align 4,,10
.Lhrdbfw_6599:
	movq	104(%rsp), %rax
	addl	$1, %r13d
	movl	119268(%rax), %eax
	cmpl	%r13d, %eax
	jbe	.Lhrdbfw_6744
.Lhrdbfw_6608:
	cmpq	$0, 96(%rsp)
	jne	.Lhrdbfw_6745
.Lhrdbfw_6598:
	movl	%r13d, %eax
	movq	88(%rsp), %rcx
	imulq	$1928, %rax, %rax
	leaq	(%rax,%rcx), %rdx
	movl	48(%rbp), %ecx
	orl	36132(%rdi,%rdx), %ecx
	je	.Lhrdbfw_6599
	movq	80(%rsp), %rcx
	xorl	%r15d, %r15d
	leaq	34208(%rcx,%rax), %r12
	addq	%rdi, %r12
	jmp	.Lhrdbfw_6600
	.p2align 4,,10
.Lhrdbfw_6601:
	addl	$1, %r15d
.Lhrdbfw_6600:
	movl	1924(%r12), %r10d
	movl	$1, %eax
	testl	%r10d, %r10d
	cmovne	1872(%r12), %eax
	cmpl	%eax, %r15d
	jnb	.Lhrdbfw_6599
	movl	%r15d, %edx
	movq	%r14, %r8
	movl	%r13d, %ecx
	call	hrdbf_app_order_name
	xorl	%edx, %edx
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_6601
	.p2align 4,,10
.Lhrdbfw_6602:
	movzbl	(%rsi,%rdx), %eax
	leal	-97(%rax), %r8d
	leal	-32(%rax), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %eax
	cmpb	%al, (%r14,%rdx)
	jne	.Lhrdbfw_6603
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	ja	.Lhrdbfw_6602
.Lhrdbfw_6603:
	cmpq	%rdx, %rbx
	jne	.Lhrdbfw_6601
	addl	$1, 72(%rsp)
	movl	%r15d, 64(%rsp)
	movl	%r13d, 68(%rsp)
	jmp	.Lhrdbfw_6601
	.p2align 4,,10
.Lhrdbfw_6745:
	leaq	400(%rsp), %rcx
	call	hrdbf_app_find_bag
	cmpl	%r13d, %eax
	je	.Lhrdbfw_6598
	jmp	.Lhrdbfw_6599
.Lhrdbfw_6609:
	movq	88(%rsp), %rax
	addq	%rbx, %rax
	addq	%rdi, %rax
	cmpl	$1, 36080(%rax)
	jbe	.Lhrdbfw_6647
	movq	104(%rsp), %rsi
	movl	68(%rsp), %ecx
	cmpl	%ecx, 119264(%rsi)
	je	.Lhrdbfw_6746
.Lhrdbfw_6645:
	imulq	$126432, %r15, %rax
	imulq	$1928, %r14, %rsi
	leaq	944(%rsp), %r8
	movq	%r8, 88(%rsp)
	addq	%rax, %rsi
	addq	%rdi, %rsi
	movq	36104(%rsi), %rdx
	movq	36088(%rsi), %rcx
	call	hrcdx_directory
	cmpl	36080(%rsi), %eax
	movl	%eax, 96(%rsp)
	jne	.Lhrdbfw_6647
	movl	96(%rsp), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_6647
	movl	64(%rsp), %ecx
	cmpl	%eax, %ecx
	jnb	.Lhrdbfw_6647
	movl	36084(%rsi), %eax
	cmpl	%eax, %ecx
	movl	%eax, %edx
	sbbl	$0, %edx
	cmpl	%eax, %ecx
	movl	$0, %eax
	cmovne	%edx, %eax
	xorl	%esi, %esi
	movl	%eax, 60(%rsp)
	movq	80(%rsp), %rax
	leaq	(%rbx,%rax), %rdx
	movq	88(%rsp), %rax
	xorl	%ebx, %ebx
	addq	%rdi, %rdx
	leaq	10(%rax), %r11
	leaq	1472(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	1478(%rsp), %rax
	movq	%rax, 72(%rsp)
.Lhrdbfw_6660:
	cmpl	%esi, 64(%rsp)
	je	.Lhrdbfw_6650
	cmpl	%esi, %r12d
	jne	.Lhrdbfw_6651
	movl	%r12d, %r9d
.Lhrdbfw_6655:
	imulq	$208, %r9, %rcx
	movq	34416(%rdx), %rax
	movq	%rax, 1472(%rsp,%rcx)
	movq	34424(%rdx), %rax
	movq	%rax, 1480(%rsp,%rcx)
	movq	34432(%rdx), %rax
	movq	%rax, 1488(%rsp,%rcx)
	movl	34440(%rdx), %eax
	movl	%eax, 1496(%rsp,%rcx)
	movzwl	34444(%rdx), %eax
	movw	%ax, 1500(%rsp,%rcx)
	movzwl	34446(%rdx), %eax
	movw	%ax, 1502(%rsp,%rcx)
	movzwl	34448(%rdx), %eax
	movw	%ax, 1504(%rsp,%rcx)
	movl	34620(%rdx), %eax
	movl	%eax, 1676(%rsp,%rcx)
	movl	34616(%rdx), %eax
	movl	%eax, 1672(%rsp,%rcx)
	movl	34544(%rdx), %eax
	movl	%eax, 1600(%rsp,%rcx)
	movl	34452(%rdx), %eax
	movl	%eax, 1508(%rsp,%rcx)
	movl	34456(%rdx), %eax
	movl	%eax, 1512(%rsp,%rcx)
	movl	34460(%rdx), %eax
	movl	%eax, 1516(%rsp,%rcx)
	movq	34464(%rdx), %rax
	movq	%rax, 1520(%rsp,%rcx)
	movl	34472(%rdx), %eax
	movl	%eax, 1528(%rsp,%rcx)
	movl	34476(%rdx), %eax
	testl	%eax, %eax
	movl	%eax, 1532(%rsp,%rcx)
	je	.Lhrdbfw_6653
	leal	-1(%rax), %r10d
	addq	104(%rsp), %rcx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6658
	.p2align 4,,10
.Lhrdbfw_6675:
	movq	%r8, %rax
.Lhrdbfw_6658:
	movzbl	34480(%rdx,%rax), %r8d
	cmpq	%r10, %rax
	movb	%r8b, 64(%rcx,%rax)
	leaq	1(%rax), %r8
	jne	.Lhrdbfw_6675
.Lhrdbfw_6653:
	imulq	$208, %r9, %r9
	movq	34552(%rdx), %rax
	movl	34564(%rdx), %ecx
	movq	%rax, 1608(%rsp,%r9)
	movl	34560(%rdx), %eax
	testl	%ecx, %ecx
	movl	%ecx, 1620(%rsp,%r9)
	movl	%eax, 1616(%rsp,%r9)
	je	.Lhrdbfw_6657
	movq	104(%rsp), %rax
	subl	$1, %ecx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%r9, %rax
	addq	72(%rsp), %r9
	leaq	(%r9,%rcx,2), %r9
	movq	%rdx, %rcx
	.p2align 4,,10
.Lhrdbfw_6659:
	movzwl	34568(%rcx), %r8d
	addq	$6, %rax
	addq	$6, %rcx
	movw	%r8w, 146(%rax)
	movzbl	34564(%rcx), %r8d
	movb	%r8b, 148(%rax)
	movzbl	34565(%rcx), %r8d
	movb	%r8b, 149(%rax)
	movzbl	34566(%rcx), %r8d
	movb	%r8b, 150(%rax)
	cmpq	%rax, %r9
	jne	.Lhrdbfw_6659
.Lhrdbfw_6657:
	addl	$1, %r12d
.Lhrdbfw_6650:
	addl	$1, %esi
	addq	$208, %rdx
	subq	$16, %rbx
	addq	$16, %r11
	cmpl	%esi, 96(%rsp)
	jne	.Lhrdbfw_6660
	movl	60(%rsp), %eax
	movq	%r13, %rcx
	movq	80(%rsp), %rdx
	movq	104(%rsp), %r9
	movq	88(%rsp), %r8
	movl	%eax, 40(%rsp)
	movl	96(%rsp), %eax
	addq	%rdi, %rdx
	subl	$1, %eax
	movl	%eax, 32(%rsp)
	call	hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.Lhrdbfw_6647
	movl	hrdbf_wa_cur(%rip), %r9d
	imulq	$1928, %r14, %r11
	imulq	$126432, %r15, %r10
	movl	64(%rsp), %esi
	imulq	$8704, %r14, %rax
	imulq	$126432, %r9, %rdx
	addq	%r10, %r11
	addq	%rdi, %r11
	leaq	49632(%rdx,%rax), %r8
	.p2align 4,,10
.Lhrdbfw_6662:
	movl	36080(%r11), %eax
	cmpl	%esi, %eax
	jbe	.Lhrdbfw_6747
	leal	1(%rsi), %eax
	movl	%esi, %edx
	imulq	$1088, %rdx, %rdx
	movq	%rax, %rsi
	imulq	$1088, %rax, %rax
	addq	%r8, %rdx
	addq	%r8, %rax
	addq	%rdi, %rdx
	addq	%rdi, %rax
	leaq	1088(%rax), %rbx
	.p2align 4,,10
.Lhrdbfw_6663:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	cmpq	%rbx, %rax
	jne	.Lhrdbfw_6663
	jmp	.Lhrdbfw_6662
.Lhrdbfw_6651:
	leaq	-10(%r11), %rax
	movl	%r12d, %r9d
	movq	%r9, %r8
	salq	$4, %r8
	.p2align 4,,10
.Lhrdbfw_6654:
	movzbl	(%rax), %r10d
	leaq	(%rax,%rbx), %rcx
	addq	$1, %rax
	cmpq	%r11, %rax
	movb	%r10b, (%rcx,%r8)
	jne	.Lhrdbfw_6654
	jmp	.Lhrdbfw_6655
.Lhrdbfw_6667:
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_6592
.Lhrdbfw_6747:
	imulq	$1088, %rax, %rax
	imulq	$126432, %r9, %r9
	imulq	$8704, %r14, %r14
	addq	%r9, %rax
	addq	%r14, %rax
	addq	%rdi, %rax
	movl	$0, 49648(%rax)
	movl	$0, 50192(%rax)
	movl	48(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_6665
	leaq	hrdbf_wa_tab+119280(%rip), %rax
	movq	$0, 4(%rax,%r9)
	movl	$1, %eax
	jmp	.Lhrdbfw_6584
.Lhrdbfw_6746:
	movl	119284(%rsi), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_6645
	movl	64(%rsp), %esi
	cmpl	%esi, 36084(%rax)
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 48(%rbp)
	jmp	.Lhrdbfw_6645
.Lhrdbfw_6665:
	addq	%rdi, %r9
	movl	68(%rsp), %esi
	movl	$1, %eax
	cmpl	%esi, 119264(%r9)
	jne	.Lhrdbfw_6584
	cmpl	$0, 119284(%r9)
	je	.Lhrdbfw_6584
	movq	24(%rdi,%r10), %rcx
	movq	%rax, 104(%rsp)
	call	hrdbf_app_cursor_replant
	movq	104(%rsp), %rax
	jmp	.Lhrdbfw_6584
.Lhrdbfw_6611:
	subl	$1, %eax
	jne	.Lhrdbfw_6647
	cmpl	$0, 36128(%rdx)
	jne	.Lhrdbfw_6647
	cmpq	$0, 36088(%rdx)
	je	.Lhrdbfw_6647
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_6673
	leaq	672(%rsp), %r8
	xorl	%edx, %edx
	jmp	.Lhrdbfw_6638
	.p2align 4,,10
.Lhrdbfw_6748:
	cmpq	$259, %rax
	movq	%rax, %rdx
	je	.Lhrdbfw_6647
.Lhrdbfw_6638:
	movb	%cl, (%r8,%rdx)
	movzbl	1(%rsi,%rdx), %ecx
	leaq	1(%rdx), %rax
	testb	%cl, %cl
	jne	.Lhrdbfw_6748
	addq	$10, %rdx
	cmpq	$260, %rdx
	ja	.Lhrdbfw_6647
.Lhrdbfw_6636:
	leaq	.Lhrdbfw_C219(%rip), %rdx
	subq	%rax, %rdx
	jmp	.Lhrdbfw_6639
.Lhrdbfw_6640:
	movb	%cl, 672(%rsp,%rax)
	addq	$1, %rax
.Lhrdbfw_6639:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_6640
	leaq	1912(%r13), %rcx
	movq	%rsi, %rdx
	movb	$0, 672(%rsp,%rax)
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.Lhrdbfw_6647
	leaq	944(%rsp), %rbx
	movq	%rsi, %rcx
	movq	%rbx, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_6647
	leaq	1472(%rsp), %rsi
	leaq	672(%rsp), %rcx
	movq	%rsi, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_6647
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call MoveFileW
	testl	%eax, %eax
	je	.Lhrdbfw_6647
	movq	%r13, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_6749
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$8, %ecx
	imulq	$126432, %rax, %rdx
	addq	%rdi, %rdx
.Lhrdbfw_6644:
	movl	$0, 49648(%rdx)
	addq	$1088, %rdx
	movl	$0, 49104(%rdx)
	subl	$1, %ecx
	jne	.Lhrdbfw_6644
	imulq	$126432, %rax, %rax
	addq	%rax, %rdi
	movb	$0, 119784(%rdi)
.Lhrdbfw_6738:
	leaq	hrdbf_wa_tab+119264(%rip), %rdx
	movq	$0, (%rdx,%rax)
	movq	$0, 119272(%rdi)
	movq	$0, 20(%rdx,%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_6584
.Lhrdbfw_6739:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6673:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6636
.Lhrdbfw_6672:
	xorl	%eax, %eax
.Lhrdbfw_6616:
	leaq	.Lhrdbfw_C219(%rip), %rdx
	subq	%rax, %rdx
	jmp	.Lhrdbfw_6619
.Lhrdbfw_6620:
	movb	%cl, 672(%rsp,%rax)
	addq	$1, %rax
.Lhrdbfw_6619:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_6620
	movb	$0, 672(%rsp,%rax)
	leaq	944(%rsp), %rax
	movq	%rsi, %rcx
	movq	%rax, %rdx
	movq	%rax, 88(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_6647
	leaq	1472(%rsp), %rax
	leaq	672(%rsp), %rcx
	movq	%rax, %rdx
	movq	%rax, 104(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_6647
	cmpq	$0, 1880(%r13)
	je	.Lhrdbfw_6623
	leaq	1912(%r13), %rcx
	movq	%rsi, %rdx
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.Lhrdbfw_6647
.Lhrdbfw_6623:
	movq	104(%rsp), %rdx
	movq	88(%rsp), %rcx
	leaq MoveFileW(%rip), %r14
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_6647
	movl	hrdbf_wa_cur(%rip), %eax
	movl	%ebx, %esi
	movl	$28, %edx
	movl	$1, %r9d
	leaq	127(%rsp), %r12
	andl	$-2, %esi
	movq	%r12, %r8
	movb	%sil, 127(%rsp)
	imulq	$126432, %rax, %rax
	movq	34040(%rdi,%rax), %rcx
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	jne	.Lhrdbfw_6627
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movq	34040(%rdi,%rax), %rcx
	call FlushFileBuffers
	testl	%eax, %eax
	jne	.Lhrdbfw_6750
.Lhrdbfw_6627:
	movq	88(%rsp), %rdx
	movq	104(%rsp), %rcx
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_6751
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, %r9d
	movq	%r12, %r8
	movb	%bl, 127(%rsp)
	movl	$28, %edx
	imulq	$126432, %rax, %rax
	movq	34040(%rdi,%rax), %rcx
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	jne	.Lhrdbfw_6630
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movq	34040(%rdi,%rax), %rcx
	call FlushFileBuffers
	testl	%eax, %eax
	jne	.Lhrdbfw_6647
.Lhrdbfw_6630:
	leaq	.Lhrdbfw_C221(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6751:
	leaq	.Lhrdbfw_C220(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6750:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%r13, %rcx
	imulq	$126432, %rax, %rax
	movq	32960(%rdi,%rax), %rax
	movb	%sil, 28(%rax)
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_6752
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$8, %ecx
	imulq	$126432, %rax, %rdx
	addq	%rdi, %rdx
.Lhrdbfw_6632:
	movl	$0, 49648(%rdx)
	addq	$1088, %rdx
	movl	$0, 49104(%rdx)
	subl	$1, %ecx
	jne	.Lhrdbfw_6632
	imulq	$126432, %rax, %rax
	addq	%rax, %rdi
	movb	$0, 119784(%rdi)
	movl	$0, 121864(%rdi)
	jmp	.Lhrdbfw_6738
.Lhrdbfw_6749:
	leaq	.Lhrdbfw_C223(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6752:
	leaq	.Lhrdbfw_C222(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
hrntx_file_cdx_membership:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	movl	%r9d, %r14d
	pushq	%r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rdi
	movl	%r8d, %edi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$1856, %rsp
	movq	1896(%rcx), %rdx
	movq	1880(%rcx), %rcx
	leaq	64(%rsp), %rsi
	movq	%rsi, %r8
	call	hrcdx_directory
	testl	%eax, %eax
	je	.Lhrdbfw_6756
	cmpl	%eax, 1872(%rbx)
	movl	%eax, %r13d
	jne	.Lhrdbfw_6756
	cmpl	%edi, %eax
	jbe	.Lhrdbfw_6756
	testl	%r14d, %r14d
	je	.Lhrdbfw_6756
	cmpl	%r14d, 16(%r12)
	jb	.Lhrdbfw_6756
	leal	-1(%r13), %r15d
	imulq	$208, %r15, %r15
	leaq	192(%rsp), %rdx
	leaq	400(%rsp), %r8
	movq	%rdx, 56(%rsp)
	movq	%rdx, %rax
	leaq	208(%rbx), %r10
	addq	%r8, %r15
	.p2align 4,,10
.Lhrdbfw_6764:
	cmpl	$1, %r13d
	movq	%r10, %rdx
	cmove	%rbx, %rdx
	movq	(%rdx), %rcx
	movl	60(%rdx), %r9d
	movq	%rcx, (%rax)
	movq	8(%rdx), %rcx
	movl	%r9d, 60(%rax)
	leal	-1(%r9), %r11d
	movq	%rcx, 8(%rax)
	movq	16(%rdx), %rcx
	movq	%rcx, 16(%rax)
	movl	24(%rdx), %ecx
	movl	%ecx, 24(%rax)
	movzwl	28(%rdx), %ecx
	movw	%cx, 28(%rax)
	movzwl	30(%rdx), %ecx
	movw	%cx, 30(%rax)
	movzwl	32(%rdx), %ecx
	movw	%cx, 32(%rax)
	movl	204(%rdx), %ecx
	movl	%ecx, 204(%rax)
	movl	200(%rdx), %ecx
	movl	%ecx, 200(%rax)
	movl	128(%rdx), %ecx
	movl	%ecx, 128(%rax)
	movl	36(%rdx), %ecx
	movl	%ecx, 36(%rax)
	movl	40(%rdx), %ecx
	movl	%ecx, 40(%rax)
	movl	44(%rdx), %ecx
	movl	%ecx, 44(%rax)
	movq	48(%rdx), %rcx
	movq	%rcx, 48(%rax)
	movl	56(%rdx), %ecx
	movl	%ecx, 56(%rax)
	xorl	%ecx, %ecx
	testl	%r9d, %r9d
	jne	.Lhrdbfw_6762
	jmp	.Lhrdbfw_6763
	.p2align 4,,10
.Lhrdbfw_6775:
	movq	%r9, %rcx
.Lhrdbfw_6762:
	movzbl	64(%rdx,%rcx), %r9d
	cmpq	%r11, %rcx
	movb	%r9b, 64(%rax,%rcx)
	leaq	1(%rcx), %r9
	jne	.Lhrdbfw_6775
.Lhrdbfw_6763:
	movq	136(%rdx), %rcx
	movl	148(%rdx), %r9d
	movq	%rcx, 136(%rax)
	movl	144(%rdx), %ecx
	testl	%r9d, %r9d
	movl	%r9d, 148(%rax)
	movl	%ecx, 144(%rax)
	je	.Lhrdbfw_6761
	leaq	152(%rdx), %rcx
	subl	$1, %r9d
	leaq	(%r9,%r9,2), %r9
	leaq	158(%rdx,%r9,2), %rdx
	.p2align 4,,10
.Lhrdbfw_6766:
	movzwl	(%rcx), %r9d
	addq	$6, %rcx
	addq	$6, %rax
	movw	%r9w, 146(%rax)
	movzbl	-4(%rcx), %r9d
	movb	%r9b, 148(%rax)
	movzbl	-3(%rcx), %r9d
	movb	%r9b, 149(%rax)
	movzbl	-2(%rcx), %r9d
	movb	%r9b, 150(%rax)
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_6766
.Lhrdbfw_6761:
	addq	$208, %r10
	cmpq	%r15, %r8
	movq	%r8, %rax
	je	.Lhrdbfw_6792
	addq	$208, %r8
	jmp	.Lhrdbfw_6764
	.p2align 4,,10
.Lhrdbfw_6792:
	imulq	$208, %rdi, %rax
	leaq	1856(%rsp), %rdx
	movl	232(%rsp,%rax), %r8d
	addq	%rax, %rdx
	testl	%r8d, %r8d
	je	.Lhrdbfw_6756
	movl	216(%rsp,%rax), %r8d
	movzbl	48(%rbp), %r9d
	andl	$1, %r9d
	testl	%r8d, %r8d
	je	.Lhrdbfw_6767
	movq	-1648(%rdx), %rcx
	leal	-1(%r8), %edx
	movl	$1, %r10d
	leaq	8(%rcx), %rax
	leaq	(%rax,%rdx,8), %r11
	xorl	%edx, %edx
	jmp	.Lhrdbfw_6769
	.p2align 4,,10
.Lhrdbfw_6795:
	addq	$8, %rax
.Lhrdbfw_6769:
	cmpl	%r14d, (%rcx)
	movq	%rax, %rcx
	cmove	%r10d, %edx
	cmpq	%rax, %r11
	jne	.Lhrdbfw_6795
	xorl	$1, %edx
	andl	$1, %edx
	cmpb	%r9b, %dl
	je	.Lhrdbfw_6796
	.p2align 4,,10
.Lhrdbfw_6756:
	xorl	%eax, %eax
.Lhrdbfw_6753:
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
.Lhrdbfw_6796:
	leaq	8(,%r8,8), %rdx
	cmpq	$67108864, %rdx
	ja	.Lhrdbfw_6756
.Lhrdbfw_6774:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %r15
	je	.Lhrdbfw_6756
	imulq	$208, %rdi, %rax
	movl	216(%rsp,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_6770
	movq	208(%rsp,%rax), %rcx
	subl	$1, %edx
	leaq	8(%rcx), %rax
	leaq	(%rax,%rdx,8), %r9
	xorl	%edx, %edx
	jmp	.Lhrdbfw_6772
	.p2align 4,,10
.Lhrdbfw_6797:
	addq	$8, %rax
.Lhrdbfw_6772:
	movl	(%rcx), %ecx
	cmpl	%r14d, %ecx
	je	.Lhrdbfw_6771
	movl	%edx, %r8d
	addl	$1, %edx
	leaq	(%r15,%r8,8), %r8
	movl	%ecx, (%r8)
	movl	$0, 4(%r8)
.Lhrdbfw_6771:
	cmpq	%r9, %rax
	movq	%rax, %rcx
	jne	.Lhrdbfw_6797
.Lhrdbfw_6770:
	movl	48(%rbp), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_6773
	movl	%edx, %eax
	addl	$1, %edx
	leaq	(%r15,%rax,8), %rax
	movl	%r14d, (%rax)
	movl	$0, 4(%rax)
.Lhrdbfw_6773:
	imulq	$208, %rdi, %rdi
	movl	1876(%rbx), %eax
	movq	%rbx, %rcx
	movq	%rsi, %r8
	movq	56(%rsp), %r9
	movl	%edx, 216(%rsp,%rdi)
	movq	%r12, %rdx
	movq	%r15, 208(%rsp,%rdi)
	movl	%eax, 40(%rsp)
	movl	%r13d, 32(%rsp)
	call	hrntx_file_cdx_replace
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%r15, %rcx
	movl	%eax, %ebx
	call VirtualFree
	xorl	%eax, %eax
	testl	%ebx, %ebx
	sete	%al
	jmp	.Lhrdbfw_6753
.Lhrdbfw_6767:
	movl	48(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_6756
	movl	$8, %edx
	jmp	.Lhrdbfw_6774
	.p2align 4,,15
	.globl	hrcdx_open
hrcdx_open:
	subq	$88, %rsp
	movq	152(%rsp), %rax
	movl	$0, 64(%rsp)
	movq	%rax, 56(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 48(%rsp)
	movq	136(%rsp), %rax
	movq	%rax, 40(%rsp)
	movq	128(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	hrcdx_open_tag
	addq	$88, %rsp
	ret
	.p2align 4,,15
	.globl	hrcdx_build
hrcdx_build:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rdi
	movq	%r9, %rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	movq	%rdx, %rbx
	movq	%r8, %rdx
	andq	$-16, %rsp
	movq	%rbx, %rcx
	subq	$192, %rsp
	leaq	64(%rsp), %r8
	call	hrcdx_directory
	xorl	%edx, %edx
	cmpl	$1, %eax
	jne	.Lhrdbfw_6800
	movl	76(%rsp), %edx
	xorl	%r8d, %r8d
	leaq	1024(%rdx), %rcx
	.p2align 4,,10
.Lhrdbfw_6802:
	movzbl	(%rbx,%r8), %eax
	movb	%al, (%rsi,%r8)
	addq	$1, %r8
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_6802
	movq	64(%rbp), %rax
	movq	%rdi, %r9
	movq	%rsi, %rcx
	movq	%rax, 48(%rsp)
	movq	56(%rbp), %rax
	movq	%rax, 40(%rsp)
	movq	48(%rbp), %rax
	movq	%rax, 32(%rsp)
	call	hrcdx_build_tree
	movq	%rax, %rdx
.Lhrdbfw_6800:
	leaq	-24(%rbp), %rsp
	movq	%rdx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,15
hrntx_file_rebuild:
	movq	(%rcx), %rax
	testq	%rax, %rax
	je	.Lhrdbfw_6857
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$608, %rsp
	movl	16(%rdx), %ecx
	movl	1924(%rbx), %edi
	leaq	0(,%rcx,8), %r14
	movq	%rcx, %r15
	salq	$4, %r15
	testl	%edi, %edi
	jne	.Lhrdbfw_6905
	movzbl	19(%rax), %edx
	sall	$8, %edx
	movl	%edx, %r8d
	movzbl	18(%rax), %edx
	orl	%r8d, %edx
	movzwl	%dx, %edx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	je	.Lhrdbfw_6817
	movq	%rax, %rdx
	movl	16(%rsi), %ecx
	shrq	$10, %rdx
	addq	$7, %rdx
	shrq	$3, %rdx
	movq	%rdx, 104(%rsp)
	leaq	7(%rcx), %rdx
	shrq	$3, %rdx
	cmpl	$8, 128(%rbx)
	movq	%rdx, 96(%rsp)
	je	.Lhrdbfw_6900
	movzwl	30(%rbx), %edx
	addq	$4, %rdx
	salq	$4, %rdx
	movzbl	11(%rsi,%rdx), %edx
	cmpb	$64, %dl
	je	.Lhrdbfw_6860
	cmpb	$84, %dl
	je	.Lhrdbfw_6860
	movq	$0, 112(%rsp)
	cmpb	$78, %dl
	jne	.Lhrdbfw_6833
.Lhrdbfw_6900:
	movzwl	28(%rbx), %edi
	imulq	%rcx, %rdi
	movq	%rdi, 112(%rsp)
.Lhrdbfw_6833:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	leaq VirtualAlloc(%rip), %r12
	movq	%rax, %rdx
	call	*%r12
	testq	%rax, %rax
	movq	%rax, 120(%rsp)
	je	.Lhrdbfw_6903
	movq	96(%rsp), %rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	104(%rsp), %rdi
	addq	%r15, %rax
	leaq	(%rax,%rdi), %r10
	movq	112(%rsp), %rax
	movq	%r10, 88(%rsp)
	addq	%r10, %rax
	movq	%rax, 80(%rsp)
	movq	%rax, %rdx
	call	*%r12
	movq	88(%rsp), %r10
	testq	%rax, %rax
	movq	%rax, %r13
	je	.Lhrdbfw_6904
	movq	16(%rbx), %rcx
	movzwl	32(%rbx), %eax
	movq	8(%rbx), %r8
	movq	(%rbx), %rdx
	movq	%rcx, 368(%rsp)
	movq	24(%rbx), %rcx
	movw	%ax, 384(%rsp)
	movl	128(%rbx), %eax
	movq	%r8, 360(%rsp)
	movl	204(%rbx), %r9d
	movl	200(%rbx), %r12d
	movq	%rdx, 352(%rsp)
	movq	%rcx, 376(%rsp)
	movl	36(%rbx), %ecx
	movl	%eax, 480(%rsp)
	movl	60(%rbx), %eax
	movq	48(%rbx), %r8
	movl	%r9d, 556(%rsp)
	movl	%r12d, 552(%rsp)
	movl	%ecx, 388(%rsp)
	movq	40(%rbx), %rcx
	testl	%eax, %eax
	movq	%r8, 400(%rsp)
	movq	%rcx, 392(%rsp)
	movq	56(%rbx), %rcx
	movq	%rcx, 408(%rsp)
	je	.Lhrdbfw_6906
	leal	-1(%rax), %ecx
	movl	$64, %eax
	leaq	352(%rsp), %rdi
	addq	$65, %rcx
	.p2align 4,,10
.Lhrdbfw_6841:
	movzbl	(%rbx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_6841
.Lhrdbfw_6842:
	movq	136(%rbx), %rax
	movl	148(%rbx), %r8d
	movq	%rax, 488(%rsp)
	movq	144(%rbx), %rax
	testl	%r8d, %r8d
	movq	%rax, 496(%rsp)
	je	.Lhrdbfw_6840
	leaq	152(%rbx), %rax
	subl	$1, %r8d
	movq	%rdi, %rcx
	leaq	(%r8,%r8,2), %r8
	leaq	158(%rbx,%r8,2), %r8
	.p2align 4,,10
.Lhrdbfw_6845:
	movzwl	(%rax), %r11d
	addq	$6, %rax
	addq	$6, %rcx
	movw	%r11w, 146(%rcx)
	movzbl	-4(%rax), %r11d
	movb	%r11b, 148(%rcx)
	movzbl	-3(%rax), %r11d
	movb	%r11b, 149(%rcx)
	movzbl	-2(%rax), %r11d
	movb	%r11b, 150(%rcx)
	cmpq	%r8, %rax
	jne	.Lhrdbfw_6845
.Lhrdbfw_6840:
	testl	%r9d, %r9d
	movq	%r15, 40(%rsp)
	movq	%rsi, %r9
	movq	%rdi, %r8
	setne	%al
	testl	%r12d, %r12d
	movq	%r13, 32(%rsp)
	movl	$0, 552(%rsp)
	setne	%cl
	xorl	%r12d, %r12d
	xorl	%ecx, %eax
	cmpq	$0, 112(%rsp)
	movzbl	%al, %eax
	movq	120(%rsp), %rcx
	movl	%eax, 556(%rsp)
	leaq	0(%r13,%r10), %rax
	cmove	%r12, %rax
	movq	%rax, 48(%rsp)
	call	hrntx_build
	testq	%rax, %rax
	movq	%rax, %r15
	je	.Lhrdbfw_6901
	movq	%r12, %rax
	movl	$26, %ecx
	movq	120(%rsp), %rdx
	movq	%rsi, %r9
	leaq	144(%rsp), %rdi
	movq	%r15, %r8
	rep stosq
	movq	104(%rsp), %rax
	leaq	0(%r13,%r14), %r10
	addq	96(%rsp), %rax
	movq	%r10, 48(%rsp)
	leaq	144(%rsp), %r12
	movq	%r12, %rcx
	movq	%rax, 56(%rsp)
	movl	16(%rsi), %eax
	movq	%r13, 32(%rsp)
	movq	%rax, 40(%rsp)
	call	hrntx_open
	testl	%eax, %eax
	jne	.Lhrdbfw_6901
	movq	1912(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6848
	movq	$0, 1912(%rbx)
	call CloseHandle
.Lhrdbfw_6848:
	movq	1880(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6849
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_6849:
	movq	1888(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6850
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_6850:
	movl	200(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_6907
.Lhrdbfw_6851:
	movq	120(%rsp), %rax
	movq	%r15, 1896(%rbx)
	movl	180(%rsp), %edx
	movq	%r13, 1888(%rbx)
	movq	%rax, 1880(%rbx)
	movq	80(%rsp), %rax
	movl	%edx, 36(%rbx)
	movq	184(%rsp), %rdx
	movq	%rax, 1904(%rbx)
	movq	144(%rsp), %rax
	movq	%rdx, 40(%rbx)
	movq	192(%rsp), %rdx
	movq	%rax, (%rbx)
	movq	152(%rsp), %rax
	movq	%rdx, 48(%rbx)
	movq	200(%rsp), %rdx
	movq	%rax, 8(%rbx)
	movq	160(%rsp), %rax
	movq	%rdx, 56(%rbx)
	movq	%rax, 16(%rbx)
	movq	168(%rsp), %rax
	movq	%rax, 24(%rbx)
	movzwl	176(%rsp), %eax
	movw	%ax, 32(%rbx)
	movq	344(%rsp), %rax
	movq	%rax, 200(%rbx)
	movl	272(%rsp), %eax
	movl	%eax, 128(%rbx)
	movl	204(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_6855
	leal	-1(%rax), %ecx
	movl	$64, %eax
	addq	$65, %rcx
	.p2align 4,,10
.Lhrdbfw_6854:
	movzbl	(%rax,%r12), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_6854
.Lhrdbfw_6855:
	movq	280(%rsp), %rax
	movl	292(%rsp), %edx
	movq	%rax, 136(%rbx)
	movq	288(%rsp), %rax
	testl	%edx, %edx
	movq	%rax, 144(%rbx)
	je	.Lhrdbfw_6828
	leaq	152(%rbx), %rax
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %rdx
	leaq	158(%rbx,%rdx,2), %rcx
	.p2align 4,,10
.Lhrdbfw_6856:
	movzwl	152(%r12), %edx
	addq	$6, %rax
	addq	$6, %r12
	movw	%dx, -6(%rax)
	movzbl	148(%r12), %edx
	movb	%dl, -4(%rax)
	movzbl	149(%r12), %edx
	movb	%dl, -3(%rax)
	movzbl	150(%r12), %edx
	movb	%dl, -2(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_6856
.Lhrdbfw_6828:
	movl	$1, 1920(%rbx)
	xorl	%eax, %eax
.Lhrdbfw_6807:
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
.Lhrdbfw_6905:
	cmpl	$1, 1872(%rbx)
	movq	1896(%rbx), %rdx
	movq	1880(%rbx), %rcx
	ja	.Lhrdbfw_6810
	movl	128(%rbx), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_6810
	movl	36(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_6810
	movl	44(%rbx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_6810
	movl	200(%rbx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_6810
	cmpq	$2047, %rdx
	movq	$512, 136(%rsp)
	jbe	.Lhrdbfw_6902
	testl	$511, %edx
	jne	.Lhrdbfw_6902
	movl	(%rcx), %edi
	cmpl	$1023, %edi
	jbe	.Lhrdbfw_6902
	testl	$511, %edi
	jne	.Lhrdbfw_6902
	subq	$512, %rdx
	cmpq	%rdx, %rdi
	jbe	.Lhrdbfw_6908
	.p2align 4,,10
.Lhrdbfw_6902:
	movl	$1, %eax
	jmp	.Lhrdbfw_6807
	.p2align 4,,10
.Lhrdbfw_6810:
	leaq	352(%rsp), %rdi
	movq	%rdi, %r8
	call	hrcdx_directory
	movl	%eax, %edx
	cmpl	1872(%rbx), %edx
	movl	$1, %eax
	jne	.Lhrdbfw_6807
	movl	1876(%rbx), %eax
	cmpl	$1, %edx
	movl	%edx, 32(%rsp)
	movq	%rdi, %r8
	leaq	208(%rbx), %r9
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	cmove	%rbx, %r9
	movl	%eax, 40(%rsp)
	call	hrntx_file_cdx_replace
	jmp	.Lhrdbfw_6807
	.p2align 4,,10
.Lhrdbfw_6857:
	movl	$6, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_6908:
	leaq	144(%rsp), %r12
	addq	%rcx, %rdi
	movl	$10, %edx
	movq	%r12, %r8
	movq	%rdi, %rcx
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_6902
	leaq	132(%rsp), %rax
	xorl	%r8d, %r8d
	movl	$10, %r9d
	movq	%rax, 48(%rsp)
	leaq	136(%rsp), %rax
	movq	%r12, %rdx
	movq	%rdi, %rcx
	movq	%rax, 40(%rsp)
	leaq	352(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_6902
	movl	132(%rsp), %r11d
	cmpq	$1023, %r11
	movq	%r11, %rax
	jbe	.Lhrdbfw_6902
	testl	$511, %eax
	jne	.Lhrdbfw_6902
	movq	1896(%rbx), %rax
	subq	$1024, %rax
	cmpq	%r11, %rax
	jb	.Lhrdbfw_6902
	movzwl	28(%rbx), %edx
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	ja	.Lhrdbfw_6817
	movl	16(%rsi), %edi
	movq	%rdi, %rcx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.Lhrdbfw_6817
	movl	$67107840, %edx
	subq	%r11, %rdx
	cmpq	%rax, %rdx
	jb	.Lhrdbfw_6817
	leaq	1024(%r11,%rax), %rdx
	addq	$7, %rdi
	xorl	%ecx, %ecx
	movq	%rdx, %rax
	shrq	$3, %rdi
	movl	$4, %r9d
	shrq	$9, %rax
	movq	%rdi, 104(%rsp)
	movl	$12288, %r8d
	leaq VirtualAlloc(%rip), %rdi
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, 112(%rsp)
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 120(%rsp)
	je	.Lhrdbfw_6903
	movq	104(%rsp), %rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	addq	%r15, %rax
	addq	112(%rsp), %rax
	movq	%rax, 96(%rsp)
	movq	%rax, %rdx
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, %r13
	je	.Lhrdbfw_6904
	movq	1880(%rbx), %rdx
	movq	%r15, 48(%rsp)
	movq	%rbx, %r9
	movq	%rax, 40(%rsp)
	movq	120(%rsp), %rcx
	movq	%rsi, 32(%rsp)
	movq	1896(%rbx), %r8
	call	hrcdx_build
	testq	%rax, %rax
	movq	%rax, %r15
	je	.Lhrdbfw_6901
	xorl	%eax, %eax
	movq	%r12, %rdi
	movl	$52, %ecx
	movq	120(%rsp), %rdx
	rep stosl
	movq	112(%rsp), %rax
	leaq	0(%r13,%r14), %r10
	movq	%rsi, %r9
	addq	104(%rsp), %rax
	movq	%r10, 48(%rsp)
	movq	%r15, %r8
	movl	$0, 64(%rsp)
	leaq	144(%rsp), %r12
	movq	%r12, %rcx
	movq	%rax, 56(%rsp)
	movl	16(%rsi), %eax
	movq	%r13, 32(%rsp)
	movq	%rax, 40(%rsp)
	call	hrcdx_open_tag
	testl	%eax, %eax
	jne	.Lhrdbfw_6901
	movq	1912(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6823
	movq	$0, 1912(%rbx)
	call CloseHandle
.Lhrdbfw_6823:
	movq	1880(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6824
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_6824:
	movq	1888(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6825
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_6825:
	movq	120(%rsp), %rax
	movq	%r15, 1896(%rbx)
	movl	180(%rsp), %edx
	movq	%r13, 1888(%rbx)
	movq	%rax, 1880(%rbx)
	movq	96(%rsp), %rax
	movl	%edx, 36(%rbx)
	movq	184(%rsp), %rdx
	movq	%rax, 1904(%rbx)
	movq	144(%rsp), %rax
	movq	%rdx, 40(%rbx)
	movq	192(%rsp), %rdx
	movq	%rax, (%rbx)
	movq	152(%rsp), %rax
	movq	%rdx, 48(%rbx)
	movq	200(%rsp), %rdx
	movq	%rax, 8(%rbx)
	movq	160(%rsp), %rax
	movq	%rdx, 56(%rbx)
	movq	%rax, 16(%rbx)
	movq	168(%rsp), %rax
	movq	%rax, 24(%rbx)
	movzwl	176(%rsp), %eax
	movw	%ax, 32(%rbx)
	movq	344(%rsp), %rax
	movq	%rax, 200(%rbx)
	movl	272(%rsp), %eax
	movl	%eax, 128(%rbx)
	movl	204(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_6830
	leal	-1(%rax), %edx
	movl	$64, %eax
	addq	$65, %rdx
.Lhrdbfw_6829:
	movzbl	(%rax,%r12), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_6829
.Lhrdbfw_6830:
	movq	280(%rsp), %rax
	movl	292(%rsp), %edx
	movq	%rax, 136(%rbx)
	movq	288(%rsp), %rax
	testl	%edx, %edx
	movq	%rax, 144(%rbx)
	je	.Lhrdbfw_6828
	leaq	152(%rbx), %rax
	subl	$1, %edx
	imulq	$6, %rdx, %rdx
	leaq	158(%rbx,%rdx), %rcx
.Lhrdbfw_6831:
	movzwl	152(%r12), %edx
	addq	$6, %rax
	addq	$6, %r12
	movw	%dx, -6(%rax)
	movzbl	148(%r12), %edx
	movb	%dl, -4(%rax)
	movzbl	149(%r12), %edx
	movb	%dl, -3(%rax)
	movzbl	150(%r12), %edx
	movb	%dl, -2(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_6831
	jmp	.Lhrdbfw_6828
	.p2align 4,,10
.Lhrdbfw_6860:
	movq	%rcx, %rdi
	salq	$4, %rdi
	addq	%rcx, %rdi
	movq	%rdi, 112(%rsp)
	jmp	.Lhrdbfw_6833
	.p2align 4,,10
.Lhrdbfw_6901:
	xorl	%edx, %edx
	movq	120(%rsp), %rcx
	movl	$32768, %r8d
	leaq VirtualFree(%rip), %rbx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	*%rbx
	jmp	.Lhrdbfw_6902
	.p2align 4,,10
.Lhrdbfw_6817:
	movl	$4, %eax
	jmp	.Lhrdbfw_6807
	.p2align 4,,10
.Lhrdbfw_6904:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	120(%rsp), %rcx
	call VirtualFree
.Lhrdbfw_6903:
	movl	$8, %eax
	jmp	.Lhrdbfw_6807
	.p2align 4,,10
.Lhrdbfw_6907:
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	hrntx_reverse_view
	jmp	.Lhrdbfw_6851
	.p2align 4,,10
.Lhrdbfw_6906:
	leaq	352(%rsp), %rdi
	jmp	.Lhrdbfw_6842
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C224:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,98,117,105,108,100,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C225:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_rebuild_index:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	movl	119268(%rbx,%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_6910
	xorl	%esi, %esi
	jmp	.Lhrdbfw_6914
	.p2align 4,,10
.Lhrdbfw_6912:
	imulq	$126432, %rax, %rdx
	addl	$1, %esi
	cmpl	%esi, 119268(%rbx,%rdx)
	jbe	.Lhrdbfw_6910
.Lhrdbfw_6914:
	imulq	$126432, %rax, %rax
	movl	%esi, %edi
	imulq	$1928, %rdi, %rbp
	leaq	(%rbx,%rax), %rdx
	leaq	34208(%rbp,%rax), %rcx
	addq	%rbx, %rcx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbfw_6918
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rcx
	cmpl	$3, 34020(%rbx,%rcx)
	jne	.Lhrdbfw_6912
	imulq	$260, %rdi, %rdi
	leaq	119784(%rcx,%rdi), %rdx
	leaq	34208(%rbp,%rcx), %rcx
	addq	%rbx, %rdx
	addq	%rbx, %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbfw_6913
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.Lhrdbfw_6912
	.p2align 4,,10
.Lhrdbfw_6910:
	imulq	$126432, %rax, %rax
	addq	%rbx, %rax
	movl	119284(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_6919
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_6919:
	movq	24(%rax), %rcx
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	jmp	hrdbf_app_cursor_replant
.Lhrdbfw_6918:
	leaq	.Lhrdbfw_C224(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_6913:
	leaq	.Lhrdbfw_C225(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C226:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,114,101,98,117,105,108,100,32,102,97,105,108,101,100,32,98,101,102,111,114,101,32,68,66,70,32,119,114,105,116,101,10,0
	.text
	.p2align 4,,15
hrdbf_app_maintenance_rebuild:
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	movl	119268(%rsi,%rdx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_6921
	movq	%rcx, %rdi
	xorl	%ebx, %ebx
	.p2align 4,,10
.Lhrdbfw_6923:
	imulq	$126432, %rax, %rax
	movl	%ebx, %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	movq	%rdi, %rdx
	addq	%rsi, %rcx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbfw_6926
	movl	hrdbf_wa_cur(%rip), %eax
	addl	$1, %ebx
	imulq	$126432, %rax, %rdx
	cmpl	%ebx, 119268(%rsi,%rdx)
	ja	.Lhrdbfw_6923
.Lhrdbfw_6921:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	jmp	hrdbf_app_maintenance_rebuild.part.67
.Lhrdbfw_6926:
	leaq	.Lhrdbfw_C226(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C227:

.byte 104,98,99,58,32,68,66,70,32,105,109,112,111,114,116,32,109,101,109,111,32,112,117,98,108,105,99,97,116,105,111,110,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.text
	.p2align 4,,15
hrdbf_app_append_from_impl:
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
	subq	$560, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	$0, 176(%rsp)
	movq	$0, 184(%rsp)
	movq	$0, 192(%rsp)
	testl	%r8d, %r8d
	jne	.Lhrdbfw_6931
	imulq	$126432, %rbx, %r14
	movq	%rdx, %r13
	movq	%rcx, %r15
	leaq	hrdbf_wa_tab(%rip), %rsi
	movl	$1, %edx
	leaq	(%rsi,%r14), %rdi
	movq	%rdi, %rcx
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbfw_7098
.Lhrdbfw_6930:
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	movl	34028(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_6931
	cmpl	$1, 34020(%rax)
	jne	.Lhrdbfw_6931
	movl	121864(%rax), %edx
	cmpl	$1, %edx
	ja	.Lhrdbfw_6931
	movq	32960(%rax), %rax
	testb	$1, 28(%rax)
	je	.Lhrdbfw_7023
	andl	$1, %edx
	je	.Lhrdbfw_6931
.Lhrdbfw_7023:
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	movl	121868(%rax), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbfw_6931
	cmpq	$0, 122320(%rax)
	jne	.Lhrdbfw_6931
	movl	121996(%rax), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_6931
	call	hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	movl	%eax, 120(%rsp)
	jne	.Lhrdbfw_6931
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab+1133616(%rip), %rcx
	imulq	$126432, %r8, %r9
	leaq	122160(%rsi,%r8,4), %rax
	leaq	(%rcx,%r8,4), %rcx
	leaq	(%rsi,%r9), %rdx
	.p2align 4,,10
.Lhrdbfw_6933:
	movl	122160(%rdx), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_6931
	movl	(%rax), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbfw_6931
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_6933
	imulq	$126432, %r8, %r8
	movl	119268(%rsi,%r8), %eax
	testq	%rax, %rax
	je	.Lhrdbfw_6934
	xorl	%r10d, %r10d
	movq	%rbx, 136(%rsp)
	leaq	34208(%rsi,%r9), %r11
	movq	%r10, %rbx
	movq	%rax, %r10
	.p2align 4,,10
.Lhrdbfw_6936:
	movl	1924(%r11), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_6935
	movq	%r11, %rcx
	call	hrntx_file_has_custom.part.20
	testl	%eax, %eax
	jne	.Lhrdbfw_6931
.Lhrdbfw_6935:
	addq	$1, %rbx
	addq	$1928, %r11
	cmpq	%rbx, %r10
	jne	.Lhrdbfw_6936
	movq	136(%rsp), %rbx
.Lhrdbfw_6934:
	leaq	-1(%r13), %rax
	cmpq	$258, %rax
	ja	.Lhrdbfw_6931
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_6938
	.p2align 4,,10
.Lhrdbfw_7100:
	cmpb	$46, %al
	leaq	1(%r8), %rax
	cmove	%r8, %rcx
	cmpq	%rax, %r13
	je	.Lhrdbfw_7099
.Lhrdbfw_7007:
	movq	%rax, %r8
.Lhrdbfw_6938:
	movzbl	(%r15,%r8), %eax
	testb	%al, %al
	je	.Lhrdbfw_6931
	cmpb	$47, %al
	movb	%al, 288(%rsp,%r8)
	leaq	288(%rsp), %rdx
	je	.Lhrdbfw_7006
	cmpb	$92, %al
	jne	.Lhrdbfw_7100
.Lhrdbfw_7006:
	leaq	1(%r8), %rax
	movq	%r13, %rcx
	cmpq	%rax, %r13
	jne	.Lhrdbfw_7007
.Lhrdbfw_7099:
	movzbl	-1(%r15,%r13), %eax
	cmpb	$47, %al
	je	.Lhrdbfw_6931
	cmpb	$92, %al
	je	.Lhrdbfw_6931
	cmpq	%r13, %rcx
	je	.Lhrdbfw_7101
	movq	%r13, %rax
	subq	%rcx, %rax
	cmpq	$4, %rax
	jne	.Lhrdbfw_6931
	movzbl	1(%r15,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	$68, %al
	jne	.Lhrdbfw_6931
	movzbl	2(%r15,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	$66, %al
	jne	.Lhrdbfw_6931
	movzbl	3(%r15,%rcx), %eax
	leal	-97(%rax), %r8d
	leal	-32(%rax), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %eax
	cmpb	$70, %al
	jne	.Lhrdbfw_6931
.Lhrdbfw_6940:
	leaq	hrdbf_import_source(%rip), %rcx
	xorl	%r8d, %r8d
	movb	$0, 288(%rsp,%r13)
	call	hrdbf_file_open
	testl	%eax, %eax
	jne	.Lhrdbfw_6947
	leaq	hrdbf_import_source(%rip), %rcx
	movl	$1, %edx
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbfw_7102
.Lhrdbfw_6946:
	imulq	$126432, %rbx, %rax
	movq	hrdbf_import_source+32960(%rip), %rdx
	movq	32960(%rsi,%rax), %rcx
	movzbl	(%rdx), %eax
	cmpb	%al, (%rcx)
	jne	.Lhrdbfw_6947
	movabs	$281474976645120, %rax
	movq	32(%rdi), %r8
	andq	%rax, %r8
	andq	hrdbf_import_source+32(%rip), %rax
	cmpq	%rax, %r8
	jne	.Lhrdbfw_6947
	movzbl	29(%rdx), %eax
	cmpb	%al, 29(%rcx)
	jne	.Lhrdbfw_6947
	movzwl	36(%rdi), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_6948
	movzbl	75(%rdi), %eax
	cmpb	%al, hrdbf_import_source+75(%rip)
	jne	.Lhrdbfw_6947
	movzwl	76(%rdi), %eax
	cmpw	%ax, hrdbf_import_source+76(%rip)
	jne	.Lhrdbfw_6947
	movzwl	hrdbf_import_source+78(%rip), %eax
	cmpw	%ax, 78(%rdi)
	jne	.Lhrdbfw_6947
	leaq	hrdbf_import_source(%rip), %rcx
	movl	$75, %edx
	leaq	16(%rcx), %r10
	leaq	3(%rcx), %r9
.Lhrdbfw_6949:
	leaq	-11(%rdx), %rax
.Lhrdbfw_6950:
	movzbl	(%rcx,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	jne	.Lhrdbfw_6947
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_6950
	addl	$1, %r12d
	cmpl	%r8d, %r12d
	je	.Lhrdbfw_6948
	movzbl	(%r10,%rdx), %eax
	cmpb	%al, 16(%rdi,%rdx)
	jne	.Lhrdbfw_6947
	movl	%r12d, %eax
	addq	$4, %rax
	salq	$4, %rax
	movzwl	12(%rcx,%rax), %r11d
	cmpw	%r11w, 12(%rdi,%rax)
	jne	.Lhrdbfw_6947
	movzwl	19(%rdi,%rdx), %eax
	addq	$16, %rdx
	cmpw	(%rdx,%r9), %ax
	je	.Lhrdbfw_6949
	.p2align 4,,10
.Lhrdbfw_6947:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movl	$0, 128(%rsp)
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	movq	$0, 136(%rsp)
.Lhrdbfw_6945:
	leaq	hrdbf_import_source(%rip), %rcx
	movl	%r8d, 124(%rsp)
	call	hrdbf_file_close
	movq	176(%rsp), %rcx
	testl	%eax, %eax
	jne	.Lhrdbfw_6990
	movl	124(%rsp), %r8d
	movl	128(%rsp), %r11d
	movl	%r8d, %eax
	xorl	$1, %eax
	testl	%r11d, %r11d
	sete	%dl
	orl	%edx, %eax
	testq	%rcx, %rcx
	je	.Lhrdbfw_6991
	movb	%al, 124(%rsp)
	movl	%r8d, 128(%rsp)
	call	hrdbf_transfer_release.isra.61
	movzbl	124(%rsp), %eax
	movl	128(%rsp), %r8d
.Lhrdbfw_6991:
	testb	%al, %al
	jne	.Lhrdbfw_7103
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119268(%rsi,%rax), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_7104
.Lhrdbfw_6995:
	testq	%r14, %r14
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	je	.Lhrdbfw_6996
	imulq	$126432, %rbx, %r10
	addq	%rsi, %r10
	movq	34032(%r10), %rcx
	movq	32984(%r10), %rdx
	testq	%rcx, %rcx
	je	.Lhrdbfw_6998
	leaq	(%r14,%rdx), %r8
	movq	%r15, %r9
	movq	%r10, 128(%rsp)
	subq	%rdx, %r9
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	jne	.Lhrdbfw_6998
	movq	128(%rsp), %r10
	xorl	%edx, %edx
	movl	$4, %r9d
	movq	%r14, %r8
	movq	34032(%r10), %rcx
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	jne	.Lhrdbfw_6998
	movq	128(%rsp), %r10
	movq	32976(%r10), %rcx
	call	hrdbf_transfer_release.isra.61
	movq	128(%rsp), %r10
	movq	%r14, 32976(%r10)
	movq	%r15, 32984(%r10)
	movq	%r14, 48(%r10)
	movq	%r15, 56(%r10)
.Lhrdbfw_6996:
	movq	136(%rsp), %r8
	movq	%r13, %rdx
	movq	%rdi, %rcx
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.Lhrdbfw_7105
	imulq	$126432, %rbx, %rbx
	leaq	(%rsi,%rbx), %r14
	movq	32960(%r14), %rcx
	call	hrdbf_transfer_release.isra.61
	movq	136(%rsp), %rax
	movq	%r13, 32960(%r14)
	xorl	%r8d, %r8d
	movq	%rax, 32968(%r14)
	movq	%rax, 8(%rdi)
	movl	hrdbf_wa_cur(%rip), %eax
	movw	%r8w, 38(%rdi)
	movq	%r13, (%rdi)
	movl	%r12d, 16(%rdi)
	imulq	$126432, %rax, %rax
	movq	%r12, 24(%rdi)
	addq	%rsi, %rax
	movl	119268(%rax), %r9d
	movl	$0, 119280(%rax)
	testl	%r9d, %r9d
	jne	.Lhrdbfw_7000
.Lhrdbfw_7097:
	movl	$1, %eax
	jmp	.Lhrdbfw_6927
	.p2align 4,,10
.Lhrdbfw_7098:
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	jne	.Lhrdbfw_6930
	.p2align 4,,10
.Lhrdbfw_6931:
	xorl	%eax, %eax
.Lhrdbfw_6927:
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
.Lhrdbfw_7101:
	leaq	5(%r8), %r13
	cmpq	$259, %r13
	ja	.Lhrdbfw_6931
	movb	$46, 288(%rsp,%rcx)
	movb	$100, 290(%rsp,%r8)
	movb	$98, 291(%rsp,%r8)
	movb	$102, 292(%rsp,%r8)
	jmp	.Lhrdbfw_6940
.Lhrdbfw_6990:
	xorl	%eax, %eax
	testq	%rcx, %rcx
	je	.Lhrdbfw_7002
	call	hrdbf_transfer_release.isra.61
.Lhrdbfw_7003:
	movslq	120(%rsp), %rax
.Lhrdbfw_7002:
	testq	%r13, %r13
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	je	.Lhrdbfw_6993
	movq	%r13, %rcx
	movq	%rax, 136(%rsp)
	call	hrdbf_transfer_release.isra.61
	movq	136(%rsp), %rax
.Lhrdbfw_6993:
	testq	%r14, %r14
	je	.Lhrdbfw_6927
	movq	%r14, %rcx
	movq	%rax, 136(%rsp)
	call	hrdbf_transfer_release.isra.61
	movq	136(%rsp), %rax
	jmp	.Lhrdbfw_6927
.Lhrdbfw_6948:
	cmpq	$0, hrdbf_import_source+48(%rip)
	je	.Lhrdbfw_7005
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	cmpq	$0, 34032(%rax)
	je	.Lhrdbfw_6947
	movq	32984(%rax), %r8
	leaq	176(%rsp), %rcx
	movq	32976(%rax), %rdx
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.Lhrdbfw_6947
.Lhrdbfw_7005:
	movl	hrdbf_import_source+16(%rip), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbfw_7008
	movzwl	hrdbf_import_source+32(%rip), %edx
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	movl	hrdbf_app_set_del(%rip), %r8d
	movzwl	hrdbf_import_source+34(%rip), %ecx
	addq	hrdbf_import_source+32960(%rip), %rdx
	jmp	.Lhrdbfw_6954
.Lhrdbfw_7107:
	cmpb	$32, (%rdx)
	je	.Lhrdbfw_6952
.Lhrdbfw_6953:
	addl	$1, %eax
	addq	%rcx, %rdx
	cmpl	%r12d, %eax
	je	.Lhrdbfw_7106
.Lhrdbfw_6954:
	testl	%r8d, %r8d
	jne	.Lhrdbfw_7107
.Lhrdbfw_6952:
	addl	$1, %r9d
	jmp	.Lhrdbfw_6953
.Lhrdbfw_7104:
	leaq	hrdbf_maintenance_view(%rip), %rcx
	call	hrdbf_app_maintenance_rebuild
	jmp	.Lhrdbfw_6995
.Lhrdbfw_7000:
	call	hrdbf_app_maintenance_publish
	leaq	hrdbf_wa_tab+32(%rip), %rax
	xorl	%edx, %edx
	movq	%r12, 24(%r14)
	movw	%dx, 6(%rax,%rbx)
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	addq	%rax, %rsi
	movl	$0, 119280(%rsi)
	movl	119284(%rsi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_7097
	movq	%r12, %rcx
	call	hrdbf_app_cursor_replant
	jmp	.Lhrdbfw_7097
.Lhrdbfw_7106:
	testl	%r9d, %r9d
	movl	%r9d, 128(%rsp)
	je	.Lhrdbfw_7009
	imulq	$126432, %rbx, %r15
	addq	%rsi, %r15
	movl	16(%r15), %eax
	movl	%eax, %edx
	notl	%edx
	cmpl	%r9d, %edx
	jb	.Lhrdbfw_7010
	movzwl	34(%r15), %r8d
	leal	(%rax,%r9), %edx
	movq	%rdx, %r12
	movzwl	32(%r15), %ecx
	imulq	%r8, %rdx
	addq	%rcx, %rdx
	movq	%rdx, 80(%rsp)
	addq	$1, %rdx
	cmpq	$1073741824, %rdx
	movq	%rdx, 136(%rsp)
	ja	.Lhrdbfw_7011
	imulq	%r8, %rax
	addq	%rcx, %rax
	cmpq	%rax, 32968(%r15)
	movq	%rax, 104(%rsp)
	jb	.Lhrdbfw_7012
	leaq VirtualAlloc(%rip), %r11
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	%r11, 64(%rsp)
	call	*%r11
	testq	%rax, %rax
	movq	%rax, %r13
	je	.Lhrdbfw_7013
	xorl	%eax, %eax
	cmpq	$0, 104(%rsp)
	je	.Lhrdbfw_6958
.Lhrdbfw_6955:
	movq	32960(%r15), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rax, 104(%rsp)
	jne	.Lhrdbfw_6955
.Lhrdbfw_6958:
	cmpl	$0, hrdbf_import_source+16(%rip)
	je	.Lhrdbfw_6957
	imulq	$126432, %rbx, %r11
	movl	%r12d, 124(%rsp)
	leaq	75(%rsi,%r14), %rax
	movl	$0, 100(%rsp)
	movq	%rax, 72(%rsp)
	leaq	(%rsi,%r14), %rax
	movq	%rax, 88(%rsp)
	movq	%rbx, 112(%rsp)
	leaq	(%rsi,%r11), %r14
	movq	%r14, %r12
.Lhrdbfw_6985:
	movl	100(%rsp), %ecx
	movzwl	hrdbf_import_source+34(%rip), %edx
	movzwl	hrdbf_import_source+32(%rip), %eax
	movl	hrdbf_app_set_del(%rip), %ebx
	imulq	%rcx, %rdx
	addq	%rax, %rdx
	addq	hrdbf_import_source+32960(%rip), %rdx
	testl	%ebx, %ebx
	je	.Lhrdbfw_6959
	cmpb	$42, (%rdx)
	je	.Lhrdbfw_6960
.Lhrdbfw_6959:
	xorl	%eax, %eax
	movq	104(%rsp), %rbx
	cmpw	$0, 34(%r12)
	leaq	0(%r13,%rbx), %r9
	je	.Lhrdbfw_6964
.Lhrdbfw_6961:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%r9,%rax)
	movzwl	34(%r12), %r8d
	addq	$1, %rax
	cmpq	%rax, %r8
	ja	.Lhrdbfw_6961
.Lhrdbfw_6964:
	cmpq	$0, hrdbf_import_source+48(%rip)
	jne	.Lhrdbfw_7108
.Lhrdbfw_6963:
	movzwl	34(%r12), %eax
	addq	%rax, 104(%rsp)
.Lhrdbfw_6960:
	addl	$1, 100(%rsp)
	movl	100(%rsp), %eax
	cmpl	%eax, hrdbf_import_source+16(%rip)
	ja	.Lhrdbfw_6985
	movl	124(%rsp), %r12d
	movq	112(%rsp), %rbx
.Lhrdbfw_6957:
	movq	104(%rsp), %rax
	movb	$26, 0(%r13,%rax)
	imulq	$126432, %rbx, %rax
	movq	184(%rsp), %r15
	cmpq	32984(%rsi,%rax), %r15
	ja	.Lhrdbfw_7109
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
.Lhrdbfw_6986:
	xorl	%r8d, %r8d
	movq	104(%rsp), %rdx
	cmpq	%rdx, 80(%rsp)
	jne	.Lhrdbfw_6945
	movl	%r12d, %edx
	movq	%r13, %rcx
	movl	%r8d, 124(%rsp)
	call	hrdbf_file_stamp
	movl	124(%rsp), %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_6945
	testq	%r14, %r14
	je	.Lhrdbfw_7110
	movq	%r15, %rdx
	movq	%r14, %r9
.Lhrdbfw_6989:
	movq	136(%rsp), %r8
	movq	%rdx, 32(%rsp)
	leaq	hrdbf_maintenance_view(%rip), %rcx
	movq	%r13, %rdx
	call	hrdbf_open_memo
	xorl	%r8d, %r8d
	testl	%eax, %eax
	sete	%r8b
	jmp	.Lhrdbfw_6945
	.p2align 4,,10
.Lhrdbfw_7102:
	leaq	hrdbf_import_source(%rip), %rcx
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	jne	.Lhrdbfw_6946
	jmp	.Lhrdbfw_6947
.Lhrdbfw_7108:
	addq	$1, %rcx
	cmpw	$0, 36(%r12)
	movq	%rcx, hrdbf_import_source+24(%rip)
	je	.Lhrdbfw_6963
	movq	72(%rsp), %r14
	leaq	208(%rsp), %rbx
	xorl	%r15d, %r15d
	jmp	.Lhrdbfw_6984
	.p2align 4,,10
.Lhrdbfw_6965:
	movzwl	36(%r12), %eax
	addq	$1, %r15
	addq	$16, %r14
	cmpq	%r15, %rax
	jbe	.Lhrdbfw_6963
.Lhrdbfw_6984:
	cmpb	$77, (%r14)
	jne	.Lhrdbfw_6965
	leal	1(%r15), %edx
	movq	%rbx, %r8
	leaq	hrdbf_import_source(%rip), %rcx
	call	hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbfw_7092
	movq	272(%rsp), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_6968
	movq	32960(%rdi), %rax
	movq	176(%rsp), %rcx
	cmpb	$-11, (%rax)
	je	.Lhrdbfw_7111
	movl	(%rcx), %edx
	leal	-1(%rdx), %eax
	movl	%edx, 152(%rsp)
	cmpl	$2097151, %eax
	ja	.Lhrdbfw_7092
	movl	%edx, %eax
	salq	$9, %rax
	cmpq	184(%rsp), %rax
	movq	%rax, 160(%rsp)
	jb	.Lhrdbfw_7092
	cmpq	$1073741822, %rax
	ja	.Lhrdbfw_7092
	movl	$1073741822, %ecx
	subq	%rax, %rcx
	cmpq	%rcx, %r8
	ja	.Lhrdbfw_7092
	leaq	2(%r8,%rax), %rax
	movq	%rax, 168(%rsp)
	leaq	513(%r8), %rax
	shrq	$9, %rax
	addl	%edx, %eax
	movl	%eax, 156(%rsp)
.Lhrdbfw_6972:
	movq	168(%rsp), %rdx
	leaq	176(%rsp), %rcx
	subq	184(%rsp), %rdx
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.Lhrdbfw_7092
	movq	184(%rsp), %rax
	cmpq	%rax, 168(%rsp)
	jbe	.Lhrdbfw_6976
.Lhrdbfw_6973:
	movq	176(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	addq	$1, %rax
	cmpq	168(%rsp), %rax
	jb	.Lhrdbfw_6973
.Lhrdbfw_6976:
	movq	32960(%rdi), %rax
	movq	272(%rsp), %r8
	cmpb	$-11, (%rax)
	je	.Lhrdbfw_7112
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.Lhrdbfw_6980
.Lhrdbfw_6977:
	movq	216(%rsp), %rdx
	movzbl	(%rdx,%rax), %ecx
	movq	176(%rsp), %rdx
	addq	%rax, %rdx
	addq	160(%rsp), %rdx
	addq	$1, %rax
	movb	%cl, (%rdx)
	cmpq	272(%rsp), %rax
	jb	.Lhrdbfw_6977
.Lhrdbfw_6980:
	movq	176(%rsp), %rdx
	movq	168(%rsp), %rax
	movb	$26, -2(%rdx,%rax)
	movq	168(%rsp), %rax
	movq	176(%rsp), %rdx
	movb	$26, -1(%rdx,%rax)
	xorl	%eax, %eax
.Lhrdbfw_6978:
	movl	156(%rsp), %edx
	leal	0(,%rax,8), %ecx
	shrl	%cl, %edx
	movq	176(%rsp), %rcx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	$4, %rax
	jne	.Lhrdbfw_6978
.Lhrdbfw_6979:
	movq	168(%rsp), %rax
	movl	152(%rsp), %r8d
	movq	%rax, 184(%rsp)
.Lhrdbfw_6981:
	movq	88(%rsp), %rdx
	movq	%r15, %rax
	salq	$4, %rax
	leaq	64(%rdx,%rax), %rdx
	movq	104(%rsp), %rax
	leaq	0(%r13,%rax), %rcx
	call	hrdbf_write_memo_ptr
	testl	%eax, %eax
	je	.Lhrdbfw_6965
.Lhrdbfw_7092:
	movl	124(%rsp), %r12d
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	112(%rsp), %rbx
	jmp	.Lhrdbfw_6945
.Lhrdbfw_6968:
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_6981
.Lhrdbfw_7111:
	movq	184(%rsp), %rdx
	cmpq	$511, %rdx
	jbe	.Lhrdbfw_7092
	leaq	168(%rsp), %rax
	movq	%rax, 48(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 40(%rsp)
	leaq	156(%rsp), %rax
	movq	%rax, 32(%rsp)
	leaq	152(%rsp), %r9
	call	hrdbfw_local_fpt_plan.part.7
	testl	%eax, %eax
	je	.Lhrdbfw_6972
	jmp	.Lhrdbfw_7092
.Lhrdbfw_7010:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 136(%rsp)
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_6945
.Lhrdbfw_7009:
	xorl	%r12d, %r12d
.Lhrdbfw_7096:
	movl	$1, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 136(%rsp)
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_6945
.Lhrdbfw_7011:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 136(%rsp)
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_6945
.Lhrdbfw_7012:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_6945
.Lhrdbfw_7008:
	movl	$0, 128(%rsp)
	jmp	.Lhrdbfw_7096
.Lhrdbfw_7103:
	movl	%r8d, 120(%rsp)
	jmp	.Lhrdbfw_7003
.Lhrdbfw_7112:
	movl	156(%rsp), %eax
	movq	176(%rsp), %rcx
	movq	216(%rsp), %r9
	movq	160(%rsp), %rdx
	bswap	%eax
	movl	%eax, (%rcx)
	call	hrdbfw_local_fpt_fill.part.8
	jmp	.Lhrdbfw_6979
.Lhrdbfw_6998:
	leaq	.Lhrdbfw_C227(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7013:
	xorl	%r8d, %r8d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	jmp	.Lhrdbfw_6945
.Lhrdbfw_7105:
	movq	%r13, %rcx
	call	hrdbf_transfer_release.isra.61
	leaq	.Lhrdbfw_C179(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7110:
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	movq	32984(%rax), %rdx
	movq	32976(%rax), %r9
	jmp	.Lhrdbfw_6989
.Lhrdbfw_7109:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%r15, %rdx
	movq	64(%rsp), %rax
	movl	$12288, %r8d
	call	*%rax
	testq	%rax, %rax
	movq	%rax, %r14
	je	.Lhrdbfw_7018
	xorl	%eax, %eax
	jmp	.Lhrdbfw_6987
.Lhrdbfw_6988:
	movq	176(%rsp), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
.Lhrdbfw_6987:
	cmpq	%rax, %r15
	jne	.Lhrdbfw_6988
	jmp	.Lhrdbfw_6986
.Lhrdbfw_7018:
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_6945
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C228:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,109,97,103,101,32,116,111,111,32,108,97,114,103,101,10,0
	.align 8
.Lhrdbfw_C229:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C230:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,112,114,111,115,112,101,99,116,105,118,101,32,105,109,97,103,101,32,105,110,118,97,108,105,100,10,0
	.align 8
.Lhrdbfw_C231:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.align 8
.Lhrdbfw_C232:

.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,115,110,97,112,115,104,111,116,32,114,101,108,101,97,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_compact:
	pushq	%r15
	movl	%ecx, %r15d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	leaq	hrdbf_wa_tab(%rip), %r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$56, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	call	hrdbf_app_maintenance_guard
	imulq	$126432, %rbx, %rbp
	addq	%r12, %rbp
	testl	%r15d, %r15d
	jne	.Lhrdbfw_7114
	movl	16(%rbp), %r8d
	movzwl	32(%rbp), %r14d
	testl	%r8d, %r8d
	je	.Lhrdbfw_7115
	movq	32960(%rbp), %rdx
	xorl	%r13d, %r13d
	xorl	%eax, %eax
	movzwl	34(%rbp), %r9d
	addq	%r14, %rdx
	.p2align 4,,10
.Lhrdbfw_7117:
	xorl	%ecx, %ecx
	cmpb	$32, (%rdx)
	sete	%cl
	addl	$1, %eax
	addq	%r9, %rdx
	addl	%ecx, %r13d
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_7117
	movl	%r13d, %eax
	imulq	%rax, %r9
	addq	%r9, %r14
	leaq	1(%r14), %rdi
	cmpq	$1073741824, %rdi
	jbe	.Lhrdbfw_7118
	leaq	.Lhrdbfw_C228(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7114:
	movzwl	32(%rbp), %r14d
.Lhrdbfw_7115:
	leaq	1(%r14), %rdi
	xorl	%r13d, %r13d
.Lhrdbfw_7118:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	%rdi, %rdx
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %rsi
	je	.Lhrdbfw_7119
	imulq	$126432, %rbx, %rcx
	xorl	%eax, %eax
	xorl	%r10d, %r10d
	addq	%r12, %rcx
	cmpw	$0, 32(%rcx)
	movq	%rcx, %rdx
	je	.Lhrdbfw_7121
	.p2align 4,,10
.Lhrdbfw_7120:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rsi,%rax)
	movzwl	32(%rdx), %r10d
	addq	$1, %rax
	cmpq	%rax, %r10
	ja	.Lhrdbfw_7120
.Lhrdbfw_7121:
	testl	%r15d, %r15d
	jne	.Lhrdbfw_7122
	imulq	$126432, %rbx, %rdx
	addq	%r12, %rdx
	movl	16(%rdx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_7122
	.p2align 4,,10
.Lhrdbfw_7126:
	movzwl	34(%rdx), %ecx
	movl	%r15d, %r9d
	movzwl	32(%rdx), %eax
	imulq	%rcx, %r9
	addq	%rax, %r9
	movq	32960(%rdx), %rax
	movzbl	(%rax,%r9), %r8d
	cmpb	$42, %r8b
	je	.Lhrdbfw_7123
	testq	%rcx, %rcx
	je	.Lhrdbfw_7124
	leaq	(%rsi,%r10), %r11
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7125
	.p2align 4,,10
.Lhrdbfw_7146:
	movq	32960(%rdx), %rcx
	addq	%r9, %rcx
	movzbl	(%rcx,%rax), %r8d
.Lhrdbfw_7125:
	movb	%r8b, (%r11,%rax)
	movzwl	34(%rdx), %ecx
	addq	$1, %rax
	cmpq	%rax, %rcx
	ja	.Lhrdbfw_7146
.Lhrdbfw_7124:
	addq	%rcx, %r10
.Lhrdbfw_7123:
	addl	$1, %r15d
	cmpl	%r15d, 16(%rdx)
	ja	.Lhrdbfw_7126
.Lhrdbfw_7122:
	cmpq	%r14, %r10
	movb	$26, (%rsi,%r10)
	jne	.Lhrdbfw_7128
	movl	%r13d, %edx
	movq	%rsi, %rcx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.Lhrdbfw_7128
	imulq	$126432, %rbx, %rbx
	movq	%rdi, %r8
	movq	%rsi, %rdx
	leaq	hrdbf_maintenance_view(%rip), %rcx
	addq	%rbx, %r12
	movq	32984(%r12), %rax
	movq	%rax, 32(%rsp)
	movq	32976(%r12), %r9
	call	hrdbf_open_memo
	testl	%eax, %eax
	jne	.Lhrdbfw_7128
	leaq	hrdbf_maintenance_view(%rip), %rcx
	call	hrdbf_app_maintenance_rebuild
	movq	%rdi, %r8
	movq	%rsi, %rdx
	movq	%rbp, %rcx
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.Lhrdbfw_7147
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	32960(%r12), %rcx
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_7148
	testl	%r13d, %r13d
	movq	%rsi, 32960(%r12)
	sete	%al
	movq	%rdi, 32968(%r12)
	movq	%rsi, (%r12)
	movq	%rdi, 8(%r12)
	movl	%r13d, 16(%r12)
	movq	$1, 24(%r12)
	movb	%al, 39(%r12)
	movb	%al, 38(%r12)
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp	hrdbf_app_maintenance_publish
.Lhrdbfw_7128:
	leaq	.Lhrdbfw_C230(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7147:
	leaq	.Lhrdbfw_C231(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7119:
	leaq	.Lhrdbfw_C229(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7148:
	leaq	.Lhrdbfw_C232(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C233:

.byte 104,98,99,58,32,68,66,70,47,78,84,88,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_close
hrdbfw_app_close:
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7153
	call	hrdbf_app_clear_view
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rbx
	xorl	%ecx, %ecx
	imulq	$126432, %rax, %rax
	movl	$0, 121872(%rbx,%rax)
	call	hrdbf_app_close_orders
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rcx
	addq	%rbx, %rcx
	call	hrdbf_file_close
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %r8
	movq	$0, 119280(%rbx,%r8)
	leaq	(%rbx,%r8), %rdx
	movl	$0, 121864(%rdx)
	movl	119264(%rdx), %ecx
	movq	$0, 119272(%rdx)
	movl	$0, 121876(%rdx)
	movq	$0, 121944(%rdx)
	imulq	$260, %rcx, %rcx
	addq	%r8, %rcx
	testl	%eax, %eax
	movb	$0, 119784(%rbx,%rcx)
	jne	.Lhrdbfw_7154
	addq	$32, %rsp
	popq	%rbx
	ret
.Lhrdbfw_7153:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7154:
	leaq	.Lhrdbfw_C233(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_close_all
hrdbfw_app_close_all:
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_7162
	.p2align 4,,10
.Lhrdbfw_7156:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbfw_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbfw_7156
	movl	$0, hrdbf_wa_cur(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
.Lhrdbfw_7162:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_neterr
hrdbfw_app_neterr:
	testq	%rcx, %rcx
	movl	hrdbf_neterr(%rip), %eax
	js	.Lhrdbfw_7164
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_7169
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, hrdbf_neterr(%rip)
.Lhrdbfw_7164:
	ret
.Lhrdbfw_7169:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_alias_stage
hrdbfw_app_alias_stage:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7179
	cmpq	$63, %rdx
	ja	.Lhrdbfw_7172
	leaq	hrdbf_app_stage(%rip), %r9
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.Lhrdbfw_7174
	.p2align 4,,10
.Lhrdbfw_7173:
	movzbl	(%rcx,%rax), %r8d
	movb	%r8b, (%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_7173
.Lhrdbfw_7174:
	movq	%rdx, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_7179:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7172:
	leaq	.Lhrdbfw_C200(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C234:

.byte 104,98,99,58,32,68,66,70,32,100,114,105,118,101,114,32,109,117,115,116,32,98,101,32,68,66,70,78,84,88,32,111,114,32,68,66,70,67,68,88,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_driver_mode
hrdbfw_app_driver_mode:
	testq	%rdx, %rdx
	je	.Lhrdbfw_7183
	subq	$40, %rsp
	testq	%rcx, %rcx
	je	.Lhrdbfw_7182
	cmpq	$6, %rdx
	jne	.Lhrdbfw_7182
	call	hrdbf_driver_mode.part.21
	testl	%eax, %eax
	js	.Lhrdbfw_7182
	cltq
	addq	$40, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_7183:
	movl	$2, %eax
	ret
.Lhrdbfw_7182:
	leaq	.Lhrdbfw_C234(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C235:

.byte 104,98,99,58,32,82,100,100,83,101,116,68,101,102,97,117,108,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rdddefault
hrdbfw_app_rdddefault:
	pushq	%rbp
	movq	%r8, %rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$200, %rsp
	testq	%rdx, %rdx
	movaps	%xmm6, 32(%rsp)
	movaps	%xmm7, 48(%rsp)
	movaps	%xmm8, 64(%rsp)
	movaps	%xmm9, 80(%rsp)
	movaps	%xmm10, 96(%rsp)
	movaps	%xmm11, 112(%rsp)
	movaps	%xmm12, 128(%rsp)
	movaps	%xmm13, 144(%rsp)
	movaps	%xmm14, 160(%rsp)
	movaps	%xmm15, 176(%rsp)
	je	.Lhrdbfw_7194
	cmpq	$6, %rdx
	jne	.Lhrdbfw_7195
	testq	%rcx, %rcx
	je	.Lhrdbfw_7195
	call	hrdbf_driver_mode.part.21
	cmpl	$1, %eax
	movl	%eax, %ebx
	ja	.Lhrdbfw_7190
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_7198
.Lhrdbfw_7190:
	movl	hrdbf_default_cdx(%rip), %eax
	leaq	.Lhrdbfw_C16(%rip), %rdi
	movl	$6, %esi
	testl	%eax, %eax
	leaq	.Lhrdbfw_C15(%rip), %rax
	cmove	%rax, %rdi
	call	*%rbp
	testq	%rax, %rax
	je	.Lhrdbfw_7199
	cmpl	$1, %ebx
	ja	.Lhrdbfw_7188
	movl	%ebx, hrdbf_default_cdx(%rip)
.Lhrdbfw_7188:
	movaps	32(%rsp), %xmm6
	movaps	48(%rsp), %xmm7
	movaps	64(%rsp), %xmm8
	movaps	80(%rsp), %xmm9
	movaps	96(%rsp), %xmm10
	movaps	112(%rsp), %xmm11
	movaps	128(%rsp), %xmm12
	movaps	144(%rsp), %xmm13
	movaps	160(%rsp), %xmm14
	movaps	176(%rsp), %xmm15
	addq	$200, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_7194:
	movl	$2, %ebx
	jmp	.Lhrdbfw_7190
.Lhrdbfw_7198:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7195:
	movl	$-1, %ebx
	jmp	.Lhrdbfw_7190
.Lhrdbfw_7199:
	leaq	.Lhrdbfw_C235(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_open
hrdbfw_app_open:
	subq	$56, %rsp
	movq	96(%rsp), %rax
	movl	$0, 40(%rsp)
	movq	%rax, 32(%rsp)
	call	hrdbf_app_open_staged
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_try_open
hrdbfw_app_try_open:
	subq	$56, %rsp
	movq	96(%rsp), %rax
	movl	$1, 40(%rsp)
	movq	%rax, 32(%rsp)
	call	hrdbf_app_open_staged
	addq	$56, %rsp
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C236:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbfw_C237:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_select
hrdbfw_app_select:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7215
	testq	%rcx, %rcx
	jne	.Lhrdbfw_7206
	leaq	hrdbf_wa_tab(%rip), %rdx
	.p2align 4,,10
.Lhrdbfw_7208:
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_7207
	addl	$1, %eax
	addq	$126432, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbfw_7208
	leaq	.Lhrdbfw_C237(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7206:
	leaq	-1(%rcx), %rax
	cmpq	$7, %rax
	ja	.Lhrdbfw_7216
	subl	$1, %ecx
	movl	%ecx, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_7207:
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_7215:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7216:
	leaq	.Lhrdbfw_C236(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_alias_area
hrdbfw_app_alias_area:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %r9
	xorl	%r10d, %r10d
	jmp	.Lhrdbfw_7224
	.p2align 4,,10
.Lhrdbfw_7218:
	addl	$1, %r10d
	addq	$126432, %r9
	cmpl	$8, %r10d
	je	.Lhrdbfw_7229
.Lhrdbfw_7224:
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_7218
	cmpq	%rdx, 121944(%r9)
	jne	.Lhrdbfw_7218
	testq	%rdx, %rdx
	je	.Lhrdbfw_7223
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_7219
	.p2align 4,,10
.Lhrdbfw_7230:
	addq	$1, %r8
	cmpq	%r8, %rdx
	je	.Lhrdbfw_7223
.Lhrdbfw_7219:
	movzbl	(%rcx,%r8), %eax
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpb	$26, %bl
	cmovb	%r11d, %eax
	cmpb	%al, 121880(%r8,%r9)
	je	.Lhrdbfw_7230
	cmpq	%rdx, %r8
	jne	.Lhrdbfw_7218
.Lhrdbfw_7223:
	movl	%r10d, %eax
	popq	%rbx
	addq	$1, %rax
	ret
	.p2align 4,,10
.Lhrdbfw_7229:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C238:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,58,32,97,108,105,97,115,32,105,115,32,110,111,116,32,111,112,101,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_select_alias
hrdbfw_app_select_alias:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7235
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbfw_7236
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_7235:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7236:
	leaq	.Lhrdbfw_C238(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_alias_enter
hrdbfw_app_alias_enter:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7244
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbfw_7237
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbfw_7237:
	addq	$40, %rsp
	ret
.Lhrdbfw_7244:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_selected
hrdbfw_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_used
hrdbfw_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %rax, %rax
	cmpb	$0, 40(%rdx,%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.section .rdata,"dr"
.Lhrdbfw_C239:

.byte 0
	.align 8
.Lhrdbfw_C240:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_alias
hrdbfw_app_alias:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	testq	%rdx, %rdx
	movl	hrdbf_wa_cur(%rip), %eax
	jne	.Lhrdbfw_7248
	imulq	$126432, %rax, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	addq	%rdx, %rax
.Lhrdbfw_7249:
	leaq	.Lhrdbfw_C239(%rip), %rcx
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	jne	.Lhrdbfw_7255
.Lhrdbfw_7250:
	call	*%r8
	testq	%rax, %rax
	je	.Lhrdbfw_7256
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_7255:
	movq	121944(%rax), %rdx
	leaq	121880(%rax), %rcx
	jmp	.Lhrdbfw_7250
	.p2align 4,,10
.Lhrdbfw_7248:
	leaq	-1(%rdx), %rax
	xorl	%edx, %edx
	leaq	.Lhrdbfw_C239(%rip), %rcx
	cmpq	$7, %rax
	ja	.Lhrdbfw_7250
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	jmp	.Lhrdbfw_7249
.Lhrdbfw_7256:
	leaq	.Lhrdbfw_C240(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_setdel
hrdbf_app_setdel:
	testq	%rcx, %rcx
	movslq	hrdbf_app_set_del(%rip), %rax
	js	.Lhrdbfw_7257
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_7263
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, hrdbf_app_set_del(%rip)
.Lhrdbfw_7257:
	ret
.Lhrdbfw_7263:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C241:

.byte 104,98,99,58,32,117,110,115,117,112,112,111,114,116,101,100,32,68,66,70,32,102,105,108,116,101,114,32,101,120,112,114,101,115,115,105,111,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_filter
hrdbfw_app_filter:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7275
	movl	hrdbf_wa_cur(%rip), %ebp
	leaq	hrdbf_wa_tab(%rip), %r12
	imulq	$126432, %rbp, %rax
	leaq	(%r12,%rax), %rsi
	cmpb	$0, 40(%rsi)
	je	.Lhrdbfw_7276
	movq	%rcx, %rdi
	movq	%rdx, %r9
	movq	%rdx, %rbx
	leaq	121952(%r12,%rax), %rcx
	movq	%rdi, %r8
	movq	%rsi, %rdx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbfw_7267
	xorl	%eax, %eax
	testq	%rbx, %rbx
	je	.Lhrdbfw_7269
	.p2align 4,,10
.Lhrdbfw_7268:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, 122328(%rsi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_7268
.Lhrdbfw_7269:
	imulq	$126432, %rbp, %rax
	addq	%r12, %rax
	movq	%rbx, 126424(%rax)
	movq	$0, 122000(%rax)
	movq	$0, 122320(%rax)
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_7275:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7267:
	leaq	.Lhrdbfw_C241(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7276:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C242:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,116,101,114,32,114,101,113,117,105,114,101,115,32,97,32,110,111,110,45,110,117,108,108,32,99,111,100,101,32,112,111,105,110,116,101,114,10,0
	.align 8
.Lhrdbfw_C243:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,116,101,114,32,116,101,120,116,32,101,120,99,101,101,100,115,32,115,116,111,114,97,103,101,32,108,105,109,105,116,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_filter_block_text
hrdbfw_app_filter_block_text:
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7292
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %r11
	imulq	$126432, %rbx, %rax
	cmpb	$0, 40(%r11,%rax)
	je	.Lhrdbfw_7293
	testq	%rcx, %rcx
	je	.Lhrdbfw_7294
	cmpq	$4096, %r8
	ja	.Lhrdbfw_7281
	testq	%rdx, %rdx
	jne	.Lhrdbfw_7286
	testq	%r8, %r8
	jne	.Lhrdbfw_7281
.Lhrdbfw_7286:
	testq	%r8, %r8
	je	.Lhrdbfw_7284
	imulq	$126432, %rbx, %r10
	xorl	%eax, %eax
	addq	%r11, %r10
	.p2align 4,,10
.Lhrdbfw_7285:
	movzbl	(%rdx,%rax), %r9d
	movb	%r9b, 122328(%r10,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.Lhrdbfw_7285
.Lhrdbfw_7284:
	imulq	$126432, %rbx, %rax
	addq	%r11, %rax
	movq	%r8, 126424(%rax)
	movl	$0, 121996(%rax)
	movq	%rcx, 122320(%rax)
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lhrdbfw_7281:
	leaq	.Lhrdbfw_C243(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7294:
	leaq	.Lhrdbfw_C242(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7293:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7292:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_filter_block
hrdbfw_app_filter_block:
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	jmp	hrdbfw_app_filter_block_text
	.p2align 4,,15
	.globl	hrdbfw_app_ordcondset
hrdbfw_app_ordcondset:
	pushq	%rbp
	xorl	%eax, %eax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rcx, %r12
	movl	$26, %ecx
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$240, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	leaq	32(%rsp), %r10
	movq	%r10, %rdi
	rep stosq
	testl	%r11d, %r11d
	jne	.Lhrdbfw_7321
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7302
	cmpq	$200, %rdx
	movq	%rdx, %rsi
	ja	.Lhrdbfw_7302
	testq	%r9, %r9
	movq	%r8, %r14
	movq	%r9, %r13
	je	.Lhrdbfw_7301
	movl	119512(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_7302
	testq	%rdx, %rdx
	jne	.Lhrdbfw_7302
.Lhrdbfw_7301:
	imulq	$126432, %rbx, %rdx
	addq	%rdi, %rdx
	movl	34028(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_7302
	movl	121876(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7302
	testq	%rsi, %rsi
	je	.Lhrdbfw_7303
	cmpb	$0, (%r12)
	je	.Lhrdbfw_7302
	leaq	1(%r12), %rax
	leaq	(%r12,%rsi), %rdx
	jmp	.Lhrdbfw_7304
	.p2align 4,,10
.Lhrdbfw_7305:
	addq	$1, %rax
	cmpb	$0, -1(%rax)
	je	.Lhrdbfw_7302
.Lhrdbfw_7304:
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_7305
	imulq	$126432, %rbx, %r15
	movq	%rsi, %r9
	movq	%r12, %r8
	movq	%r10, %rcx
	addq	%rdi, %r15
	movq	%r15, %rdx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbfw_7302
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_7307:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 119312(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbfw_7307
.Lhrdbfw_7308:
	imulq	$126432, %rbx, %rbx
	xorl	%eax, %eax
	addq	%rbx, %rdi
	testq	%r14, %r14
	setne	%al
	movq	%rsi, 119304(%rdi)
	movl	%eax, 119292(%rdi)
	xorl	%eax, %eax
	testq	%r13, %r13
	setne	%al
	movl	%eax, 119296(%rdi)
	movl	$1, %eax
	jmp	.Lhrdbfw_7296
.Lhrdbfw_7303:
	xorl	%r9d, %r9d
	movq	%r12, %r8
	movq	%r10, %rcx
	call	hrntx_filter_compile
	testl	%eax, %eax
	jne	.Lhrdbfw_7308
	.p2align 4,,10
.Lhrdbfw_7302:
	xorl	%eax, %eax
.Lhrdbfw_7296:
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
.Lhrdbfw_7321:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_order_clear
hrdbfw_app_order_clear:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7326
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7327
	xorl	%ecx, %ecx
	cmpl	$1, 121864(%rax)
	sete	%cl
	addq	$40, %rsp
	jmp	hrdbf_app_close_orders
.Lhrdbfw_7326:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7327:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_set_found
hrdbf_app_set_found:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7332
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7333
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, 119280(%rax)
	addq	$40, %rsp
	ret
.Lhrdbfw_7332:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7333:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_found
hrdbfw_app_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7339
	movl	119280(%rax), %eax
	ret
.Lhrdbfw_7339:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_recno
hrdbfw_app_recno:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7345
	movq	24(%rax), %rax
	ret
.Lhrdbfw_7345:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_valtype_pos
hrdbf_app_valtype_pos:
	movl	hrdbf_wa_cur(%rip), %r8d
	subq	$1, %rdx
	movq	%rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$7902, %r8, %r8
	leaq	4(%rdx,%r8), %rcx
	salq	$4, %rcx
	movzbl	11(%r9,%rcx), %ecx
	movl	%ecx, %r10d
	andl	$-5, %r10d
	cmpb	$66, %r10b
	je	.Lhrdbfw_7348
	cmpb	$73, %cl
	jne	.Lhrdbfw_7350
.Lhrdbfw_7348:
	leaq	hrdbf_app_vt_n(%rip), %rdx
.Lhrdbfw_7347:
	movq	%rdx, (%rax)
	movq	$1, 8(%rax)
	ret
	.p2align 4,,10
.Lhrdbfw_7350:
	cmpb	$64, %cl
	je	.Lhrdbfw_7349
	cmpb	$61, %cl
	jne	.Lhrdbfw_7351
.Lhrdbfw_7349:
	leaq	hrdbf_app_vt_t(%rip), %rdx
	movq	$1, 8(%rax)
	movq	%rdx, (%rax)
	ret
.Lhrdbfw_7351:
	leaq	4(%rdx,%r8), %rdx
	salq	$4, %rdx
	leaq	11(%r9,%rdx), %rdx
	jmp	.Lhrdbfw_7347
	.p2align 4,,15
	.globl	hrdbfw_app_lastrec
hrdbfw_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7357
	movl	16(%rax), %eax
	ret
.Lhrdbfw_7357:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_reccount
hrdbf_app_reccount:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_7358
	movl	16(%rdx), %eax
.Lhrdbfw_7358:
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_fcount
hrdbfw_app_fcount:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7366
	movzwl	36(%rax), %eax
	ret
.Lhrdbfw_7366:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_goto
hrdbfw_app_goto:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_7375
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$126432, %rdx, %r10
	leaq	(%r8,%r10), %r9
	cmpb	$0, 40(%r9)
	movl	119264(%r9), %eax
	je	.Lhrdbfw_7376
	movl	$0, 119280(%r9)
	testq	%rcx, %rcx
	jle	.Lhrdbfw_7370
	movl	16(%r9), %r11d
	cmpq	%rcx, %r11
	jnb	.Lhrdbfw_7371
.Lhrdbfw_7370:
	imulq	$126432, %rdx, %r9
	leaq	(%r8,%r9), %r10
	movl	16(%r10), %ecx
	addq	$1, %rcx
	movq	%rcx, 24(%r10)
	leaq	hrdbf_wa_tab+32(%rip), %rcx
	movl	$257, %r10d
	movw	%r10w, 6(%rcx,%r9)
.Lhrdbfw_7372:
	imulq	$1928, %rax, %rax
	imulq	$126432, %rdx, %rdx
	addq	%rdx, %rax
	cmpq	$0, 34208(%r8,%rax)
	je	.Lhrdbfw_7373
	addq	%r8, %rdx
	movl	119284(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7377
.Lhrdbfw_7373:
	addq	$40, %rsp
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.Lhrdbfw_7371:
	movq	%rcx, 24(%r9)
	leaq	hrdbf_wa_tab+32(%rip), %rcx
	xorl	%r9d, %r9d
	movw	%r9w, 6(%rcx,%r10)
	jmp	.Lhrdbfw_7372
	.p2align 4,,10
.Lhrdbfw_7377:
	movq	24(%rdx), %rcx
	call	hrdbf_app_cursor_replant
	addq	$40, %rsp
	jmp	hrdbf_app_sync_relation
.Lhrdbfw_7376:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7375:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C244:

.byte 104,98,99,58,32,68,66,70,32,114,101,108,97,116,105,111,110,32,99,104,105,108,100,32,111,114,100,101,114,32,99,104,97,110,103,101,100,32,111,114,32,117,110,115,117,112,112,111,114,116,101,100,10,0
	.align 8
.Lhrdbfw_C245:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,110,117,109,101,114,105,99,32,114,101,108,97,116,105,111,110,32,107,101,121,10,0
	.text
	.p2align 4,,15
hrdbf_app_sync_relation:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_7400
	pushq	%r15
	pushq	%r14
	pushq	%r13
	leaq	hrdbf_wa_tab(%rip), %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movq	%r13, %rsi
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$104, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdi
	movq	%rax, %r14
	imulq	$7902, %rax, %rax
	addq	%r13, %rdi
	movq	%rax, 72(%rsp)
	movq	%rdi, %r12
	movq	%rax, 40(%rsp)
	.p2align 4,,10
.Lhrdbfw_7396:
	movl	122160(%rdi,%rbx,4), %r15d
	movl	%ebx, %ebp
	movq	$0, 88(%rsp)
	testl	%r15d, %r15d
	je	.Lhrdbfw_7381
	cmpb	$0, 40(%rsi)
	je	.Lhrdbfw_7382
	movq	%rsi, %r8
	movl	%r15d, %edx
	movq	%rdi, %rcx
	call	hrdbf_app_relation_shape
	testl	%eax, %eax
	je	.Lhrdbfw_7382
	movq	24(%r12), %rax
	testq	%rax, %rax
	je	.Lhrdbfw_7386
	movl	16(%r12), %edx
	cmpq	%rdx, %rax
	ja	.Lhrdbfw_7386
	cmpb	$0, 39(%r12)
	jne	.Lhrdbfw_7386
	leaq	-1(%rax), %r10
	movzwl	34(%r12), %eax
	leal	-1(%r15), %r11d
	imulq	%rax, %r10
	movzwl	32(%r12), %eax
	addq	%rax, %r10
	movq	40(%rsp), %rax
	leaq	4(%r11,%rax), %r9
	salq	$4, %r9
	addq	%r13, %r9
	movzwl	14(%r9), %eax
	addq	%rax, %r10
	addq	(%r12), %r10
	je	.Lhrdbfw_7386
	cmpb	$78, 11(%r9)
	je	.Lhrdbfw_7403
	movl	%ebx, hrdbf_wa_cur(%rip)
	.p2align 4,,10
.Lhrdbfw_7391:
	movq	40(%rsp), %rax
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%r10, %rcx
	leaq	4(%r11,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r13,%rax), %edx
	call	hrdbf_app_seek_encoded
	jmp	.Lhrdbfw_7393
	.p2align 4,,10
.Lhrdbfw_7386:
	xorl	%ecx, %ecx
	movl	%ebx, hrdbf_wa_cur(%rip)
	call	hrdbfw_app_goto
.Lhrdbfw_7393:
	movl	%r14d, hrdbf_wa_cur(%rip)
.Lhrdbfw_7381:
	addq	$1, %rbx
	addq	$126432, %rsi
	cmpq	$8, %rbx
	jne	.Lhrdbfw_7396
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
.Lhrdbfw_7400:
	ret
	.p2align 4,,10
.Lhrdbfw_7403:
	movq	72(%rsp), %rax
	leaq	88(%rsp), %r8
	movq	%r10, %rcx
	movq	%r9, 56(%rsp)
	movq	%r11, 48(%rsp)
	movq	%r10, 64(%rsp)
	leaq	4(%rax,%r11), %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	call	hrdbf_number
	testl	%eax, %eax
	jne	.Lhrdbfw_7389
	movq	56(%rsp), %r9
	movl	%ebx, hrdbf_wa_cur(%rip)
	movq	64(%rsp), %r10
	movq	48(%rsp), %r11
	cmpb	$78, 11(%r9)
	jne	.Lhrdbfw_7391
	movl	119284(%rsi), %eax
	movq	88(%rsp), %rdx
	testl	%eax, %eax
	je	.Lhrdbfw_7394
	movl	119264(%rsi), %eax
	imulq	$126432, %rbp, %rbp
	imulq	$1928, %rax, %rax
	addq	%rax, %rbp
	cmpq	$0, 34208(%r13,%rbp)
	je	.Lhrdbfw_7394
	movq	40(%rsp), %rax
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	leaq	4(%r11,%rax), %rax
	salq	$4, %rax
	movzbl	13(%r13,%rax), %ecx
	salq	$8, %rcx
	orq	$12, %rcx
	call	hrdbfw_app_seek_dyn
	jmp	.Lhrdbfw_7393
	.p2align 4,,10
.Lhrdbfw_7394:
	movq	%rdx, %rcx
	call	hrdbfw_app_goto
	jmp	.Lhrdbfw_7393
.Lhrdbfw_7382:
	leaq	.Lhrdbfw_C244(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7389:
	leaq	.Lhrdbfw_C245(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_top
hrdbfw_app_top:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7407
	call	hrdbf_app_raw_top
	addq	$40, %rsp
	jmp	hrdbf_app_sync_relation
.Lhrdbfw_7407:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C246:

.byte 104,98,99,58,32,68,66,70,32,78,84,88,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
	.align 8
.Lhrdbfw_C247:

.byte 104,98,99,58,32,68,66,70,32,73,78,68,69,88,32,79,78,32,111,118,101,114,32,116,104,105,115,32,102,105,101,108,100,32,116,121,112,101,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,99,104,97,114,97,99,116,101,114,44,32,100,97,116,101,32,97,110,100,32,116,105,109,101,115,116,97,109,112,32,107,101,121,115,41,10,0
	.align 8
.Lhrdbfw_C248:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,40,102,111,114,109,97,116,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbfw_C249:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C250:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
.Lhrdbfw_C251:

.byte 104,98,99,58,32,72,82,86,70,80,32,100,105,115,97,108,108,111,119,115,32,105,110,100,101,120,101,115,10,0
	.align 8
.Lhrdbfw_C252:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,107,101,121,32,102,105,101,108,100,32,110,111,116,32,102,111,117,110,100,32,111,114,32,117,110,115,117,112,112,111,114,116,101,100,32,102,105,120,101,100,45,119,105,100,116,104,32,101,120,112,114,101,115,115,105,111,110,10,0
	.align 8
.Lhrdbfw_C253:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,114,101,97,116,105,111,110,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
.Lhrdbfw_C254:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,97,108,114,101,97,100,121,32,111,112,101,110,10,0
	.text
	.p2align 4,,15
hrdbf_app_indexon_internal:
	pushq	%rbp
	xorl	%eax, %eax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$576, %rsp
	movl	hrdbf_wa_cur(%rip), %r15d
	movq	%rcx, 16(%rbp)
	movl	$26, %ecx
	leaq	96(%rsp), %r12
	movq	%r12, %rdi
	rep stosq
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %r15, %rax
	cmpb	$0, 40(%rdi,%rax)
	je	.Lhrdbfw_7438
	leaq	-1(%r9), %rax
	cmpq	$254, %rax
	ja	.Lhrdbfw_7439
	movq	%rdx, %r14
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_7410
	.p2align 4,,10
.Lhrdbfw_7412:
	cmpq	%rbx, %r9
	je	.Lhrdbfw_7440
.Lhrdbfw_7427:
	movq	%rbx, %rdx
.Lhrdbfw_7410:
	movzbl	(%r8,%rdx), %eax
	testb	%al, %al
	je	.Lhrdbfw_7441
	movb	%al, 304(%rsp,%rdx)
	leaq	304(%rsp), %r13
	cmpb	$47, %al
	leaq	1(%rdx), %rbx
	je	.Lhrdbfw_7431
	cmpb	$92, %al
	jne	.Lhrdbfw_7412
.Lhrdbfw_7431:
	cmpq	%rbx, %r9
	movq	%rbx, %rcx
	jne	.Lhrdbfw_7427
.Lhrdbfw_7440:
	cmpq	%rbx, %rcx
	jnb	.Lhrdbfw_7414
	leaq	(%r8,%rcx), %rax
	movl	$1, %r9d
	addq	%rbx, %r8
	xorl	%ecx, %ecx
	.p2align 4,,10
.Lhrdbfw_7416:
	cmpb	$46, (%rax)
	cmove	%r9, %rcx
	addq	$1, %rax
	cmpq	%r8, %rax
	jne	.Lhrdbfw_7416
	testq	%rcx, %rcx
	je	.Lhrdbfw_7414
.Lhrdbfw_7417:
	imulq	$126432, %r15, %r15
	movb	$0, 304(%rsp,%rbx)
	leaq	(%rdi,%r15), %rsi
	cmpl	$4, 34020(%rsi)
	je	.Lhrdbfw_7442
	movq	16(%rbp), %r8
	movq	%r14, %r9
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_nxshape
	testl	%eax, %eax
	je	.Lhrdbfw_7443
	movl	121876(%rsi), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7444
	movzwl	124(%rsp), %ecx
	movl	$1022, %eax
	cltd
	addl	$10, %ecx
	idivl	%ecx
	movl	16(%rsi), %ecx
	leal	-1(%rax), %edx
	andl	$-2, %edx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	je	.Lhrdbfw_7445
	movq	%r13, %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbfw_7446
	call	hrdbf_app_new_order
	movq	%r12, %r9
	movq	%rsi, %r8
	movq	%r13, %rdx
	movl	119264(%rsi), %eax
	movq	%r14, 40(%rsp)
	imulq	$1928, %rax, %rax
	leaq	34208(%r15,%rax), %rcx
	movl	80(%rbp), %eax
	addq	%rdi, %rcx
	movl	%eax, 80(%rsp)
	movq	72(%rbp), %rax
	movq	%rax, 72(%rsp)
	movq	64(%rbp), %rax
	movq	%rax, 64(%rsp)
	movl	56(%rbp), %eax
	movl	%eax, 56(%rsp)
	xorl	%eax, %eax
	cmpq	$0, 48(%rbp)
	setne	%al
	movl	%eax, 48(%rsp)
	movq	16(%rbp), %rax
	movq	%rax, 32(%rsp)
	call	hrntx_file_create
	testl	%eax, %eax
	jne	.Lhrdbfw_7447
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$126432, %r8, %rax
	movl	119264(%rdi,%rax), %ecx
	imulq	$260, %rcx, %rcx
	addq	%rax, %rcx
	xorl	%eax, %eax
	addq	%rdi, %rcx
	jmp	.Lhrdbfw_7425
	.p2align 4,,10
.Lhrdbfw_7430:
	movq	%rdx, %rax
.Lhrdbfw_7425:
	movzbl	0(%r13,%rax), %edx
	cmpq	%rax, %rbx
	movb	%dl, 119784(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_7430
	imulq	$126432, %r8, %r8
	movl	$1, 119284(%rdi,%r8)
	call	hrdbfw_app_top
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
.Lhrdbfw_7414:
	movb	$46, 304(%rsp,%rbx)
	leaq	5(%rdx), %rbx
	movb	$110, 306(%rsp,%rdx)
	movb	$116, 307(%rsp,%rdx)
	movb	$120, 308(%rsp,%rdx)
	jmp	.Lhrdbfw_7417
.Lhrdbfw_7441:
	leaq	.Lhrdbfw_C250(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7439:
	leaq	.Lhrdbfw_C249(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7438:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7447:
	leaq	.Lhrdbfw_C246(%rip), %rcx
	cmpl	$4, %eax
	je	.Lhrdbfw_7424
	leaq	.Lhrdbfw_C247(%rip), %rcx
	cmpl	$3, %eax
	leaq	.Lhrdbfw_C248(%rip), %rax
	cmovne	%rax, %rcx
.Lhrdbfw_7424:
	call	hrdbf_app_fail
.Lhrdbfw_7446:
	leaq	.Lhrdbfw_C254(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7445:
	leaq	.Lhrdbfw_C246(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7444:
	leaq	.Lhrdbfw_C253(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7443:
	leaq	.Lhrdbfw_C252(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7442:
	leaq	.Lhrdbfw_C251(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_indexon
hrdbfw_app_indexon:
	subq	$88, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7451
	movq	128(%rsp), %rax
	movl	$0, 64(%rsp)
	movq	$0, 56(%rsp)
	movq	$0, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	%rax, 32(%rsp)
	call	hrdbf_app_indexon_internal
	addq	$88, %rsp
	ret
.Lhrdbfw_7451:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C255:

.byte 104,98,99,58,32,78,84,88,32,105,110,100,101,120,32,111,112,116,105,111,110,115,32,114,101,113,117,105,114,101,32,97,32,68,66,70,78,84,88,32,119,111,114,107,32,97,114,101,97,10,0
	.align 8
.Lhrdbfw_C256:

.byte 104,98,99,58,32,78,84,88,32,70,79,82,32,114,101,113,117,105,114,101,115,32,97,32,108,111,103,105,99,97,108,32,102,105,101,108,100,32,111,114,32,115,117,112,112,111,114,116,101,100,32,98,111,111,108,101,97,110,32,101,120,112,114,101,115,115,105,111,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_indexon_opts
hrdbfw_app_indexon_opts:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%r8, %r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$288, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	movq	48(%rbp), %r14
	movq	56(%rbp), %r8
	testl	%r10d, %r10d
	jne	.Lhrdbfw_7462
	movq	%rdx, %rsi
	movl	hrdbf_wa_cur(%rip), %edx
	xorl	%eax, %eax
	movq	%rcx, %rbx
	leaq	80(%rsp), %r10
	movl	$26, %ecx
	movq	%r10, %rdi
	rep stosq
	imulq	$126432, %rdx, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_7463
	movl	119512(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7464
	testq	%r8, %r8
	je	.Lhrdbfw_7457
	movzbl	(%r14), %eax
	subl	$48, %eax
	cmpb	$3, %al
	ja	.Lhrdbfw_7457
	leaq	-1(%r8), %rdi
	movq	%r9, %r13
	movq	%r10, %rcx
	leaq	1(%r14), %r15
	movq	%rdi, %r9
	movq	%r15, %r8
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbfw_7457
	movzbl	(%r14), %eax
	movq	%r13, %r9
	movq	%rdi, 56(%rsp)
	movq	%r12, %r8
	movq	%r15, 48(%rsp)
	movq	%rbx, %rcx
	movl	$0, 64(%rsp)
	movl	%eax, %edx
	andl	$1, %eax
	andl	$2, %edx
	movq	%rax, 32(%rsp)
	movl	%edx, 40(%rsp)
	movq	%rsi, %rdx
	call	hrdbf_app_indexon_internal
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
.Lhrdbfw_7457:
	leaq	.Lhrdbfw_C256(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7464:
	leaq	.Lhrdbfw_C255(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7463:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7462:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C257:

.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbfw_C258:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbfw_C259:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbfw_C260:

.byte 104,98,99,58,32,99,117,115,116,111,109,32,116,97,103,115,32,114,101,113,117,105,114,101,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_order_add
hrdbfw_app_order_add:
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
	subq	$304, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_7533
	movl	hrdbf_wa_cur(%rip), %r12d
	leaq	hrdbf_wa_tab(%rip), %r13
	imulq	$126432, %r12, %rax
	addq	%r13, %rax
	cmpl	$4, 34020(%rax)
	je	.Lhrdbfw_7534
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7535
	leaq	-1(%rdx), %rax
	movq	%rdx, %rbx
	cmpq	$254, %rax
	ja	.Lhrdbfw_7536
	xorl	%r8d, %r8d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7469
	.p2align 4,,10
.Lhrdbfw_7471:
	cmpq	%rbx, %rax
	je	.Lhrdbfw_7537
.Lhrdbfw_7469:
	movzbl	(%rcx,%rax), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_7538
	movb	%dl, 32(%rsp,%rax)
	leaq	32(%rsp), %rsi
	addq	$1, %rax
	cmpb	$47, %dl
	je	.Lhrdbfw_7505
	cmpb	$92, %dl
	jne	.Lhrdbfw_7471
.Lhrdbfw_7505:
	cmpq	%rbx, %rax
	movq	%rax, %r8
	jne	.Lhrdbfw_7469
.Lhrdbfw_7537:
	xorl	%edi, %edi
	cmpq	%rbx, %r8
	movq	%rbx, %rax
	jnb	.Lhrdbfw_7473
	movl	$1, %edx
	.p2align 4,,10
.Lhrdbfw_7475:
	cmpb	$46, (%rcx,%r8)
	cmove	%r8, %rax
	cmove	%edx, %edi
	addq	$1, %r8
	cmpq	%r8, %rbx
	jne	.Lhrdbfw_7475
.Lhrdbfw_7473:
	imulq	$126432, %r12, %r9
	addq	%r13, %r9
	movl	119512(%r9), %r14d
	testl	%r14d, %r14d
	jne	.Lhrdbfw_7539
.Lhrdbfw_7476:
	imulq	$126432, %r12, %rax
	movl	121876(%r13,%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_7540
	testl	%edi, %edi
	je	.Lhrdbfw_7541
.Lhrdbfw_7491:
	movq	%rsi, %rcx
	movb	$0, 32(%rsp,%rbx)
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbfw_7542
	call	hrdbf_app_new_order
	imulq	$126432, %r12, %r12
	movq	%rsi, %rdx
	leaq	0(%r13,%r12), %r8
	movl	119264(%r8), %eax
	movl	119512(%r8), %r9d
	imulq	$1928, %rax, %rax
	leaq	34208(%r12,%rax), %rcx
	addq	%r13, %rcx
	call	hrntx_file_open
	testl	%eax, %eax
	jne	.Lhrdbfw_7543
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$126432, %r10, %rax
	movl	119264(%r13,%rax), %r11d
	imulq	$1928, %r11, %rdx
	leaq	(%rdx,%rax), %rcx
	movl	36132(%r13,%rcx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_7497
	leaq	34208(%rax,%rdx), %rcx
	addq	%r13, %rcx
	call	hrntx_file_has_custom.part.20
	testl	%eax, %eax
	jne	.Lhrdbfw_7544
.Lhrdbfw_7497:
	imulq	$126432, %r10, %rcx
	xorl	%eax, %eax
	imulq	$260, %r11, %r11
	addq	%r11, %rcx
	addq	%r13, %rcx
	jmp	.Lhrdbfw_7498
	.p2align 4,,10
.Lhrdbfw_7504:
	movq	%rdx, %rax
.Lhrdbfw_7498:
	movzbl	(%rsi,%rax), %edx
	cmpq	%rax, %rbx
	movb	%dl, 119784(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_7504
	imulq	$126432, %r10, %r10
	movl	$1, 119284(%r13,%r10)
	call	hrdbfw_app_top
.Lhrdbfw_7530:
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
.Lhrdbfw_7539:
	cmpq	%rax, 119776(%r9)
	jne	.Lhrdbfw_7476
	testq	%rax, %rax
	je	.Lhrdbfw_7477
	movl	$1, %r10d
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_7480
	.p2align 4,,10
.Lhrdbfw_7546:
	leal	-97(%rdx), %r15d
	leal	-32(%rdx), %r11d
	cmpb	$26, %r15b
	cmovb	%r11d, %edx
.Lhrdbfw_7478:
	cmpb	%dl, 119516(%r9,%r8)
	movl	$0, %edx
	cmovne	%edx, %r10d
	addq	$1, %r8
	cmpq	%r8, %rax
	je	.Lhrdbfw_7545
.Lhrdbfw_7480:
	movzbl	(%rcx,%r8), %edx
	cmpb	$92, %dl
	jne	.Lhrdbfw_7546
	movl	$47, %edx
	jmp	.Lhrdbfw_7478
	.p2align 4,,10
.Lhrdbfw_7541:
	cmpl	$1, %r14d
	movb	$46, 32(%rsp,%rbx)
	sbbl	%edx, %edx
	andl	$11, %edx
	addl	$99, %edx
	cmpl	$1, %r14d
	sbbl	%eax, %eax
	movb	%dl, 33(%rsp,%rbx)
	leaq	3(%rbx), %rdx
	andl	$16, %eax
	addl	$100, %eax
	movb	%al, 34(%rsp,%rbx)
	addq	$4, %rbx
	movb	$120, 32(%rsp,%rdx)
	jmp	.Lhrdbfw_7491
	.p2align 4,,10
.Lhrdbfw_7542:
	imulq	$126432, %r12, %r12
	addq	%r12, %r13
	movl	%eax, 119264(%r13)
	movl	$1, 119284(%r13)
	call	hrdbfw_app_top
	jmp	.Lhrdbfw_7530
.Lhrdbfw_7545:
	testl	%r10d, %r10d
	je	.Lhrdbfw_7476
.Lhrdbfw_7477:
	imulq	$126432, %r12, %rdx
	leaq	0(%r13,%rdx), %rax
	cmpl	$1, 121864(%rax)
	je	.Lhrdbfw_7547
	call	hrdbf_app_struct_check
	jmp	.Lhrdbfw_7476
.Lhrdbfw_7547:
	movl	36132(%rax), %r9d
	movl	$0, 119264(%rax)
	testl	%r9d, %r9d
	je	.Lhrdbfw_7482
	cmpl	$1, 36080(%rax)
	ja	.Lhrdbfw_7548
.Lhrdbfw_7482:
	imulq	$126432, %r12, %r12
	movl	$1, 119284(%r13,%r12)
	call	hrdbfw_app_top
	jmp	.Lhrdbfw_7530
.Lhrdbfw_7538:
	leaq	.Lhrdbfw_C250(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7548:
	movq	34416(%rax), %rcx
	movq	%rcx, 34208(%rax)
	movq	34424(%rax), %rcx
	movq	%rcx, 34216(%rax)
	movq	34432(%rax), %rcx
	movq	%rcx, 34224(%rax)
	leaq	hrdbf_wa_tab+34432(%rip), %rcx
	movq	8(%rcx,%rdx), %r8
	movq	%r8, -200(%rcx,%rdx)
	movzwl	34448(%rax), %ecx
	movw	%cx, 34240(%rax)
	leaq	hrdbf_wa_tab+34608(%rip), %rcx
	movq	8(%rcx,%rdx), %r8
	movq	%r8, -200(%rcx,%rdx)
	movl	34544(%rax), %ecx
	movl	%ecx, 34336(%rax)
	movl	34452(%rax), %ecx
	movl	%ecx, 34244(%rax)
	leaq	hrdbf_wa_tab+34448(%rip), %rcx
	movq	8(%rcx,%rdx), %r8
	movq	%r8, -200(%rcx,%rdx)
	movq	34464(%rax), %rcx
	movl	34476(%rax), %r8d
	movq	%rcx, 34256(%rax)
	leaq	hrdbf_wa_tab+34464(%rip), %rax
	movq	8(%rax,%rdx), %rcx
	testl	%r8d, %r8d
	movq	%rcx, -200(%rax,%rdx)
	je	.Lhrdbfw_7487
	leaq	hrdbf_wa_tab+34273(%rip), %rax
	leaq	34272(%r13,%rdx), %rcx
	addq	%rdx, %rax
	leal	-1(%r8), %edx
	addq	%rdx, %rax
.Lhrdbfw_7486:
	movzbl	208(%rcx), %edx
	addq	$1, %rcx
	movb	%dl, -1(%rcx)
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_7486
.Lhrdbfw_7487:
	imulq	$126432, %r12, %rdx
	leaq	0(%r13,%rdx), %rax
	movq	34552(%rax), %rcx
	movl	34564(%rax), %r8d
	movq	%rcx, 34344(%rax)
	leaq	hrdbf_wa_tab+34560(%rip), %rcx
	movq	(%rcx,%rdx), %r9
	testl	%r8d, %r8d
	movq	%r9, -208(%rcx,%rdx)
	je	.Lhrdbfw_7485
	leaq	hrdbf_wa_tab+6(%rip), %rcx
	addq	%rcx, %rdx
	leal	-1(%r8), %ecx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rdx,%rcx,2), %rdx
.Lhrdbfw_7488:
	movzwl	34568(%rax), %ecx
	addq	$6, %rax
	movw	%cx, 34354(%rax)
	movzbl	34564(%rax), %ecx
	movb	%cl, 34356(%rax)
	movzbl	34565(%rax), %ecx
	movb	%cl, 34357(%rax)
	movzbl	34566(%rax), %ecx
	movb	%cl, 34358(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_7488
.Lhrdbfw_7485:
	imulq	$126432, %r12, %rax
	movl	$0, 36084(%r13,%rax)
	jmp	.Lhrdbfw_7482
.Lhrdbfw_7544:
	leaq	.Lhrdbfw_C260(%rip), %rcx
.Lhrdbfw_7532:
	call	hrdbf_app_fail
.Lhrdbfw_7543:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rdx
	cmpl	$0, 119512(%r13,%rdx)
	je	.Lhrdbfw_7506
	leaq	.Lhrdbfw_C257(%rip), %rcx
	cmpl	$3, %eax
	je	.Lhrdbfw_7532
.Lhrdbfw_7506:
	leaq	.Lhrdbfw_C258(%rip), %rcx
	jmp	.Lhrdbfw_7532
.Lhrdbfw_7536:
	leaq	.Lhrdbfw_C249(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7540:
	leaq	.Lhrdbfw_C259(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7533:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7535:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7534:
	leaq	.Lhrdbfw_C251(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C261:

.byte 104,98,99,58,32,67,68,88,32,102,105,101,108,100,32,97,110,100,32,116,97,103,32,110,97,109,101,115,32,109,117,115,116,32,98,101,32,49,32,116,111,32,49,48,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbfw_C262:

.byte 104,98,99,58,32,67,68,88,32,116,97,103,32,114,101,113,117,105,114,101,115,32,97,110,32,111,114,100,105,110,97,114,121,32,105,100,101,110,116,105,102,105,101,114,10,0
	.align 8
.Lhrdbfw_C263:

.byte 104,98,99,58,32,110,97,116,105,118,101,32,67,68,88,32,99,114,101,97,116,105,111,110,32,114,101,113,117,105,114,101,115,32,97,32,99,104,97,114,97,99,116,101,114,32,102,105,101,108,100,32,111,114,32,115,117,112,112,111,114,116,101,100,32,102,105,120,101,100,45,119,105,100,116,104,32,101,120,112,114,101,115,115,105,111,110,44,32,110,117,109,101,114,105,99,32,78,32,60,61,49,54,32,111,114,32,100,97,116,101,32,102,105,101,108,100,10,0
	.align 8
.Lhrdbfw_C264:

.byte 104,98,99,58,32,99,117,115,116,111,109,32,116,97,103,32,114,101,113,117,105,114,101,115,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,119,105,116,104,111,117,116,32,70,79,82,32,111,114,32,85,78,73,81,85,69,10,0
	.align 8
.Lhrdbfw_C265:

.byte 104,98,99,58,32,67,68,88,32,70,79,82,32,114,101,113,117,105,114,101,115,32,97,32,108,111,103,105,99,97,108,32,102,105,101,108,100,32,111,114,32,115,117,112,112,111,114,116,101,100,32,98,111,111,108,101,97,110,32,101,120,112,114,101,115,115,105,111,110,10,0
	.align 8
.Lhrdbfw_C266:

.byte 104,98,99,58,32,67,68,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,110,32,101,120,105,115,116,105,110,103,32,110,111,110,45,99,117,115,116,111,109,32,116,97,103,10,0
	.align 8
.Lhrdbfw_C267:

.byte 104,98,99,58,32,67,68,88,32,100,117,112,108,105,99,97,116,101,32,116,97,103,32,111,114,32,117,110,115,117,112,112,111,114,116,101,100,32,98,97,103,32,99,97,112,97,99,105,116,121,10,0
	.align 8
.Lhrdbfw_C268:

.byte 104,98,99,58,32,67,68,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,101,120,105,115,116,105,110,103,32,98,97,103,10,0
	.align 8
.Lhrdbfw_C269:

.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,114,101,113,117,105,114,101,115,32,110,111,32,101,120,105,115,116,105,110,103,32,111,112,101,110,32,111,114,100,101,114,10,0
.Lhrdbfw_C270:

.byte 104,98,99,58,32,67,68,88,32,105,110,100,101,120,32,97,108,114,101,97,100,121,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C271:

.byte 104,98,99,58,32,68,66,70,32,97,108,114,101,97,100,121,32,100,101,99,108,97,114,101,115,32,97,32,115,116,114,117,99,116,117,114,97,108,32,105,110,100,101,120,10,0
	.align 8
.Lhrdbfw_C272:

.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
.Lhrdbfw_C273:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,67,68,88,32,102,105,108,101,110,97,109,101,10,0
	.align 8
.Lhrdbfw_C274:

.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C275:

.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,105,109,97,103,101,32,118,97,108,105,100,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C276:

.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,105,110,99,111,109,112,108,101,116,101,32,102,105,108,101,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.align 8
.Lhrdbfw_C277:

.byte 104,98,99,58,32,67,68,88,32,101,120,99,108,117,115,105,118,101,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,59,32,101,120,105,115,116,105,110,103,32,102,105,108,101,115,32,97,114,101,32,110,111,116,32,114,101,112,108,97,99,101,100,10,0
	.align 8
.Lhrdbfw_C278:

.byte 104,98,99,58,32,67,68,88,32,114,101,111,112,101,110,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,110,101,119,32,102,105,108,101,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.align 8
.Lhrdbfw_C279:

.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,99,111,117,108,100,32,110,111,116,32,114,101,111,112,101,110,32,116,104,101,32,110,101,119,32,105,110,100,101,120,10,0
	.align 8
.Lhrdbfw_C280:

.byte 104,98,99,58,32,67,68,88,32,104,101,97,100,101,114,32,119,114,105,116,101,32,97,110,100,32,114,111,108,108,98,97,99,107,32,102,97,105,108,101,100,59,32,110,101,119,32,105,110,100,101,120,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbfw_C281:

.byte 104,98,99,58,32,67,68,88,32,104,101,97,100,101,114,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C282:

.byte 104,98,99,58,32,67,68,88,32,104,101,97,100,101,114,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,110,101,119,32,105,110,100,101,120,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.align 8
.Lhrdbfw_C283:

.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,99,111,117,108,100,32,110,111,116,32,109,97,114,107,32,116,104,101,32,68,66,70,32,104,101,97,100,101,114,10,0
	.text
	.p2align 4,,15
hrdbf_app_create_cdx_file.constprop.71:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	leaq	hrdbf_wa_tab(%rip), %r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$2384, %rsp
	movq	%rcx, 16(%rbp)
	movl	$26, %ecx
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	304(%rsp), %rdi
	movl	96(%rbp), %r15d
	movq	%rdi, 144(%rsp)
	imulq	$126432, %rax, %rbx
	movq	%rax, 120(%rsp)
	leaq	(%r12,%rbx), %rax
	movq	%rax, 152(%rsp)
	movq	32960(%rax), %rax
	movzbl	28(%rax), %eax
	movb	%al, 96(%rsp)
	xorl	%eax, %eax
	rep stosq
	leaq	512(%rsp), %rdi
	movl	$26, %ecx
	movq	%rdi, 104(%rsp)
	rep stosq
	movq	16(%rbp), %rax
	cmpb	$0, (%rax)
	je	.Lhrdbfw_7550
	leaq	-1(%r8), %rax
	movq	%r8, %rsi
	cmpq	$9, %rax
	ja	.Lhrdbfw_7550
	movq	48(%rbp), %rax
	subq	$1, %rax
	cmpq	$199, %rax
	ja	.Lhrdbfw_7550
	leaq	(%r8,%rdx), %rcx
	movq	%rdx, %r13
	movq	%r9, %r14
	movabs	$149533581247487, %r8
	.p2align 4,,10
.Lhrdbfw_7554:
	movzbl	(%rdx), %eax
	subl	$48, %eax
	cmpb	$47, %al
	jbe	.Lhrdbfw_7732
.Lhrdbfw_7552:
	leaq	.Lhrdbfw_C262(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7732:
	btq	%rax, %r8
	jnc	.Lhrdbfw_7552
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_7554
	movq	48(%rbp), %r9
	movq	%r14, %r8
	movq	152(%rsp), %rdx
	movq	144(%rsp), %rcx
	call	hrdbfw_local_cxshape
	testl	%eax, %eax
	je	.Lhrdbfw_7733
	movl	64(%rbp), %edi
	testl	%edi, %edi
	setne	140(%rsp)
	movzbl	140(%rsp), %eax
	movl	%eax, 508(%rsp)
	movl	72(%rbp), %eax
	testl	%eax, %eax
	setne	%dl
	movzbl	%dl, %eax
	movl	%eax, 340(%rsp)
	xorl	%eax, %eax
	testl	%r15d, %r15d
	setne	%al
	movl	%eax, 344(%rsp)
	je	.Lhrdbfw_7556
	movl	56(%rbp), %eax
	xorl	$1, %eax
	andl	$1, %eax
	cmpq	$0, 88(%rbp)
	setne	%cl
	orb	%cl, %al
	jne	.Lhrdbfw_7674
	testb	%dl, %dl
	jne	.Lhrdbfw_7674
	movq	80(%rbp), %r8
	xorl	%r9d, %r9d
	movq	152(%rsp), %rdx
	movq	144(%rsp), %rcx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbfw_7663
	movzwl	332(%rsp), %eax
	movw	%ax, 94(%rsp)
	movl	%eax, 136(%rsp)
.Lhrdbfw_7662:
	imulq	$126432, 120(%rsp), %rax
	addq	%r12, %rax
	movl	121864(%rax), %edx
	cmpl	$1, %edx
	je	.Lhrdbfw_7734
	movl	104(%rbp), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_7659
	orl	119268(%rax), %edx
	jne	.Lhrdbfw_7632
	movq	16(%rbp), %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbfw_7735
	movl	56(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_7635
	testb	$1, 96(%rsp)
	jne	.Lhrdbfw_7736
.Lhrdbfw_7635:
	imulq	$126432, 120(%rsp), %r15
	movl	136(%rsp), %edx
	leal	-1(%rdx), %eax
	addq	%r12, %r15
	cmpl	$239, %eax
	movl	16(%r15), %ecx
	ja	.Lhrdbfw_7636
	call	hrcdx_tree_capacity.part.16
	leaq	-1(%rax), %rdx
	cmpq	$67106303, %rdx
	ja	.Lhrdbfw_7636
	movq	16(%rbp), %rcx
	addq	$2560, %rax
	movq	%rax, 128(%rsp)
	leaq	720(%rsp), %rax
	movq	%rax, %rdx
	movq	%rax, 112(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_7737
	leaq VirtualAlloc(%rip), %r11
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movl	16(%r15), %edi
	movq	128(%rsp), %rdx
	movq	%r11, 80(%rsp)
	call	*%r11
	addq	$7, %rdi
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%rax, %rbx
	movl	16(%r15), %eax
	shrq	$3, %rdi
	movl	$12288, %r8d
	movq	80(%rsp), %r11
	leal	1(%rax), %r15d
	movl	136(%rsp), %eax
	addl	$16, %eax
	imulq	%rax, %r15
	addq	%r15, %rdi
	movq	128(%rsp), %r15
	shrq	$9, %r15
	addq	$7, %r15
	shrq	$3, %r15
	addq	%rdi, %r15
	movq	%r15, %rdx
	call	*%r11
	testq	%rbx, %rbx
	movq	%rax, %rdi
	je	.Lhrdbfw_7675
	testq	%rax, %rax
	je	.Lhrdbfw_7675
	movq	128(%rsp), %rcx
	movq	%rbx, %rax
	leaq	(%rcx,%rbx), %rdx
	.p2align 4,,10
.Lhrdbfw_7641:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_7641
	movl	$1, %eax
	movq	%rbx, %rdx
	movl	$1024, (%rbx)
	movw	%ax, 510(%rbx)
	subq	%rsi, %rdx
	movabs	$-4294901757, %rax
	movq	%rax, 1024(%rbx)
	movl	$485, %eax
	movl	$31457290, 12(%rbx)
	subl	%esi, %eax
	movb	%al, 1036(%rbx)
	movabs	$1157160121948700417, %rax
	movq	%rax, 1037(%rbx)
	movl	$10, %eax
	subl	%esi, %eax
	movl	$65537, 504(%rbx)
	sall	$4, %eax
	movb	$6, 1049(%rbx)
	movb	%al, 1050(%rbx)
	leaq	1536(%rdx), %rcx
	xorl	%eax, %eax
	movl	$-1, 1032(%rbx)
	movl	$197636, 1045(%rbx)
	.p2align 4,,10
.Lhrdbfw_7642:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbfw_7642
	movzwl	94(%rsp), %eax
	movl	$352, %r11d
	movl	$256, %esi
	movl	$2560, 1536(%rbx)
	movq	48(%rbp), %rcx
	movw	%r11w, 1550(%rbx)
	movw	%si, 2041(%rbx)
	movb	$0, 2043(%rbx)
	movw	%ax, 1548(%rbx)
	movzwl	48(%rbp), %eax
	movb	$0, 2047(%rbx)
	addl	$1, %eax
	movb	%al, 2040(%rbx)
	movb	%al, 2046(%rbx)
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_7643:
	movzbl	(%r14,%rax), %edx
	movb	%dl, 2048(%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	ja	.Lhrdbfw_7643
	movq	144(%rsp), %rsi
	leaq	1536(%rbx), %rcx
	movb	$0, 2039(%rbx)
	movzbl	140(%rsp), %eax
	movq	48(%rbp), %r8
	movq	%rsi, %rdx
	movb	%al, 2038(%rbx)
	call	hrcdx_options.isra.17
	movq	%rsi, %r9
	movq	%rbx, %rdx
	movq	%r15, 48(%rsp)
	movq	152(%rsp), %rax
	movq	%rdi, 40(%rsp)
	movl	$3072, %r8d
	movq	%rbx, %rcx
	movq	%rax, 32(%rsp)
	call	hrcdx_build
	imulq	$126432, 120(%rsp), %rsi
	movq	%rax, %r13
	addq	%r12, %rsi
	testq	%r13, %r13
	movl	16(%rsi), %edx
	leaq	0(,%rdx,8), %rax
	je	.Lhrdbfw_7646
	cmpq	%r13, 128(%rsp)
	jb	.Lhrdbfw_7646
	movq	104(%rsp), %rcx
	subq	%rax, %r15
	addq	%rdi, %rax
	movq	%rdx, 40(%rsp)
	movq	152(%rsp), %r9
	movq	%r15, 56(%rsp)
	movq	%r13, %r8
	movq	%rbx, %rdx
	movl	$0, 64(%rsp)
	movq	%rax, 48(%rsp)
	movq	%rdi, 32(%rsp)
	call	hrcdx_open_tag
	testl	%eax, %eax
	jne	.Lhrdbfw_7646
	movq	112(%rsp), %rcx
	xorl	%r10d, %r10d
	movl	%r13d, %r8d
	movq	%rbx, %rdx
	movw	%r10w, 544(%rsp)
	movq	$0, 512(%rsp)
	movq	$0, 520(%rsp)
	movq	$0, 528(%rsp)
	movq	$0, 536(%rsp)
	movq	$0, 712(%rsp)
	movl	$0, 640(%rsp)
	movl	$0, 548(%rsp)
	movq	$0, 552(%rsp)
	movq	$0, 560(%rsp)
	movq	$0, 568(%rsp)
	movq	$0, 648(%rsp)
	movq	$0, 656(%rsp)
	call	hrdbfw_create_new
	xorl	%edx, %edx
	movq	%rbx, %rcx
	movl	$32768, %r8d
	movl	%eax, %r13d
	leaq VirtualFree(%rip), %rbx
	call	*%rbx
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%rdi, %rcx
	call	*%rbx
	testl	%r13d, %r13d
	js	.Lhrdbfw_7738
	je	.Lhrdbfw_7739
	call	hrdbf_app_new_order
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, %r9d
	movq	152(%rsp), %r8
	imulq	$126432, %rax, %rax
	movl	119264(%r12,%rax), %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	movq	16(%rbp), %rdx
	addq	%r12, %rcx
	call	hrntx_file_open
	testl	%eax, %eax
	jne	.Lhrdbfw_7740
	movl	56(%rbp), %r9d
	movl	hrdbf_wa_cur(%rip), %r8d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_7741
.Lhrdbfw_7651:
	imulq	$126432, %r8, %rax
	movq	16(%rbp), %rsi
	movq	16(%rbp), %r9
	movzbl	(%rsi), %edx
	movl	119264(%r12,%rax), %ecx
	imulq	$260, %rcx, %rcx
	addq	%rax, %rcx
	xorl	%eax, %eax
	addq	%r12, %rcx
	testb	%dl, %dl
	movb	%dl, 119784(%rcx)
	je	.Lhrdbfw_7657
	.p2align 4,,10
.Lhrdbfw_7658:
	addq	$1, %rax
	movzbl	(%r9,%rax), %edx
	testb	%dl, %dl
	movb	%dl, 119784(%rcx,%rax)
	jne	.Lhrdbfw_7658
.Lhrdbfw_7657:
	imulq	$126432, %r8, %r8
	movl	$1, 119284(%r12,%r8)
	call	hrdbfw_app_top
.Lhrdbfw_7549:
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
.Lhrdbfw_7556:
	movq	88(%rbp), %r9
	movq	80(%rbp), %r8
	movq	152(%rsp), %rdx
	movq	144(%rsp), %rcx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbfw_7663
	movl	56(%rbp), %r11d
	movzwl	332(%rsp), %eax
	testl	%r11d, %r11d
	movw	%ax, 94(%rsp)
	movl	%eax, 136(%rsp)
	jne	.Lhrdbfw_7662
	movq	16(%rbp), %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	js	.Lhrdbfw_7563
	movslq	%eax, %rdi
	imulq	$1928, %rdi, %rdi
	leaq	(%rdi,%rbx), %rcx
.Lhrdbfw_7561:
	movl	104(%rbp), %r10d
	leaq	34208(%r12,%rcx), %rcx
	movq	%rcx, 128(%rsp)
	leaq	176(%rsp), %r14
	imulq	$126432, 120(%rsp), %rdx
	leaq	(%r12,%rdx), %r15
	movl	%eax, 119264(%r15)
	movl	%eax, %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	testl	%r10d, %r10d
	je	.Lhrdbfw_7564
	leaq	(%r12,%rax), %r15
	movq	%r14, %r8
	movq	36104(%r15), %rdx
	movq	36088(%r15), %rcx
	call	hrcdx_directory
	testl	%eax, %eax
	je	.Lhrdbfw_7566
	cmpl	36080(%r15), %eax
	je	.Lhrdbfw_7742
.Lhrdbfw_7566:
	leaq	.Lhrdbfw_C266(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7740:
	movq	112(%rsp), %rcx
	call DeleteFileW
	testl	%eax, %eax
	jne	.Lhrdbfw_7650
	leaq	.Lhrdbfw_C278(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7663:
	leaq	.Lhrdbfw_C265(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7563:
	movl	104(%rbp), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_7659
	imulq	$126432, 120(%rsp), %rax
	cmpl	$8, 119268(%r12,%rax)
	jne	.Lhrdbfw_7635
	leaq	.Lhrdbfw_C139(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7650:
	leaq	.Lhrdbfw_C279(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7734:
	movq	%rbx, %rcx
	xorl	%edi, %edi
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7561
.Lhrdbfw_7564:
	addq	%r12, %rax
	movq	%r14, %r8
	movq	36104(%rax), %rdx
	movq	36088(%rax), %rcx
	call	hrcdx_directory
	movl	%eax, 140(%rsp)
	subl	$1, %eax
	cmpl	$6, %eax
	movl	%eax, 120(%rsp)
	ja	.Lhrdbfw_7591
	movzwl	334(%rsp), %eax
	cmpw	36(%r15), %ax
	movw	%ax, 136(%rsp)
	jnb	.Lhrdbfw_7591
	leaq	166(%rsp), %rdx
	xorl	%eax, %eax
.Lhrdbfw_7594:
	cmpq	%rax, %rsi
	movl	$32, %ecx
	jbe	.Lhrdbfw_7593
	movzbl	0(%r13,%rax), %ecx
	leal	-97(%rcx), %r9d
	leal	-32(%rcx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %ecx
.Lhrdbfw_7593:
	movb	%cl, (%rax,%rdx)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.Lhrdbfw_7594
	movq	%r14, %rcx
	xorl	%r15d, %r15d
.Lhrdbfw_7599:
	xorl	%eax, %eax
.Lhrdbfw_7598:
	movzbl	(%rax,%rdx), %esi
	cmpb	%sil, (%rcx,%rax)
	jne	.Lhrdbfw_7743
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.Lhrdbfw_7598
.Lhrdbfw_7591:
	leaq	.Lhrdbfw_C267(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7741:
	movzbl	96(%rsp), %edi
	imulq	$126432, %r8, %r8
	movl	$28, %edx
	movl	$1, %r9d
	leaq	176(%rsp), %rbx
	orl	$1, %edi
	movq	34040(%r12,%r8), %rcx
	movq	%rbx, %r8
	movb	%dil, 176(%rsp)
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	jne	.Lhrdbfw_7744
	movq	32960(%rsi), %rax
	movl	hrdbf_wa_cur(%rip), %r8d
	movb	%dil, 28(%rax)
	imulq	$126432, %r8, %rax
	movl	$1, 121864(%r12,%rax)
	jmp	.Lhrdbfw_7651
.Lhrdbfw_7659:
	leaq	.Lhrdbfw_C268(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7743:
	jb	.Lhrdbfw_7596
.Lhrdbfw_7597:
	movl	120(%rsp), %esi
	leaq	34416(%rdi,%rbx), %r11
	leaq	720(%rsp), %rax
	addq	%r12, %r11
	movq	%rax, 112(%rsp)
	imulq	$208, %rsi, %rbx
	leaq	208(%rax,%rbx), %rdi
.Lhrdbfw_7606:
	cmpl	$1, 140(%rsp)
	movq	128(%rsp), %rcx
	cmovne	%r11, %rcx
	movq	(%rcx), %r8
	movq	%r8, (%rax)
	movq	8(%rcx), %r8
	movq	%r8, 8(%rax)
	movq	16(%rcx), %r8
	movq	%r8, 16(%rax)
	movl	24(%rcx), %r8d
	movl	%r8d, 24(%rax)
	movzwl	28(%rcx), %r8d
	movw	%r8w, 28(%rax)
	movzwl	30(%rcx), %r8d
	movw	%r8w, 30(%rax)
	movzwl	32(%rcx), %r8d
	movw	%r8w, 32(%rax)
	movl	204(%rcx), %r8d
	movl	%r8d, 204(%rax)
	movl	200(%rcx), %r8d
	movl	%r8d, 200(%rax)
	movl	128(%rcx), %r8d
	movl	%r8d, 128(%rax)
	movl	36(%rcx), %r8d
	movl	%r8d, 36(%rax)
	movl	40(%rcx), %r8d
	movl	%r8d, 40(%rax)
	movl	44(%rcx), %r8d
	movl	%r8d, 44(%rax)
	movq	48(%rcx), %r8
	movq	%r8, 48(%rax)
	movl	56(%rcx), %r8d
	movl	%r8d, 56(%rax)
	movl	60(%rcx), %r9d
	xorl	%r8d, %r8d
	movl	%r9d, 60(%rax)
	leal	-1(%r9), %r10d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_7604
	jmp	.Lhrdbfw_7605
	.p2align 4,,10
.Lhrdbfw_7672:
	movq	%r9, %r8
.Lhrdbfw_7604:
	movzbl	64(%rcx,%r8), %r9d
	cmpq	%r10, %r8
	movb	%r9b, 64(%rax,%r8)
	leaq	1(%r8), %r9
	jne	.Lhrdbfw_7672
.Lhrdbfw_7605:
	movq	136(%rcx), %r8
	movl	148(%rcx), %r9d
	movq	%r8, 136(%rax)
	movl	144(%rcx), %r8d
	testl	%r9d, %r9d
	movl	%r9d, 148(%rax)
	movl	%r8d, 144(%rax)
	je	.Lhrdbfw_7603
	leaq	152(%rcx), %r8
	subl	$1, %r9d
	leaq	(%r9,%r9,2), %r9
	leaq	158(%rcx,%r9,2), %r10
	movq	%rax, %rcx
.Lhrdbfw_7608:
	movzwl	(%r8), %r9d
	addq	$6, %r8
	addq	$6, %rcx
	movw	%r9w, 146(%rcx)
	movzbl	-4(%r8), %r9d
	movb	%r9b, 148(%rcx)
	movzbl	-3(%r8), %r9d
	movb	%r9b, 149(%rcx)
	movzbl	-2(%r8), %r9d
	movb	%r9b, 150(%rcx)
	cmpq	%r10, %r8
	jne	.Lhrdbfw_7608
.Lhrdbfw_7603:
	addq	$208, %rax
	addq	$208, %r11
	cmpq	%rdi, %rax
	jne	.Lhrdbfw_7606
	cmpl	%r15d, 140(%rsp)
	jbe	.Lhrdbfw_7618
	movq	112(%rsp), %rdi
	movq	%rsi, %r8
	movq	%rsi, %r13
	movl	140(%rsp), %r9d
	salq	$4, %r8
	negq	%r13
	leaq	10(%r14,%r8), %r10
	movl	120(%rsp), %r8d
	salq	$4, %r13
	leaq	(%rdi,%rbx), %rax
	imulq	$208, %r9, %rbx
	movq	%r9, %r11
	subl	%r15d, %r8d
	salq	$4, %r11
	subq	%r8, %r9
	movq	%r9, %r8
	salq	$4, %r8
	leaq	(%rdi,%rbx), %rcx
	movq	%r8, 120(%rsp)
	imulq	$-208, %rsi, %rdi
	movq	112(%rsp), %rsi
	addq	$6, %rsi
	movq	%rsi, 104(%rsp)
.Lhrdbfw_7617:
	leaq	-10(%r10), %r8
.Lhrdbfw_7611:
	movzbl	(%r8), %esi
	leaq	(%r8,%r13), %r9
	addq	$1, %r8
	cmpq	%r10, %r8
	movb	%sil, (%r9,%r11)
	jne	.Lhrdbfw_7611
	movq	(%rax), %r8
	movq	%r8, (%rcx)
	movq	8(%rax), %r8
	movq	%r8, 8(%rcx)
	movq	16(%rax), %r8
	movq	%r8, 16(%rcx)
	movl	24(%rax), %r8d
	movl	%r8d, 24(%rcx)
	movzwl	28(%rax), %r8d
	movw	%r8w, 28(%rcx)
	movzwl	30(%rax), %r8d
	movw	%r8w, 30(%rcx)
	movzwl	32(%rax), %r8d
	movw	%r8w, 32(%rcx)
	movl	204(%rax), %r8d
	movl	%r8d, 204(%rcx)
	movl	200(%rax), %r8d
	movl	%r8d, 200(%rcx)
	movl	128(%rax), %r8d
	movl	%r8d, 128(%rcx)
	movl	36(%rax), %r8d
	movl	%r8d, 36(%rcx)
	movl	40(%rax), %r8d
	movl	%r8d, 40(%rcx)
	movl	44(%rax), %r8d
	movl	%r8d, 44(%rcx)
	movq	48(%rax), %r8
	movq	%r8, 48(%rcx)
	movl	56(%rax), %r8d
	movl	%r8d, 56(%rcx)
	movl	60(%rax), %r8d
	movl	%r8d, 60(%rcx)
	movl	60(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_7616
	leaq	64(%rax), %r8
	subl	$1, %r9d
	movq	%rax, 96(%rsp)
	leaq	65(%rax,%r9), %rsi
.Lhrdbfw_7615:
	movzbl	(%r8), %eax
	leaq	(%r8,%rdi), %r9
	addq	$1, %r8
	cmpq	%rsi, %r8
	movb	%al, (%r9,%rbx)
	jne	.Lhrdbfw_7615
	movq	96(%rsp), %rax
.Lhrdbfw_7616:
	movq	136(%rax), %r8
	movq	%r8, 136(%rcx)
	movl	144(%rax), %r8d
	movl	%r8d, 144(%rcx)
	movl	148(%rax), %r8d
	movl	%r8d, 148(%rcx)
	movl	148(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_7614
	subl	$1, %r8d
	movq	%rax, 96(%rsp)
	leaq	(%r8,%r8,2), %r9
	movq	104(%rsp), %r8
	subq	%rdi, %r8
	leaq	(%r8,%r9,2), %rsi
	movq	%rcx, %r9
	movq	%rax, %r8
.Lhrdbfw_7619:
	movzwl	152(%r8), %eax
	addq	$6, %r8
	addq	$6, %r9
	movw	%ax, 146(%r9)
	movzbl	148(%r8), %eax
	movb	%al, 148(%r9)
	movzbl	149(%r8), %eax
	movb	%al, 149(%r9)
	movzbl	150(%r8), %eax
	movb	%al, 150(%r9)
	cmpq	%rsi, %r8
	jne	.Lhrdbfw_7619
	movq	96(%rsp), %rax
.Lhrdbfw_7614:
	subq	$208, %rax
	addq	$16, %r13
	subq	$16, %r10
	subq	$208, %rcx
	addq	$208, %rdi
	subq	$208, %rbx
	cmpq	120(%rsp), %r11
	leaq	-16(%r11), %r8
	je	.Lhrdbfw_7618
	movq	%r8, %r11
	jmp	.Lhrdbfw_7617
.Lhrdbfw_7596:
	addl	$1, %r15d
	addq	$16, %rcx
	cmpl	%r15d, 140(%rsp)
	jne	.Lhrdbfw_7599
	jmp	.Lhrdbfw_7597
.Lhrdbfw_7744:
	movzbl	96(%rsp), %eax
	movl	$1, %r9d
	movq	%rbx, %r8
	movl	$28, %edx
	movb	%al, 176(%rsp)
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movq	34040(%r12,%rax), %rcx
	call	hrdbfw_local_write_handle
	testl	%eax, %eax
	jne	.Lhrdbfw_7745
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119264(%r12,%rax), %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	addq	%r12, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_7746
	movq	112(%rsp), %rcx
	call DeleteFileW
	testl	%eax, %eax
	jne	.Lhrdbfw_7655
	leaq	.Lhrdbfw_C282(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7742:
	movl	344(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_7566
	leaq	166(%rsp), %rdx
	xorl	%ecx, %ecx
.Lhrdbfw_7569:
	cmpq	%rcx, %rsi
	movl	$32, %r8d
	jbe	.Lhrdbfw_7568
	movzbl	0(%r13,%rcx), %r8d
	leal	-97(%r8), %r10d
	leal	-32(%r8), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %r8d
.Lhrdbfw_7568:
	movb	%r8b, (%rcx,%rdx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.Lhrdbfw_7569
	movq	%r14, %r8
	xorl	%r11d, %r11d
.Lhrdbfw_7570:
	xorl	%ecx, %ecx
.Lhrdbfw_7572:
	movzbl	(%rcx,%rdx), %esi
	cmpb	%sil, (%r8,%rcx)
	jne	.Lhrdbfw_7571
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.Lhrdbfw_7572
	cmpl	%r11d, %eax
	je	.Lhrdbfw_7566
	leaq	34416(%rdi,%rbx), %rdi
	leal	-1(%rax), %ebx
	addq	%r12, %rdi
	imulq	$208, %rbx, %rbx
	leaq	720(%rsp), %rsi
	movq	%rsi, 112(%rsp)
	movq	%rsi, %rdx
	leaq	928(%rsp), %rsi
	addq	%rsi, %rbx
.Lhrdbfw_7579:
	movq	128(%rsp), %r8
	cmpl	$1, %eax
	cmovne	%rdi, %r8
	movq	(%r8), %rcx
	movl	60(%r8), %r9d
	movq	%rcx, (%rdx)
	movq	8(%r8), %rcx
	leal	-1(%r9), %r10d
	movq	%rcx, 8(%rdx)
	movq	16(%r8), %rcx
	movq	%rcx, 16(%rdx)
	movl	24(%r8), %ecx
	movl	%ecx, 24(%rdx)
	movzwl	28(%r8), %ecx
	movw	%cx, 28(%rdx)
	movzwl	30(%r8), %ecx
	movw	%cx, 30(%rdx)
	movzwl	32(%r8), %ecx
	movw	%cx, 32(%rdx)
	movl	204(%r8), %ecx
	movl	%ecx, 204(%rdx)
	movl	200(%r8), %ecx
	movl	%ecx, 200(%rdx)
	movl	128(%r8), %ecx
	movl	%ecx, 128(%rdx)
	movl	36(%r8), %ecx
	movl	%ecx, 36(%rdx)
	movl	40(%r8), %ecx
	movl	%ecx, 40(%rdx)
	movl	44(%r8), %ecx
	movl	%ecx, 44(%rdx)
	movq	48(%r8), %rcx
	movq	%rcx, 48(%rdx)
	movl	56(%r8), %ecx
	movl	%ecx, 56(%rdx)
	xorl	%ecx, %ecx
	testl	%r9d, %r9d
	movl	%r9d, 60(%rdx)
	jne	.Lhrdbfw_7577
	jmp	.Lhrdbfw_7578
	.p2align 4,,10
.Lhrdbfw_7669:
	movq	%r9, %rcx
.Lhrdbfw_7577:
	movzbl	64(%r8,%rcx), %r9d
	cmpq	%rcx, %r10
	movb	%r9b, 64(%rdx,%rcx)
	leaq	1(%rcx), %r9
	jne	.Lhrdbfw_7669
.Lhrdbfw_7578:
	movq	136(%r8), %rcx
	movl	148(%r8), %r9d
	movq	%rcx, 136(%rdx)
	movl	144(%r8), %ecx
	testl	%r9d, %r9d
	movl	%r9d, 148(%rdx)
	movl	%ecx, 144(%rdx)
	je	.Lhrdbfw_7576
	leaq	152(%r8), %rcx
	subl	$1, %r9d
	leaq	(%r9,%r9,2), %r9
	leaq	158(%r8,%r9,2), %r9
.Lhrdbfw_7581:
	movzwl	(%rcx), %r8d
	addq	$6, %rcx
	addq	$6, %rdx
	movw	%r8w, 146(%rdx)
	movzbl	-4(%rcx), %r8d
	movb	%r8b, 148(%rdx)
	movzbl	-3(%rcx), %r8d
	movb	%r8b, 149(%rdx)
	movzbl	-2(%rcx), %r8d
	movb	%r8b, 150(%rdx)
	cmpq	%r9, %rcx
	jne	.Lhrdbfw_7581
.Lhrdbfw_7576:
	addq	$208, %rdi
	cmpq	%rsi, %rbx
	movq	%rsi, %rdx
	je	.Lhrdbfw_7718
	addq	$208, %rsi
	jmp	.Lhrdbfw_7579
.Lhrdbfw_7571:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%r11d, %eax
	jne	.Lhrdbfw_7570
	jmp	.Lhrdbfw_7566
	.p2align 4,,10
.Lhrdbfw_7655:
	leaq	.Lhrdbfw_C283(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7618:
	leaq	10(%rdx), %r8
	movl	%r15d, %eax
	movq	%rax, %rcx
	salq	$4, %rcx
	addq	%r14, %rcx
.Lhrdbfw_7610:
	movzbl	(%rdx), %r9d
	addq	$1, %rdx
	addq	$1, %rcx
	movb	%r9b, -1(%rcx)
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_7610
	imulq	$208, %rax, %rdx
	movq	304(%rsp), %rcx
	movzwl	136(%rsp), %esi
	movq	%rcx, 720(%rsp,%rdx)
	movq	312(%rsp), %rcx
	movw	%si, 750(%rsp,%rdx)
	movq	%rcx, 728(%rsp,%rdx)
	movq	320(%rsp), %rcx
	movq	%rcx, 736(%rsp,%rdx)
	movl	328(%rsp), %ecx
	movl	%ecx, 744(%rsp,%rdx)
	movzwl	332(%rsp), %ecx
	movw	%cx, 748(%rsp,%rdx)
	movzwl	336(%rsp), %ecx
	movw	%cx, 752(%rsp,%rdx)
	movq	504(%rsp), %rcx
	movq	%rcx, 920(%rsp,%rdx)
	movl	432(%rsp), %ecx
	movl	%ecx, 848(%rsp,%rdx)
	movl	340(%rsp), %ecx
	movl	%ecx, 756(%rsp,%rdx)
	movq	344(%rsp), %rcx
	movq	%rcx, 760(%rsp,%rdx)
	movq	352(%rsp), %rcx
	movl	364(%rsp), %r8d
	movq	%rcx, 768(%rsp,%rdx)
	movq	360(%rsp), %rcx
	testl	%r8d, %r8d
	movq	%rcx, 776(%rsp,%rdx)
	je	.Lhrdbfw_7624
	movq	144(%rsp), %rsi
	subl	$1, %r8d
	movq	112(%rsp), %rdi
	leaq	64(%rsi), %rcx
	leaq	64(%rdi,%rdx), %rdx
	leaq	65(%rsi,%r8), %r8
.Lhrdbfw_7623:
	movzbl	(%rcx), %r9d
	addq	$1, %rcx
	addq	$1, %rdx
	movb	%r9b, -1(%rdx)
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_7623
.Lhrdbfw_7624:
	imulq	$208, %rax, %rax
	movq	440(%rsp), %rdx
	movq	448(%rsp), %rcx
	movq	%rdx, 856(%rsp,%rax)
	movl	452(%rsp), %edx
	movq	%rcx, 864(%rsp,%rax)
	testl	%edx, %edx
	je	.Lhrdbfw_7622
	movq	144(%rsp), %rcx
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %r8
	addq	112(%rsp), %rax
	leaq	6(%rcx), %rdx
	leaq	(%rdx,%r8,2), %r8
	jmp	.Lhrdbfw_7626
.Lhrdbfw_7747:
	addq	$6, %rdx
.Lhrdbfw_7626:
	movzwl	152(%rcx), %r9d
	addq	$6, %rax
	movw	%r9w, 146(%rax)
	movzbl	154(%rcx), %r9d
	movb	%r9b, 148(%rax)
	movzbl	155(%rcx), %r9d
	movzbl	156(%rcx), %ecx
	movb	%r9b, 149(%rax)
	movb	%cl, 150(%rax)
	cmpq	%r8, %rdx
	movq	%rdx, %rcx
	jne	.Lhrdbfw_7747
.Lhrdbfw_7622:
	movl	140(%rsp), %eax
	movl	%r15d, 40(%rsp)
	movq	%r14, %r8
	movq	112(%rsp), %r9
	movq	152(%rsp), %rdx
	movq	128(%rsp), %rcx
	addl	$1, %eax
	movl	%eax, 32(%rsp)
	call	hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.Lhrdbfw_7591
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$126432, %r11, %rdx
	movl	119264(%r12,%rdx), %ebx
	imulq	$1928, %rbx, %rax
	addq	%rdx, %rax
	addq	%r12, %rax
	movl	36080(%rax), %ecx
	movl	36084(%rax), %edi
	leal	-1(%rcx), %esi
	cmpl	%esi, %edi
	jnb	.Lhrdbfw_7630
	leaq	hrdbf_wa_tab+50720(%rip), %r8
	leal	-2(%rcx), %eax
	addq	%rdx, %r8
	imulq	$8704, %rbx, %rdx
	addq	%rdx, %r8
	imulq	$1088, %rax, %rdx
	imulq	$-1088, %rax, %rax
	addq	%rdx, %r8
	movl	%esi, %edx
	imulq	$1088, %rdx, %rdx
	leaq	-1088(%rax,%rdx), %r10
.Lhrdbfw_7629:
	leaq	-1088(%r8), %r9
	subl	$1, %esi
	leaq	(%r10,%r8), %rdx
	movq	%r9, %rax
	.p2align 4,,10
.Lhrdbfw_7628:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	cmpq	%r8, %rax
	jne	.Lhrdbfw_7628
	cmpl	%esi, %edi
	movq	%r9, %r8
	jne	.Lhrdbfw_7629
.Lhrdbfw_7630:
	imulq	$126432, %r11, %rax
	movl	%edi, %edx
	imulq	$1088, %rdx, %rdx
	imulq	$8704, %rbx, %rbx
	addq	%rax, %rdx
	addq	%rbx, %rdx
	addq	%r12, %rdx
	movl	$0, 49648(%rdx)
	movl	$0, 50192(%rdx)
.Lhrdbfw_7589:
	imulq	$126432, %r11, %rax
	movl	$1, 119284(%r12,%rax)
	call	hrdbfw_app_top
	jmp	.Lhrdbfw_7549
.Lhrdbfw_7718:
	movl	%r11d, %edx
	imulq	$208, %rdx, %rcx
	movl	760(%rsp,%rcx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_7566
	movq	304(%rsp), %r8
	movq	%r8, 720(%rsp,%rcx)
	movq	312(%rsp), %r8
	movq	%r8, 728(%rsp,%rcx)
	movq	320(%rsp), %r8
	movq	%r8, 736(%rsp,%rcx)
	movq	328(%rsp), %r8
	movq	%r8, 744(%rsp,%rcx)
	movzwl	336(%rsp), %r8d
	movw	%r8w, 752(%rsp,%rcx)
	movq	504(%rsp), %r8
	movq	%r8, 920(%rsp,%rcx)
	movl	432(%rsp), %r8d
	movl	364(%rsp), %r9d
	movl	%r8d, 848(%rsp,%rcx)
	movl	340(%rsp), %r8d
	testl	%r9d, %r9d
	movl	%r8d, 756(%rsp,%rcx)
	movl	348(%rsp), %r8d
	movl	%r8d, 764(%rsp,%rcx)
	movq	352(%rsp), %r8
	movq	%r8, 768(%rsp,%rcx)
	movq	360(%rsp), %r8
	movq	%r8, 776(%rsp,%rcx)
	je	.Lhrdbfw_7586
	movq	144(%rsp), %rsi
	subl	$1, %r9d
	movq	112(%rsp), %rdi
	leaq	64(%rsi), %r8
	leaq	64(%rdi,%rcx), %rcx
	leaq	65(%rsi,%r9), %r9
.Lhrdbfw_7585:
	movzbl	(%r8), %r10d
	addq	$1, %r8
	addq	$1, %rcx
	movb	%r10b, -1(%rcx)
	cmpq	%r8, %r9
	jne	.Lhrdbfw_7585
.Lhrdbfw_7586:
	imulq	$208, %rdx, %rdx
	movq	440(%rsp), %rcx
	movq	448(%rsp), %r8
	movq	%rcx, 856(%rsp,%rdx)
	movl	452(%rsp), %ecx
	movq	%r8, 864(%rsp,%rdx)
	testl	%ecx, %ecx
	je	.Lhrdbfw_7584
	movq	144(%rsp), %r8
	subl	$1, %ecx
	leaq	(%rcx,%rcx,2), %r9
	addq	112(%rsp), %rdx
	leaq	6(%r8), %rcx
	leaq	(%rcx,%r9,2), %r9
	jmp	.Lhrdbfw_7588
.Lhrdbfw_7748:
	addq	$6, %rcx
.Lhrdbfw_7588:
	movzwl	152(%r8), %r10d
	addq	$6, %rdx
	movw	%r10w, 146(%rdx)
	movzbl	154(%r8), %r10d
	movb	%r10b, 148(%rdx)
	movzbl	155(%r8), %r10d
	movzbl	156(%r8), %r8d
	movb	%r10b, 149(%rdx)
	movb	%r8b, 150(%rdx)
	cmpq	%rcx, %r9
	movq	%rcx, %r8
	jne	.Lhrdbfw_7748
.Lhrdbfw_7584:
	movq	112(%rsp), %r9
	movl	%r11d, 40(%rsp)
	movq	%r14, %r8
	movq	152(%rsp), %rdx
	movl	%eax, 32(%rsp)
	movq	128(%rsp), %rcx
	call	hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.Lhrdbfw_7566
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$126432, %r11, %rcx
	movl	119264(%r12,%rcx), %edx
	imulq	$1928, %rdx, %rax
	imulq	$8704, %rdx, %rdx
	addq	%rcx, %rax
	movl	36084(%r12,%rax), %eax
	imulq	$1088, %rax, %rax
	addq	%rcx, %rax
	addq	%rdx, %rax
	addq	%r12, %rax
	movl	$0, 49648(%rax)
	movl	$0, 50192(%rax)
	jmp	.Lhrdbfw_7589
.Lhrdbfw_7550:
	leaq	.Lhrdbfw_C261(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7746:
	leaq	.Lhrdbfw_C281(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7745:
	leaq	.Lhrdbfw_C280(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7739:
	leaq	.Lhrdbfw_C277(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7674:
	leaq	.Lhrdbfw_C264(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7636:
	leaq	.Lhrdbfw_C272(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7733:
	leaq	.Lhrdbfw_C263(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7736:
	leaq	.Lhrdbfw_C271(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7737:
	leaq	.Lhrdbfw_C273(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7675:
	leaq	.Lhrdbfw_C274(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7646:
	leaq	.Lhrdbfw_C275(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7632:
	leaq	.Lhrdbfw_C269(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7735:
	leaq	.Lhrdbfw_C270(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7738:
	leaq	.Lhrdbfw_C276(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C284:

.byte 104,98,99,58,32,73,78,68,69,88,32,79,78,32,84,65,71,32,114,101,113,117,105,114,101,115,32,97,32,68,66,70,67,68,88,32,119,111,114,107,97,114,101,97,10,0
	.align 8
.Lhrdbfw_C285:

.byte 104,98,99,58,32,73,78,68,69,88,32,79,78,32,84,65,71,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,101,120,99,108,117,115,105,118,101,32,68,66,70,67,68,88,32,119,111,114,107,97,114,101,97,10,0
	.text
	.p2align 4,,15
hrdbf_app_indextag_internal:
	pushq	%rbx
	movq	%r8, %r11
	movq	%r9, %r8
	movq	%rcx, %rbx
	leaq	hrdbf_app_struct_path(%rip), %r9
	subq	$96, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$260, %rax, %r10
	leaq	(%r10,%r9), %rcx
	imulq	$126432, %rax, %r9
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%r9, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7755
	movl	119512(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_7756
	movl	34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_7752
	movl	121876(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7752
	cmpb	$0, (%rcx)
	je	.Lhrdbfw_7752
	movl	184(%rsp), %eax
	movq	%rdx, 32(%rsp)
	movq	%rbx, %r9
	movq	%r11, %rdx
	movl	$1, 40(%rsp)
	movl	%eax, 88(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 80(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 72(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 64(%rsp)
	movl	152(%rsp), %eax
	movl	%eax, 56(%rsp)
	movl	144(%rsp), %eax
	movl	%eax, 48(%rsp)
	call	hrdbf_app_create_cdx_file.constprop.71
	addq	$96, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lhrdbfw_7752:
	leaq	.Lhrdbfw_C285(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7756:
	leaq	.Lhrdbfw_C284(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7755:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_indextag_ex
hrdbfw_app_indextag_ex:
	subq	$88, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7760
	xorl	%eax, %eax
	cmpq	$0, 128(%rsp)
	movl	$0, 72(%rsp)
	movl	$0, 64(%rsp)
	movq	$0, 56(%rsp)
	movq	$0, 48(%rsp)
	setne	%al
	movl	$0, 40(%rsp)
	movl	%eax, 32(%rsp)
	call	hrdbf_app_indextag_internal
	addq	$88, %rsp
	ret
.Lhrdbfw_7760:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_indextag
hrdbfw_app_indextag:
	subq	$56, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7764
	movq	$0, 32(%rsp)
	call	hrdbfw_app_indextag_ex
	addq	$56, %rsp
	ret
.Lhrdbfw_7764:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C286:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,67,68,88,32,116,97,103,32,111,112,116,105,111,110,115,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_indextag_opts
hrdbfw_app_indextag_opts:
	pushq	%rbx
	subq	$80, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	movq	128(%rsp), %r10
	movq	136(%rsp), %r11
	testl	%eax, %eax
	jne	.Lhrdbfw_7773
	testq	%r11, %r11
	je	.Lhrdbfw_7767
	movzbl	(%r10), %eax
	leal	-48(%rax), %ebx
	cmpb	$3, %bl
	ja	.Lhrdbfw_7767
	addq	$1, %r10
	subq	$1, %r11
	movl	$0, 72(%rsp)
	movq	%r10, 48(%rsp)
	movl	%eax, %r10d
	andl	$1, %eax
	andl	$2, %r10d
	movl	$0, 64(%rsp)
	movq	%r11, 56(%rsp)
	movl	%r10d, 40(%rsp)
	movl	%eax, 32(%rsp)
	call	hrdbf_app_indextag_internal
	addq	$80, %rsp
	popq	%rbx
	ret
.Lhrdbfw_7767:
	leaq	.Lhrdbfw_C286(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7773:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C287:

.byte 104,98,99,58,32,67,68,88,32,102,105,108,101,110,97,109,101,32,115,116,101,109,32,109,117,115,116,32,98,101,32,49,32,116,111,32,49,48,32,105,100,101,110,116,105,102,105,101,114,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbfw_C288:

.byte 104,98,99,58,32,105,110,100,101,112,101,110,100,101,110,116,32,67,68,88,32,109,117,115,116,32,104,97,118,101,32,97,32,100,105,102,102,101,114,101,110,116,32,115,116,101,109,32,102,114,111,109,32,116,104,101,32,68,66,70,10,0
	.text
	.p2align 4,,15
hrdbf_app_create_cdx:
	pushq	%rbp
	leaq	hrdbf_app_struct_path(%rip), %rax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%r9, %rbx
	andq	$-16, %rsp
	subq	%r8, %rbx
	subq	$384, %rsp
	movl	hrdbf_wa_cur(%rip), %r13d
	imulq	$260, %r13, %rdi
	addq	%rax, %rdi
	leaq	-1(%rbx), %rax
	cmpq	$9, %rax
	ja	.Lhrdbfw_7823
	leaq	(%rcx,%r8), %r10
	leaq	102(%rsp), %rsi
	leaq	(%rbx,%r10), %r14
	movq	%rsi, %r11
	.p2align 4,,10
.Lhrdbfw_7777:
	movzbl	(%r10), %eax
	leal	-97(%rax), %r12d
	leal	-32(%rax), %r8d
	cmpb	$26, %r12b
	cmovb	%r8d, %eax
	addq	$1, %r10
	addq	$1, %r11
	movb	%al, -1(%r11)
	cmpq	%r10, %r14
	jne	.Lhrdbfw_7777
	imulq	$126432, %r13, %r8
	movzbl	(%rdi), %eax
	leaq	hrdbf_wa_tab(%rip), %r12
	testb	%al, %al
	movq	119776(%r12,%r8), %r11
	jne	.Lhrdbfw_7824
.Lhrdbfw_7778:
	testq	%r11, %r11
	je	.Lhrdbfw_7792
.Lhrdbfw_7786:
	imulq	$126432, %r13, %r13
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	leaq	(%r12,%r13), %rdi
	.p2align 4,,10
.Lhrdbfw_7790:
	movzbl	119516(%rdi,%rax), %r8d
	addq	$1, %rax
	cmpb	$47, %r8b
	cmove	%rax, %r10
	cmpq	%r11, %rax
	jne	.Lhrdbfw_7790
	subq	%r10, %rax
	cmpq	%rbx, %rax
	je	.Lhrdbfw_7825
.Lhrdbfw_7792:
	leaq	112(%rsp), %rdi
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.Lhrdbfw_7799
	.p2align 4,,10
.Lhrdbfw_7794:
	movzbl	(%rcx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_7794
.Lhrdbfw_7799:
	cmpq	%rdx, %r9
	jne	.Lhrdbfw_7796
	leaq	3(%rdx), %rax
	movb	$46, 112(%rsp,%rdx)
	movb	$99, 113(%rsp,%rdx)
	movb	$100, 114(%rsp,%rdx)
	addq	$4, %rdx
	movb	$120, 112(%rsp,%rax)
.Lhrdbfw_7796:
	movq	%rdi, %rcx
	movb	$0, 112(%rsp,%rdx)
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbfw_7826
	movl	$0, 88(%rsp)
	movl	$0, 80(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 64(%rsp)
	movl	$0, 56(%rsp)
	movl	$0, 48(%rsp)
	movl	$0, 40(%rsp)
.Lhrdbfw_7822:
	movq	56(%rbp), %rax
	movq	%rbx, %r8
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	movq	48(%rbp), %r9
	movq	%rax, 32(%rsp)
	call	hrdbf_app_create_cdx_file.constprop.71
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
.Lhrdbfw_7824:
	cmpq	%r11, %r9
	jne	.Lhrdbfw_7778
	testq	%r9, %r9
	je	.Lhrdbfw_7779
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_7785
	.p2align 4,,10
.Lhrdbfw_7827:
	leal	-97(%r10), %r14d
	cmpb	$25, %r14b
	ja	.Lhrdbfw_7781
	subl	$32, %r10d
	cmpb	$92, %al
	je	.Lhrdbfw_7782
.Lhrdbfw_7783:
	leal	-97(%rax), %r15d
	leal	-32(%rax), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %eax
.Lhrdbfw_7784:
	cmpb	%r10b, %al
	jne	.Lhrdbfw_7782
.Lhrdbfw_7801:
	addq	$1, %r8
	cmpq	%r11, %r8
	je	.Lhrdbfw_7779
	movzbl	(%rdi,%r8), %eax
.Lhrdbfw_7785:
	movzbl	(%rcx,%r8), %r10d
	cmpb	$92, %r10b
	jne	.Lhrdbfw_7827
	cmpb	$92, %al
	movl	$47, %r10d
	jne	.Lhrdbfw_7783
	jmp	.Lhrdbfw_7801
	.p2align 4,,10
.Lhrdbfw_7825:
	addq	%r13, %r10
	xorl	%eax, %eax
	addq	%r12, %r10
	.p2align 4,,10
.Lhrdbfw_7793:
	movzbl	119516(%r10,%rax), %edi
	cmpb	%dil, (%rsi,%rax)
	jne	.Lhrdbfw_7828
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_7793
.Lhrdbfw_7797:
	leaq	.Lhrdbfw_C288(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_7828:
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_7792
	jmp	.Lhrdbfw_7797
	.p2align 4,,10
.Lhrdbfw_7781:
	cmpb	$92, %al
	jne	.Lhrdbfw_7783
	movl	$47, %eax
	jmp	.Lhrdbfw_7784
.Lhrdbfw_7782:
	cmpq	%r11, %r8
	jne	.Lhrdbfw_7786
.Lhrdbfw_7779:
	imulq	$126432, %r13, %r13
	cmpl	$1, 121864(%r12,%r13)
	je	.Lhrdbfw_7829
	movl	$0, 88(%rsp)
	movl	$0, 80(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 64(%rsp)
	movl	$0, 56(%rsp)
	movl	$0, 48(%rsp)
	movl	$1, 40(%rsp)
	jmp	.Lhrdbfw_7822
.Lhrdbfw_7826:
	leaq	.Lhrdbfw_C270(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7823:
	leaq	.Lhrdbfw_C287(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7829:
	leaq	.Lhrdbfw_C269(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C289:

.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,110,32,78,84,88,32,102,105,108,101,110,97,109,101,10,0
	.align 8
.Lhrdbfw_C290:

.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,32,67,68,88,32,102,105,108,101,110,97,109,101,10,0
	.align 8
.Lhrdbfw_C291:

.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,101,120,99,108,117,115,105,118,101,32,97,114,101,97,10,0
	.align 8
.Lhrdbfw_C292:

.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,101,120,112,101,99,116,115,32,97,110,32,105,110,100,101,120,32,112,97,116,104,32,97,110,100,32,97,32,115,105,110,103,108,101,32,102,105,101,108,100,32,110,97,109,101,10,0
	.align 8
.Lhrdbfw_C293:

.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,112,97,116,104,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbfw_C294:

.byte 104,98,99,58,32,110,97,116,105,118,101,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,32,115,105,110,103,108,101,32,102,105,101,108,100,32,110,97,109,101,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_createindex
hrdbfw_app_createindex:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$48, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_7902
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%r8, %r10
	imulq	$126432, %rax, %r8
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_7903
	movl	34028(%rax), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_7833
	movl	121876(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_7833
	leaq	-1(%rdx), %r8
	cmpq	$254, %r8
	ja	.Lhrdbfw_7835
	testq	%r9, %r9
	movq	%r9, %r11
	je	.Lhrdbfw_7835
	movl	119512(%rax), %ebx
	cmpl	$1, %ebx
	sbbq	%rax, %rax
	andq	$-13, %rax
	addq	$23, %rax
	cmpq	%r9, %rax
	jb	.Lhrdbfw_7835
	xorl	%r8d, %r8d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7837
	.p2align 4,,10
.Lhrdbfw_7839:
	cmpq	%rdx, %rax
	jnb	.Lhrdbfw_7904
.Lhrdbfw_7837:
	movzbl	(%rcx,%rax), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_7905
	addq	$1, %rax
	cmpb	$47, %r9b
	je	.Lhrdbfw_7874
	cmpb	$92, %r9b
	jne	.Lhrdbfw_7839
.Lhrdbfw_7874:
	cmpq	%rdx, %rax
	movq	%rax, %r8
	jb	.Lhrdbfw_7837
.Lhrdbfw_7904:
	cmpq	%rdx, %r8
	jnb	.Lhrdbfw_7841
	movq	%rdx, %r9
	movq	%r8, %rax
	.p2align 4,,10
.Lhrdbfw_7843:
	cmpb	$46, (%rcx,%rax)
	cmove	%rax, %r9
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_7843
	cmpq	%r9, %r8
	je	.Lhrdbfw_7844
	cmpq	%rdx, %r9
	je	.Lhrdbfw_7845
	movq	%rdx, %rax
	subq	%r9, %rax
	cmpq	$4, %rax
	jne	.Lhrdbfw_7844
	movzbl	1(%rcx,%r9), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	testl	%ebx, %ebx
	movzbl	%al, %eax
	je	.Lhrdbfw_7906
	cmpl	$67, %eax
	jne	.Lhrdbfw_7872
	movzbl	2(%rcx,%r9), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	jbe	.Lhrdbfw_7907
.Lhrdbfw_7860:
	cmpl	$68, %eax
	jne	.Lhrdbfw_7872
.Lhrdbfw_7857:
	movzbl	3(%rcx,%r9), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	cmpb	$88, %al
	jne	.Lhrdbfw_7844
.Lhrdbfw_7845:
	xorl	%eax, %eax
	testl	%ebx, %ebx
	jne	.Lhrdbfw_7908
	.p2align 4,,10
.Lhrdbfw_7850:
	movzbl	(%r10,%rax), %r8d
	movl	%r8d, %r9d
	andl	$-33, %r9d
	subl	$65, %r9d
	cmpb	$25, %r9b
	jbe	.Lhrdbfw_7853
	cmpb	$95, %r8b
	je	.Lhrdbfw_7853
	subl	$48, %r8d
	cmpb	$9, %r8b
	ja	.Lhrdbfw_7875
	testq	%rax, %rax
	je	.Lhrdbfw_7875
.Lhrdbfw_7853:
	addq	$1, %rax
	cmpq	%rax, %r11
	ja	.Lhrdbfw_7850
	movq	$0, 32(%rsp)
	movq	%rdx, %r9
	movq	%rcx, %r8
	movq	%r11, %rdx
	movq	%r10, %rcx
	call	hrdbfw_app_indexon
	addq	$48, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_7906:
	cmpl	$78, %eax
	jne	.Lhrdbfw_7873
	movzbl	2(%rcx,%r9), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.Lhrdbfw_7863
	subl	$32, %eax
	movzbl	%al, %eax
.Lhrdbfw_7863:
	cmpl	$84, %eax
	je	.Lhrdbfw_7857
.Lhrdbfw_7873:
	leaq	.Lhrdbfw_C289(%rip), %rcx
	jmp	.Lhrdbfw_7901
	.p2align 4,,10
.Lhrdbfw_7908:
	movq	%r11, 40(%rsp)
	movq	%r10, 32(%rsp)
	call	hrdbf_app_create_cdx
	addq	$48, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.Lhrdbfw_7907:
	subl	$32, %eax
	movzbl	%al, %eax
	jmp	.Lhrdbfw_7860
.Lhrdbfw_7841:
	je	.Lhrdbfw_7844
	movq	%rdx, %r9
	jmp	.Lhrdbfw_7845
.Lhrdbfw_7905:
	leaq	.Lhrdbfw_C293(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7875:
	leaq	.Lhrdbfw_C294(%rip), %rcx
.Lhrdbfw_7901:
	call	hrdbf_app_fail
.Lhrdbfw_7844:
	leaq	.Lhrdbfw_C289(%rip), %rcx
	testl	%ebx, %ebx
	leaq	.Lhrdbfw_C290(%rip), %rax
	cmovne	%rax, %rcx
	jmp	.Lhrdbfw_7901
.Lhrdbfw_7835:
	leaq	.Lhrdbfw_C292(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7833:
	leaq	.Lhrdbfw_C291(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7903:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7902:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7872:
	leaq	.Lhrdbfw_C290(%rip), %rcx
	jmp	.Lhrdbfw_7901
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C295:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,105,110,100,101,120,10,0
	.text
	.p2align 4,,15
hrdbf_app_seek_encoded:
	pushq	%r15
	movq	%rdx, %r11
	pushq	%r14
	movq	%rcx, %r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$88, %rsp
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$126432, %r12, %r10
	leaq	(%rbx,%r10), %r13
	movl	119264(%r13), %eax
	imulq	$1928, %rax, %rdx
	movq	%rax, 56(%rsp)
	leaq	34208(%r10,%rdx), %rcx
	addq	%rbx, %rcx
	cmpb	$0, 40(%r13)
	je	.Lhrdbfw_7941
	addq	%r10, %rdx
	leaq	(%rbx,%rdx), %rdi
	cmpq	$0, 34208(%rdi)
	je	.Lhrdbfw_7911
	movl	119284(%r13), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_7911
	movq	%r9, %rsi
	xorl	%r9d, %r9d
	testq	%r8, %r8
	movq	%r11, 168(%rsp)
	leaq	76(%rsp), %rax
	setne	%r9b
	movq	%r14, %rdx
	movq	%rax, 40(%rsp)
	xorl	%eax, %eax
	testq	%rsi, %rsi
	movq	%r8, %rbp
	setne	%al
	movq	%r11, %r8
	movl	%eax, 32(%rsp)
	call	hrntx_seek
	movl	%eax, %r15d
	movq	%r15, 119272(%r13)
	call	hrdbf_app_view_active
	movq	168(%rsp), %r11
	testl	%eax, %eax
	je	.Lhrdbfw_7942
	movzwl	34236(%rdi), %r13d
	cmpq	%r11, %r13
	cmova	%r11, %r13
	.p2align 4,,10
.Lhrdbfw_7915:
	movl	34232(%rdi), %eax
	cmpq	%r15, %rax
	jbe	.Lhrdbfw_7921
.Lhrdbfw_7925:
	movq	34224(%rdi), %rcx
	testq	%r13, %r13
	movq	34208(%rdi), %r8
	movl	4(%rcx,%r15,8), %ecx
	je	.Lhrdbfw_7916
	addq	%rcx, %r8
	movzbl	(%r14), %edx
	cmpb	%dl, (%r8)
	jne	.Lhrdbfw_7917
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_7918
	.p2align 4,,10
.Lhrdbfw_7920:
	movzbl	(%r14,%rcx), %edx
	cmpb	%dl, (%r8,%rcx)
	jne	.Lhrdbfw_7917
.Lhrdbfw_7918:
	addq	$1, %rcx
	cmpq	%rcx, %r13
	jne	.Lhrdbfw_7920
.Lhrdbfw_7916:
	movq	%r15, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.Lhrdbfw_7921
	testq	%rsi, %rsi
	je	.Lhrdbfw_7922
	testq	%r15, %r15
	je	.Lhrdbfw_7943
	movl	34232(%rdi), %eax
	subq	$1, %r15
	cmpq	%r15, %rax
	ja	.Lhrdbfw_7925
.Lhrdbfw_7921:
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$126432, %r12, %rdx
	imulq	$126432, %r11, %rax
	movq	%r15, 119272(%rbx,%rax)
	imulq	$1928, 56(%rsp), %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	movl	34232(%rax), %edx
	cmpq	%r15, %rdx
	jbe	.Lhrdbfw_7933
	movq	34208(%rax), %rdx
	testq	%r13, %r13
	movq	34224(%rax), %rax
	movl	4(%rax,%r15,8), %eax
	je	.Lhrdbfw_7931
	addq	%rax, %rdx
	movzbl	(%r14), %eax
	cmpb	%al, (%rdx)
	jne	.Lhrdbfw_7933
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7927
	.p2align 4,,10
.Lhrdbfw_7928:
	movzbl	(%r14,%rax), %esi
	cmpb	%sil, (%rdx,%rax)
	jne	.Lhrdbfw_7933
.Lhrdbfw_7927:
	addq	$1, %rax
	cmpq	%rax, %r13
	jne	.Lhrdbfw_7928
.Lhrdbfw_7931:
	movl	$1, %eax
	movl	$1, %edx
	jmp	.Lhrdbfw_7926
	.p2align 4,,10
.Lhrdbfw_7942:
	movl	76(%rsp), %eax
	movq	%r12, %r11
.Lhrdbfw_7914:
	imulq	$126432, %r11, %rsi
	addq	%rbx, %rsi
	movl	%eax, 119280(%rsi)
	call	hrdbf_app_order_sync
	movl	119512(%rsi), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_7929
	imulq	$1928, 56(%rsp), %rax
	imulq	$126432, %r12, %r12
	addq	%r12, %rax
	movl	34232(%rbx,%rax), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbfw_7929:
	imulq	$126432, %r11, %r11
	movb	%al, 38(%rbx,%r11)
	call	hrdbf_app_sync_relation
	movslq	76(%rsp), %rax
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
.Lhrdbfw_7917:
	testq	%rbp, %rbp
	jne	.Lhrdbfw_7916
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$126432, %r11, %rdx
	movq	%rax, 119272(%rbx,%rdx)
	xorl	%eax, %eax
	xorl	%edx, %edx
	jmp	.Lhrdbfw_7926
	.p2align 4,,10
.Lhrdbfw_7922:
	addq	$1, %r15
	jmp	.Lhrdbfw_7915
.Lhrdbfw_7933:
	xorl	%eax, %eax
	xorl	%edx, %edx
.Lhrdbfw_7926:
	movl	%edx, 76(%rsp)
	jmp	.Lhrdbfw_7914
.Lhrdbfw_7943:
	imulq	$1928, 56(%rsp), %rax
	imulq	$126432, %r12, %rdx
	addq	%rdx, %rax
	movl	34232(%rbx,%rax), %r15d
	jmp	.Lhrdbfw_7921
.Lhrdbfw_7941:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7911:
	leaq	.Lhrdbfw_C295(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_bottom
hrdbfw_app_bottom:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_7965
	movl	hrdbf_wa_cur(%rip), %edi
	leaq	hrdbf_wa_tab(%rip), %r12
	imulq	$126432, %rdi, %rbp
	leaq	(%r12,%rbp), %rsi
	cmpb	$0, 40(%rsi)
	movl	119264(%rsi), %ebx
	je	.Lhrdbfw_7966
	movl	$0, 119280(%rsi)
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.Lhrdbfw_7967
	movl	hrdbf_app_set_del(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_7968
	movl	%ebx, %r11d
	imulq	$1928, %r11, %r11
	addq	%rbp, %r11
	addq	%r12, %r11
	cmpq	$0, 34208(%r11)
	je	.Lhrdbfw_7954
	movl	119284(%rsi), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_7954
	movl	34232(%r11), %edx
	leal	-1(%rdx), %eax
	testl	%edx, %edx
	movl	$0, %edx
	cmove	%rdx, %rax
	movq	%rax, 119272(%rsi)
	call	hrdbf_app_order_sync
	movl	34232(%r11), %r8d
	testl	%r8d, %r8d
	sete	38(%rsi)
.Lhrdbfw_7948:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.Lhrdbfw_7954:
	imulq	$126432, %rdi, %rdi
	movl	$1, %edx
	addq	%r12, %rdi
	movl	16(%rdi), %eax
	testl	%eax, %eax
	cmovne	%eax, %edx
	sete	%al
	movb	%al, 39(%rdi)
	movl	%edx, %ebx
	movb	%al, 38(%rdi)
	movq	%rbx, 24(%rdi)
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.Lhrdbfw_7967:
	movl	$1, %ecx
	call	hrdbf_app_view_edge
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.Lhrdbfw_7968:
	movl	16(%rsi), %r9d
	testq	%r9, %r9
	je	.Lhrdbfw_7950
	movzwl	34(%rsi), %r8d
	leaq	-1(%r9), %rcx
	movq	(%rsi), %rdx
	movzwl	32(%rsi), %r10d
	movq	%r8, %rax
	imulq	%rcx, %rax
	leaq	(%rdx,%r10), %r11
	cmpb	$42, (%r11,%rax)
	jne	.Lhrdbfw_7958
	leaq	-2(%r9), %rax
	imulq	%r8, %rax
	addq	%r10, %rax
	addq	%rdx, %rax
	jmp	.Lhrdbfw_7952
	.p2align 4,,10
.Lhrdbfw_7953:
	leaq	-1(%rcx), %rdx
	subq	%r8, %rax
	cmpb	$42, (%rax,%r8)
	jne	.Lhrdbfw_7951
	movq	%rdx, %rcx
.Lhrdbfw_7952:
	testq	%rcx, %rcx
	jne	.Lhrdbfw_7953
.Lhrdbfw_7950:
	imulq	$126432, %rdi, %rdi
	addq	$1, %r9
	movl	$257, %ecx
	leaq	hrdbf_wa_tab+32(%rip), %rax
	movq	%r9, 24(%r12,%rdi)
	movw	%cx, 6(%rax,%rdi)
	jmp	.Lhrdbfw_7948
.Lhrdbfw_7958:
	movq	%r9, %rcx
	.p2align 4,,10
.Lhrdbfw_7951:
	imulq	$126432, %rdi, %rdi
	xorl	%edx, %edx
	leaq	hrdbf_wa_tab+32(%rip), %rax
	movq	%rcx, 24(%r12,%rdi)
	movw	%dx, 6(%rax,%rdi)
	jmp	.Lhrdbfw_7948
.Lhrdbfw_7966:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_7965:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordskipunique
hrdbfw_app_ordskipunique:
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
	subq	$288, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	movl	hrdbf_wa_cur(%rip), %r14d
	testl	%esi, %esi
	jne	.Lhrdbfw_8022
	leaq	hrdbf_wa_tab(%rip), %r13
	movq	%rcx, %rdi
	xorl	%eax, %eax
	imulq	$126432, %r14, %rcx
	leaq	0(%r13,%rcx), %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_7969
	movl	119284(%rdx), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_7969
	movl	119264(%rdx), %r15d
	imulq	$1928, %r15, %r8
	leaq	(%r8,%rcx), %rax
	addq	%r13, %rax
	movq	34208(%rax), %rbx
	testq	%rbx, %rbx
	je	.Lhrdbfw_7996
	testq	%rdi, %rdi
	je	.Lhrdbfw_7996
	movl	34232(%rax), %r12d
	movq	119272(%rdx), %rsi
	cmpq	%rsi, %r12
	cmovbe	%r12, %rsi
	cmpb	$0, 39(%rdx)
	jne	.Lhrdbfw_7972
	movl	119288(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_8023
	cmpq	%r12, %rsi
	jnb	.Lhrdbfw_7976
	movq	34224(%rax), %rax
	movl	4(%rax,%rsi,8), %eax
	movl	$0, 119280(%rdx)
	addq	%rax, %rbx
	testq	%rdi, %rdi
	jle	.Lhrdbfw_7978
.Lhrdbfw_7977:
	addq	$1, %rsi
	cmpq	%rsi, %r12
	jbe	.Lhrdbfw_7981
.Lhrdbfw_7993:
	imulq	$1928, %r15, %rdi
	imulq	$126432, %r14, %r14
	addq	%r14, %rdi
	.p2align 4,,10
.Lhrdbfw_7986:
	testq	%rbx, %rbx
	je	.Lhrdbfw_7982
	leaq	0(%r13,%rdi), %rax
	movzwl	34236(%rax), %ecx
	movq	34208(%rax), %rdx
	movq	34224(%rax), %rax
	testq	%rcx, %rcx
	movl	4(%rax,%rsi,8), %eax
	je	.Lhrdbfw_7983
	addq	%rax, %rdx
	movzbl	(%rbx), %eax
	cmpb	%al, (%rdx)
	jne	.Lhrdbfw_7982
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7984
	.p2align 4,,10
.Lhrdbfw_7985:
	movzbl	(%rdx,%rax), %r10d
	cmpb	%r10b, (%rbx,%rax)
	jne	.Lhrdbfw_7982
.Lhrdbfw_7984:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_7985
.Lhrdbfw_7983:
	addq	$1, %rsi
	cmpq	%rsi, %r12
	ja	.Lhrdbfw_7986
.Lhrdbfw_7981:
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	hrdbf_app_view_place
.Lhrdbfw_7980:
	call	hrdbf_app_sync_relation
	xorl	%eax, %eax
.Lhrdbfw_7969:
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
.Lhrdbfw_7996:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7969
.Lhrdbfw_7974:
	call	hrdbfw_local_nxrecord_key
	testl	%eax, %eax
	jne	.Lhrdbfw_7975
	.p2align 4,,10
.Lhrdbfw_7972:
	xorl	%ebx, %ebx
.Lhrdbfw_7975:
	imulq	$126432, %r14, %rax
	addq	%r13, %rax
	testq	%rdi, %rdi
	movl	$0, 119280(%rax)
	jle	.Lhrdbfw_7978
	cmpq	%r12, %rsi
	jnb	.Lhrdbfw_7981
	movl	119288(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_7993
	jmp	.Lhrdbfw_7977
.Lhrdbfw_7976:
	movl	$0, 119280(%rdx)
	xorl	%ebx, %ebx
	testq	%rdi, %rdi
	jg	.Lhrdbfw_7981
	.p2align 4,,10
.Lhrdbfw_7978:
	testq	%rsi, %rsi
	je	.Lhrdbfw_7992
	imulq	$1928, %r15, %rdi
	imulq	$126432, %r14, %rax
	addq	%rax, %rdi
	.p2align 4,,10
.Lhrdbfw_7991:
	subq	$1, %rsi
	testq	%rbx, %rbx
	je	.Lhrdbfw_7987
	leaq	0(%r13,%rdi), %rax
	movzwl	34236(%rax), %ecx
	movq	34208(%rax), %rdx
	movq	34224(%rax), %rax
	testq	%rcx, %rcx
	movl	4(%rax,%rsi,8), %eax
	je	.Lhrdbfw_7988
	addq	%rax, %rdx
	movzbl	(%rdx), %eax
	cmpb	%al, (%rbx)
	jne	.Lhrdbfw_7987
	xorl	%eax, %eax
	jmp	.Lhrdbfw_7989
	.p2align 4,,10
.Lhrdbfw_7990:
	movzbl	(%rdx,%rax), %r11d
	cmpb	%r11b, (%rbx,%rax)
	jne	.Lhrdbfw_7987
.Lhrdbfw_7989:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_7990
.Lhrdbfw_7988:
	testq	%rsi, %rsi
	jne	.Lhrdbfw_7991
.Lhrdbfw_7992:
	imulq	$126432, %r14, %r14
	xorl	%ecx, %ecx
	call	hrdbf_app_view_edge
	movb	$1, 38(%r13,%r14)
	jmp	.Lhrdbfw_7980
	.p2align 4,,10
.Lhrdbfw_7987:
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_7988
.Lhrdbfw_8020:
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call	hrdbf_app_view_place
	call	hrdbf_app_sync_relation
	movl	$1, %eax
	jmp	.Lhrdbfw_7969
.Lhrdbfw_8023:
	movl	36132(%rax), %r10d
	leaq	34208(%rcx,%r8), %rcx
	leaq	32(%rsp), %rbx
	addq	%r13, %rcx
	movq	24(%rdx), %r8
	movq	%rbx, %r9
	testl	%r10d, %r10d
	je	.Lhrdbfw_7974
	call	hrdbfw_local_cxencode
	jmp	.Lhrdbfw_7975
	.p2align 4,,10
.Lhrdbfw_7982:
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.Lhrdbfw_8020
	addq	$1, %rsi
	cmpq	%rsi, %r12
	ja	.Lhrdbfw_7986
	jmp	.Lhrdbfw_7981
.Lhrdbfw_8022:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
hrdbf_app_seek_miss_end.isra.68:
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	movl	(%rcx), %eax
	imulq	$126432, %rbx, %r11
	addq	%rsi, %r11
	movq	%rax, 119272(%r11)
	movl	$0, 119280(%r11)
	call	hrdbf_app_order_sync
	xorl	%eax, %eax
	movl	119512(%r11), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_8025
	movl	(%rdi), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbfw_8025:
	imulq	$126432, %rbx, %rbx
	movb	%al, 38(%rsi,%rbx)
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	jmp	hrdbf_app_sync_relation
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C296:

.byte 104,98,99,58,32,68,66,70,32,99,111,100,101,112,97,103,101,32,115,101,101,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_seek
hrdbfw_app_seek:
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
	subq	$304, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbfw_8106
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$126432, %rbx, %rdi
	leaq	(%rax,%rdi), %r14
	movl	119264(%r14), %r11d
	imulq	$1928, %r11, %r13
	leaq	0(%r13,%rdi), %r10
	addq	%rax, %r10
	cmpq	$0, 34208(%r10)
	je	.Lhrdbfw_8105
	movl	119284(%r14), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbfw_8105
	movl	34336(%r10), %r12d
	cmpl	$7, %r12d
	je	.Lhrdbfw_8107
	movl	121872(%r14), %edi
	testl	%edi, %edi
	je	.Lhrdbfw_8108
	cmpl	$8, %r12d
	je	.Lhrdbfw_8035
	testl	%r12d, %r12d
	jne	.Lhrdbfw_8105
	movzwl	34238(%r10), %r13d
	cmpw	36(%r14), %r13w
	jb	.Lhrdbfw_8109
	.p2align 4,,10
.Lhrdbfw_8105:
	call	hrdbf_app_seek_encoded
.Lhrdbfw_8029:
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
.Lhrdbfw_8108:
	cmpl	$8, %r12d
	jne	.Lhrdbfw_8105
	cmpl	$1, 34356(%r10)
	jne	.Lhrdbfw_8105
	cmpb	$2, 34364(%r10)
	jbe	.Lhrdbfw_8105
	movzwl	34236(%r10), %r10d
	cmpq	%rdx, %r10
	cmovbe	%r10, %rdx
.Lhrdbfw_8062:
	imulq	$1928, %r11, %r11
	imulq	$126432, %rbx, %rbx
	addq	%rbx, %r11
	addq	%r11, %rax
	cmpl	$1, 34356(%rax)
	jne	.Lhrdbfw_8105
	movzbl	34364(%rax), %eax
	cmpb	$2, %al
	jbe	.Lhrdbfw_8105
	subl	$3, %eax
	cmpl	$2, %eax
	ja	.Lhrdbfw_8037
	leaq	48(%rsp), %rbx
	testq	%rdx, %rdx
	je	.Lhrdbfw_8055
	movzbl	(%rcx), %r10d
	leaq	hrdbf_es1_ranks(%rip), %r11
	salq	$8, %rax
	addq	%rax, %r11
	movzbl	(%r11,%r10), %r10d
	cmpb	$-1, %r10b
	je	.Lhrdbfw_8037
	leaq	48(%rsp), %rbx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_8056
	.p2align 4,,10
.Lhrdbfw_8058:
	movzbl	(%rcx,%rax), %r10d
	movzbl	(%r11,%r10), %r10d
	cmpb	$-1, %r10b
	je	.Lhrdbfw_8037
.Lhrdbfw_8056:
	movb	%r10b, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_8058
.Lhrdbfw_8055:
	movq	%rbx, %rcx
	jmp	.Lhrdbfw_8105
	.p2align 4,,10
.Lhrdbfw_8109:
	imulq	$7902, %rbx, %r14
	leaq	4(%r13,%r14), %r13
	salq	$4, %r13
	cmpb	$67, 11(%rax,%r13)
	jne	.Lhrdbfw_8105
	.p2align 4,,10
.Lhrdbfw_8035:
	movzwl	34236(%r10), %r10d
	cmpq	%rdx, %r10
	cmovbe	%r10, %rdx
	imulq	$126432, %rbx, %r10
	addq	%rax, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_8037
	movq	(%r10), %r13
	testq	%r13, %r13
	je	.Lhrdbfw_8037
	cmpq	$31, 8(%r10)
	jbe	.Lhrdbfw_8037
	movzbl	29(%r13), %r10d
	cmpl	$1, %r10d
	je	.Lhrdbfw_8110
	cmpl	$2, %r10d
	je	.Lhrdbfw_8111
	cmpl	$3, %r10d
	jne	.Lhrdbfw_8037
	cmpl	$437, %edi
	je	.Lhrdbfw_8069
	cmpl	$850, %edi
	je	.Lhrdbfw_8070
	cmpl	$1252, %edi
	jne	.Lhrdbfw_8037
	leaq	hrdbf_cp1252(%rip), %r15
	movq	%r15, 40(%rsp)
.Lhrdbfw_8041:
	testq	%rcx, %rcx
	jne	.Lhrdbfw_8044
	testq	%rdx, %rdx
	jne	.Lhrdbfw_8037
.Lhrdbfw_8044:
	xorl	%r14d, %r14d
	testq	%rdx, %rdx
	jne	.Lhrdbfw_8051
	jmp	.Lhrdbfw_8053
	.p2align 4,,10
.Lhrdbfw_8046:
	movzwl	%di, %r13d
.Lhrdbfw_8048:
	testl	%esi, %esi
	je	.Lhrdbfw_8050
	movb	%r13b, 48(%rsp,%r14)
.Lhrdbfw_8050:
	addq	$1, %r14
	cmpq	%rdx, %r14
	je	.Lhrdbfw_8053
.Lhrdbfw_8051:
	movzbl	(%rcx,%r14), %edi
	testb	%dil, %dil
	jns	.Lhrdbfw_8046
	movq	40(%rsp), %r10
	movzwl	-256(%r10,%rdi,2), %edi
	cmpw	$-1, %di
	je	.Lhrdbfw_8037
	cmpw	$127, %di
	movl	$128, %r10d
	jbe	.Lhrdbfw_8046
	.p2align 4,,10
.Lhrdbfw_8047:
	cmpw	-256(%r15,%r10,2), %di
	movl	%r10d, %r13d
	je	.Lhrdbfw_8048
	addq	$1, %r10
	cmpq	$256, %r10
	jne	.Lhrdbfw_8047
	.p2align 4,,10
.Lhrdbfw_8037:
	leaq	.Lhrdbfw_C296(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_8107:
	leaq	34208(%rdi,%r13), %rdx
	leaq	24(%rax,%rdx), %rcx
	call	hrdbf_app_seek_miss_end.isra.68
	xorl	%eax, %eax
	jmp	.Lhrdbfw_8029
.Lhrdbfw_8053:
	cmpl	$1, %esi
	jne	.Lhrdbfw_8112
	leaq	48(%rsp), %rcx
	cmpl	$8, %r12d
	jne	.Lhrdbfw_8105
	jmp	.Lhrdbfw_8062
	.p2align 4,,10
.Lhrdbfw_8110:
	cmpl	$437, %edi
	je	.Lhrdbfw_8063
	cmpl	$850, %edi
	je	.Lhrdbfw_8064
	leaq	hrdbf_cp1252(%rip), %r15
	cmpl	$1252, %edi
	movq	%r15, 40(%rsp)
	jne	.Lhrdbfw_8037
.Lhrdbfw_8039:
	leaq	hrdbf_cp437(%rip), %r15
	jmp	.Lhrdbfw_8041
.Lhrdbfw_8111:
	cmpl	$437, %edi
	je	.Lhrdbfw_8066
	cmpl	$850, %edi
	je	.Lhrdbfw_8067
	cmpl	$1252, %edi
	jne	.Lhrdbfw_8037
	leaq	hrdbf_cp1252(%rip), %rdi
	leaq	hrdbf_cp850(%rip), %r15
	movq	%rdi, 40(%rsp)
	jmp	.Lhrdbfw_8041
.Lhrdbfw_8063:
	leaq	hrdbf_cp437(%rip), %rdi
	movq	%rdi, 40(%rsp)
	jmp	.Lhrdbfw_8039
.Lhrdbfw_8064:
	leaq	hrdbf_cp850(%rip), %rdi
	movq	%rdi, 40(%rsp)
	jmp	.Lhrdbfw_8039
.Lhrdbfw_8106:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8066:
	leaq	hrdbf_cp437(%rip), %rdi
	leaq	hrdbf_cp850(%rip), %r15
	movq	%rdi, 40(%rsp)
	jmp	.Lhrdbfw_8041
.Lhrdbfw_8067:
	leaq	hrdbf_cp850(%rip), %r15
	movq	%r15, 40(%rsp)
	jmp	.Lhrdbfw_8041
.Lhrdbfw_8069:
	leaq	hrdbf_cp437(%rip), %rdi
	movq	%rdi, 40(%rsp)
.Lhrdbfw_8042:
	leaq	hrdbf_cp1252(%rip), %r15
	jmp	.Lhrdbfw_8041
.Lhrdbfw_8070:
	leaq	hrdbf_cp850(%rip), %rdi
	movq	%rdi, 40(%rsp)
	jmp	.Lhrdbfw_8042
.Lhrdbfw_8112:
	movl	$1, %esi
	jmp	.Lhrdbfw_8044
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C297:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,101,120,112,101,99,116,115,32,97,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,118,97,108,117,101,10,0
	.align 8
.Lhrdbfw_C298:

.byte 104,98,99,58,32,68,66,70,32,100,97,116,101,32,115,101,101,107,32,111,110,32,97,32,100,101,115,99,101,110,100,105,110,103,32,116,105,109,101,115,116,97,109,112,32,105,110,100,101,120,32,105,115,32,117,110,109,101,97,115,117,114,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_seek_dyn
hrdbfw_app_seek_dyn:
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
	subq	$368, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_8210
	movl	hrdbf_wa_cur(%rip), %r12d
	movq	%r8, %r13
	movq	%rcx, %r10
	movq	%rdx, %rcx
	leaq	hrdbf_wa_tab(%rip), %rbx
	movq	%r9, %r14
	movzbl	%r10b, %r9d
	imulq	$126432, %r12, %r8
	leaq	(%rbx,%r8), %rdx
	movl	119264(%rdx), %edi
	imulq	$1928, %rdi, %rax
	leaq	34208(%r8,%rax), %rsi
	addq	%rbx, %rsi
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_8211
	addq	%r8, %rax
	addq	%rbx, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_8116
	movl	119284(%rdx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_8116
	movl	34336(%rax), %edx
	cmpl	$7, %edx
	je	.Lhrdbfw_8212
	leal	-2(%rdx), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_8213
	leal	-2(%r9), %eax
	andl	$-3, %eax
	je	.Lhrdbfw_8214
	testl	%r9d, %r9d
	je	.Lhrdbfw_8154
	cmpl	$9, %r9d
	je	.Lhrdbfw_8154
	cmpl	$5, %r9d
	je	.Lhrdbfw_8215
	cmpl	$12, %r9d
	je	.Lhrdbfw_8216
	cmpl	$17, %r9d
	sete	%al
	cmpl	$11, %r9d
	sete	%dl
	orl	%edx, %eax
	testq	%rcx, %rcx
	sete	%dl
	andb	%al, %dl
	jne	.Lhrdbfw_8217
	cmpl	$17, %r9d
	je	.Lhrdbfw_8218
	testb	%al, %al
	jne	.Lhrdbfw_8219
	.p2align 4,,10
.Lhrdbfw_8167:
	leaq	24(%rsi), %rcx
	call	hrdbf_app_seek_miss_end.isra.68
	xorl	%eax, %eax
	jmp	.Lhrdbfw_8113
	.p2align 4,,10
.Lhrdbfw_8213:
	cmpl	$3, %edx
	je	.Lhrdbfw_8220
	testl	%r9d, %r9d
	je	.Lhrdbfw_8183
	cmpl	$9, %r9d
	je	.Lhrdbfw_8183
	cmpl	$12, %r9d
	je	.Lhrdbfw_8221
	cmpl	$5, %r9d
	jne	.Lhrdbfw_8167
	testq	%r10, %r10
	jns	.Lhrdbfw_8143
	movq	(%rcx), %rcx
.Lhrdbfw_8143:
	movq	%rcx, %xmm0
	jmp	.Lhrdbfw_8137
	.p2align 4,,10
.Lhrdbfw_8212:
	movzwl	34238(%rax), %edx
	imulq	$7902, %r12, %rax
	leaq	4(%rdx,%rax), %rax
	salq	$4, %rax
	addq	%rbx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rax
	movq	%rdx, 48(%rsp)
	xorl	%edx, %edx
	testl	%r9d, %r9d
	movq	%rax, 56(%rsp)
	movw	%dx, 62(%rsp)
	je	.Lhrdbfw_8182
	cmpl	$9, %r9d
	je	.Lhrdbfw_8182
	cmpl	$12, %r9d
	je	.Lhrdbfw_8222
	cmpl	$5, %r9d
	jne	.Lhrdbfw_8167
	testq	%r10, %r10
	jns	.Lhrdbfw_8124
	movq	(%rcx), %rcx
.Lhrdbfw_8124:
	pxor	%xmm0, %xmm0
	movq	%rcx, %xmm2
	xorl	%eax, %eax
	comisd	%xmm2, %xmm0
	leaq	64(%rsp), %r11
	leaq	48(%rsp), %r15
	movq	%r11, %rcx
	movq	%r11, 32(%rsp)
	movq	%r15, %rdx
	seta	%al
	movl	%eax, 40(%rsp)
	call	hrdbf_write_number_double
	movq	32(%rsp), %r11
.Lhrdbfw_8121:
	testl	%eax, %eax
	jne	.Lhrdbfw_8167
	imulq	$1928, %rdi, %rdi
	movq	%r11, %rdx
	movq	%r15, %rcx
	imulq	$126432, %r12, %r12
	leaq	80(%rsp), %rsi
	movq	%rsi, %r8
	call	hrdbfw_local_nxnum_record
	addq	%r12, %rdi
	testl	%eax, %eax
	jne	.Lhrdbfw_8127
	movzwl	34236(%rbx,%rdi), %ecx
	testl	%ecx, %ecx
	movq	%rcx, %rdx
	je	.Lhrdbfw_8176
	movl	40(%rsp), %r15d
	subl	$1, %ecx
	movq	%rsi, %rax
	leaq	1(%rsi,%rcx), %rcx
	xorl	$1, %r15d
	negl	%r15d
	.p2align 4,,10
.Lhrdbfw_8129:
	movb	%r15b, (%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_8129
.Lhrdbfw_8128:
	movq	%r14, %r9
	movq	%r13, %r8
	movq	%rsi, %rcx
	call	hrdbf_app_seek_encoded
	jmp	.Lhrdbfw_8113
	.p2align 4,,10
.Lhrdbfw_8214:
	testq	%rcx, %rcx
	je	.Lhrdbfw_8223
	movq	-8(%rcx), %rdx
	movq	%r14, %r9
	movq	%r13, %r8
	call	hrdbfw_app_seek
.Lhrdbfw_8113:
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
.Lhrdbfw_8220:
	cmpl	$11, %r9d
	jne	.Lhrdbfw_8167
	call	hrdbfw_local_cxjulian
	pxor	%xmm0, %xmm0
	movl	%eax, %eax
	cvtsi2sdq	%rax, %xmm0
	jmp	.Lhrdbfw_8137
	.p2align 4,,10
.Lhrdbfw_8182:
	leaq	48(%rsp), %r15
	movq	%rcx, %rax
	xorl	%r9d, %r9d
	leaq	64(%rsp), %r11
	shrq	$63, %rax
	movq	%rax, 40(%rsp)
.Lhrdbfw_8208:
	movq	%rcx, %r8
	movq	%r15, %rdx
	movq	%r11, %rcx
	movq	%r11, 32(%rsp)
	call	hrdbf_write_number_scaled
	movq	32(%rsp), %r11
	jmp	.Lhrdbfw_8121
	.p2align 4,,10
.Lhrdbfw_8215:
	testq	%r10, %r10
	jns	.Lhrdbfw_8153
	movq	(%rcx), %rcx
.Lhrdbfw_8153:
	movq	%rcx, %xmm0
	comisd	.Lhrdbfw_C62(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_8154
	movsd	.Lhrdbfw_C63(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_8154
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_8224
	addsd	.Lhrdbfw_C21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	.p2align 4,,10
.Lhrdbfw_8154:
	imulq	$1928, %rdi, %rdi
	imulq	$126432, %r12, %r12
	leaq	80(%rsp), %rsi
	addq	%r12, %rdi
	movzwl	34236(%rbx,%rdi), %edx
.Lhrdbfw_8209:
	movq	%rsi, %r8
	call	hrdbf_app_pad_ll
	movq	%r14, %r9
	movq	%r13, %r8
	movq	%rsi, %rcx
	movq	%rax, %rdx
	call	hrdbfw_app_seek
	jmp	.Lhrdbfw_8113
	.p2align 4,,10
.Lhrdbfw_8127:
	movzwl	34236(%rbx,%rdi), %edx
	jmp	.Lhrdbfw_8128
	.p2align 4,,10
.Lhrdbfw_8183:
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
.Lhrdbfw_8137:
	ucomisd	.Lhrdbfw_C61(%rip), %xmm0
	jp	.Lhrdbfw_8184
	movabs	$-9223372036854775808, %rdx
	je	.Lhrdbfw_8147
.Lhrdbfw_8184:
	movq	%xmm0, %rax
	movq	%xmm0, %rdx
	testq	%rax, %rax
	notq	%rdx
	jns	.Lhrdbfw_8225
.Lhrdbfw_8147:
	bswap	%rdx
	leaq	80(%rsp), %rcx
	movq	%rdx, 80(%rsp)
	movq	%r14, %r9
	movq	%r13, %r8
	movl	$8, %edx
	call	hrdbfw_app_seek
	jmp	.Lhrdbfw_8113
	.p2align 4,,10
.Lhrdbfw_8222:
	leaq	48(%rsp), %r15
	movq	%rcx, %rax
	leaq	64(%rsp), %r11
	shrq	$63, %rax
	movq	%rax, 40(%rsp)
	movl	%r10d, %eax
	movzbl	%ah, %eax
	movl	%eax, %r9d
	jmp	.Lhrdbfw_8208
	.p2align 4,,10
.Lhrdbfw_8219:
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r8
	addq	%r8, %rax
	movzwl	34238(%rbx,%rax), %eax
	cmpw	$2045, %ax
	ja	.Lhrdbfw_8167
.Lhrdbfw_8165:
	imulq	$7902, %r12, %r8
	cltq
	leaq	4(%rax,%r8), %rax
	salq	$4, %rax
	movzbl	11(%rbx,%rax), %eax
	cmpb	$84, %al
	je	.Lhrdbfw_8174
	cmpb	$64, %al
	je	.Lhrdbfw_8174
	cmpb	$68, %al
	jne	.Lhrdbfw_8167
	testb	%dl, %dl
	je	.Lhrdbfw_8170
	movabs	$2314885530818453536, %rax
	movq	%rax, 80(%rsp)
	leaq	80(%rsp), %rsi
.Lhrdbfw_8172:
	movq	%r14, %r9
	movq	%r13, %r8
	movl	$8, %edx
	movq	%rsi, %rcx
	call	hrdbfw_app_seek
	jmp	.Lhrdbfw_8113
	.p2align 4,,10
.Lhrdbfw_8216:
	movl	%r10d, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	movzbl	%ah, %eax
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbfw_8158
	movsd	.Lhrdbfw_C1(%rip), %xmm1
	.p2align 4,,10
.Lhrdbfw_8159:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	cmpl	$-1, %edx
	jne	.Lhrdbfw_8159
.Lhrdbfw_8158:
	comisd	.Lhrdbfw_C62(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_8160
	movsd	.Lhrdbfw_C63(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_8160
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_8226
	addsd	.Lhrdbfw_C21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	.p2align 4,,10
.Lhrdbfw_8160:
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r12
	leaq	80(%rsp), %rsi
	addq	%r12, %rax
	movzwl	34236(%rbx,%rax), %edx
	jmp	.Lhrdbfw_8209
	.p2align 4,,10
.Lhrdbfw_8221:
	movl	%r10d, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	movzbl	%ah, %edx
	leal	-1(%rdx), %eax
	testl	%edx, %edx
	je	.Lhrdbfw_8137
	movsd	.Lhrdbfw_C1(%rip), %xmm1
	.p2align 4,,10
.Lhrdbfw_8141:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	cmpl	$-1, %eax
	jne	.Lhrdbfw_8141
	jmp	.Lhrdbfw_8137
	.p2align 4,,10
.Lhrdbfw_8217:
	cmpl	$11, %r9d
	jne	.Lhrdbfw_8167
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r8
	addq	%r8, %rax
	movzwl	34238(%rbx,%rax), %eax
	cmpw	$2045, %ax
	ja	.Lhrdbfw_8167
	imulq	$7902, %r12, %r8
	movslq	%eax, %r9
	leaq	4(%r9,%r8), %r8
	salq	$4, %r8
	cmpb	$68, 11(%rbx,%r8)
	je	.Lhrdbfw_8165
	jmp	.Lhrdbfw_8167
.Lhrdbfw_8225:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.Lhrdbfw_8147
.Lhrdbfw_8218:
	leaq	80(%rsp), %rbx
	movq	%rcx, %rax
	movl	%ecx, %edx
	shrq	$32, %rax
	movq	%rbx, %r8
	movl	%eax, %ecx
	call	hrntx_ts_key
	movq	%r14, %r9
	movq	%r13, %r8
	movl	$17, %edx
	movq	%rbx, %rcx
	call	hrdbfw_app_seek
	jmp	.Lhrdbfw_8113
.Lhrdbfw_8176:
	xorl	%edx, %edx
	jmp	.Lhrdbfw_8128
.Lhrdbfw_8174:
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r12
	addq	%r12, %rax
	movl	34412(%rbx,%rax), %eax
	testl	%eax, %eax
	jg	.Lhrdbfw_8227
	leaq	80(%rsp), %rsi
	movl	$-858993459, %r9d
	leaq	72(%rsp), %r10
	movq	%rsi, %r8
	.p2align 4,,10
.Lhrdbfw_8169:
	movl	%ecx, %eax
	subq	$1, %r8
	mull	%r9d
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %ecx
	addl	$48, %ecx
	movb	%cl, 8(%r8)
	cmpq	%r8, %r10
	movl	%edx, %ecx
	jne	.Lhrdbfw_8169
	jmp	.Lhrdbfw_8172
.Lhrdbfw_8224:
	subsd	.Lhrdbfw_C21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_8154
.Lhrdbfw_8226:
	subsd	.Lhrdbfw_C21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_8160
.Lhrdbfw_8170:
	leaq	80(%rsp), %rsi
	movl	$-858993459, %r9d
	leaq	72(%rsp), %r10
	movq	%rsi, %r8
.Lhrdbfw_8171:
	movl	%ecx, %eax
	subq	$1, %r8
	mull	%r9d
	shrl	$3, %edx
	leal	(%rdx,%rdx,4), %eax
	addl	%eax, %eax
	subl	%eax, %ecx
	leal	48(%rcx), %eax
	movl	%edx, %ecx
	movb	%al, 8(%r8)
	cmpq	%r8, %r10
	jne	.Lhrdbfw_8171
	jmp	.Lhrdbfw_8172
.Lhrdbfw_8116:
	leaq	.Lhrdbfw_C295(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8211:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8210:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8223:
	leaq	.Lhrdbfw_C297(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8227:
	leaq	.Lhrdbfw_C298(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C299:

.byte 104,98,99,58,32,68,66,70,32,114,101,108,97,116,105,111,110,32,114,101,113,117,105,114,101,115,32,97,32,100,105,114,101,99,116,32,109,97,116,99,104,105,110,103,32,67,47,78,32,105,110,100,101,120,32,111,114,32,105,110,116,101,103,101,114,32,78,32,114,101,99,111,114,100,32,110,117,109,98,101,114,10,0
	.align 8
.Lhrdbfw_C300:

.byte 104,98,99,58,32,68,66,70,32,99,104,105,108,100,32,97,108,114,101,97,100,121,32,104,97,115,32,97,110,111,116,104,101,114,32,112,97,114,101,110,116,10,0
.Lhrdbfw_C301:

.byte 104,98,99,58,32,99,121,99,108,105,99,32,68,66,70,32,114,101,108,97,116,105,111,110,10,0
	.text
	.p2align 4,,15
hrdbf_app_relation_set:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$72, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_8266
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rax, %r11
	movq	%rax, %r12
	movq	%rax, 32(%rsp)
	addq	%rdi, %r11
	cmpb	$0, 40(%r11)
	je	.Lhrdbfw_8267
	movl	176(%rsp), %r14d
	movq	%rdx, %rax
	movq	%rcx, %r13
	movq	%rdx, %rbp
	xorl	$1, %r14d
	andl	$1, %r14d
	orq	%r9, %rax
	jne	.Lhrdbfw_8231
	testb	%r14b, %r14b
	jne	.Lhrdbfw_8268
.Lhrdbfw_8231:
	movq	%r9, %rdx
	movq	%r8, %rcx
	call	hrdbfw_app_alias_area
	movq	%rax, %r11
	imulq	$126432, 32(%rsp), %rax
	movq	%rax, 56(%rsp)
	leaq	(%rdi,%rax), %rsi
	leaq	-1(%rbp), %rax
	cmpq	$10, %rax
	ja	.Lhrdbfw_8269
	movq	%rbp, %r8
	movq	%r13, %rdx
	movq	%rsi, %rcx
	movq	%r11, 40(%rsp)
	call	hrntx_find_field.part.54
	movq	40(%rsp), %r11
.Lhrdbfw_8235:
	testq	%r11, %r11
	je	.Lhrdbfw_8236
	leal	1(%r12), %edx
	cmpq	%r11, %rdx
	je	.Lhrdbfw_8236
	imulq	$126432, 32(%rsp), %rdx
	movzwl	36(%rdi,%rdx), %edx
	cmpl	%eax, %edx
	jbe	.Lhrdbfw_8236
	leaq	-1(%r11), %r15
	addl	$1, %eax
	movq	%rsi, %rcx
	movq	%r11, 48(%rsp)
	imulq	$126432, %r15, %r8
	movl	%eax, %edx
	movl	%eax, 40(%rsp)
	addq	%rdi, %r8
	call	hrdbf_app_relation_shape
	movq	48(%rsp), %r11
	testl	%eax, %eax
	je	.Lhrdbfw_8236
	leaq	122156(%rdi,%r11,4), %rdx
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_8239:
	cmpl	%eax, %r12d
	je	.Lhrdbfw_8238
	movl	(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_8270
.Lhrdbfw_8238:
	addl	$1, %eax
	addq	$126432, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbfw_8239
	leal	-1(%r11), %ecx
	xorl	%r8d, %r8d
	movl	%r12d, %edx
	call	hrdbf_app_relation_reaches
	testl	%eax, %eax
	jne	.Lhrdbfw_8271
	testb	%r14b, %r14b
	je	.Lhrdbfw_8244
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_8241:
	movl	$0, 122160(%rsi,%rax,4)
	movl	$0, 122192(%rsi,%rax,4)
	movb	$0, 122224(%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_8241
.Lhrdbfw_8244:
	imulq	$31608, 32(%rsp), %rax
	leaq	30548(%r15,%rax), %rax
	movl	(%rdi,%rax,4), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_8243
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_8242:
	movl	122192(%rsi,%rax,4), %r8d
	leal	1(%rdx), %ecx
	testl	%r8d, %r8d
	je	.Lhrdbfw_8245
	leal	2(%rdx), %r8d
	movl	%ecx, %edx
	movl	%r8d, %ecx
.Lhrdbfw_8245:
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_8242
	imulq	$31608, 32(%rsp), %rax
	leaq	30548(%r15,%rax), %rax
	movl	%ecx, (%rdi,%rax,4)
.Lhrdbfw_8243:
	imulq	$126432, 32(%rsp), %rax
	addq	%rdi, %rax
	testq	%rbp, %rbp
	movb	%bpl, 122224(%r15,%rax)
	je	.Lhrdbfw_8248
	movq	56(%rsp), %rsi
	leaq	(%r15,%r15,4), %rax
	leaq	(%r15,%rax,2), %rax
	leaq	122232(%rsi,%rax), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_8247:
	leaq	(%rax,%rcx), %rdx
	movzbl	0(%r13,%rax), %eax
	addq	%rdi, %rdx
	movb	%al, (%rdx)
	leal	1(%rbx), %eax
	cmpq	%rbp, %rax
	movq	%rax, %rbx
	jb	.Lhrdbfw_8247
.Lhrdbfw_8248:
	imulq	$31608, 32(%rsp), %r13
	movl	40(%rsp), %ebx
	leaq	30540(%r15,%r13), %rax
	movl	%ebx, (%rdi,%rax,4)
	call	hrdbf_app_sync_relation
.Lhrdbfw_8233:
	addq	$72, %rsp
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
.Lhrdbfw_8269:
	movzwl	36(%rsi), %eax
	jmp	.Lhrdbfw_8235
	.p2align 4,,10
.Lhrdbfw_8268:
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_8232:
	movl	$0, 122160(%r11,%rax,4)
	movl	$0, 122192(%r11,%rax,4)
	movb	$0, 122224(%r11,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_8232
	jmp	.Lhrdbfw_8233
.Lhrdbfw_8270:
	leaq	.Lhrdbfw_C300(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8236:
	leaq	.Lhrdbfw_C299(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8266:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8267:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8271:
	leaq	.Lhrdbfw_C301(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C302:

.byte 104,98,99,58,32,115,104,97,114,101,100,32,68,66,70,32,97,112,112,101,110,100,32,114,101,113,117,105,114,101,115,32,70,76,111,99,107,10,0
	.align 8
.Lhrdbfw_C303:

.byte 104,98,99,58,32,78,84,88,32,97,112,112,101,110,100,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
	.align 8
.Lhrdbfw_C304:

.byte 104,98,99,58,32,67,68,88,32,97,112,112,101,110,100,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
.Lhrdbfw_C305:

.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C306:

.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,98,108,97,110,107,32,102,105,108,108,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C307:

.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,98,108,97,110,107,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_append_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$72, %rsp
	movl	hrdbf_callback_mode(%rip), %ebp
	testl	%ebp, %ebp
	jne	.Lhrdbfw_8317
	movl	hrdbf_wa_cur(%rip), %r12d
	leaq	hrdbf_wa_tab(%rip), %r13
	movl	$0, hrdbf_neterr(%rip)
	imulq	$126432, %r12, %rax
	addq	%r13, %rax
	testl	%ecx, %ecx
	movl	34020(%rax), %ebx
	je	.Lhrdbfw_8274
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_8274
	movl	34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_8274
	cmpl	$3, %ebx
	je	.Lhrdbfw_8318
.Lhrdbfw_8275:
	call	hrdbf_app_require_writable
	.p2align 4,,10
.Lhrdbfw_8278:
	imulq	$126432, %r12, %rbx
	addq	%r13, %rbx
	movl	16(%rbx), %esi
	movl	119268(%rbx), %edx
	addq	$1, %rsi
	testl	%edx, %edx
	je	.Lhrdbfw_8295
	xorl	%edi, %edi
	movq	%rbx, 40(%rsp)
.Lhrdbfw_8282:
	movl	36132(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_8280
	movq	36088(%rbx), %rcx
	movzbl	19(%rcx), %edx
	movl	%edx, %eax
	movzbl	18(%rcx), %edx
	movq	%rsi, %rcx
	sall	$8, %eax
	orl	%eax, %edx
	movzwl	%dx, %edx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	je	.Lhrdbfw_8281
.Lhrdbfw_8284:
	movq	40(%rsp), %rax
	addl	$1, %edi
	addq	$1928, %rbx
	movl	119268(%rax), %eax
	cmpl	%eax, %edi
	jb	.Lhrdbfw_8282
	testl	%eax, %eax
	setne	%r8b
.Lhrdbfw_8279:
	imulq	$126432, %r12, %rcx
	xorl	%eax, %eax
	leaq	60(%rsp), %rdx
	addq	%r13, %rcx
	cmpl	$1, 121864(%rcx)
	sete	%al
	andl	%eax, %r8d
	call	hrdbf_file_append_ex
	testl	%eax, %eax
	jne	.Lhrdbfw_8319
	movl	hrdbf_wa_cur(%rip), %esi
	movl	60(%rsp), %eax
	imulq	$126432, %rsi, %rdi
	leal	-1(%rax), %ebx
	addq	%r13, %rdi
	movzwl	34(%rdi), %edx
	imulq	%rdx, %rbx
	movzwl	32(%rdi), %edx
	addq	%rdx, %rbx
	addq	32960(%rdi), %rbx
	cmpw	$0, 36(%rdi)
	je	.Lhrdbfw_8291
	imulq	$7902, %rsi, %r11
	addq	$4, %r11
	salq	$4, %r11
	addq	%r13, %r11
	.p2align 4,,10
.Lhrdbfw_8293:
	movq	%r11, %rdx
	movq	%rbx, %rcx
	call	hrdbf_write_blank
	testl	%eax, %eax
	je	.Lhrdbfw_8292
	cmpl	$3, %eax
	jne	.Lhrdbfw_8320
.Lhrdbfw_8292:
	movzwl	36(%rdi), %eax
	addl	$1, %ebp
	addq	$16, %r11
	cmpl	%ebp, %eax
	ja	.Lhrdbfw_8293
	movl	60(%rsp), %eax
.Lhrdbfw_8291:
	imulq	$126432, %rsi, %rcx
	movl	%eax, %edx
	addq	%r13, %rcx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbfw_8321
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	$0, 119280(%r13,%rax)
	call	hrdbf_app_rebuild_index
	call	hrdbf_app_sync_relation
	movl	60(%rsp), %eax
.Lhrdbfw_8272:
	addq	$72, %rsp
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
.Lhrdbfw_8274:
	call	hrdbf_app_require_writable
	cmpl	$3, %ebx
	jne	.Lhrdbfw_8278
	imulq	$126432, %r12, %rax
	movl	34024(%r13,%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_8278
	leaq	.Lhrdbfw_C302(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_8280:
	movl	36080(%rbx), %r14d
	movl	%r14d, %r8d
	sall	$10, %r8d
	testl	%r14d, %r14d
	leal	1536(%r8), %r11d
	je	.Lhrdbfw_8284
	leal	-1(%r14), %eax
	imulq	$208, %rax, %rax
	cmpl	$1, %r14d
	leaq	34444(%rbx), %r15
	leaq	34652(%rbx,%rax), %rax
	movq	%rax, 32(%rsp)
	je	.Lhrdbfw_8322
.Lhrdbfw_8285:
	movzwl	(%r15), %edx
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	ja	.Lhrdbfw_8287
.Lhrdbfw_8323:
	movq	%rsi, %rcx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.Lhrdbfw_8287
	movl	$67108864, %edx
	subq	%rax, %rdx
	cmpq	%r11, %rdx
	jb	.Lhrdbfw_8287
	addq	%rax, %r11
	addq	$208, %r15
	cmpq	32(%rsp), %r15
	je	.Lhrdbfw_8284
	cmpl	$1, %r14d
	jne	.Lhrdbfw_8285
.Lhrdbfw_8322:
	movzwl	34236(%rbx), %edx
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	jbe	.Lhrdbfw_8323
.Lhrdbfw_8287:
	leaq	.Lhrdbfw_C304(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8318:
	movl	34024(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_8275
	movl	$1, hrdbf_neterr(%rip)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_8272
.Lhrdbfw_8295:
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_8279
.Lhrdbfw_8317:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8320:
	leaq	.Lhrdbfw_C306(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8319:
	leaq	.Lhrdbfw_C305(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8321:
	leaq	.Lhrdbfw_C307(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8281:
	leaq	.Lhrdbfw_C303(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C308:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,98,97,103,10,0
	.align 8
.Lhrdbfw_C309:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,32,99,108,101,97,110,32,78,84,88,32,98,97,103,10,0
	.align 8
.Lhrdbfw_C310:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,105,110,118,97,108,105,100,32,107,101,121,10,0
	.align 8
.Lhrdbfw_C311:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,112,97,116,104,32,116,111,111,32,108,111,110,103,10,0
.Lhrdbfw_C312:

.byte 46,104,114,45,110,101,119,0
	.align 8
.Lhrdbfw_C313:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,98,97,99,107,117,112,32,111,114,32,115,116,97,103,105,110,103,32,101,120,105,115,116,115,10,0
	.align 8
.Lhrdbfw_C314:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C315:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,115,116,97,103,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C316:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,111,108,108,98,97,99,107,32,102,97,105,108,101,100,59,32,98,97,99,107,117,112,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbfw_C317:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,111,108,100,32,115,110,97,112,115,104,111,116,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C318:

.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,102,97,105,108,101,100,59,32,111,114,105,103,105,110,97,108,32,114,101,116,97,105,110,101,100,10,0
	.text
	.p2align 4,,15
hrdbf_app_replace_ntx:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	leaq	hrdbf_wa_tab(%rip), %r15
	movq	%r8, %r14
	pushq	%r13
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$2480, %rsp
	movq	%rdx, 24(%rbp)
	movl	%r9d, 40(%rbp)
	leaq	144(%rsp), %r13
	call	hrdbf_app_find_bag
	movl	hrdbf_wa_cur(%rip), %esi
	movl	$26, %ecx
	movq	%r13, %rdi
	movl	%eax, %ebx
	movl	%eax, 132(%rsp)
	xorl	%eax, %eax
	rep stosq
	imulq	$126432, %rsi, %rax
	movq	%rsi, 112(%rsp)
	testl	%ebx, %ebx
	leaq	(%r15,%rax), %rdx
	movq	24(%rdx), %rsi
	movq	%rsi, 96(%rsp)
	js	.Lhrdbfw_8393
	movslq	132(%rsp), %rdi
	imulq	$1928, %rdi, %rcx
	movq	%rdi, 120(%rsp)
	leaq	34208(%rcx,%rax), %r8
	addq	%rcx, %rax
	movq	%rax, 104(%rsp)
	leaq	(%r15,%r8), %rdi
	movq	%rax, %rbx
	leaq	hrdbf_wa_tab+34208(%rip), %rax
	movq	%rdi, 136(%rsp)
	cmpq	$0, 1920(%rax,%rbx)
	jne	.Lhrdbfw_8326
	cmpq	$0, 36088(%r15,%rbx)
	je	.Lhrdbfw_8326
	movq	24(%rbp), %r8
	movq	%r14, %r9
	movq	%r13, %rcx
	call	hrdbfw_local_nxshape
	testl	%eax, %eax
	je	.Lhrdbfw_8328
	movzbl	(%r12), %edx
	xorl	%ecx, %ecx
	leaq	624(%rsp), %rdi
	leaq	352(%rsp), %rsi
	testb	%dl, %dl
	je	.Lhrdbfw_8330
	leaq	624(%rsp), %rdi
	xorl	%eax, %eax
	leaq	352(%rsp), %rsi
	jmp	.Lhrdbfw_8329
	.p2align 4,,10
.Lhrdbfw_8394:
	cmpq	$259, %rcx
	movq	%rcx, %rax
	je	.Lhrdbfw_8358
.Lhrdbfw_8329:
	movb	%dl, (%rdi,%rax)
	leaq	1(%rax), %rcx
	movb	%dl, (%rsi,%rax)
	movzbl	1(%r12,%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_8394
	addq	$10, %rax
	cmpq	$260, %rax
	ja	.Lhrdbfw_8358
.Lhrdbfw_8330:
	leaq	.Lhrdbfw_C312(%rip), %r9
	xorl	%eax, %eax
	movl	$46, %edx
	leaq	(%rsi,%rcx), %r8
	.p2align 4,,10
.Lhrdbfw_8332:
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	movzbl	(%r9,%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_8332
	leaq	2480(%rsp), %rbx
	movl	$46, %edx
	leaq	.Lhrdbfw_C219(%rip), %r9
	addq	%rbx, %rax
	movb	$0, -2128(%rcx,%rax)
	leaq	(%rdi,%rcx), %r8
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_8333:
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	movzbl	(%r9,%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_8333
	leaq	2480(%rsp), %rbx
	addq	%rbx, %rcx
	movb	$0, -1856(%rax,%rcx)
	movq	%rdi, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.Lhrdbfw_8335
	movq	%rsi, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.Lhrdbfw_8335
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movl	$1928, %edx
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %rbx
	je	.Lhrdbfw_8395
	leaq	1928(%rax), %rdx
	.p2align 4,,10
.Lhrdbfw_8337:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_8337
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%r14, 40(%rsp)
	movq	%r13, %r9
	movq	56(%rbp), %rdx
	movl	$1, 80(%rsp)
	movl	40(%rbp), %ecx
	movl	$0, 56(%rsp)
	imulq	$126432, %rax, %rax
	movq	%rdx, 72(%rsp)
	movq	48(%rbp), %rdx
	movl	%ecx, 48(%rsp)
	movq	24(%rbp), %rcx
	movq	%rdx, 64(%rsp)
	leaq	(%r15,%rax), %r8
	movq	%rsi, %rdx
	movq	%rcx, 32(%rsp)
	movq	%rbx, %rcx
	call	hrntx_file_create
	testl	%eax, %eax
	jne	.Lhrdbfw_8396
	cmpq	$0, 1880(%rbx)
	je	.Lhrdbfw_8343
	leaq	1912(%rbx), %rcx
	movq	%rsi, %rdx
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.Lhrdbfw_8392
.Lhrdbfw_8343:
	movq	136(%rsp), %rax
	cmpq	$0, 1880(%rax)
	je	.Lhrdbfw_8340
	movq	136(%rsp), %rax
	movq	%r12, %rdx
	leaq	1912(%rax), %rcx
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.Lhrdbfw_8392
.Lhrdbfw_8340:
	leaq	896(%rsp), %r13
	movq	%r12, %rcx
	movq	%r13, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_8392
	leaq	1424(%rsp), %r14
	movq	%rsi, %rcx
	leaq	1952(%rsp), %r12
	movq	%r14, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_8349
	movq	%r12, %rdx
	movq	%rdi, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_8349
	movq	%r12, %rdx
	movq	%r13, %rcx
	leaq MoveFileW(%rip), %rdi
	call	*%rdi
	testl	%eax, %eax
	je	.Lhrdbfw_8349
	movq	%r13, %rdx
	movq	%r14, %rcx
	call	*%rdi
	testl	%eax, %eax
	je	.Lhrdbfw_8397
	movq	136(%rsp), %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_8398
	imulq	$126432, 112(%rsp), %rax
	imulq	$1928, 120(%rsp), %rdx
	movq	1880(%rbx), %rcx
	addq	%rax, %rdx
	leaq	(%r15,%rdx), %rax
	movq	%rcx, 36088(%rax)
	movq	1896(%rbx), %rcx
	movq	%rcx, 36104(%rax)
	movq	1888(%rbx), %rcx
	movq	%rcx, 36096(%rax)
	movq	1904(%rbx), %rcx
	movq	%rcx, 36112(%rax)
	leaq	hrdbf_wa_tab+36128(%rip), %rcx
	movq	$0, (%rcx,%rdx)
	movq	(%rbx), %rdx
	movq	%rdx, 34208(%rax)
	movq	8(%rbx), %rdx
	movq	%rdx, 34216(%rax)
	movq	16(%rbx), %rdx
	movq	%rdx, 34224(%rax)
	movl	24(%rbx), %edx
	movl	%edx, 34232(%rax)
	movzwl	28(%rbx), %edx
	movw	%dx, 34236(%rax)
	movzwl	30(%rbx), %edx
	movw	%dx, 34238(%rax)
	movzwl	32(%rbx), %edx
	movw	%dx, 34240(%rax)
	movl	204(%rbx), %edx
	movl	%edx, 34412(%rax)
	movl	200(%rbx), %edx
	movl	%edx, 34408(%rax)
	movl	128(%rbx), %edx
	movl	%edx, 34336(%rax)
	movl	36(%rbx), %edx
	movl	%edx, 34244(%rax)
	movl	40(%rbx), %edx
	movl	%edx, 34248(%rax)
	movl	44(%rbx), %edx
	movl	%edx, 34252(%rax)
	movq	48(%rbx), %rdx
	movq	%rdx, 34256(%rax)
	movl	56(%rbx), %edx
	movl	%edx, 34264(%rax)
	movl	60(%rbx), %edx
	movl	%edx, 34268(%rax)
	movl	60(%rbx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_8354
	leal	-1(%rax), %r8d
	movq	104(%rsp), %rax
	leaq	(%r15,%rax), %rcx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_8353
	.p2align 4,,10
.Lhrdbfw_8360:
	movq	%rdx, %rax
.Lhrdbfw_8353:
	movzbl	64(%rbx,%rax), %edx
	cmpq	%r8, %rax
	movb	%dl, 34272(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.Lhrdbfw_8360
.Lhrdbfw_8354:
	imulq	$126432, 112(%rsp), %rcx
	imulq	$1928, 120(%rsp), %rax
	movq	136(%rbx), %rdx
	addq	%rcx, %rax
	addq	%r15, %rax
	movq	%rdx, 34344(%rax)
	movl	144(%rbx), %edx
	movl	%edx, 34352(%rax)
	movl	148(%rbx), %edx
	movl	%edx, 34356(%rax)
	movl	148(%rbx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_8352
	movq	104(%rsp), %rdx
	leaq	152(%rbx), %rax
	subl	$1, %ecx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	158(%rbx,%rcx,2), %r8
	addq	%r15, %rdx
	.p2align 4,,10
.Lhrdbfw_8356:
	movzwl	(%rax), %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%cx, 34354(%rdx)
	movzbl	-4(%rax), %ecx
	movb	%cl, 34356(%rdx)
	movzbl	-3(%rax), %ecx
	movb	%cl, 34357(%rdx)
	movzbl	-2(%rax), %ecx
	movb	%cl, 34358(%rdx)
	cmpq	%r8, %rax
	jne	.Lhrdbfw_8356
.Lhrdbfw_8352:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rbx, %rcx
	call VirtualFree
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab+8704(%rip), %rdx
	imulq	$8704, 120(%rsp), %r9
	movl	132(%rsp), %eax
	imulq	$126432, %rcx, %r8
	movl	%eax, 119264(%r15,%r8)
	leaq	(%r9,%r8), %rax
	addq	%r8, %rdx
	addq	%r15, %rax
	addq	%r9, %rdx
	.p2align 4,,10
.Lhrdbfw_8355:
	movl	$0, 49648(%rax)
	addq	$1088, %rax
	movl	$0, 49104(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_8355
	imulq	$126432, %rcx, %rcx
	movl	$1, 119284(%r15,%rcx)
	movq	96(%rsp), %rcx
	call	hrdbfw_app_goto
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
.Lhrdbfw_8397:
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	*%rdi
	testl	%eax, %eax
	jne	.Lhrdbfw_8349
	leaq	.Lhrdbfw_C316(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8392:
	leaq	1952(%rsp), %r12
.Lhrdbfw_8349:
	movq	%rbx, %rcx
	call	hrntx_file_close
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%rbx, %rcx
	call VirtualFree
	movq	%r12, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	jne	.Lhrdbfw_8399
.Lhrdbfw_8357:
	leaq	.Lhrdbfw_C318(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8399:
	movq	%r12, %rcx
	call DeleteFileW
	jmp	.Lhrdbfw_8357
.Lhrdbfw_8398:
	leaq	.Lhrdbfw_C317(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8396:
	movq	%rbx, %rcx
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
	leaq	.Lhrdbfw_C315(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8395:
	leaq	.Lhrdbfw_C314(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8335:
	leaq	.Lhrdbfw_C313(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8358:
	leaq	.Lhrdbfw_C311(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8328:
	leaq	.Lhrdbfw_C310(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8326:
	leaq	.Lhrdbfw_C309(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8393:
	leaq	.Lhrdbfw_C308(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C319:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,101,120,99,108,117,115,105,118,101,32,97,114,101,97,10,0
	.align 8
.Lhrdbfw_C320:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,105,110,118,97,108,105,100,32,98,97,103,44,32,116,97,103,32,111,114,32,107,101,121,32,108,101,110,103,116,104,10,0
	.align 8
.Lhrdbfw_C321:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,107,101,121,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbfw_C322:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,98,97,103,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbfw_C323:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,98,97,103,32,101,120,116,101,110,115,105,111,110,32,100,111,101,115,32,110,111,116,32,109,97,116,99,104,32,82,68,68,10,0
	.align 8
.Lhrdbfw_C324:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,67,85,83,84,79,77,32,114,101,113,117,105,114,101,115,32,67,68,88,10,0
	.align 8
.Lhrdbfw_C325:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,78,84,88,32,114,101,113,117,105,114,101,115,32,97,32,98,97,103,32,102,105,108,101,110,97,109,101,10,0
	.align 8
.Lhrdbfw_C326:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,78,84,88,32,116,97,103,32,109,117,115,116,32,109,97,116,99,104,32,98,97,103,32,115,116,101,109,32,111,114,32,98,101,32,101,109,112,116,121,10,0
	.align 8
.Lhrdbfw_C327:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,67,68,88,32,114,101,113,117,105,114,101,115,32,97,32,116,97,103,32,110,97,109,101,10,0
	.align 8
.Lhrdbfw_C328:

.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,105,110,100,101,112,101,110,100,101,110,116,32,67,68,88,32,109,117,115,116,32,100,105,102,102,101,114,32,102,114,111,109,32,68,66,70,32,115,116,101,109,10,0
	.text
	.p2align 4,,15
hrdbf_app_ordcreate_internal:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	leaq	hrdbf_wa_tab(%rip), %r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$416, %rsp
	movl	hrdbf_wa_cur(%rip), %r13d
	movl	hrdbf_callback_mode(%rip), %r10d
	movq	48(%rbp), %rdi
	movq	56(%rbp), %rsi
	imulq	$126432, %r13, %rbx
	testl	%r10d, %r10d
	leaq	(%r12,%rbx), %rax
	movq	%rbx, 96(%rsp)
	movq	119304(%rax), %r15
	leaq	119312(%r12,%rbx), %rbx
	movq	%rbx, 104(%rsp)
	movq	%r15, 112(%rsp)
	movl	119292(%rax), %r15d
	movl	%r15d, 120(%rsp)
	movl	119296(%rax), %r15d
	movl	%r15d, 124(%rsp)
	jne	.Lhrdbfw_8528
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_8529
	movl	34028(%rax), %r15d
	movl	$0, 119296(%rax)
	movl	$0, 119292(%rax)
	movq	$0, 119304(%rax)
	testl	%r15d, %r15d
	je	.Lhrdbfw_8403
	movl	121876(%rax), %r14d
	testl	%r14d, %r14d
	jne	.Lhrdbfw_8403
	leaq	-1(%rsi), %rax
	cmpq	$199, %rax
	ja	.Lhrdbfw_8405
	cmpq	$255, %rdx
	ja	.Lhrdbfw_8405
	cmpq	$10, %r9
	ja	.Lhrdbfw_8405
	cmpb	$0, (%rdi)
	je	.Lhrdbfw_8406
	xorl	%eax, %eax
	jmp	.Lhrdbfw_8407
	.p2align 4,,10
.Lhrdbfw_8408:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbfw_8406
.Lhrdbfw_8407:
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbfw_8408
	testq	%rdx, %rdx
	je	.Lhrdbfw_8466
	movzbl	(%rcx), %r11d
	testb	%r11b, %r11b
	je	.Lhrdbfw_8411
	leaq	144(%rsp), %r10
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	jmp	.Lhrdbfw_8410
	.p2align 4,,10
.Lhrdbfw_8412:
	cmpq	%rax, %rdx
	je	.Lhrdbfw_8530
.Lhrdbfw_8414:
	movzbl	(%rcx,%rax), %r11d
	movq	%rax, %r14
	testb	%r11b, %r11b
	je	.Lhrdbfw_8411
.Lhrdbfw_8410:
	movb	%r11b, (%r10,%r14)
	leaq	1(%r14), %rax
	cmpb	$47, %r11b
	je	.Lhrdbfw_8474
	cmpb	$92, %r11b
	jne	.Lhrdbfw_8412
.Lhrdbfw_8474:
	cmpq	%rax, %rdx
	movq	%rax, %rbx
	jne	.Lhrdbfw_8414
.Lhrdbfw_8530:
	cmpq	%rax, %rbx
	jnb	.Lhrdbfw_8531
	movq	%rbx, %r10
	jmp	.Lhrdbfw_8417
	.p2align 4,,10
.Lhrdbfw_8468:
	movq	%r11, %r10
.Lhrdbfw_8417:
	cmpb	$46, (%rcx,%r10)
	leaq	1(%r10), %r11
	cmove	%r10, %rdx
	cmpq	%r10, %r14
	jne	.Lhrdbfw_8468
	cmpq	%rax, %rbx
	je	.Lhrdbfw_8418
	cmpq	%rdx, %rbx
	je	.Lhrdbfw_8418
	cmpq	%rax, %rdx
	je	.Lhrdbfw_8419
	movq	%rax, %r10
	subq	%rdx, %r10
	cmpq	$4, %r10
	jne	.Lhrdbfw_8418
	movzbl	1(%rcx,%rdx), %r10d
	leal	-97(%r10), %r14d
	leal	-32(%r10), %r11d
	cmpb	$26, %r14b
	cmovb	%r11d, %r10d
	imulq	$126432, %r13, %r11
	movzbl	%r10b, %r10d
	movl	119512(%r12,%r11), %r11d
	cmpl	$1, %r11d
	sbbl	%r14d, %r14d
	andl	$11, %r14d
	addl	$67, %r14d
	cmpl	%r14d, %r10d
	jne	.Lhrdbfw_8418
	movzbl	2(%rcx,%rdx), %r10d
	leal	-97(%r10), %r15d
	leal	-32(%r10), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %r10d
	cmpl	$1, %r11d
	sbbl	%r11d, %r11d
	andl	$16, %r11d
	movzbl	%r10b, %r10d
	addl	$68, %r11d
	cmpl	%r11d, %r10d
	jne	.Lhrdbfw_8418
	movzbl	3(%rcx,%rdx), %ecx
	leal	-97(%rcx), %r11d
	leal	-32(%rcx), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %ecx
	cmpb	$88, %cl
	jne	.Lhrdbfw_8418
.Lhrdbfw_8409:
	testq	%r9, %r9
	movb	$0, 144(%rsp,%rax)
	je	.Lhrdbfw_8425
.Lhrdbfw_8536:
	leaq	134(%rsp), %rcx
	xorl	%r11d, %r11d
	.p2align 4,,10
.Lhrdbfw_8427:
	movzbl	(%r8,%r11), %r10d
	leal	-97(%r10), %r15d
	leal	-32(%r10), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %r10d
	movb	%r10b, (%rcx,%r11)
	addq	$1, %r11
	cmpq	%r11, %r9
	jne	.Lhrdbfw_8427
	imulq	$126432, %r13, %r8
	movl	119512(%r12,%r8), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_8460
	testq	%rax, %rax
	je	.Lhrdbfw_8438
	imulq	$260, %r13, %r14
	leaq	hrdbf_app_struct_path(%rip), %rax
	addq	%rax, %r14
	movzbl	(%r14), %eax
	testb	%al, %al
	je	.Lhrdbfw_8439
	movzbl	144(%rsp), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_8439
	xorl	%r10d, %r10d
	jmp	.Lhrdbfw_8445
	.p2align 4,,10
.Lhrdbfw_8532:
	leal	-97(%r9), %r8d
	cmpb	$25, %r8b
	ja	.Lhrdbfw_8441
	subl	$32, %r9d
	cmpb	$92, %al
	je	.Lhrdbfw_8439
.Lhrdbfw_8442:
	leal	-97(%rax), %r15d
	leal	-32(%rax), %r8d
	cmpb	$26, %r15b
	cmovb	%r8d, %eax
.Lhrdbfw_8443:
	cmpb	%r9b, %al
	jne	.Lhrdbfw_8439
.Lhrdbfw_8459:
	addq	$1, %r10
	movzbl	144(%rsp,%r10), %r9d
	movzbl	(%r14,%r10), %eax
	testb	%r9b, %r9b
	je	.Lhrdbfw_8444
	testb	%al, %al
	je	.Lhrdbfw_8439
.Lhrdbfw_8445:
	cmpb	$92, %r9b
	jne	.Lhrdbfw_8532
	cmpb	$92, %al
	movl	$47, %r9d
	jne	.Lhrdbfw_8442
	jmp	.Lhrdbfw_8459
.Lhrdbfw_8444:
	testb	%al, %al
	je	.Lhrdbfw_8438
	.p2align 4,,10
.Lhrdbfw_8439:
	imulq	$126432, %r13, %r13
	movq	96(%rsp), %rax
	xorl	%r9d, %r9d
	movq	119776(%r12,%r13), %r10
	leaq	(%r12,%rax), %r13
	xorl	%eax, %eax
	testq	%r10, %r10
	jne	.Lhrdbfw_8448
	jmp	.Lhrdbfw_8533
	.p2align 4,,10
.Lhrdbfw_8535:
	cmpb	$92, %r8b
	je	.Lhrdbfw_8475
	cmpq	%r10, %rax
	je	.Lhrdbfw_8534
.Lhrdbfw_8448:
	movzbl	119516(%r13,%rax), %r8d
	addq	$1, %rax
	cmpb	$47, %r8b
	jne	.Lhrdbfw_8535
.Lhrdbfw_8475:
	cmpq	%r10, %rax
	movq	%rax, %r9
	jne	.Lhrdbfw_8448
.Lhrdbfw_8534:
	subq	%rbx, %rdx
	subq	%r9, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_8527
	testq	%rdx, %rdx
	je	.Lhrdbfw_8453
	addq	96(%rsp), %r9
	leaq	144(%rsp), %r10
	addq	%r10, %rbx
	addq	%r9, %r12
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_8454
	.p2align 4,,10
.Lhrdbfw_8457:
	addq	$1, %r9
	cmpq	%r9, %rdx
	je	.Lhrdbfw_8453
.Lhrdbfw_8454:
	movzbl	(%rbx,%r9), %eax
	leal	-97(%rax), %r13d
	leal	-32(%rax), %r8d
	cmpb	$26, %r13b
	cmovb	%r8d, %eax
	movzbl	119516(%r12,%r9), %r8d
	leal	-97(%r8), %r14d
	leal	-32(%r8), %r13d
	cmpb	$26, %r14b
	cmovb	%r13d, %r8d
	cmpb	%al, %r8b
	je	.Lhrdbfw_8457
	cmpq	%r9, %rdx
	jne	.Lhrdbfw_8450
	jmp	.Lhrdbfw_8453
.Lhrdbfw_8531:
	je	.Lhrdbfw_8418
	je	.Lhrdbfw_8418
.Lhrdbfw_8419:
	imulq	$126432, %r13, %rdx
	movb	$46, 144(%rsp,%rax)
	movb	$120, 148(%rsp,%r14)
	addq	%r12, %rdx
	cmpl	$1, 119512(%rdx)
	sbbl	%ecx, %ecx
	andl	$11, %ecx
	addl	$99, %ecx
	cmpl	$1, 119512(%rdx)
	movb	%cl, 146(%rsp,%r14)
	sbbl	%edx, %edx
	andl	$16, %edx
	addl	$100, %edx
	testq	%r9, %r9
	movb	%dl, 147(%rsp,%r14)
	movq	%rax, %rdx
	leaq	5(%r14), %rax
	movb	$0, 144(%rsp,%rax)
	jne	.Lhrdbfw_8536
.Lhrdbfw_8425:
	imulq	$126432, %r13, %r13
	movl	119512(%r12,%r13), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_8537
.Lhrdbfw_8460:
	movl	124(%rsp), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbfw_8538
	testq	%rax, %rax
	je	.Lhrdbfw_8539
	leaq	144(%rsp), %r10
	testq	%r9, %r9
	je	.Lhrdbfw_8431
	subq	%rbx, %rdx
	cmpq	%r9, %rdx
	jne	.Lhrdbfw_8434
	leaq	134(%rsp), %rcx
	leaq	144(%rsp), %r10
	addq	%rcx, %r9
	addq	%r10, %rbx
	.p2align 4,,10
.Lhrdbfw_8435:
	movzbl	(%rbx), %edx
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r11b
	cmovb	%r8d, %edx
	cmpb	%dl, (%rcx)
	jne	.Lhrdbfw_8434
	addq	$1, %rcx
	addq	$1, %rbx
	cmpq	%rcx, %r9
	jne	.Lhrdbfw_8435
.Lhrdbfw_8431:
	movl	64(%rbp), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_8436
	movq	112(%rsp), %rax
	movq	%rsi, %r8
	movq	%rdi, %rdx
	movq	%r10, %rcx
	movl	120(%rsp), %r9d
	movq	%rax, 40(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	hrdbf_app_replace_ntx
.Lhrdbfw_8400:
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
.Lhrdbfw_8436:
	movq	112(%rsp), %rbx
	movq	%rax, %r9
	movq	%r10, %r8
	movq	%rsi, %rdx
	movl	$1, 64(%rsp)
	movq	%rdi, %rcx
	movl	$0, 40(%rsp)
	movq	%rbx, 56(%rsp)
	movq	104(%rsp), %rbx
	movq	%rbx, 48(%rsp)
	movl	120(%rsp), %ebx
	movq	%rbx, 32(%rsp)
	call	hrdbf_app_indexon_internal
	jmp	.Lhrdbfw_8400
.Lhrdbfw_8527:
	leaq	144(%rsp), %r10
.Lhrdbfw_8450:
	movl	64(%rbp), %eax
	movq	%rcx, %rdx
	movq	%rsi, 32(%rsp)
	movq	%rdi, %r9
	movl	$0, 56(%rsp)
	movq	%r11, %r8
	movq	%r10, %rcx
	movl	$0, 40(%rsp)
	movl	%eax, 88(%rsp)
	movl	124(%rsp), %eax
	movl	%eax, 80(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 72(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 64(%rsp)
	movl	120(%rsp), %eax
	movl	%eax, 48(%rsp)
	call	hrdbf_app_create_cdx_file.constprop.71
	jmp	.Lhrdbfw_8400
	.p2align 4,,10
.Lhrdbfw_8441:
	cmpb	$92, %al
	jne	.Lhrdbfw_8442
	movl	$47, %eax
	jmp	.Lhrdbfw_8443
.Lhrdbfw_8438:
	movl	64(%rbp), %eax
	movq	%rcx, %r8
	movq	%r11, %r9
	movq	%rsi, %rdx
	movl	$0, 40(%rsp)
	movq	%rdi, %rcx
	movl	%eax, 72(%rsp)
	movl	124(%rsp), %eax
	movl	%eax, 64(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 56(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 48(%rsp)
	movl	120(%rsp), %eax
	movl	%eax, 32(%rsp)
	call	hrdbf_app_indextag_internal
	jmp	.Lhrdbfw_8400
.Lhrdbfw_8466:
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_8409
.Lhrdbfw_8533:
	cmpq	%rdx, %rbx
	jne	.Lhrdbfw_8527
.Lhrdbfw_8453:
	leaq	.Lhrdbfw_C328(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_8406:
	leaq	.Lhrdbfw_C321(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8411:
	leaq	.Lhrdbfw_C322(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8434:
	leaq	.Lhrdbfw_C326(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8528:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8537:
	leaq	.Lhrdbfw_C327(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8529:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8418:
	leaq	.Lhrdbfw_C323(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8538:
	leaq	.Lhrdbfw_C324(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8405:
	leaq	.Lhrdbfw_C320(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8403:
	leaq	.Lhrdbfw_C319(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8539:
	leaq	.Lhrdbfw_C325(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordcreate
hrdbfw_app_ordcreate:
	subq	$72, %rsp
	movq	120(%rsp), %rax
	movl	$0, 48(%rsp)
	movq	%rax, 40(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	hrdbf_app_ordcreate_internal
	addq	$72, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_ordcreate_replace
hrdbfw_app_ordcreate_replace:
	subq	$72, %rsp
	movq	120(%rsp), %rax
	movl	$1, 48(%rsp)
	movq	%rax, 40(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	hrdbf_app_ordcreate_internal
	addq	$72, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_relation
hrdbfw_app_relation:
	subq	$56, %rsp
	movl	$0, 32(%rsp)
	call	hrdbf_app_relation_set
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_relation_add
hrdbfw_app_relation_add:
	subq	$56, %rsp
	movl	$1, 32(%rsp)
	call	hrdbf_app_relation_set
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_ordselect
hrdbfw_app_ordselect:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$56, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_8574
	movl	hrdbf_wa_cur(%rip), %edi
	leaq	hrdbf_wa_tab(%rip), %rsi
	imulq	$126432, %rdi, %rdx
	leaq	(%rsi,%rdx), %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_8575
	testq	%rcx, %rcx
	jle	.Lhrdbfw_8554
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	cmpq	$0, 34208(%rsi,%rax)
	je	.Lhrdbfw_8576
.Lhrdbfw_8553:
	imulq	$126432, %rdi, %r10
	movl	119268(%rsi,%r10), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_8554
	leaq	34208(%rsi,%r10), %rdx
	jmp	.Lhrdbfw_8564
	.p2align 4,,10
.Lhrdbfw_8556:
	addl	$1, %ebx
	subq	%rax, %rcx
	addq	$1928, %rdx
	cmpl	%ebx, %r9d
	je	.Lhrdbfw_8554
.Lhrdbfw_8564:
	movl	1924(%rdx), %r13d
	movl	1872(%rdx), %eax
	testl	%r13d, %r13d
	movl	%eax, %r8d
	jne	.Lhrdbfw_8555
	movl	$1, %r8d
	movl	$1, %eax
.Lhrdbfw_8555:
	cmpq	%r8, %rcx
	ja	.Lhrdbfw_8556
	imulq	$126432, %rdi, %rax
	movl	%ebx, %r11d
	imulq	$1928, %r11, %r8
	movl	%ebx, 119264(%rsi,%rax)
	leaq	(%r8,%rax), %rbp
	addq	%rsi, %rbp
	movl	36132(%rbp), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbfw_8557
	cmpl	$1, 36080(%rbp)
	jbe	.Lhrdbfw_8557
	leal	-1(%rcx), %ebp
	leaq	1(%rbp), %r12
	movq	%rbp, %r9
	imulq	$208, %r12, %r12
	addq	%rax, %r12
	addq	%r8, %r12
	addq	%rsi, %r12
	movq	34208(%r12), %r13
	movq	34216(%r12), %r12
	movq	%r13, (%rdx)
	imulq	$208, %rbp, %r13
	movq	%r12, 8(%rdx)
	addq	%r13, %rax
	addq	%r8, %rax
	addq	%rsi, %rax
	movq	34432(%rax), %r12
	movq	%r12, 16(%rdx)
	movl	34440(%rax), %r12d
	movl	%r12d, 24(%rdx)
	movzwl	34444(%rax), %r12d
	movw	%r12w, 28(%rdx)
	movzwl	34446(%rax), %r12d
	movw	%r12w, 30(%rdx)
	movzwl	34448(%rax), %r12d
	movw	%r12w, 32(%rdx)
	movl	34620(%rax), %r12d
	movl	%r12d, 204(%rdx)
	movl	34616(%rax), %r12d
	movl	%r12d, 200(%rdx)
	movl	34544(%rax), %r12d
	movl	%r12d, 128(%rdx)
	movl	34452(%rax), %r12d
	movl	%r12d, 36(%rdx)
	movl	34456(%rax), %r12d
	movl	%r12d, 40(%rdx)
	movl	34460(%rax), %r12d
	movl	%r12d, 44(%rdx)
	movq	34464(%rax), %r12
	movq	%r12, 48(%rdx)
	movl	34472(%rax), %r12d
	movl	34476(%rax), %eax
	movl	%r12d, 56(%rdx)
	testl	%eax, %eax
	movl	%eax, 60(%rdx)
	je	.Lhrdbfw_8562
	leal	-1(%rax), %r12d
	addq	%r10, %r8
	xorl	%eax, %eax
	addq	%r13, %r8
	addq	%rsi, %r8
	jmp	.Lhrdbfw_8561
	.p2align 4,,10
.Lhrdbfw_8566:
	movq	%r13, %rax
.Lhrdbfw_8561:
	movzbl	34480(%r8,%rax), %r13d
	cmpq	%r12, %rax
	movb	%r13b, 64(%rdx,%rax)
	leaq	1(%rax), %r13
	jne	.Lhrdbfw_8566
.Lhrdbfw_8562:
	imulq	$208, %rbp, %rbp
	imulq	$126432, %rdi, %rax
	imulq	$1928, %r11, %r8
	addq	%rbp, %rax
	addq	%r8, %rax
	addq	%rsi, %rax
	movq	34552(%rax), %r12
	movq	%r12, 136(%rdx)
	movl	34560(%rax), %r12d
	movl	%r12d, 144(%rdx)
	movl	34564(%rax), %r12d
	testl	%r12d, %r12d
	movl	%r12d, 148(%rdx)
	je	.Lhrdbfw_8560
	leaq	152(%rdx), %rax
	addq	%r10, %r8
	leal	-1(%r12), %r10d
	addq	%rbp, %r8
	leaq	(%r10,%r10,2), %r10
	addq	%rsi, %r8
	leaq	158(%rdx,%r10,2), %r10
	.p2align 4,,10
.Lhrdbfw_8563:
	movzwl	34568(%r8), %edx
	addq	$6, %rax
	addq	$6, %r8
	movw	%dx, -6(%rax)
	movzbl	34564(%r8), %edx
	movb	%dl, -4(%rax)
	movzbl	34565(%r8), %edx
	movb	%dl, -3(%rax)
	movzbl	34566(%r8), %edx
	movb	%dl, -2(%rax)
	cmpq	%r10, %rax
	jne	.Lhrdbfw_8563
.Lhrdbfw_8560:
	imulq	$126432, %rdi, %rdx
	imulq	$1928, %r11, %rax
	addq	%rdx, %rax
	movl	%r9d, 36084(%rsi,%rax)
	movl	119268(%rsi,%rdx), %r9d
.Lhrdbfw_8557:
	testq	%rcx, %rcx
	jle	.Lhrdbfw_8554
	cmpl	%r9d, %ebx
	je	.Lhrdbfw_8554
	imulq	$126432, %rdi, %rdi
	addq	%rdi, %rsi
	movl	$1, 119284(%rsi)
	movq	24(%rsi), %rcx
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
.Lhrdbfw_8554:
	imulq	$126432, %rdi, %rdi
	movl	$0, 119284(%rsi,%rdi)
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.Lhrdbfw_8576:
	movq	%rcx, 40(%rsp)
	call	hrdbf_app_struct_check
	movq	40(%rsp), %rcx
	jmp	.Lhrdbfw_8553
.Lhrdbfw_8574:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8575:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_orddestroy
hrdbfw_app_orddestroy:
	subq	$56, %rsp
	movl	$0, 32(%rsp)
	call	hrdbf_app_orddestroy_internal
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_orddestroy_last
hrdbfw_app_orddestroy_last:
	subq	$56, %rsp
	movl	$1, 32(%rsp)
	call	hrdbf_app_orddestroy_internal
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_orddescend_set
hrdbfw_app_orddescend_set:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$56, %rsp
	movl	hrdbf_callback_mode(%rip), %r13d
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%r13d, %r13d
	jne	.Lhrdbfw_8601
	imulq	$126432, %rbx, %rdi
	xorl	%eax, %eax
	movq	%rcx, 128(%rsp)
	leaq	hrdbf_wa_tab(%rip), %r12
	leaq	(%r12,%rdi), %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_8581
	movl	119284(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_8581
	movl	119264(%rdx), %r14d
	imulq	$1928, %r14, %r8
	leaq	(%r8,%rdi), %r15
	movq	%r8, 32(%rsp)
	leaq	(%r12,%r15), %rbp
	cmpq	$0, 34208(%rbp)
	je	.Lhrdbfw_8581
	movl	34412(%rbp), %ecx
	movl	121876(%rdx), %r8d
	testl	%ecx, %ecx
	setne	%sil
	testl	%r8d, %r8d
	movb	%sil, 47(%rsp)
	jne	.Lhrdbfw_8584
	call	hrdbf_app_scope_active
	movzbl	47(%rsp), %r9d
	testl	%eax, %eax
	movq	32(%rsp), %r8
	movq	128(%rsp), %rcx
	jne	.Lhrdbfw_8584
	testq	%rcx, %rcx
	setne	%al
	cmpb	%sil, %al
	jne	.Lhrdbfw_8602
.Lhrdbfw_8586:
	movzbl	%r9b, %eax
.Lhrdbfw_8581:
	addq	$56, %rsp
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
.Lhrdbfw_8584:
	movzbl	%sil, %eax
	jmp	.Lhrdbfw_8581
	.p2align 4,,10
.Lhrdbfw_8602:
	movl	36132(%rbp), %edx
	leaq	34208(%rdi,%r8), %rcx
	movq	%r8, 32(%rsp)
	addq	%r12, %rcx
	call	hrntx_reverse_view
	cmpl	$1, 36080(%rbp)
	movq	32(%rsp), %r8
	ja	.Lhrdbfw_8587
.Lhrdbfw_8590:
	imulq	$126432, %rbx, %rbx
	imulq	$1928, %r14, %r14
	movq	24(%r12,%rbx), %rcx
	addq	%r14, %rbx
	call	hrdbf_app_cursor_replant
	movl	34412(%r12,%rbx), %eax
	testl	%eax, %eax
	setne	%r9b
	jmp	.Lhrdbfw_8586
	.p2align 4,,10
.Lhrdbfw_8587:
	movl	36084(%rbp), %eax
	movq	34208(%rbp), %rcx
	movq	34224(%rbp), %r9
	leaq	1(%rax), %rdx
	imulq	$208, %rdx, %rdx
	addq	%rdi, %rdx
	addq	%r8, %rdx
	addq	%r12, %rdx
	movq	%rcx, 34208(%rdx)
	movq	34216(%rbp), %rcx
	movq	%rcx, 34216(%rdx)
	imulq	$208, %rax, %rcx
	leaq	(%rcx,%rdi), %rdx
	leaq	(%rcx,%r8), %r10
	addq	%r8, %rdx
	addq	%r12, %rdx
	addq	%rdi, %r10
	movq	%r9, 34432(%rdx)
	leaq	hrdbf_wa_tab+34224(%rip), %r9
	movq	8(%r9,%r15), %r11
	movq	%r11, 216(%r9,%r10)
	movzwl	34240(%rbp), %r9d
	movw	%r9w, 34448(%rdx)
	leaq	hrdbf_wa_tab+34400(%rip), %r9
	movq	8(%r9,%r15), %r11
	movq	%r11, 216(%r9,%r10)
	movl	34336(%rbp), %r9d
	movl	%r9d, 34544(%rdx)
	movl	34244(%rbp), %r9d
	movl	%r9d, 34452(%rdx)
	leaq	hrdbf_wa_tab+34240(%rip), %r9
	movq	8(%r9,%r15), %r11
	movq	%r11, 216(%r9,%r10)
	movq	34256(%rbp), %r11
	movl	34268(%rbp), %r9d
	movq	%r11, 34464(%rdx)
	leaq	hrdbf_wa_tab+34256(%rip), %rdx
	movq	8(%rdx,%r15), %r11
	testl	%r9d, %r9d
	movq	%r11, 216(%rdx,%r10)
	je	.Lhrdbfw_8592
	leaq	hrdbf_wa_tab+1(%rip), %rdx
	addq	%rdx, %rdi
	leal	-1(%r9), %edx
	addq	%rdi, %r8
	addq	%rdx, %r8
	.p2align 4,,10
.Lhrdbfw_8591:
	movzbl	34272(%rbp), %edx
	addq	$1, %rbp
	movb	%dl, 34479(%rbp,%rcx)
	cmpq	%r8, %rbp
	jne	.Lhrdbfw_8591
.Lhrdbfw_8592:
	imulq	$126432, %rbx, %r9
	imulq	$1928, %r14, %rdx
	imulq	$208, %rax, %rax
	leaq	(%rdx,%r9), %r10
	leaq	(%r12,%r10), %r8
	movq	34344(%r8), %r11
	leaq	(%rax,%r9), %rcx
	addq	%rdx, %rcx
	movl	34356(%r8), %r8d
	addq	%rax, %rdx
	addq	%r15, %rax
	addq	%r9, %rdx
	addq	%r12, %rax
	movq	%r11, 34552(%r12,%rcx)
	leaq	hrdbf_wa_tab+34352(%rip), %rcx
	movq	(%rcx,%r10), %r10
	testl	%r8d, %r8d
	movq	%r10, 208(%rcx,%rdx)
	leaq	(%r12,%r15), %rdx
	je	.Lhrdbfw_8590
	.p2align 4,,10
.Lhrdbfw_8593:
	movzwl	34360(%rdx), %ecx
	addl	$1, %r13d
	addq	$6, %rdx
	addq	$6, %rax
	movw	%cx, 34562(%rax)
	movzbl	34356(%rdx), %ecx
	movb	%cl, 34564(%rax)
	movzbl	34357(%rdx), %ecx
	movb	%cl, 34565(%rax)
	movzbl	34358(%rdx), %ecx
	movb	%cl, 34566(%rax)
	cmpl	%r13d, %r8d
	jne	.Lhrdbfw_8593
	jmp	.Lhrdbfw_8590
.Lhrdbfw_8601:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C329:

.byte 104,98,99,58,32,68,66,70,32,111,114,100,101,114,32,110,97,109,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordsetfocus
hrdbfw_app_ordsetfocus:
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
	subq	$608, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	movq	%rcx, 16(%rbp)
	movq	%r8, 32(%rbp)
	testl	%r10d, %r10d
	jne	.Lhrdbfw_8624
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdi
	movq	%rdx, %rsi
	imulq	$126432, %rax, %rax
	leaq	(%rdi,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_8625
	movl	119284(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_8626
	leaq	64(%rsp), %rbx
	xorl	%edx, %edx
.Lhrdbfw_8606:
	movq	%rbx, %rcx
	call	*%r9
	testq	%rax, %rax
	movq	%rax, 40(%rsp)
	je	.Lhrdbfw_8627
	cmpq	$0, 32(%rbp)
	je	.Lhrdbfw_8608
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rax, %rax
	leaq	(%rdi,%rax), %rdx
	movl	119268(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_8609
	addq	$34208, %rax
	xorl	%edi, %edi
	xorl	%r12d, %r12d
	movq	%rdx, 48(%rsp)
	movq	%rax, 56(%rsp)
	leaq	336(%rsp), %r15
.Lhrdbfw_8610:
	movl	%r12d, %ebx
	xorl	%r14d, %r14d
	movq	%rsi, 24(%rbp)
	movl	$1, %r13d
	imulq	$1928, %rbx, %rbx
	movl	%r14d, %esi
	movq	24(%rbp), %r14
	addq	56(%rsp), %rbx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rax, %rbx
	jmp	.Lhrdbfw_8618
	.p2align 4,,10
.Lhrdbfw_8612:
	addl	$1, %esi
.Lhrdbfw_8618:
	movl	1924(%rbx), %eax
	testl	%eax, %eax
	movl	%r13d, %eax
	cmovne	1872(%rbx), %eax
	cmpl	%eax, %esi
	jnb	.Lhrdbfw_8628
	movq	%r15, %r8
	movl	%esi, %edx
	movl	%r12d, %ecx
	call	hrdbf_app_order_name
	addl	$1, %edi
	cmpq	%rax, 32(%rbp)
	jne	.Lhrdbfw_8612
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_8615
	.p2align 4,,10
.Lhrdbfw_8629:
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jbe	.Lhrdbfw_8614
.Lhrdbfw_8615:
	movzbl	(%r14,%rcx), %edx
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %edx
	cmpb	%dl, (%r15,%rcx)
	je	.Lhrdbfw_8629
.Lhrdbfw_8614:
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_8612
	movl	%edi, %ecx
.Lhrdbfw_8623:
	call	hrdbfw_app_ordselect
	movq	16(%rbp), %rax
	movq	40(%rsp), %rdi
	movq	$4, (%rax)
	movq	%rdi, 8(%rax)
.Lhrdbfw_8603:
	movq	16(%rbp), %rax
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
.Lhrdbfw_8628:
	movq	48(%rsp), %rax
	addl	$1, %r12d
	movq	%r14, %rsi
	cmpl	%r12d, 119268(%rax)
	ja	.Lhrdbfw_8610
.Lhrdbfw_8609:
	movq	16(%rbp), %rax
	movq	40(%rsp), %rdi
	movq	$4, (%rax)
	movq	%rdi, 8(%rax)
	jmp	.Lhrdbfw_8603
.Lhrdbfw_8626:
	movl	119264(%rdx), %edx
	leaq	hrdbf_wa_tab(%rip), %rdi
	movq	%r9, 40(%rbp)
	leaq	64(%rsp), %rbx
	movq	%rbx, %r8
	movq	%rdx, %rcx
	imulq	$1928, %rdx, %rdx
	addq	%rdx, %rax
	movl	36084(%rdi,%rax), %edx
	call	hrdbf_app_order_name
	movq	40(%rbp), %r9
	movq	%rax, %rdx
	jmp	.Lhrdbfw_8606
.Lhrdbfw_8608:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_8623
.Lhrdbfw_8624:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8627:
	leaq	.Lhrdbfw_C329(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8625:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C330:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,101,120,112,101,99,116,115,32,48,32,40,116,111,112,41,44,32,49,32,40,98,111,116,116,111,109,41,44,32,111,114,32,50,32,119,105,116,104,32,98,111,117,110,100,47,78,73,76,32,40,98,111,116,104,41,10,0
	.align 8
.Lhrdbfw_C331:

.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordscope
hrdbfw_app_ordscope:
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
	subq	$592, %rsp
	cmpq	$2, %rdx
	ja	.Lhrdbfw_8631
	cmpq	$1, %r8
	ja	.Lhrdbfw_8631
	cmpq	$2, %rdx
	movq	%rcx, %rsi
	movq	%rdx, %rbx
	jne	.Lhrdbfw_8632
	testb	$1, %r8b
	je	.Lhrdbfw_8631
.Lhrdbfw_8632:
	movl	hrdbf_callback_mode(%rip), %r13d
	testl	%r13d, %r13d
	jne	.Lhrdbfw_8664
	movl	hrdbf_wa_cur(%rip), %r15d
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %r15, %rdx
	leaq	(%rdi,%rdx), %rax
	movl	119284(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_8634
	movl	119264(%rax), %r12d
	imulq	$1928, %r12, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_8634
	cmpq	$2, %rbx
	movl	36132(%rax), %edx
	je	.Lhrdbfw_8665
	xorl	%r13d, %r13d
	xorl	%r10d, %r10d
	testl	%edx, %edx
	je	.Lhrdbfw_8641
	movl	36084(%rax), %r10d
	imulq	$1088, %r10, %r13
.Lhrdbfw_8641:
	imulq	$8704, %r12, %rdx
	imulq	$126432, %r15, %rcx
	imulq	$544, %rbx, %rax
	leaq	(%rdx,%rcx), %r11
	addq	%rax, %r11
	addq	%rcx, %rax
	imulq	$1088, %r10, %rcx
	addq	%r13, %r11
	addq	%rcx, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	movl	49648(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_8666
	xorl	%r14d, %r14d
	movl	$1, %r13d
.Lhrdbfw_8642:
	testq	%r8, %r8
	je	.Lhrdbfw_8644
	cmpb	$1, %r9b
	jne	.Lhrdbfw_8645
	imulq	$544, %rbx, %rdx
	imulq	$126432, %r15, %r15
	imulq	$1088, %r10, %r10
	imulq	$8704, %r12, %r12
	addq	%r15, %rdx
	addq	%r10, %rdx
	addq	%r12, %rdx
	movl	$0, 49648(%rdi,%rdx)
.Lhrdbfw_8644:
	movq	%r13, (%rsi)
	movq	%r14, 8(%rsi)
	jmp	.Lhrdbfw_8630
	.p2align 4,,10
.Lhrdbfw_8665:
	testl	%edx, %edx
	je	.Lhrdbfw_8638
	movl	36084(%rax), %r13d
.Lhrdbfw_8638:
	cmpb	$1, %r9b
	jne	.Lhrdbfw_8639
	imulq	$126432, %r15, %r15
	movl	%r13d, %eax
	imulq	$1088, %rax, %rax
	imulq	$8704, %r12, %r12
	addq	%r15, %rax
	addq	%r12, %rax
	addq	%rax, %rdi
	movl	$0, 49648(%rdi)
	movl	$0, 50192(%rdi)
	.p2align 4,,10
.Lhrdbfw_8634:
	movq	$1, (%rsi)
	movq	$0, 8(%rsi)
.Lhrdbfw_8630:
	leaq	-56(%rbp), %rsp
	movq	%rsi, %rax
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
.Lhrdbfw_8666:
	movq	49632(%rax), %r13
	cmpq	$4, %r13
	je	.Lhrdbfw_8643
	movq	49640(%rax), %r14
	jmp	.Lhrdbfw_8642
	.p2align 4,,10
.Lhrdbfw_8645:
	movq	48(%rbp), %r8
	leaq	49632(%rdi,%r11), %rcx
	movq	%r9, %rdx
	call	hrdbf_app_scope_encode
	jmp	.Lhrdbfw_8644
.Lhrdbfw_8639:
	leaq	48(%rsp), %r10
	movl	$544, %r8d
	xorl	%edx, %edx
	movq	%r9, 40(%rbp)
	movq	%r10, %rcx
	call	hrdbfw_crt_memset
	imulq	$126432, %r15, %rdx
	movq	40(%rbp), %r9
	movq	%rax, %r10
	movq	48(%rbp), %r8
	imulq	$8704, %r12, %rax
	movq	%r10, %rcx
	addq	%rax, %rdx
	movl	%r13d, %eax
	imulq	$1088, %rax, %rax
	addq	%rdx, %rax
	movq	%r9, %rdx
	leaq	49632(%rdi,%rax), %r12
	leaq	50176(%rdi,%rax), %rbx
	call	hrdbf_app_scope_encode
	movl	$544, %eax
	leaq	544(%r12), %r9
	leaq	544(%rbx), %r8
	.p2align 4,,10
.Lhrdbfw_8640:
	leaq	592(%rsp), %rdx
	movq	%r9, %rcx
	subq	%rax, %rdx
	subq	%rax, %rcx
	movzbl	(%rdx), %edx
	movb	%dl, (%rcx)
	movq	%r8, %rcx
	subq	%rax, %rcx
	subq	$1, %rax
	movb	%dl, (%rcx)
	jne	.Lhrdbfw_8640
	jmp	.Lhrdbfw_8634
.Lhrdbfw_8631:
	leaq	.Lhrdbfw_C330(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_8643:
	movq	%r10, 32(%rsp)
	leaq	49915(%rdi,%r11), %rcx
	movl	49656(%rax), %edx
	movq	%r9, 40(%rbp)
	movq	%r8, 32(%rbp)
	movq	%r11, 40(%rsp)
	call	*56(%rbp)
	movq	40(%rsp), %r11
	testq	%rax, %rax
	movq	%rax, %r14
	movq	32(%rbp), %r8
	movq	40(%rbp), %r9
	movq	32(%rsp), %r10
	jne	.Lhrdbfw_8642
	leaq	.Lhrdbfw_C331(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_8664:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeycount
hrdbfw_app_ordkeycount:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_8682
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	xorl	%esi, %esi
	imulq	$126432, %rax, %r8
	leaq	(%rcx,%r8), %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_8667
	movl	119284(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_8683
.Lhrdbfw_8670:
	imulq	$126432, %rax, %rax
	movl	16(%rcx,%rax), %edi
.Lhrdbfw_8671:
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	movq	%rdi, %rsi
	je	.Lhrdbfw_8667
	testq	%rdi, %rdi
	je	.Lhrdbfw_8667
	xorl	%esi, %esi
	xorl	%ebx, %ebx
	.p2align 4,,10
.Lhrdbfw_8673:
	movq	%rbx, %rcx
	call	hrdbf_app_view_visible
	cmpl	$1, %eax
	sbbq	$-1, %rsi
	addq	$1, %rbx
	cmpq	%rdi, %rbx
	jne	.Lhrdbfw_8673
.Lhrdbfw_8667:
	addq	$32, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.Lhrdbfw_8683:
	movl	119264(%rdx), %edx
	imulq	$1928, %rdx, %rdx
	addq	%r8, %rdx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%rdx)
	je	.Lhrdbfw_8670
	movl	34232(%rdx), %edi
	jmp	.Lhrdbfw_8671
.Lhrdbfw_8682:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeyno
hrdbfw_app_ordkeyno:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_8711
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rbx, %rdx
	leaq	(%rdi,%rdx), %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_8686
	cmpb	$0, 39(%rax)
	jne	.Lhrdbfw_8686
	movl	119284(%rax), %esi
	testl	%esi, %esi
	je	.Lhrdbfw_8687
	movl	119264(%rax), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rdx
	addq	%rdi, %rdx
	cmpq	$0, 34208(%rdx)
	je	.Lhrdbfw_8687
	movl	34232(%rdx), %ebp
	movq	24(%rax), %r12
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.Lhrdbfw_8689
.Lhrdbfw_8688:
	imulq	$126432, %rbx, %rbx
	movq	%r12, %rsi
	leaq	(%rdi,%rbx), %rdx
	movl	119264(%rdx), %eax
	imulq	$1928, %rax, %rax
	addq	%rax, %rbx
	addq	%rbx, %rdi
	cmpq	$0, 34208(%rdi)
	je	.Lhrdbfw_8684
	movl	119288(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_8686
	movq	119272(%rdx), %rax
	cmpq	%rbp, %rax
	jnb	.Lhrdbfw_8686
	movq	34224(%rdi), %rdx
	movl	(%rdx,%rax,8), %edx
	cmpq	%r12, %rdx
	jne	.Lhrdbfw_8686
	leaq	1(%rax), %rsi
	jmp	.Lhrdbfw_8684
	.p2align 4,,10
.Lhrdbfw_8686:
	xorl	%esi, %esi
.Lhrdbfw_8684:
	addq	$32, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_8687:
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	movl	16(%rax), %ebp
	movq	24(%rax), %r12
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.Lhrdbfw_8689
	testl	%esi, %esi
	jne	.Lhrdbfw_8688
	movq	%r12, %rsi
	jmp	.Lhrdbfw_8684
	.p2align 4,,10
.Lhrdbfw_8689:
	xorl	%esi, %esi
	xorl	%ebx, %ebx
	testq	%rbp, %rbp
	jne	.Lhrdbfw_8691
	jmp	.Lhrdbfw_8686
	.p2align 4,,10
.Lhrdbfw_8712:
	movl	119264(%rdx), %edx
	imulq	$1928, %rdx, %rdx
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_8694
	movq	34224(%rax), %rax
	movl	(%rax,%rbx,8), %eax
.Lhrdbfw_8695:
	cmpq	%r12, %rax
	je	.Lhrdbfw_8684
.Lhrdbfw_8693:
	addq	$1, %rbx
	cmpq	%rbp, %rbx
	je	.Lhrdbfw_8686
.Lhrdbfw_8691:
	movq	%rbx, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_8693
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rsi
	imulq	$126432, %rax, %rax
	leaq	(%rdi,%rax), %rdx
	movl	119284(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_8712
.Lhrdbfw_8694:
	leaq	1(%rbx), %rax
	jmp	.Lhrdbfw_8695
.Lhrdbfw_8711:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
hrdbf_app_meta_keypos:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rcx, %r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	movq	(%rdx), %rcx
	movq	8(%rdx), %rdx
	testl	%esi, %esi
	jne	.Lhrdbfw_8763
	movl	hrdbf_wa_cur(%rip), %r14d
	leaq	hrdbf_wa_tab(%rip), %rbx
	imulq	$126432, %r14, %rax
	cmpb	$0, 40(%rbx,%rax)
	je	.Lhrdbfw_8736
	movzbl	%cl, %eax
	cmpl	$1, %eax
	je	.Lhrdbfw_8762
	cmpl	$9, %eax
	je	.Lhrdbfw_8737
	testl	%eax, %eax
	jne	.Lhrdbfw_8717
.Lhrdbfw_8737:
	testq	%rdx, %rdx
	je	.Lhrdbfw_8762
.Lhrdbfw_8717:
	movq	%rcx, 48(%rsp)
	leaq	76(%rsp), %r8
	movq	%rdx, 56(%rsp)
	leaq	48(%rsp), %rcx
	leaq	72(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.Lhrdbfw_8736
	imulq	$126432, %r14, %rdx
	leaq	(%rbx,%rdx), %rax
	movl	119284(%rax), %edi
	testl	%edi, %edi
	je	.Lhrdbfw_8721
	movl	119264(%rax), %eax
	movq	%rax, %rcx
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_8721
	cmpl	%ecx, 72(%rsp)
	je	.Lhrdbfw_8764
.Lhrdbfw_8721:
	cmpq	$-11, %r13
	je	.Lhrdbfw_8765
.Lhrdbfw_8724:
	movl	72(%rsp), %ecx
	imulq	$126432, %r14, %r8
	movl	76(%rsp), %edx
	imulq	$1928, %rcx, %rax
	addq	%r8, %rax
	leaq	(%rbx,%rax), %r9
	movl	36132(%r9), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_8766
.Lhrdbfw_8725:
	leaq	34208(%rbx,%rax), %rsi
.Lhrdbfw_8726:
	imulq	$1088, %rdx, %rax
	movl	24(%rsi), %r12d
	imulq	$8704, %rcx, %r10
	leaq	49632(%r8,%rax), %rdi
	imulq	$126432, %r14, %r8
	addq	%r10, %rdi
	addq	%rbx, %rdi
	cmpq	$-10, %r13
	leaq	(%rbx,%r8), %r9
	movq	24(%r9), %r11
	movq	%r11, 40(%rsp)
	je	.Lhrdbfw_8767
	testl	%r12d, %r12d
	je	.Lhrdbfw_8736
	addq	%r8, %rax
	addq	%r10, %rax
	movl	49648(%rbx,%rax), %eax
.Lhrdbfw_8735:
	imulq	$1088, %rdx, %rdx
	xorl	%r12d, %r12d
	xorl	%r15d, %r15d
	imulq	$126432, %r14, %r14
	imulq	$8704, %rcx, %rcx
	addq	%r14, %rdx
	addq	%rcx, %rdx
	addq	%rdx, %rbx
	jmp	.Lhrdbfw_8734
	.p2align 4,,10
.Lhrdbfw_8730:
	movq	%r15, %r8
	movq	%rdi, %rdx
	movq	%rsi, %rcx
	call	hrdbf_app_scope_match.part.22
	testl	%eax, %eax
	jne	.Lhrdbfw_8731
.Lhrdbfw_8732:
	movl	24(%rsi), %eax
	addq	$1, %r15
	cmpq	%r15, %rax
	jbe	.Lhrdbfw_8768
.Lhrdbfw_8733:
	movl	49648(%rbx), %eax
.Lhrdbfw_8734:
	testl	%eax, %eax
	jne	.Lhrdbfw_8730
	movl	50192(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_8730
.Lhrdbfw_8731:
	movq	16(%rsi), %rax
	leaq	0(,%r15,8), %r14
	movl	(%rax,%r15,8), %ecx
	call	hrdbf_app_visible
	testl	%eax, %eax
	je	.Lhrdbfw_8732
	addq	$1, %r12
	cmpq	$-11, %r13
	jne	.Lhrdbfw_8732
	movq	16(%rsi), %rax
	movl	(%rax,%r14), %eax
	cmpq	40(%rsp), %rax
	je	.Lhrdbfw_8713
	movl	24(%rsi), %eax
	addq	$1, %r15
	cmpq	%r15, %rax
	ja	.Lhrdbfw_8733
	.p2align 4,,10
.Lhrdbfw_8768:
	cmpq	$-10, %r13
	je	.Lhrdbfw_8713
.Lhrdbfw_8736:
	xorl	%r12d, %r12d
.Lhrdbfw_8713:
	leaq	-56(%rbp), %rsp
	movq	%r12, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
.Lhrdbfw_8764:
	movl	36132(%rax), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_8722
	movl	36084(%rax), %esi
.Lhrdbfw_8722:
	cmpl	%esi, 76(%rsp)
	jne	.Lhrdbfw_8721
	.p2align 4,,10
.Lhrdbfw_8762:
	cmpq	$-10, %r13
	je	.Lhrdbfw_8769
	call	hrdbfw_app_ordkeyno
	movq	%rax, %r12
	jmp	.Lhrdbfw_8713
	.p2align 4,,10
.Lhrdbfw_8766:
	cmpl	$1, 36080(%r9)
	jbe	.Lhrdbfw_8725
	leaq	1(%rdx), %r9
	imulq	$208, %r9, %r9
	leaq	34208(%r9,%rax), %rsi
	addq	%rbx, %rsi
	jmp	.Lhrdbfw_8726
	.p2align 4,,10
.Lhrdbfw_8769:
	call	hrdbfw_app_ordkeycount
	movq	%rax, %r12
	jmp	.Lhrdbfw_8713
	.p2align 4,,10
.Lhrdbfw_8765:
	imulq	$126432, %r14, %rax
	cmpb	$0, 39(%rbx,%rax)
	je	.Lhrdbfw_8724
	jmp	.Lhrdbfw_8736
	.p2align 4,,10
.Lhrdbfw_8767:
	addq	%r8, %rax
	leaq	(%rax,%r10), %r8
	addq	%rbx, %r8
	movl	49648(%r8), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_8729
	movl	hrdbf_app_set_del(%rip), %r10d
	orl	50192(%r8), %r10d
	jne	.Lhrdbfw_8729
	cmpq	$0, 122320(%r9)
	jne	.Lhrdbfw_8729
	movl	121996(%r9), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_8713
	.p2align 4,,10
.Lhrdbfw_8729:
	testl	%r12d, %r12d
	jne	.Lhrdbfw_8735
	jmp	.Lhrdbfw_8736
.Lhrdbfw_8763:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeygoto
hrdbfw_app_ordkeygoto:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_8789
	movl	hrdbf_wa_cur(%rip), %ebp
	leaq	hrdbf_wa_tab(%rip), %r12
	imulq	$126432, %rbp, %rdx
	leaq	(%r12,%rdx), %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_8779
	testq	%rcx, %rcx
	movq	%rcx, %rbx
	jle	.Lhrdbfw_8779
	movl	119284(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_8775
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rax, %rdx
	addq	%r12, %rdx
	cmpq	$0, 34208(%rdx)
	je	.Lhrdbfw_8775
	movl	34232(%rdx), %edi
	movq	%rbx, %rsi
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	je	.Lhrdbfw_8777
.Lhrdbfw_8791:
	xorl	%ebx, %ebx
	testq	%rdi, %rdi
	je	.Lhrdbfw_8779
	.p2align 4,,10
.Lhrdbfw_8778:
	movq	%rbx, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_8781
	subq	$1, %rsi
	je	.Lhrdbfw_8790
.Lhrdbfw_8781:
	addq	$1, %rbx
	cmpq	%rdi, %rbx
	jne	.Lhrdbfw_8778
.Lhrdbfw_8779:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_8775:
	imulq	$126432, %rbp, %rax
	movq	%rbx, %rsi
	movl	16(%r12,%rax), %edi
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.Lhrdbfw_8791
.Lhrdbfw_8777:
	cmpq	%rdi, %rbx
	ja	.Lhrdbfw_8779
	subq	$1, %rbx
.Lhrdbfw_8780:
	imulq	$126432, %rbp, %rbp
	movq	%rbx, %rcx
	xorl	%edx, %edx
	call	hrdbf_app_view_place
	movl	$0, 119280(%r12,%rbp)
	call	hrdbf_app_sync_relation
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.Lhrdbfw_8790:
	movl	hrdbf_wa_cur(%rip), %ebp
	jmp	.Lhrdbfw_8780
.Lhrdbfw_8789:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordnumber
hrdbfw_app_ordnumber:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$126432, %rax, %rax
	cmpb	$0, 40(%r8,%rax)
	je	.Lhrdbfw_8793
	jmp	hrdbfw_app_ordnumber.part.69
	.p2align 4,,10
.Lhrdbfw_8793:
	xorl	%eax, %eax
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C332:

.byte 104,98,99,58,32,79,114,100,78,97,109,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordname
hrdbfw_app_ordname:
	pushq	%rbp
	leaq	hrdbf_wa_tab(%rip), %r9
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	movq	%r8, %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$304, %rsp
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$126432, %r8, %r8
	leaq	(%r9,%r8), %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_8807
	testq	%rdx, %rdx
	jne	.Lhrdbfw_8796
	movl	119284(%rax), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_8811
	.p2align 4,,10
.Lhrdbfw_8807:
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
.Lhrdbfw_8795:
	movq	%rdi, %rcx
	call	*%rsi
	testq	%rax, %rax
	je	.Lhrdbfw_8812
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_8796:
	jle	.Lhrdbfw_8807
	movl	119268(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_8807
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_8800
	.p2align 4,,10
.Lhrdbfw_8814:
	movl	%r8d, %r9d
.Lhrdbfw_8798:
	cmpq	%r9, %rdx
	jbe	.Lhrdbfw_8813
	addl	$1, %ecx
	subq	%r8, %rdx
	addq	$1928, %rax
	cmpl	%r10d, %ecx
	je	.Lhrdbfw_8807
.Lhrdbfw_8800:
	movl	36132(%rax), %r9d
	movl	36080(%rax), %r8d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_8814
	movl	$1, %r9d
	movl	$1, %r8d
	jmp	.Lhrdbfw_8798
	.p2align 4,,10
.Lhrdbfw_8811:
	movl	119264(%rax), %eax
	movq	%rax, %rcx
	imulq	$1928, %rax, %rax
	addq	%rax, %r8
	addq	%r8, %r9
	cmpq	$0, 34208(%r9)
	je	.Lhrdbfw_8807
	movl	36132(%r9), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_8797
	movl	36084(%r9), %edx
.Lhrdbfw_8797:
	leaq	32(%rsp), %rdi
	movq	%rdi, %r8
	call	hrdbf_app_order_name
	movq	%rax, %rdx
	jmp	.Lhrdbfw_8795
	.p2align 4,,10
.Lhrdbfw_8813:
	leaq	32(%rsp), %rdi
	subl	$1, %edx
	movq	%rdi, %r8
	call	hrdbf_app_order_name
	movq	%rax, %rdx
	jmp	.Lhrdbfw_8795
.Lhrdbfw_8812:
	leaq	.Lhrdbfw_C332(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeychange
hrdbfw_app_ordkeychange:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$96, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%esi, %esi
	jne	.Lhrdbfw_8833
	imulq	$126432, %rbx, %rax
	leaq	hrdbf_wa_tab(%rip), %rsi
	addq	%rsi, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_8819
	movl	34028(%rax), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_8819
	movl	121876(%rax), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_8819
	cmpl	$1, 121864(%rax)
	jne	.Lhrdbfw_8819
	cmpb	$0, 39(%rax)
	jne	.Lhrdbfw_8819
	movq	%r8, %rdi
	movq	24(%rax), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_8819
	movl	16(%rax), %eax
	cmpq	%rax, %r8
	jbe	.Lhrdbfw_8834
	.p2align 4,,10
.Lhrdbfw_8819:
	xorl	%eax, %eax
.Lhrdbfw_8815:
	leaq	-32(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_8834:
	movq	%rcx, 64(%rsp)
	leaq	92(%rsp), %r8
	movq	%rdx, 72(%rsp)
	leaq	64(%rsp), %rcx
	leaq	88(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.Lhrdbfw_8819
	movl	88(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_8819
	imulq	$126432, %rbx, %rbx
	xorl	%eax, %eax
	testq	%rdi, %rdi
	movl	92(%rsp), %r8d
	setne	%al
	movl	%eax, 32(%rsp)
	leaq	(%rsi,%rbx), %r12
	movl	24(%r12), %r9d
	leaq	34208(%rsi,%rbx), %rcx
	movq	%r12, %rdx
	call	hrntx_file_cdx_membership
	testl	%eax, %eax
	je	.Lhrdbfw_8819
	movl	hrdbf_wa_cur(%rip), %edx
	movl	$1, %eax
	imulq	$126432, %rdx, %rdx
	leaq	(%rsi,%rdx), %rcx
	movl	119284(%rcx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_8815
	movl	119264(%rcx), %ecx
	movq	%rcx, %r8
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%rsi,%rdx)
	je	.Lhrdbfw_8815
	cmpl	%r8d, 88(%rsp)
	jne	.Lhrdbfw_8815
	movq	24(%r12), %rcx
	movq	%rax, 56(%rsp)
	call	hrdbf_app_cursor_replant
	movq	56(%rsp), %rax
	jmp	.Lhrdbfw_8815
.Lhrdbfw_8833:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeycount_raw
hrdbfw_app_ordkeycount_raw:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$64, %rsp
	testq	%r8, %r8
	je	.Lhrdbfw_8857
	movl	hrdbf_callback_mode(%rip), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbfw_8858
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rsi
	imulq	$126432, %rbx, %rax
	cmpb	$0, 40(%rsi,%rax)
	je	.Lhrdbfw_8844
	movzbl	%cl, %eax
	cmpl	$1, %eax
	je	.Lhrdbfw_8840
	testl	%eax, %eax
	je	.Lhrdbfw_8846
	cmpl	$9, %eax
	jne	.Lhrdbfw_8841
.Lhrdbfw_8846:
	testq	%rdx, %rdx
	je	.Lhrdbfw_8840
.Lhrdbfw_8841:
	movq	%rcx, 32(%rsp)
	leaq	60(%rsp), %r8
	movq	%rdx, 40(%rsp)
	leaq	32(%rsp), %rcx
	leaq	56(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.Lhrdbfw_8844
	movl	56(%rsp), %eax
	imulq	$126432, %rbx, %r8
	imulq	$1928, %rax, %rcx
	leaq	(%rcx,%r8), %rdx
	addq	%rsi, %rdx
	movl	36132(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_8845
	cmpl	$1, 36080(%rdx)
	jbe	.Lhrdbfw_8845
	movl	60(%rsp), %eax
	imulq	$208, %rax, %rax
	addq	%r8, %rax
	addq	%rcx, %rax
	movl	34440(%rsi,%rax), %eax
	jmp	.Lhrdbfw_8835
	.p2align 4,,10
.Lhrdbfw_8840:
	imulq	$126432, %rbx, %r8
	leaq	(%rsi,%r8), %rax
	movl	119284(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_8843
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%r8, %rax
	cmpq	$0, 34208(%rsi,%rax)
	jne	.Lhrdbfw_8841
.Lhrdbfw_8843:
	imulq	$126432, %rbx, %rbx
	movl	16(%rsi,%rbx), %eax
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_8844:
	xorl	%eax, %eax
.Lhrdbfw_8835:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_8857:
	movq	%rcx, 32(%rsp)
	movq	$-10, %rcx
	movq	%rdx, 40(%rsp)
	leaq	32(%rsp), %rdx
	call	hrdbf_app_meta_keypos
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_8845:
	imulq	$1928, %rax, %rax
	imulq	$126432, %rbx, %rbx
	addq	%rax, %rbx
	movl	34232(%rsi,%rbx), %eax
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
.Lhrdbfw_8858:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C333:

.byte 46,99,100,120,0
.Lhrdbfw_C334:

.byte 46,110,116,120,0
	.align 8
.Lhrdbfw_C335:

.byte 104,98,99,58,32,68,98,79,114,100,101,114,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.align 8
.Lhrdbfw_C336:

.byte 104,98,99,58,32,68,66,67,77,68,47,50,48,48,49,32,79,82,68,75,69,89,58,32,87,111,114,107,97,114,101,97,32,110,111,116,32,105,110,32,117,115,101,10,0
	.align 8
.Lhrdbfw_C337:

.byte 104,98,99,58,32,111,114,100,101,114,32,109,101,116,97,100,97,116,97,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C338:

.byte 104,98,99,58,32,79,114,100,67,111,117,110,116,32,101,120,112,101,99,116,115,32,98,97,103,32,110,97,109,101,10,0
	.align 8
.Lhrdbfw_C339:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,67,68,88,32,109,101,116,97,100,97,116,97,32,100,105,114,101,99,116,111,114,121,10,0
	.align 8
.Lhrdbfw_C340:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,78,84,88,32,107,101,121,32,101,120,112,114,101,115,115,105,111,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordmeta
hrdbfw_app_ordmeta:
	pushq	%rbp
	leaq	11(%rdx), %rax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	subq	$704, %rsp
	cmpq	$13, %rdx
	movl	$0, 144(%rsp)
	movl	$0, 148(%rsp)
	jle	.Lhrdbfw_9017
	cmpq	$40, %rdx
	jg	.Lhrdbfw_8863
	cmpq	$39, %rdx
	jge	.Lhrdbfw_8861
	leaq	-24(%rdx), %rdx
	cmpq	$2, %rdx
	jbe	.Lhrdbfw_8861
.Lhrdbfw_8862:
	cmpq	$10, %rax
	ja	.Lhrdbfw_9018
.Lhrdbfw_8861:
	cmpq	$1, %rax
	jbe	.Lhrdbfw_9019
.Lhrdbfw_8864:
	movl	hrdbf_wa_cur(%rip), %r13d
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %r13, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	jne	.Lhrdbfw_8866
	cmpq	$-4, %rbx
	je	.Lhrdbfw_9020
	cmpq	$-3, %rbx
	je	.Lhrdbfw_8900
	cmpq	$-9, %rbx
	je	.Lhrdbfw_8910
	leaq	8(%rbx), %rax
	cmpq	$1, %rax
	jbe	.Lhrdbfw_8897
	testq	%rbx, %rbx
	jns	.Lhrdbfw_8910
.Lhrdbfw_9013:
	leaq	.Lhrdbfw_C239(%rip), %rcx
	xorl	%edx, %edx
.Lhrdbfw_9015:
	call	*48(%rbp)
	testq	%rax, %rax
	jne	.Lhrdbfw_9011
	jmp	.Lhrdbfw_8876
	.p2align 4,,10
.Lhrdbfw_8863:
	cmpq	$52, %rdx
	je	.Lhrdbfw_8861
	cmpq	$111, %rdx
	jne	.Lhrdbfw_8862
	cmpq	$1, %rax
	ja	.Lhrdbfw_8864
.Lhrdbfw_9019:
	leaq	112(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%r8, 112(%rsp)
	movq	%r9, 120(%rsp)
	call	hrdbf_app_meta_keypos
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
	.p2align 4,,10
.Lhrdbfw_9017:
	cmpq	$11, %rdx
	jge	.Lhrdbfw_8861
	testq	%rdx, %rdx
	jle	.Lhrdbfw_8862
	cmpq	$3, %rdx
	jle	.Lhrdbfw_8861
	leaq	-5(%rdx), %rdx
	cmpq	$4, %rdx
	ja	.Lhrdbfw_8862
	jmp	.Lhrdbfw_8861
	.p2align 4,,10
.Lhrdbfw_8866:
	cmpq	$-2, %rbx
	je	.Lhrdbfw_8942
	cmpq	$8, %rbx
	je	.Lhrdbfw_8942
	cmpq	$-3, %rbx
	je	.Lhrdbfw_8943
	cmpq	$9, %rbx
	je	.Lhrdbfw_8943
	cmpq	$111, %rbx
	je	.Lhrdbfw_9021
	cmpq	$3, %rbx
	je	.Lhrdbfw_9022
	cmpq	$26, %rbx
	je	.Lhrdbfw_9023
	leaq	-39(%rbx), %rdx
	cmpq	$1, %rdx
	jbe	.Lhrdbfw_9024
	cmpq	$52, %rbx
	je	.Lhrdbfw_9025
	movq	%r8, 112(%rsp)
	leaq	144(%rsp), %rdx
	leaq	112(%rsp), %rcx
	movq	%r9, 120(%rsp)
	leaq	148(%rsp), %r8
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	jne	.Lhrdbfw_8896
	cmpq	$-9, %rbx
	je	.Lhrdbfw_8910
	leaq	8(%rbx), %rax
	cmpq	$1, %rax
	jbe	.Lhrdbfw_8897
	movq	%rbx, %rdx
	shrq	$63, %rdx
	cmpq	$24, %rbx
	movl	%edx, %eax
	ja	.Lhrdbfw_8898
	movl	$16777382, %eax
	movl	%ebx, %ecx
	shrq	%cl, %rax
	andl	$1, %eax
	orl	%edx, %eax
.Lhrdbfw_8898:
	testb	%al, %al
	jne	.Lhrdbfw_9013
	subq	$11, %rbx
	cmpq	$2, %rbx
	ja	.Lhrdbfw_8900
	.p2align 4,,10
.Lhrdbfw_8897:
	movq	$3, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.Lhrdbfw_8859
	.p2align 4,,10
.Lhrdbfw_8942:
	imulq	$126432, %r13, %r13
	movl	$4, %edx
	leaq	.Lhrdbfw_C333(%rip), %rcx
	movl	119512(%rdi,%r13), %eax
	testl	%eax, %eax
	leaq	.Lhrdbfw_C334(%rip), %rax
	cmove	%rax, %rcx
	call	*48(%rbp)
	testq	%rax, %rax
	je	.Lhrdbfw_8876
.Lhrdbfw_9011:
	movq	$4, (%rsi)
	movq	%rax, 8(%rsi)
.Lhrdbfw_8859:
	leaq	-56(%rbp), %rsp
	movq	%rsi, %rax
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
.Lhrdbfw_8943:
	movzbl	%r8b, %r8d
	leal	-2(%r8), %eax
	andl	$-3, %eax
	je	.Lhrdbfw_9026
	cmpl	$1, %r8d
	jne	.Lhrdbfw_9027
	movq	$0, 80(%rsp)
	xorl	%r12d, %r12d
.Lhrdbfw_8880:
	imulq	$126432, %r13, %r14
	xorl	%r13d, %r13d
	leaq	(%rdi,%r14), %rax
	movl	119268(%rax), %r15d
	testl	%r15d, %r15d
	je	.Lhrdbfw_8881
	leaq	168(%rsp), %rcx
	xorl	%r15d, %r15d
	movq	%rsi, 16(%rbp)
	movq	%rcx, 88(%rsp)
	leaq	160(%rsp), %rcx
	movl	%r15d, %esi
	movq	%rax, %r15
	movq	%rcx, 96(%rsp)
	leaq	152(%rsp), %rcx
	movq	%rcx, 104(%rsp)
	leaq	34208(%r14), %rcx
	movq	%rcx, 72(%rsp)
	.p2align 4,,10
.Lhrdbfw_8888:
	movq	88(%rsp), %r9
	movl	%esi, %ecx
	movl	%esi, %ebx
	movq	96(%rsp), %r8
	movq	104(%rsp), %rdx
	call	hrdbf_app_bag_parts
	testq	%r12, %r12
	je	.Lhrdbfw_8882
	imulq	$260, %rbx, %rax
	movq	168(%rsp), %r11
	leaq	119784(%r14,%rax), %r9
	addq	%rdi, %r9
	cmpq	%r12, %r11
	jne	.Lhrdbfw_8883
	movq	80(%rsp), %rcx
	movq	%r9, %r8
	movq	%r12, %rdx
	movq	%r11, 56(%rsp)
	movq	%r9, 64(%rsp)
	call	hrdbf_app_meta_eq.part.24
	movq	64(%rsp), %r9
	testl	%eax, %eax
	movq	56(%rsp), %r11
	je	.Lhrdbfw_8883
.Lhrdbfw_8884:
	imulq	$1928, %rbx, %rbx
	movq	16(%rbp), %rsi
	leaq	34208(%r14,%rbx), %rax
	addq	%rax, %rdi
	movl	1924(%rdi), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_8934
	movl	$1, %eax
.Lhrdbfw_8935:
	addq	%rax, %r13
	jmp	.Lhrdbfw_8881
	.p2align 4,,10
.Lhrdbfw_8882:
	imulq	$1928, %rbx, %rbx
	addq	72(%rsp), %rbx
	addq	%rdi, %rbx
	movl	1924(%rbx), %ecx
	movl	1872(%rbx), %eax
	testl	%ecx, %ecx
	je	.Lhrdbfw_9028
	addq	%rax, %r13
.Lhrdbfw_8886:
	addl	$1, %esi
	cmpl	%esi, 119268(%r15)
	ja	.Lhrdbfw_8888
	movq	16(%rbp), %rsi
.Lhrdbfw_8881:
	movq	$0, (%rsi)
	movq	%r13, 8(%rsi)
	jmp	.Lhrdbfw_8859
	.p2align 4,,10
.Lhrdbfw_8883:
	movq	152(%rsp), %rax
	leaq	(%r9,%rax), %r8
	subq	%rax, %r11
	cmpq	%r12, %r11
	jne	.Lhrdbfw_8885
	movq	80(%rsp), %rcx
	movq	%r12, %rdx
	call	hrdbf_app_meta_eq.part.24
	testl	%eax, %eax
	jne	.Lhrdbfw_8884
	jmp	.Lhrdbfw_8886
	.p2align 4,,10
.Lhrdbfw_8885:
	movq	160(%rsp), %rcx
	subq	%rax, %rcx
	cmpq	%r12, %rcx
	jne	.Lhrdbfw_8886
	movq	80(%rsp), %rcx
	movq	%r12, %rdx
	call	hrdbf_app_meta_eq.part.24
	testl	%eax, %eax
	je	.Lhrdbfw_8886
	imulq	$1928, %rbx, %rbx
	movq	16(%rbp), %rsi
	leaq	34208(%r14,%rbx), %rax
	addq	%rax, %rdi
	movl	1924(%rdi), %edx
	movl	1872(%rdi), %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_8935
	addq	$1, %r13
	jmp	.Lhrdbfw_8881
	.p2align 4,,10
.Lhrdbfw_8910:
	movq	$1, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.Lhrdbfw_8859
	.p2align 4,,10
.Lhrdbfw_9028:
	addq	$1, %r13
	jmp	.Lhrdbfw_8886
	.p2align 4,,10
.Lhrdbfw_8900:
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.Lhrdbfw_8859
	.p2align 4,,10
.Lhrdbfw_9025:
	imulq	$126432, %r13, %rdx
	leaq	(%rdi,%rdx), %rax
	movl	119284(%rax), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_8894
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.Lhrdbfw_8894
	movl	34232(%rax), %eax
.Lhrdbfw_9012:
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
.Lhrdbfw_9018:
	leaq	.Lhrdbfw_C335(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9026:
	movq	%r9, 80(%rsp)
	movq	-8(%r9), %r12
	jmp	.Lhrdbfw_8880
	.p2align 4,,10
.Lhrdbfw_9021:
	movl	119268(%rax), %eax
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
	.p2align 4,,10
.Lhrdbfw_8896:
	movl	144(%rsp), %edx
	imulq	$126432, %r13, %r12
	imulq	$1928, %rdx, %rax
	movq	%rdx, %rcx
	addq	%r12, %rax
	leaq	(%rdi,%rax), %r8
	movl	36132(%r8), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_8901
	cmpl	$1, 36080(%r8)
	jbe	.Lhrdbfw_8901
	movl	148(%rsp), %r8d
	addq	$1, %r8
	imulq	$208, %r8, %r8
	leaq	34208(%r8,%rax), %r14
	addq	%rdi, %r14
.Lhrdbfw_8902:
	cmpq	$2, %rbx
	je	.Lhrdbfw_8903
	jle	.Lhrdbfw_9029
	cmpq	$11, %rbx
	je	.Lhrdbfw_8913
	jle	.Lhrdbfw_9030
	cmpq	$13, %rbx
	je	.Lhrdbfw_8908
	jl	.Lhrdbfw_8907
	cmpq	$24, %rbx
	je	.Lhrdbfw_8917
	cmpq	$25, %rbx
	jne	.Lhrdbfw_8910
	movzwl	28(%r14), %eax
	jmp	.Lhrdbfw_9012
	.p2align 4,,10
.Lhrdbfw_9029:
	cmpq	$-6, %rbx
	je	.Lhrdbfw_8905
	jg	.Lhrdbfw_8906
	cmpq	$-8, %rbx
	je	.Lhrdbfw_8907
	jg	.Lhrdbfw_8908
	cmpq	$-9, %rbx
	jne	.Lhrdbfw_8910
	imulq	$126432, %r13, %rax
	addq	%rdi, %rax
	cmpb	$0, 39(%rax)
	jne	.Lhrdbfw_8910
	movq	24(%rax), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_8910
	movl	16(%rax), %eax
	cmpq	%rax, %r8
	ja	.Lhrdbfw_8910
	cmpl	$8, 128(%r14)
	jne	.Lhrdbfw_8927
	cmpl	$1, 148(%r14)
	je	.Lhrdbfw_9031
.Lhrdbfw_8928:
	leaq	176(%rsp), %rbx
	movq	%r14, %rcx
	leaq	(%rdi,%r12), %rdx
	movq	%rbx, %r9
	call	hrntx_key_encode
	movzwl	28(%r14), %edx
	movq	%rbx, %rcx
	call	*48(%rbp)
	testq	%rax, %rax
	jne	.Lhrdbfw_9011
.Lhrdbfw_8876:
	leaq	.Lhrdbfw_C337(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_8906:
	cmpq	$-1, %rbx
	je	.Lhrdbfw_8911
	testq	%rbx, %rbx
	jns	.Lhrdbfw_8912
	cmpq	$-4, %rbx
	jg	.Lhrdbfw_8910
.Lhrdbfw_8903:
	imulq	$1928, %rdx, %rax
	xorl	%edx, %edx
	imulq	$126432, %r13, %r13
	addq	%r13, %rax
	addq	%rax, %rdi
	testl	%r9d, %r9d
	movq	36088(%rdi), %rax
	leaq	22(%rax), %rcx
	jne	.Lhrdbfw_9032
	.p2align 4,,10
.Lhrdbfw_8922:
	cmpb	$0, 22(%rax,%rdx)
	je	.Lhrdbfw_9015
	addq	$1, %rdx
	cmpq	$256, %rdx
	jne	.Lhrdbfw_8922
	leaq	.Lhrdbfw_C340(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_8912:
	cmpq	$1, %rbx
	jne	.Lhrdbfw_8910
.Lhrdbfw_8905:
	movl	44(%r14), %r11d
	leaq	.Lhrdbfw_C239(%rip), %rcx
	xorl	%edx, %edx
	testl	%r11d, %r11d
	je	.Lhrdbfw_9015
	movl	56(%r14), %edx
	movq	48(%r14), %rcx
	jmp	.Lhrdbfw_9015
	.p2align 4,,10
.Lhrdbfw_9030:
	cmpq	$6, %rbx
	je	.Lhrdbfw_8915
	cmpq	$7, %rbx
	je	.Lhrdbfw_8911
	cmpq	$5, %rbx
	jne	.Lhrdbfw_8910
	movl	148(%rsp), %edx
	leaq	432(%rsp), %rbx
	movq	%rbx, %r8
	call	hrdbf_app_order_name
	movq	%rbx, %rcx
	movq	%rax, %rdx
	call	*48(%rbp)
	testq	%rax, %rax
	jne	.Lhrdbfw_9011
	jmp	.Lhrdbfw_8876
	.p2align 4,,10
.Lhrdbfw_8901:
	leaq	34208(%rdi,%rax), %r14
	jmp	.Lhrdbfw_8902
	.p2align 4,,10
.Lhrdbfw_8894:
	imulq	$126432, %r13, %r13
	movl	16(%rdi,%r13), %eax
	jmp	.Lhrdbfw_9012
.Lhrdbfw_9024:
	movq	48(%rbp), %rax
	movl	$1, %r9d
	xorl	%r8d, %r8d
	movq	%rsi, %rcx
	movq	$0, 32(%rsp)
	movq	%rax, 40(%rsp)
	call	hrdbfw_app_ordscope
	jmp	.Lhrdbfw_8859
.Lhrdbfw_9022:
	call	hrdbfw_app_ordkeyno
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
.Lhrdbfw_9023:
	call	hrdbfw_app_ordkeycount
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
.Lhrdbfw_8934:
	movl	1872(%rdi), %eax
	addq	%rax, %r13
	jmp	.Lhrdbfw_8881
.Lhrdbfw_8913:
	movl	44(%r14), %r10d
	xorl	%eax, %eax
	movq	$3, (%rsi)
	testl	%r10d, %r10d
	setne	%al
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
.Lhrdbfw_8911:
	leaq	152(%rsp), %rdx
	leaq	168(%rsp), %r9
	leaq	160(%rsp), %r8
	call	hrdbf_app_bag_parts
	movl	144(%rsp), %eax
	movq	152(%rsp), %r8
	movq	160(%rsp), %rdx
	imulq	$260, %rax, %rax
	subq	%r8, %rdx
	leaq	119784(%r12,%rax), %rcx
	addq	%r8, %rcx
	addq	%rdi, %rcx
	call	*48(%rbp)
	testq	%rax, %rax
	jne	.Lhrdbfw_9011
	jmp	.Lhrdbfw_8876
	.p2align 4,,10
.Lhrdbfw_8907:
	movl	204(%r14), %r9d
	xorl	%eax, %eax
	movq	$3, (%rsi)
	testl	%r9d, %r9d
	setne	%al
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
.Lhrdbfw_8908:
	movl	36(%r14), %r8d
	xorl	%eax, %eax
	movq	$3, (%rsi)
	testl	%r8d, %r8d
	setne	%al
	movq	%rax, 8(%rsi)
	jmp	.Lhrdbfw_8859
.Lhrdbfw_8917:
	cmpl	$8, 128(%r14)
	movl	$67, %eax
	je	.Lhrdbfw_8929
	imulq	$7902, %r13, %r13
	movzwl	30(%r14), %eax
	leaq	4(%rax,%r13), %rax
	salq	$4, %rax
	movzbl	11(%rdi,%rax), %eax
.Lhrdbfw_8929:
	movb	%al, 143(%rsp)
	leaq	143(%rsp), %rcx
	movl	$1, %edx
	jmp	.Lhrdbfw_9015
.Lhrdbfw_8915:
	imulq	$126432, %r13, %r13
	xorl	%eax, %eax
	cmpb	$0, 40(%rdi,%r13)
	je	.Lhrdbfw_9012
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	hrdbfw_app_ordnumber.part.69
	jmp	.Lhrdbfw_9012
.Lhrdbfw_9032:
	movq	36104(%rdi), %rdx
	leaq	432(%rsp), %r8
	movq	%rax, %rcx
	call	hrcdx_directory
	movl	148(%rsp), %edx
	cmpl	%eax, %edx
	jnb	.Lhrdbfw_9033
	movl	%edx, %eax
	movq	36088(%rdi), %r8
	salq	$4, %rax
	movl	444(%rsp,%rax), %eax
	leaq	510(%r8,%rax), %rdx
	leaq	512(%r8,%rax), %rcx
	movzbl	1(%rdx), %eax
	movzbl	(%rdx), %edx
	sall	$8, %eax
	orl	%eax, %edx
	movzwl	%dx, %edx
	subl	$1, %edx
	movslq	%edx, %rdx
	jmp	.Lhrdbfw_9015
.Lhrdbfw_9020:
	leaq	.Lhrdbfw_C336(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9031:
	cmpb	$2, 156(%r14)
	jbe	.Lhrdbfw_8928
.Lhrdbfw_8927:
	movzwl	30(%r14), %edx
	movq	%rsi, %rcx
	movq	48(%rbp), %r8
	addq	$1, %rdx
	call	hrdbfw_app_get_ord
	jmp	.Lhrdbfw_8859
.Lhrdbfw_9027:
	leaq	.Lhrdbfw_C338(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9033:
	leaq	.Lhrdbfw_C339(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C341:

.byte 104,98,99,58,32,68,98,83,116,114,117,99,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C342:

.byte 104,98,99,58,32,68,98,83,116,114,117,99,116,32,114,111,119,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_dbstruct
hrdbfw_app_dbstruct:
	pushq	%r15
	leaq	hrdbf_wa_tab(%rip), %r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$232, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	movaps	%xmm6, 64(%rsp)
	movaps	%xmm7, 80(%rsp)
	movaps	%xmm8, 96(%rsp)
	imulq	$126432, %rbx, %rax
	movaps	%xmm9, 112(%rsp)
	movaps	%xmm10, 128(%rsp)
	movaps	%xmm11, 144(%rsp)
	movaps	%xmm12, 160(%rsp)
	movaps	%xmm13, 176(%rsp)
	addq	%r15, %rax
	movq	%rcx, 304(%rsp)
	cmpb	$0, 40(%rax)
	movq	%rdx, 312(%rsp)
	movaps	%xmm14, 192(%rsp)
	movaps	%xmm15, 208(%rsp)
	je	.Lhrdbfw_9045
	movzwl	36(%rax), %r12d
	movq	%r12, %rdi
	movq	%r12, %rbp
	salq	$4, %rdi
	addq	$8, %rdi
.Lhrdbfw_9035:
	call	*304(%rsp)
	testq	%rax, %rax
	je	.Lhrdbfw_9037
	movq	%rax, %rdx
	movq	%rbp, (%rax)
	addq	$8, %rdx
	movq	%rdx, 56(%rsp)
	je	.Lhrdbfw_9037
	testl	%r12d, %r12d
	je	.Lhrdbfw_9034
	imulq	$7902, %rbx, %rbp
	imulq	$126432, %rbx, %rbx
	leal	-1(%r12), %edx
	salq	$4, %rdx
	addq	$4, %rbp
	salq	$4, %rbp
	addq	%r15, %rbp
	addq	%rbx, %r15
	leaq	16(%rax), %rbx
	leaq	32(%rax,%rdx), %rax
	movq	%rax, 48(%rsp)
	.p2align 4,,10
.Lhrdbfw_9042:
	xorl	%r14d, %r14d
	.p2align 4,,10
.Lhrdbfw_9044:
	cmpb	$0, 64(%r15,%r14)
	je	.Lhrdbfw_9039
	addq	$1, %r14
	cmpq	$11, %r14
	jne	.Lhrdbfw_9044
.Lhrdbfw_9039:
	movzbl	77(%r15), %eax
	movl	$72, %edi
	movzbl	76(%r15), %r13d
	movq	%rax, 40(%rsp)
	call	*304(%rsp)
	testq	%rax, %rax
	movq	%rax, %r12
	je	.Lhrdbfw_9041
	movq	$4, (%rax)
	addq	$8, %rax
	je	.Lhrdbfw_9041
	movq	%rax, -8(%rbx)
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movq	$4, (%rbx)
	movq	$4, 8(%r12)
	call	*312(%rsp)
	testq	%rax, %rax
	movq	%rax, 16(%r12)
	je	.Lhrdbfw_9041
	movq	$4, 24(%r12)
	leaq	11(%rbp), %rdi
	movl	$1, %esi
	call	*312(%rsp)
	testq	%rax, %rax
	movq	%rax, 32(%r12)
	je	.Lhrdbfw_9041
	movq	40(%rsp), %rax
	addq	$16, %rbp
	addq	$16, %r15
	addq	$16, %rbx
	cmpq	%rbx, 48(%rsp)
	movq	%r13, 48(%r12)
	movq	$9, 40(%r12)
	movq	$9, 56(%r12)
	movq	%rax, 64(%r12)
	jne	.Lhrdbfw_9042
.Lhrdbfw_9034:
	movq	56(%rsp), %rax
	movaps	64(%rsp), %xmm6
	movaps	80(%rsp), %xmm7
	movaps	96(%rsp), %xmm8
	movaps	112(%rsp), %xmm9
	movaps	128(%rsp), %xmm10
	movaps	144(%rsp), %xmm11
	movaps	160(%rsp), %xmm12
	movaps	176(%rsp), %xmm13
	movaps	192(%rsp), %xmm14
	movaps	208(%rsp), %xmm15
	addq	$232, %rsp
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
.Lhrdbfw_9041:
	leaq	.Lhrdbfw_C342(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9045:
	movl	$8, %edi
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_9035
.Lhrdbfw_9037:
	leaq	.Lhrdbfw_C341(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C343:

.byte 104,98,99,58,32,82,100,100,76,105,115,116,32,101,120,112,101,99,116,115,32,82,68,84,95,70,85,76,76,32,111,114,32,82,68,84,95,84,82,65,78,83,70,69,82,10,0
	.align 8
.Lhrdbfw_C344:

.byte 104,98,99,58,32,82,100,100,76,105,115,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rddlist
hrdbfw_app_rddlist:
	pushq	%r13
	leaq	1(%rcx), %rax
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$200, %rsp
	cmpq	$3, %rax
	movaps	%xmm6, 32(%rsp)
	movaps	%xmm7, 48(%rsp)
	movaps	%xmm8, 64(%rsp)
	movaps	%xmm9, 80(%rsp)
	movaps	%xmm10, 96(%rsp)
	movaps	%xmm11, 112(%rsp)
	movaps	%xmm12, 128(%rsp)
	movaps	%xmm13, 144(%rsp)
	movaps	%xmm14, 160(%rsp)
	movaps	%xmm15, 176(%rsp)
	ja	.Lhrdbfw_9090
	cmpq	$2, %rcx
	movl	$40, %eax
	movl	$8, %edi
	cmovne	%rax, %rdi
	setne	%bl
	movq	%r8, %r12
	call	*%rdx
	movzbl	%bl, %r13d
	movzbl	%bl, %ebx
	addq	%r13, %r13
	addl	%ebx, %ebx
	testq	%rax, %rax
	movq	%rax, %rbp
	je	.Lhrdbfw_9074
	movq	%r13, (%rax)
	movq	%rax, %r13
	addq	$8, %r13
	je	.Lhrdbfw_9074
	testl	%ebx, %ebx
	je	.Lhrdbfw_9070
	movq	$2, 8(%rax)
	movl	$6, %esi
	leaq	.Lhrdbfw_C15(%rip), %rdi
	call	*%r12
	testq	%rax, %rax
	movq	%rax, 16(%rbp)
	je	.Lhrdbfw_9074
	movq	$2, 24(%rbp)
	movl	$6, %esi
	leaq	.Lhrdbfw_C16(%rip), %rdi
	call	*%r12
	testq	%rax, %rax
	movq	%rax, 32(%rbp)
	je	.Lhrdbfw_9074
.Lhrdbfw_9070:
	movaps	32(%rsp), %xmm6
	movq	%r13, %rax
	movaps	48(%rsp), %xmm7
	movaps	64(%rsp), %xmm8
	movaps	80(%rsp), %xmm9
	movaps	96(%rsp), %xmm10
	movaps	112(%rsp), %xmm11
	movaps	128(%rsp), %xmm12
	movaps	144(%rsp), %xmm13
	movaps	160(%rsp), %xmm14
	movaps	176(%rsp), %xmm15
	addq	$200, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.Lhrdbfw_9074:
	leaq	.Lhrdbfw_C344(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9090:
	leaq	.Lhrdbfw_C343(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C345:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,114,101,108,97,116,105,111,110,32,109,101,116,97,100,97,116,97,32,111,112,101,114,97,116,105,111,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_relmeta
hrdbfw_app_relmeta:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpq	$1, %rdx
	ja	.Lhrdbfw_9107
	leaq	-1(%r8), %rax
	movq	%rcx, %rbx
	cmpq	$7, %rax
	ja	.Lhrdbfw_9093
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r11
	imulq	$126432, %r10, %rsi
	leaq	(%r11,%rsi), %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9093
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_9098
	.p2align 4,,10
.Lhrdbfw_9094:
	addl	$1, %ecx
	addq	$4, %rax
	cmpl	$8, %ecx
	je	.Lhrdbfw_9093
.Lhrdbfw_9098:
	cmpl	%r8d, 122192(%rax)
	jne	.Lhrdbfw_9094
	cmpl	$0, 122160(%rax)
	je	.Lhrdbfw_9094
	cmpq	$1, %rdx
	je	.Lhrdbfw_9108
	imulq	$126432, %r10, %rax
	addq	%r11, %rax
	movzbl	122224(%rcx,%rax), %edx
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rcx,%rax,2), %rax
	leaq	122232(%rsi,%rax), %rcx
	addq	%r11, %rcx
	call	*%r9
	testq	%rax, %rax
	jne	.Lhrdbfw_9106
.Lhrdbfw_9100:
	leaq	.Lhrdbfw_C337(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9093:
	cmpq	$1, %rdx
	je	.Lhrdbfw_9109
	leaq	.Lhrdbfw_C239(%rip), %rcx
	xorl	%edx, %edx
	call	*%r9
	testq	%rax, %rax
	je	.Lhrdbfw_9100
.Lhrdbfw_9106:
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
.Lhrdbfw_9091:
	addq	$40, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_9109:
	movq	$0, (%rbx)
	movq	%rbx, %rax
	movq	$0, 8(%rbx)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_9108:
	leal	1(%rcx), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9091
.Lhrdbfw_9107:
	leaq	.Lhrdbfw_C345(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C346:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,82,100,100,73,110,102,111,32,100,114,105,118,101,114,32,109,111,100,101,10,0
.Lhrdbfw_C347:

.byte 46,100,98,102,0
	.align 8
.Lhrdbfw_C348:

.byte 104,98,99,58,32,82,100,100,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rddinfo
hrdbfw_app_rddinfo:
	pushq	%rbx
	subq	$32, %rsp
	cmpq	$2, %r8
	ja	.Lhrdbfw_9138
	movl	hrdbf_default_cdx(%rip), %eax
	movq	%rcx, %rbx
	cmove	%rax, %r8
	cmpq	$7, %rdx
	je	.Lhrdbfw_9113
	jle	.Lhrdbfw_9139
	cmpq	$11, %rdx
	je	.Lhrdbfw_9118
	cmpq	$15, %rdx
	je	.Lhrdbfw_9118
	cmpq	$10, %rdx
	je	.Lhrdbfw_9115
.Lhrdbfw_9117:
	leaq	.Lhrdbfw_C348(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9139:
	cmpq	$1, %rdx
	je	.Lhrdbfw_9115
	cmpq	$5, %rdx
	jne	.Lhrdbfw_9117
	leaq	.Lhrdbfw_C347(%rip), %rcx
	movl	$4, %edx
	call	*%r9
	testq	%rax, %rax
	je	.Lhrdbfw_9122
.Lhrdbfw_9137:
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_9115:
	movq	$3, (%rbx)
	movq	%rbx, %rax
	movq	$1, 8(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_9118:
	movq	$3, (%rbx)
	movq	%rbx, %rax
	movq	$0, 8(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.Lhrdbfw_9113:
	leaq	.Lhrdbfw_C334(%rip), %rax
	testq	%r8, %r8
	movl	$4, %edx
	leaq	.Lhrdbfw_C333(%rip), %rcx
	cmove	%rax, %rcx
	call	*%r9
	testq	%rax, %rax
	jne	.Lhrdbfw_9137
.Lhrdbfw_9122:
	leaq	.Lhrdbfw_C337(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9138:
	leaq	.Lhrdbfw_C346(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C349:

.byte 104,98,99,58,32,68,98,70,105,101,108,100,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_fieldinfo
hrdbfw_app_fieldinfo:
	pushq	%rbp
	leaq	-1(%rdx), %rax
	movq	%rsp, %rbp
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	cmpq	$3, %rax
	ja	.Lhrdbfw_9148
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rcx, %rbx
	imulq	$126432, %rax, %rcx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rcx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9142
	testq	%r8, %r8
	movq	%r8, %rdx
	jle	.Lhrdbfw_9142
	movzwl	36(%rax), %eax
	cmpq	%r8, %rax
	jl	.Lhrdbfw_9142
	leaq	32(%rsp), %rcx
	movq	%r9, 40(%rbp)
	leal	-1(%rsi), %r8d
	call	hrdbf_app_fieldmeta
	cmpq	$2, %rsi
	movq	32(%rsp), %rcx
	movq	40(%rsp), %rdx
	jg	.Lhrdbfw_9145
	movq	40(%rbp), %r9
	call	*%r9
	testq	%rax, %rax
	je	.Lhrdbfw_9149
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_9142:
	movq	$1, (%rbx)
	movq	%rbx, %rax
	movq	$0, 8(%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_9145:
	movq	$0, (%rbx)
	movq	%rbx, %rax
	movq	%rcx, 8(%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
.Lhrdbfw_9148:
	leaq	.Lhrdbfw_C349(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9149:
	leaq	.Lhrdbfw_C337(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C350:

.byte 104,98,99,58,32,68,98,82,101,99,111,114,100,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_recordinfo
hrdbfw_app_recordinfo:
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	leaq	-1(%rdx), %rcx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	cmpq	$6, %rcx
	ja	.Lhrdbfw_9186
	imulq	$126432, %rax, %rcx
	leaq	hrdbf_wa_tab(%rip), %r11
	addq	%r11, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_9166
	testq	%r8, %r8
	js	.Lhrdbfw_9166
	jne	.Lhrdbfw_9156
	movq	24(%rcx), %r8
.Lhrdbfw_9156:
	cmpq	$3, %rdx
	je	.Lhrdbfw_9187
	cmpq	$4, %rdx
	je	.Lhrdbfw_9188
	testq	%r8, %r8
	je	.Lhrdbfw_9159
	imulq	$126432, %rax, %r10
	leaq	(%r11,%r10), %rsi
	movl	16(%rsi), %r10d
	cmpq	%r8, %r10
	jb	.Lhrdbfw_9159
	cmpq	$6, %rdx
	jg	.Lhrdbfw_9162
	cmpq	$5, %rdx
	jge	.Lhrdbfw_9163
	cmpq	$1, %rdx
	je	.Lhrdbfw_9164
	cmpq	$2, %rdx
	jne	.Lhrdbfw_9166
	movl	121876(%rsi), %ecx
	movl	$1, %edx
	testl	%ecx, %ecx
	je	.Lhrdbfw_9168
	movl	32992(%rsi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_9173
	imulq	$126432, %rax, %rdx
	movl	32996(%r11,%rdx), %r9d
	cmpq	%r9, %r8
	je	.Lhrdbfw_9175
	imulq	$31608, %rax, %rax
	subl	$1, %ecx
	leaq	33000(%r11,%rdx), %rdx
	addq	%rcx, %rax
	leaq	hrdbf_wa_tab+33000(%rip), %rcx
	leaq	(%rcx,%rax,4), %rcx
	jmp	.Lhrdbfw_9169
	.p2align 4,,10
.Lhrdbfw_9170:
	movl	(%rdx), %eax
	addq	$4, %rdx
	cmpq	%rax, %r8
	je	.Lhrdbfw_9175
.Lhrdbfw_9169:
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_9170
.Lhrdbfw_9173:
	xorl	%edx, %edx
.Lhrdbfw_9168:
	movq	$3, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.Lhrdbfw_9150
	.p2align 4,,10
.Lhrdbfw_9159:
	imulq	$126432, %rax, %rax
	cmpq	%r8, 24(%r11,%rax)
	jne	.Lhrdbfw_9166
	cmpq	$1, %rdx
	je	.Lhrdbfw_9163
	.p2align 4,,10
.Lhrdbfw_9166:
	movq	$1, (%rbx)
	movq	$0, 8(%rbx)
.Lhrdbfw_9150:
	addq	$40, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_9163:
	movq	$3, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.Lhrdbfw_9150
	.p2align 4,,10
.Lhrdbfw_9187:
	imulq	$126432, %rax, %rax
	movq	$0, (%rbx)
	movzwl	34(%r11,%rax), %eax
	movq	%rax, 8(%rbx)
	addq	$40, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_9188:
	movq	$0, (%rbx)
	movq	%r8, 8(%rbx)
	jmp	.Lhrdbfw_9150
	.p2align 4,,10
.Lhrdbfw_9162:
	cmpq	$7, %rdx
	jne	.Lhrdbfw_9166
	movzwl	34(%rsi), %edx
	leaq	-1(%r8), %rcx
	movzwl	32(%rsi), %eax
	imulq	%rdx, %rcx
	addq	%rax, %rcx
	addq	(%rsi), %rcx
	call	*%r9
	testq	%rax, %rax
	je	.Lhrdbfw_9189
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9150
	.p2align 4,,10
.Lhrdbfw_9164:
	movzwl	34(%rsi), %ecx
	leaq	-1(%r8), %rax
	movq	$3, (%rbx)
	movzwl	32(%rsi), %edx
	imulq	%rax, %rcx
	movq	(%rsi), %rax
	addq	%rcx, %rax
	cmpb	$42, (%rax,%rdx)
	sete	%al
	movzbl	%al, %eax
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9150
.Lhrdbfw_9175:
	movl	$1, %edx
	jmp	.Lhrdbfw_9168
.Lhrdbfw_9186:
	leaq	.Lhrdbfw_C350(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9189:
	leaq	.Lhrdbfw_C337(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C351:

.byte 104,98,99,58,32,68,98,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_dbinfo
hrdbfw_app_dbinfo:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	cmpq	$-1, %rdx
	movl	hrdbf_wa_cur(%rip), %eax
	je	.Lhrdbfw_9278
	cmpq	$-2, %rdx
	je	.Lhrdbfw_9279
	cmpq	$20, %rdx
	je	.Lhrdbfw_9198
	jle	.Lhrdbfw_9280
	cmpq	$31, %rdx
	jle	.Lhrdbfw_9281
	cmpq	$36, %rdx
	je	.Lhrdbfw_9198
	cmpq	$129, %rdx
	je	.Lhrdbfw_9198
	cmpq	$33, %rdx
	je	.Lhrdbfw_9198
.Lhrdbfw_9201:
	leaq	.Lhrdbfw_C351(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9279:
	imulq	$126432, %rax, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	leaq	.Lhrdbfw_C239(%rip), %rcx
	addq	%rdx, %rax
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	jne	.Lhrdbfw_9282
	.p2align 4,,10
.Lhrdbfw_9277:
	call	*%r8
	testq	%rax, %rax
	je	.Lhrdbfw_9197
.Lhrdbfw_9274:
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
.Lhrdbfw_9190:
	movq	%rbx, %rax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_9281:
	cmpq	$26, %rdx
	jge	.Lhrdbfw_9198
	cmpq	$22, %rdx
	jne	.Lhrdbfw_9201
	.p2align 4,,10
.Lhrdbfw_9198:
	imulq	$126432, %rax, %r10
	leaq	hrdbf_wa_tab(%rip), %rcx
	leaq	(%rcx,%r10), %r9
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_9212
	cmpq	$26, %rdx
	je	.Lhrdbfw_9205
	jle	.Lhrdbfw_9283
	cmpq	$30, %rdx
	je	.Lhrdbfw_9216
	jle	.Lhrdbfw_9284
	cmpq	$33, %rdx
	je	.Lhrdbfw_9221
	jle	.Lhrdbfw_9285
	cmpq	$36, %rdx
	je	.Lhrdbfw_9224
	cmpq	$129, %rdx
	jne	.Lhrdbfw_9212
	movl	34028(%r9), %r8d
	xorl	%edx, %edx
	testl	%r8d, %r8d
	jne	.Lhrdbfw_9229
	imulq	$126432, %rax, %rax
	xorl	%edx, %edx
	cmpl	$4, 34020(%rcx,%rax)
	setne	%dl
.Lhrdbfw_9229:
	movq	$3, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9283:
	cmpq	$7, %rdx
	je	.Lhrdbfw_9207
	jg	.Lhrdbfw_9208
	cmpq	$3, %rdx
	je	.Lhrdbfw_9209
	cmpq	$4, %rdx
	je	.Lhrdbfw_9210
	cmpq	$1, %rdx
	je	.Lhrdbfw_9286
.Lhrdbfw_9212:
	movq	$1, (%rbx)
.Lhrdbfw_9273:
	movq	$0, 8(%rbx)
	movq	%rbx, %rax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_9208:
	cmpq	$20, %rdx
	je	.Lhrdbfw_9213
	cmpq	$22, %rdx
	je	.Lhrdbfw_9214
	cmpq	$9, %rdx
	jne	.Lhrdbfw_9212
	leaq	.Lhrdbfw_C347(%rip), %rcx
	movl	$4, %edx
	call	*%r8
	testq	%rax, %rax
	jne	.Lhrdbfw_9274
.Lhrdbfw_9197:
	leaq	.Lhrdbfw_C337(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9284:
	cmpq	$28, %rdx
	je	.Lhrdbfw_9218
	jg	.Lhrdbfw_9287
	xorl	%eax, %eax
	cmpb	$0, 39(%r9)
	movq	$3, (%rbx)
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9285:
	cmpq	$31, %rdx
	jne	.Lhrdbfw_9212
	movl	32992(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9280:
	cmpq	$4, %rdx
	jg	.Lhrdbfw_9200
	cmpq	$3, %rdx
	jge	.Lhrdbfw_9198
	cmpq	$1, %rdx
	jne	.Lhrdbfw_9201
	jmp	.Lhrdbfw_9198
	.p2align 4,,10
.Lhrdbfw_9200:
	cmpq	$7, %rdx
	je	.Lhrdbfw_9198
	cmpq	$9, %rdx
	jne	.Lhrdbfw_9201
	jmp	.Lhrdbfw_9198
	.p2align 4,,10
.Lhrdbfw_9278:
	imulq	$126432, %rax, %r9
	xorl	%edx, %edx
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rcx, %r9
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_9192
	movq	126424(%r9), %rdx
.Lhrdbfw_9192:
	imulq	$126432, %rax, %rax
	leaq	122328(%rcx,%rax), %rcx
	jmp	.Lhrdbfw_9277
	.p2align 4,,10
.Lhrdbfw_9282:
	movl	119512(%rax), %eax
	leaq	.Lhrdbfw_C16(%rip), %rcx
	movl	$6, %edx
	testl	%eax, %eax
	leaq	.Lhrdbfw_C15(%rip), %rax
	cmove	%rax, %rcx
	jmp	.Lhrdbfw_9277
	.p2align 4,,10
.Lhrdbfw_9224:
	movl	121876(%r9), %r9d
	xorl	%eax, %eax
	movq	$3, (%rbx)
	testl	%r9d, %r9d
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9287:
	movl	119280(%r9), %r10d
	xorl	%eax, %eax
	movq	$3, (%rbx)
	testl	%r10d, %r10d
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9210:
	movq	32960(%r9), %rax
	movzbl	1(%rax), %edx
	movzbl	3(%rax), %ecx
	movzbl	2(%rax), %eax
	movq	$11, 32(%rsp)
	imull	$10000, %edx, %edx
	imull	$100, %eax, %eax
	leal	19000000(%rdx,%rcx), %r11d
	leaq	32(%rsp), %rcx
	addl	%eax, %r11d
	movq	%r11, 40(%rsp)
	call	hrv_validate
	movq	$11, (%rbx)
	testl	%eax, %eax
	jne	.Lhrdbfw_9273
	movq	%r11, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9286:
	movq	$3, (%rbx)
	movq	$1, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9214:
	xorl	%eax, %eax
	xorl	%edx, %edx
	.p2align 4,,10
.Lhrdbfw_9228:
	cmpl	$1, 122160(%r9,%rax,4)
	sbbl	$-1, %edx
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_9228
	movl	%edx, %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9209:
	movzwl	32(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9213:
	movl	34024(%r9), %r11d
	xorl	%eax, %eax
	movq	$3, (%rbx)
	testl	%r11d, %r11d
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9218:
	leaq	122328(%rcx,%r10), %rcx
	movq	126424(%r9), %rdx
	call	*%r8
	testq	%rax, %rax
	jne	.Lhrdbfw_9274
	jmp	.Lhrdbfw_9197
	.p2align 4,,10
.Lhrdbfw_9207:
	movzwl	34(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9205:
	xorl	%eax, %eax
	cmpb	$0, 38(%r9)
	movq	$3, (%rbx)
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9216:
	movzwl	36(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9190
	.p2align 4,,10
.Lhrdbfw_9221:
	leaq	121880(%rcx,%r10), %rcx
	movq	121944(%r9), %rdx
	jmp	.Lhrdbfw_9277
	.p2align 4,,15
	.globl	hrdbfw_app_bof
hrdbfw_app_bof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9293
	movzbl	38(%rax), %eax
	ret
.Lhrdbfw_9293:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_eof
hrdbfw_app_eof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9299
	movzbl	39(%rax), %eax
	ret
.Lhrdbfw_9299:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_deleted
hrdbfw_app_deleted:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_9307
	movq	24(%rdx), %rcx
	xorl	%eax, %eax
	movl	16(%rdx), %r8d
	cmpq	%r8, %rcx
	ja	.Lhrdbfw_9300
	movzwl	34(%rdx), %eax
	subq	$1, %rcx
	imulq	%rax, %rcx
	movzwl	32(%rdx), %eax
	addq	(%rdx), %rcx
	cmpb	$42, (%rcx,%rax)
	sete	%al
	movzbl	%al, %eax
.Lhrdbfw_9300:
	ret
.Lhrdbfw_9307:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_codepage
hrdbfw_app_codepage:
	movl	hrdbf_wa_cur(%rip), %r9d
	leaq	hrdbf_wa_tab(%rip), %r10
	imulq	$126432, %r9, %rax
	addq	%r10, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9332
	movq	(%rax), %r8
	xorl	%edx, %edx
	testq	%r8, %r8
	je	.Lhrdbfw_9310
	cmpq	$31, 8(%rax)
	ja	.Lhrdbfw_9347
.Lhrdbfw_9310:
	cmpq	$-1, %rcx
	je	.Lhrdbfw_9348
	cmpq	$-2, %rcx
	je	.Lhrdbfw_9349
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_9350
	testq	%rcx, %rcx
	je	.Lhrdbfw_9313
	cmpq	$437, %rcx
	setne	%r8b
	cmpq	$850, %rcx
	setne	%al
	testb	%al, %r8b
	je	.Lhrdbfw_9333
	cmpq	$1252, %rcx
	jne	.Lhrdbfw_9332
.Lhrdbfw_9333:
	testl	%edx, %edx
	je	.Lhrdbfw_9332
.Lhrdbfw_9313:
	imulq	$126432, %r9, %rax
	cmpl	%ecx, 121872(%r10,%rax)
	je	.Lhrdbfw_9315
	leaq	hrdbf_wa_tab+8704(%rip), %r8
	leaq	hrdbf_wa_tab+78336(%rip), %rdx
	addq	%rax, %r8
	addq	%rdx, %rax
.Lhrdbfw_9316:
	leaq	-8704(%r8), %rdx
	.p2align 4,,10
.Lhrdbfw_9320:
	movl	49648(%rdx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_9318
	cmpq	$4, 49632(%rdx)
	je	.Lhrdbfw_9332
.Lhrdbfw_9318:
	movl	50192(%rdx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_9319
	cmpq	$4, 50176(%rdx)
	je	.Lhrdbfw_9332
.Lhrdbfw_9319:
	addq	$1088, %rdx
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_9320
	addq	$8704, %r8
	cmpq	%rax, %r8
	jne	.Lhrdbfw_9316
.Lhrdbfw_9315:
	imulq	$126432, %r9, %r9
	movq	%rcx, %rax
	movl	%ecx, 121872(%r10,%r9)
	ret
	.p2align 4,,10
.Lhrdbfw_9332:
	movq	$-1, %rax
	ret
	.p2align 4,,10
.Lhrdbfw_9348:
	movl	%edx, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_9347:
	movzbl	29(%r8), %eax
	movl	$437, %edx
	cmpl	$1, %eax
	je	.Lhrdbfw_9310
	cmpl	$2, %eax
	movl	$850, %edx
	je	.Lhrdbfw_9310
	cmpl	$3, %eax
	movl	$1252, %edx
	movl	$0, %eax
	cmovne	%eax, %edx
	jmp	.Lhrdbfw_9310
	.p2align 4,,10
.Lhrdbfw_9349:
	imulq	$126432, %r9, %r9
	movl	121872(%r10,%r9), %eax
	ret
.Lhrdbfw_9350:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C352:

.byte 104,98,99,58,32,68,66,70,32,99,111,100,101,112,97,103,101,32,114,101,97,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_get
hrdbfw_app_get:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	movq	%r8, %r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	leaq	hrdbf_wa_tab(%rip), %rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$368, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$126432, %rsi, %rax
	addq	%rdi, %rax
	movl	121872(%rax), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbfw_9352
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbfw_9352
	testq	%rdx, %rdx
	jle	.Lhrdbfw_9352
	movzwl	36(%rax), %ecx
	cmpq	%rdx, %rcx
	jge	.Lhrdbfw_9417
	.p2align 4,,10
.Lhrdbfw_9352:
	movq	%r14, %r8
	movq	%rbx, %rcx
	call	hrdbfw_app_get_ord
.Lhrdbfw_9351:
	leaq	-56(%rbp), %rsp
	movq	%rbx, %rax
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
.Lhrdbfw_9417:
	imulq	$7902, %rsi, %rcx
	leaq	-1(%rdx), %r15
	leaq	4(%r15,%rcx), %rcx
	salq	$4, %rcx
	cmpb	$67, 11(%rdi,%rcx)
	jne	.Lhrdbfw_9352
	movl	16(%rax), %ecx
	cmpq	%rcx, 24(%rax)
	ja	.Lhrdbfw_9352
	cmpb	$0, 39(%rax)
	jne	.Lhrdbfw_9352
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9353
	movq	(%rax), %rcx
	xorl	%r13d, %r13d
	testq	%rcx, %rcx
	je	.Lhrdbfw_9354
	cmpq	$31, 8(%rax)
	jbe	.Lhrdbfw_9354
	movzbl	29(%rcx), %eax
	cmpl	$1, %eax
	je	.Lhrdbfw_9376
	cmpl	$2, %eax
	je	.Lhrdbfw_9377
	cmpl	$3, %eax
	movl	$1252, %eax
	cmove	%eax, %r13d
.Lhrdbfw_9354:
	imulq	$126432, %rsi, %rcx
	leaq	32(%rsp), %r8
	addq	%rdi, %rcx
	call	hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbfw_9353
	cmpb	$67, 32(%rsp)
	jne	.Lhrdbfw_9353
	cmpl	$437, %r13d
	je	.Lhrdbfw_9379
	cmpl	$850, %r13d
	je	.Lhrdbfw_9380
	leaq	hrdbf_cp1252(%rip), %r10
	cmpl	$1252, %r13d
	jne	.Lhrdbfw_9353
.Lhrdbfw_9355:
	leaq	hrdbf_cp437(%rip), %rcx
	cmpl	$437, %r12d
	je	.Lhrdbfw_9372
	cmpl	$850, %r12d
	je	.Lhrdbfw_9384
	leaq	hrdbf_cp1252(%rip), %rcx
	cmpl	$1252, %r12d
	jne	.Lhrdbfw_9353
.Lhrdbfw_9372:
	movq	40(%rsp), %r12
	movzbl	33(%rsp), %r11d
	testq	%r12, %r12
	jne	.Lhrdbfw_9386
	testq	%r11, %r11
	jne	.Lhrdbfw_9353
.Lhrdbfw_9386:
	xorl	%r9d, %r9d
.Lhrdbfw_9358:
	xorl	%r8d, %r8d
	testq	%r11, %r11
	jne	.Lhrdbfw_9365
	jmp	.Lhrdbfw_9367
	.p2align 4,,10
.Lhrdbfw_9360:
	movzwl	%dx, %r13d
.Lhrdbfw_9362:
	testl	%r9d, %r9d
	je	.Lhrdbfw_9364
	movb	%r13b, 112(%rsp,%r8)
.Lhrdbfw_9364:
	addq	$1, %r8
	cmpq	%r8, %r11
	je	.Lhrdbfw_9367
.Lhrdbfw_9365:
	movzbl	(%r12,%r8), %edx
	testb	%dl, %dl
	jns	.Lhrdbfw_9360
	movzwl	-256(%r10,%rdx,2), %edx
	cmpw	$-1, %dx
	je	.Lhrdbfw_9353
	cmpw	$127, %dx
	movl	$128, %eax
	jbe	.Lhrdbfw_9360
	.p2align 4,,10
.Lhrdbfw_9361:
	cmpw	-256(%rcx,%rax,2), %dx
	movl	%eax, %r13d
	je	.Lhrdbfw_9362
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.Lhrdbfw_9361
.Lhrdbfw_9353:
	leaq	.Lhrdbfw_C352(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9379:
	leaq	hrdbf_cp437(%rip), %r10
	jmp	.Lhrdbfw_9355
.Lhrdbfw_9380:
	leaq	hrdbf_cp850(%rip), %r10
	jmp	.Lhrdbfw_9355
.Lhrdbfw_9384:
	leaq	hrdbf_cp850(%rip), %rcx
	jmp	.Lhrdbfw_9372
.Lhrdbfw_9367:
	subl	$1, %r9d
	jne	.Lhrdbfw_9418
	imulq	$7902, %rsi, %rsi
	leaq	112(%rsp), %rcx
	leaq	4(%r15,%rsi), %rax
	salq	$4, %rax
	movzbl	12(%rdi,%rax), %edx
	call	*%r14
	testq	%rax, %rax
	je	.Lhrdbfw_9419
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_9351
.Lhrdbfw_9377:
	movl	$850, %r13d
	jmp	.Lhrdbfw_9354
.Lhrdbfw_9376:
	movl	$437, %r13d
	jmp	.Lhrdbfw_9354
.Lhrdbfw_9419:
	leaq	.Lhrdbfw_C154(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9418:
	movl	$1, %r9d
	jmp	.Lhrdbfw_9358
	.p2align 4,,15
	.globl	hrdbfw_app_get_name
hrdbfw_app_get_name:
	pushq	%r12
	movq	%rdx, %rax
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	leaq	hrdbf_wa_tab(%rip), %rcx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$126432, %r10, %rdx
	addq	%rcx, %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_9421
	movzwl	36(%rdx), %esi
	testl	%esi, %esi
	je	.Lhrdbfw_9423
	imulq	$7902, %r10, %r10
	movq	%r9, %rdi
	xorl	%r12d, %r12d
	addq	$4, %r10
	salq	$4, %r10
	leaq	(%r10,%rcx), %rdx
	.p2align 4,,10
.Lhrdbfw_9433:
	xorl	%r10d, %r10d
	.p2align 4,,10
.Lhrdbfw_9424:
	cmpb	$0, (%rdx,%r10)
	je	.Lhrdbfw_9425
	addq	$1, %r10
	cmpq	$11, %r10
	jne	.Lhrdbfw_9424
.Lhrdbfw_9425:
	cmpq	%r10, %r8
	je	.Lhrdbfw_9444
.Lhrdbfw_9427:
	addl	$1, %r12d
	addq	$16, %rdx
	cmpl	%r12d, %esi
	jne	.Lhrdbfw_9433
.Lhrdbfw_9423:
	movq	%r8, %rdx
	movq	%rax, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
.Lhrdbfw_9444:
	testq	%r8, %r8
	je	.Lhrdbfw_9428
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_9432
	.p2align 4,,10
.Lhrdbfw_9445:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.Lhrdbfw_9428
.Lhrdbfw_9432:
	movzbl	(%rax,%rcx), %r10d
	leal	-97(%r10), %r11d
	leal	-32(%r10), %r9d
	cmpb	$26, %r11b
	movzbl	(%rdx,%rcx), %r11d
	cmovb	%r9d, %r10d
	leal	-97(%r11), %ebp
	leal	-32(%r11), %r9d
	cmpb	$26, %bpl
	cmovb	%r9d, %r11d
	cmpb	%r10b, %r11b
	je	.Lhrdbfw_9445
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_9427
.Lhrdbfw_9428:
	movl	%r12d, %edx
	movq	%rdi, %r8
	movq	%rbx, %rcx
	addq	$1, %rdx
	call	hrdbfw_app_get
	addq	$32, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_9421:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C353:

.byte 104,98,99,58,32,68,66,70,32,114,101,102,114,101,115,104,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_refresh
hrdbfw_app_refresh:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_9464
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$126432, %rbx, %rax
	leaq	hrdbf_wa_tab(%rip), %rbx
	addq	%rax, %rbx
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_9450
	cmpl	$1, 34020(%rbx)
	jle	.Lhrdbfw_9456
	movl	34024(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_9456
	cmpl	$4, 121864(%rbx)
	je	.Lhrdbfw_9450
	movq	34040(%rbx), %rcx
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	jne	.Lhrdbfw_9465
.Lhrdbfw_9450:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_9456:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_9465:
	movq	%rbx, %rcx
	call	hrdbf_file_refresh_locked
	testl	%eax, %eax
	movl	%eax, %esi
	je	.Lhrdbfw_9466
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	je	.Lhrdbfw_9453
.Lhrdbfw_9454:
	xorl	%eax, %eax
	testl	%esi, %esi
	sete	%al
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_9466:
	call	hrdbf_app_reload_production
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	je	.Lhrdbfw_9453
	call	hrdbf_app_sync_relation
	jmp	.Lhrdbfw_9454
.Lhrdbfw_9464:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9453:
	leaq	.Lhrdbfw_C353(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_skip
hrdbfw_app_skip:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_9562
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	movl	119264(%rax), %esi
	je	.Lhrdbfw_9563
	movl	$0, 119280(%rax)
	testq	%rcx, %rcx
	movq	%rcx, %rbp
	je	.Lhrdbfw_9564
.Lhrdbfw_9470:
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.Lhrdbfw_9565
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_9566
	imulq	$1928, %rsi, %rdx
	imulq	$126432, %rbx, %rax
	addq	%rax, %rdx
	cmpq	$0, 34208(%rdi,%rdx)
	je	.Lhrdbfw_9498
	addq	%rdi, %rax
	movl	119284(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_9498
	testq	%rbp, %rbp
	je	.Lhrdbfw_9471
	testq	%rbp, %rbp
	movb	$0, 38(%rax)
	movq	%rbp, %rdx
	jle	.Lhrdbfw_9500
	cmpl	$1, 119288(%rax)
	adcq	$-1, %rdx
	imulq	$126432, %rbx, %rbx
	imulq	$1928, %rsi, %rsi
	addq	%rbx, %rsi
	movl	34232(%rdi,%rsi), %eax
	addq	%rbx, %rdi
	movq	119272(%rdi), %rcx
	movq	%rax, %r8
	subq	%rcx, %r8
	addq	%rdx, %rcx
	cmpq	%rdx, %r8
	cmovnb	%rcx, %rax
	movq	%rax, 119272(%rdi)
.Lhrdbfw_9503:
	call	hrdbf_app_order_sync
.Lhrdbfw_9471:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.Lhrdbfw_9564:
	movl	121876(%rax), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_9470
	call	hrdbfw_app_refresh
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9498:
	testq	%rbp, %rbp
	je	.Lhrdbfw_9471
	imulq	$126432, %rbx, %rcx
	movq	%rbp, %rdx
	addq	%rdi, %rcx
	call	hrdbf_skip.part.40
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9500:
	movq	119272(%rax), %rdx
	movq	%rbp, %rcx
	negq	%rcx
	cmpq	%rdx, %rcx
	jbe	.Lhrdbfw_9504
	movq	$0, 119272(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbfw_9503
	.p2align 4,,10
.Lhrdbfw_9565:
	imulq	$126432, %rbx, %rdx
	leaq	(%rdi,%rdx), %rax
	movl	119284(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_9473
	imulq	$1928, %rsi, %rcx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%rdi,%rdx)
	je	.Lhrdbfw_9473
	movl	119288(%rax), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_9474
	xorl	%eax, %eax
	testq	%rbp, %rbp
	je	.Lhrdbfw_9471
.Lhrdbfw_9505:
	imulq	$126432, %rbx, %rdx
	imulq	$1928, %rsi, %rsi
	addq	%rdx, %rsi
	movl	34232(%rdi,%rsi), %r13d
	movq	119272(%rdi,%rdx), %rsi
.Lhrdbfw_9477:
	cmpq	%r13, %rsi
	movq	%rbp, %r12
	cmova	%r13, %rsi
	testq	%rbp, %rbp
	jle	.Lhrdbfw_9567
.Lhrdbfw_9480:
	cmpq	%rsi, %r13
	jbe	.Lhrdbfw_9482
	xorl	$1, %eax
	cmpb	$1, %al
	sbbq	$-1, %rsi
.Lhrdbfw_9482:
	cmpq	%rsi, %r13
	jbe	.Lhrdbfw_9485
	.p2align 4,,10
.Lhrdbfw_9484:
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_9483
	subq	$1, %r12
	je	.Lhrdbfw_9561
.Lhrdbfw_9483:
	addq	$1, %rsi
	cmpq	%rsi, %r13
	jne	.Lhrdbfw_9484
.Lhrdbfw_9485:
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	hrdbf_app_view_place
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9566:
	testq	%rbp, %rbp
	je	.Lhrdbfw_9471
	imulq	$126432, %rbx, %rax
	movq	%rbp, %r10
	addq	%rdi, %rax
	testq	%rbp, %rbp
	movb	$0, 38(%rax)
	jle	.Lhrdbfw_9488
	movl	16(%rax), %r11d
	movq	24(%rax), %rcx
	.p2align 4,,10
.Lhrdbfw_9508:
	cmpq	%rcx, %r11
	jnb	.Lhrdbfw_9489
	jmp	.Lhrdbfw_9568
	.p2align 4,,10
.Lhrdbfw_9570:
	movzwl	34(%rax), %edx
	movzwl	32(%rax), %r9d
	imulq	%rcx, %rdx
	movq	%r8, %rcx
	addq	(%rax), %rdx
	cmpb	$42, (%rdx,%r9)
	jne	.Lhrdbfw_9569
.Lhrdbfw_9489:
	leaq	1(%rcx), %r8
	cmpq	%r8, %r11
	jnb	.Lhrdbfw_9570
	imulq	$126432, %rbx, %rbx
	addq	%rbx, %rdi
	movq	%r8, 24(%rdi)
	movb	$1, 39(%rdi)
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9569:
	subq	$1, %r10
	movq	%r8, 24(%rax)
	jne	.Lhrdbfw_9508
	movb	$0, 39(%rax)
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9473:
	testq	%rbp, %rbp
	je	.Lhrdbfw_9471
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	movq	24(%rax), %rsi
	movl	16(%rax), %r13d
	testq	%rsi, %rsi
	jne	.Lhrdbfw_9478
	xorl	%eax, %eax
	testq	%rbp, %rbp
	movq	%rbp, %r12
	jg	.Lhrdbfw_9480
.Lhrdbfw_9479:
	imulq	$126432, %rbx, %rbx
	xorl	%ecx, %ecx
	call	hrdbf_app_view_edge
	movb	$1, 38(%rdi,%rbx)
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9474:
	testq	%rbp, %rbp
	movl	$1, %eax
	jne	.Lhrdbfw_9505
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9504:
	addq	%rbp, %rdx
	movq	%rdx, 119272(%rax)
	jmp	.Lhrdbfw_9503
	.p2align 4,,10
.Lhrdbfw_9478:
	subq	$1, %rsi
	xorl	%eax, %eax
	jmp	.Lhrdbfw_9477
	.p2align 4,,10
.Lhrdbfw_9488:
	movl	16(%rax), %edx
	negq	%rbp
	movq	%rax, %r8
	movq	24(%rax), %r9
	leal	1(%rdx), %ecx
	.p2align 4,,10
.Lhrdbfw_9506:
	cmpq	%r9, %rcx
	movq	%r9, %rax
	cmovbe	%rcx, %rax
	jmp	.Lhrdbfw_9495
	.p2align 4,,10
.Lhrdbfw_9492:
	movzwl	34(%r8), %r10d
	subq	$2, %rax
	imulq	%r10, %rax
	movzwl	32(%r8), %r10d
	addq	(%r8), %rax
	movq	%rax, %r11
	movq	%r9, %rax
	cmpb	$42, (%r11,%r10)
	jne	.Lhrdbfw_9571
.Lhrdbfw_9495:
	movq	%rax, %r9
	subq	$1, %r9
	jne	.Lhrdbfw_9492
	testq	%rdx, %rdx
	je	.Lhrdbfw_9510
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	movq	(%rax), %r8
	movzwl	32(%rax), %ecx
	movzwl	34(%rax), %eax
	cmpb	$42, (%r8,%rcx)
	jne	.Lhrdbfw_9510
	leaq	1(%rdx), %r9
	addq	%rax, %rcx
	movq	%rax, %r10
	addq	%r8, %rcx
	negq	%r10
	movl	$1, %r8d
.Lhrdbfw_9497:
	leaq	1(%r8), %r11
	cmpq	%r8, %rdx
	je	.Lhrdbfw_9493
	addq	%rax, %rcx
	movq	%r11, %r8
	cmpb	$42, (%rcx,%r10)
	je	.Lhrdbfw_9497
	movq	%r11, %r9
	.p2align 4,,10
.Lhrdbfw_9493:
	imulq	$126432, %rbx, %rbx
	movl	$1, %ecx
	leaq	hrdbf_wa_tab+32(%rip), %rax
	movq	%r9, 24(%rdi,%rbx)
	movw	%cx, 6(%rax,%rbx)
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9571:
	subq	$1, %rbp
	movq	%r9, 24(%r8)
	jne	.Lhrdbfw_9506
	movb	$0, 39(%r8)
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9567:
	negq	%rbp
	.p2align 4,,10
.Lhrdbfw_9560:
	testq	%rsi, %rsi
	je	.Lhrdbfw_9479
	subq	$1, %rsi
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbfw_9560
	subq	$1, %rbp
	jne	.Lhrdbfw_9560
.Lhrdbfw_9561:
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call	hrdbf_app_view_place
	jmp	.Lhrdbfw_9471
	.p2align 4,,10
.Lhrdbfw_9510:
	movl	$1, %r9d
	jmp	.Lhrdbfw_9493
	.p2align 4,,10
.Lhrdbfw_9568:
	imulq	$126432, %rbx, %rbx
	movb	$1, 39(%rdi,%rbx)
	jmp	.Lhrdbfw_9471
.Lhrdbfw_9563:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9562:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C354:

.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,68,66,69,118,97,108,32,115,99,111,112,101,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_eval
hrdbfw_app_eval:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	movq	128(%rsp), %rsi
	testl	%eax, %eax
	jne	.Lhrdbfw_9608
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r12
	movq	%rdx, %rdi
	imulq	$126432, %rax, %rdx
	cmpb	$0, 40(%r12,%rdx)
	je	.Lhrdbfw_9609
	cmpq	$-1, %r9
	movq	%rcx, %r13
	movq	%r9, %rbx
	setl	%cl
	cmpq	$-1, %rsi
	setl	%dl
	orb	%dl, %cl
	jne	.Lhrdbfw_9575
	testq	%r13, %r13
	je	.Lhrdbfw_9575
	movq	%r9, %rcx
	movq	%rsi, %rdx
	notq	%rcx
	notq	%rdx
	shrq	$63, %rcx
	shrq	$63, %rdx
	testb	%dl, %cl
	jne	.Lhrdbfw_9575
	testq	%rsi, %rsi
	je	.Lhrdbfw_9575
	testq	%r9, %r9
	je	.Lhrdbfw_9572
	testq	%rsi, %rsi
	movq	%r8, %rbp
	jns	.Lhrdbfw_9610
	movq	%r8, %rdx
	orq	136(%rsp), %rdx
	jne	.Lhrdbfw_9607
	cmpq	$-1, %r9
	jne	.Lhrdbfw_9607
	call	hrdbfw_app_top
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.Lhrdbfw_9607
	.p2align 4,,10
.Lhrdbfw_9585:
	testq	%rdi, %rdi
	je	.Lhrdbfw_9583
	movl	$1, %edx
	movq	%rdi, %rcx
	call	hrdbf_app_call_block
	testq	%rax, %rax
	je	.Lhrdbfw_9586
.Lhrdbfw_9583:
	movl	$2, %edx
	movq	%r13, %rcx
	call	hrdbf_app_call_block
	call	hrdbf_app_sync_relation
.Lhrdbfw_9586:
	testq	%rsi, %rsi
	jns	.Lhrdbfw_9572
	testq	%rbx, %rbx
	jle	.Lhrdbfw_9587
	subq	$1, %rbx
	je	.Lhrdbfw_9572
.Lhrdbfw_9587:
	movl	$1, %ecx
	call	hrdbfw_app_skip
	movl	hrdbf_wa_cur(%rip), %eax
.Lhrdbfw_9607:
	imulq	$126432, %rax, %rax
	cmpb	$0, 39(%r12,%rax)
	jne	.Lhrdbfw_9572
	testq	%rbp, %rbp
	je	.Lhrdbfw_9585
	movl	$1, %edx
	movq	%rbp, %rcx
	call	hrdbf_app_call_block
	testq	%rax, %rax
	jne	.Lhrdbfw_9585
.Lhrdbfw_9572:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.Lhrdbfw_9610:
	movq	%rsi, %rcx
	call	hrdbfw_app_goto
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.Lhrdbfw_9607
.Lhrdbfw_9575:
	leaq	.Lhrdbfw_C354(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9609:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9608:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_flock
hrdbfw_app_flock:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_9625
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rbx
	imulq	$126432, %rcx, %rcx
	addq	%rbx, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_9626
	movl	34024(%rcx), %esi
	call	hrdbf_file_lock
	xorl	%edx, %edx
	testl	%eax, %eax
	je	.Lhrdbfw_9611
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	cmpl	$3, 34020(%rbx,%rax)
	jne	.Lhrdbfw_9616
	testl	%esi, %esi
	je	.Lhrdbfw_9627
.Lhrdbfw_9616:
	movl	$1, %edx
.Lhrdbfw_9611:
	addq	$40, %rsp
	movq	%rdx, %rax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_9627:
	call	hrdbf_app_reload_production
	movl	$1, %edx
	jmp	.Lhrdbfw_9611
.Lhrdbfw_9625:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9626:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_rlock
hrdbfw_app_rlock:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_9635
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %r8, %rdx
	addq	%rcx, %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_9636
	cmpl	$3, 34020(%rdx)
	jne	.Lhrdbfw_9631
	cmpl	$1, 121864(%rdx)
	je	.Lhrdbfw_9637
.Lhrdbfw_9631:
	imulq	$126432, %r8, %r8
	addq	%r8, %rcx
	call	hrdbf_file_rlock
	cltq
.Lhrdbfw_9628:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_9637:
	movl	34024(%rdx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_9631
	jmp	.Lhrdbfw_9628
.Lhrdbfw_9635:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9636:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_rlock_at
hrdbfw_app_rlock_at:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_9646
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %r10, %r8
	addq	%r9, %r8
	cmpb	$0, 40(%r8)
	je	.Lhrdbfw_9647
	cmpl	$3, 34020(%r8)
	je	.Lhrdbfw_9648
.Lhrdbfw_9641:
	xorl	%eax, %eax
	testq	%rcx, %rcx
	jle	.Lhrdbfw_9638
	imulq	$126432, %r10, %r10
	movq	%rcx, %rdx
	addq	%r10, %r9
	movq	%r9, %rcx
	call	hrdbf_file_rlock_at
	cltq
.Lhrdbfw_9638:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_9648:
	cmpl	$1, 121864(%r8)
	jne	.Lhrdbfw_9641
	movl	34024(%r8), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_9641
	jmp	.Lhrdbfw_9638
.Lhrdbfw_9646:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9647:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C355:

.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_runlock_at
hrdbfw_app_runlock_at:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_9657
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %r8
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9658
	testq	%rcx, %rcx
	jg	.Lhrdbfw_9659
.Lhrdbfw_9649:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_9659:
	movq	%rcx, %rdx
	movq	%rax, %rcx
	call	hrdbf_file_runlock_at
	testl	%eax, %eax
	je	.Lhrdbfw_9649
	leaq	.Lhrdbfw_C355(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9658:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9657:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C356:

.byte 104,98,99,58,32,68,66,70,32,108,111,99,107,32,108,105,115,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rlock_list
hrdbfw_app_rlock_list:
	pushq	%r12
	leaq	hrdbf_wa_tab(%rip), %r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$192, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	movaps	%xmm6, 32(%rsp)
	movaps	%xmm7, 48(%rsp)
	movaps	%xmm8, 64(%rsp)
	imulq	$126432, %rax, %rax
	movaps	%xmm9, 80(%rsp)
	movaps	%xmm10, 96(%rsp)
	movaps	%xmm11, 112(%rsp)
	movaps	%xmm12, 128(%rsp)
	movaps	%xmm13, 144(%rsp)
	movl	32992(%r12,%rax), %ebp
	movaps	%xmm14, 160(%rsp)
	movaps	%xmm15, 176(%rsp)
	movq	%rbp, %rdi
	salq	$4, %rdi
	addq	$8, %rdi
	call	*%rcx
	testq	%rax, %rax
	je	.Lhrdbfw_9669
	testl	%ebp, %ebp
	movq	%rax, %r8
	movq	%rbp, (%rax)
	leaq	8(%rax), %rax
	je	.Lhrdbfw_9662
	movl	hrdbf_wa_cur(%rip), %ecx
	leal	-1(%rbp), %r9d
	movq	%rax, %rdx
	salq	$4, %r9
	leaq	24(%r8,%r9), %r8
	imulq	$126432, %rcx, %rcx
	leaq	32996(%r12,%rcx), %rcx
	.p2align 4,,10
.Lhrdbfw_9663:
	movl	(%rcx), %esi
	movq	$9, (%rdx)
	addq	$16, %rdx
	addq	$4, %rcx
	movq	%rsi, -8(%rdx)
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_9663
.Lhrdbfw_9662:
	movaps	32(%rsp), %xmm6
	movaps	48(%rsp), %xmm7
	movaps	64(%rsp), %xmm8
	movaps	80(%rsp), %xmm9
	movaps	96(%rsp), %xmm10
	movaps	112(%rsp), %xmm11
	movaps	128(%rsp), %xmm12
	movaps	144(%rsp), %xmm13
	movaps	160(%rsp), %xmm14
	movaps	176(%rsp), %xmm15
	addq	$192, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_9669:
	leaq	.Lhrdbfw_C356(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C357:

.byte 104,98,99,58,32,68,66,70,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_unlock
hrdbfw_app_unlock:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_9675
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_9676
	call	hrdbf_file_unlock
	testl	%eax, %eax
	jne	.Lhrdbfw_9677
	addq	$40, %rsp
	ret
.Lhrdbfw_9675:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9677:
	leaq	.Lhrdbfw_C357(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9676:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_unlock_all
hrdbfw_app_unlock_all:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_9684
	leaq	hrdbf_wa_tab(%rip), %rbx
	leaq	1011456(%rbx), %rsi
	.p2align 4,,10
.Lhrdbfw_9681:
	movq	%rbx, %rcx
	call	hrdbf_file_unlock
	testl	%eax, %eax
	jne	.Lhrdbfw_9685
	addq	$126432, %rbx
	cmpq	%rsi, %rbx
	jne	.Lhrdbfw_9681
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_9685:
	leaq	.Lhrdbfw_C357(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9684:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C358:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,112,111,115,105,116,105,111,110,101,100,32,114,101,99,111,114,100,10,0
	.align 8
.Lhrdbfw_C359:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbfw_C360:

.byte 104,98,99,58,32,72,82,86,70,80,32,102,105,101,108,100,32,105,115,32,114,101,97,100,45,111,110,108,121,10,0
	.align 8
.Lhrdbfw_C361:

.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,111,110,118,101,114,115,105,111,110,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C362:

.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,111,100,101,112,97,103,101,32,119,114,105,116,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C363:

.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,109,101,109,111,32,116,97,98,108,101,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C364:

.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C365:

.byte 104,98,99,58,32,105,110,100,101,120,101,100,32,111,114,32,115,104,97,114,101,100,32,110,117,109,101,114,105,99,32,102,105,101,108,100,32,117,112,100,97,116,101,32,101,120,99,101,101,100,115,32,115,116,111,114,101,100,32,112,114,101,99,105,115,105,111,110,10,0
	.align 8
.Lhrdbfw_C366:

.byte 104,98,99,58,32,68,66,70,32,110,117,109,101,114,105,99,32,78,84,88,32,107,101,121,32,99,97,110,110,111,116,32,114,101,112,114,101,115,101,110,116,32,102,105,101,108,100,32,117,112,100,97,116,101,10,0
	.align 8
.Lhrdbfw_C367:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbfw_C368:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbfw_C369:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C370:

.byte 104,98,99,58,32,117,110,100,101,102,105,110,101,100,32,67,80,49,50,53,50,32,98,121,116,101,32,105,110,32,83,112,97,110,105,115,104,32,107,101,121,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_fieldput
hrdbfw_app_fieldput:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	movq	%rdx, %r15
	pushq	%r14
	pushq	%r13
	movq	%r8, %r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$126432, %r12, %r10
	addq	%rsi, %r10
	movl	34020(%r10), %r9d
	cmpl	$4, %r9d
	jne	.Lhrdbfw_9687
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_10000
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_10001
	movl	119268(%r10), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_10002
.Lhrdbfw_9690:
	imulq	$126432, %r12, %rax
	addq	%rsi, %rax
	cmpb	$0, 39(%rax)
	jne	.Lhrdbfw_9691
	movq	24(%rax), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_9691
	movl	16(%rax), %ecx
	cmpq	%rcx, %rdx
	ja	.Lhrdbfw_9691
	testq	%rbx, %rbx
	jle	.Lhrdbfw_9693
	movzwl	36(%rax), %eax
	cmpq	%rbx, %rax
	movq	%rax, %rcx
	jl	.Lhrdbfw_9693
	imulq	$7902, %r12, %rax
	leaq	-1(%rbx), %rdi
	leaq	4(%rdi,%rax), %r14
	leaq	4(%rdi,%rax), %rax
	salq	$4, %r14
	salq	$4, %rax
	addq	%rsi, %r14
	cmpl	$4, %r9d
	movzbl	11(%rsi,%rax), %r8d
	je	.Lhrdbfw_10003
.Lhrdbfw_9695:
	imulq	$126432, %r12, %rax
	subq	$1, %rdx
	addq	%rsi, %rax
	movzwl	34(%rax), %r9d
	imulq	%r9, %rdx
	movzwl	32(%rax), %r9d
	addq	%r9, %rdx
	addq	32960(%rax), %rdx
	cmpb	$70, %r8b
	movzbl	%r15b, %r9d
	movq	%rdx, 72(%rsp)
	je	.Lhrdbfw_9697
	jbe	.Lhrdbfw_10004
	cmpb	$77, %r8b
	je	.Lhrdbfw_9705
	ja	.Lhrdbfw_9706
	cmpb	$73, %r8b
	je	.Lhrdbfw_9707
	cmpb	$76, %r8b
	jne	.Lhrdbfw_9702
	cmpl	$3, %r9d
	je	.Lhrdbfw_10005
.Lhrdbfw_9750:
	cmpl	$1, %r9d
	je	.Lhrdbfw_10006
.Lhrdbfw_9702:
	leaq	.Lhrdbfw_C367(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_10004:
	cmpb	$66, %r8b
	je	.Lhrdbfw_9699
	jbe	.Lhrdbfw_10007
	cmpb	$67, %r8b
	je	.Lhrdbfw_9703
	cmpb	$68, %r8b
	jne	.Lhrdbfw_9702
	cmpl	$11, %r9d
	jne	.Lhrdbfw_9750
	movq	72(%rsp), %rcx
	movl	%r13d, %r8d
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_date
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
	.p2align 4,,10
.Lhrdbfw_9706:
	cmpb	$78, %r8b
	je	.Lhrdbfw_9697
	cmpb	$84, %r8b
	jne	.Lhrdbfw_9702
.Lhrdbfw_9701:
	cmpl	$17, %r9d
	je	.Lhrdbfw_10008
	cmpl	$11, %r9d
	jne	.Lhrdbfw_9702
	xorl	%r8d, %r8d
	testl	%r13d, %r13d
	movl	%r13d, %r9d
	je	.Lhrdbfw_9748
	movl	%r13d, %eax
	movl	$-776530087, %edx
	movl	$1374389535, %r8d
	mull	%edx
	movl	%r13d, %eax
	shrl	$13, %edx
	movl	%edx, %ecx
	mull	%r8d
	shrl	$5, %edx
	movl	%edx, %eax
	movl	%edx, %r11d
	mull	%r8d
	movl	%edx, %eax
	shrl	$5, %eax
	imull	$100, %eax, %eax
	subl	%eax, %r11d
	movl	%r11d, %r8d
	movq	%r8, %rax
	imulq	$153, %r8, %r8
	cmpl	$2, %eax
	ja	.Lhrdbfw_9749
	subq	$1, %rcx
	addq	$1379, %r8
	movabs	$737869762948382065, %rdx
	movq	%rcx, %r11
	shrq	$4, %r11
	movq	%r11, %rax
	mulq	%rdx
	imulq	$400, %rdx, %rax
	movq	%rdx, %r11
	subq	%rax, %rcx
.Lhrdbfw_9991:
	movabs	$-3689348814741910323, %rdx
	movq	%r8, %rax
	mulq	%rdx
	movl	%r9d, %eax
	imulq	$146097, %r11, %r11
	shrq	$2, %rdx
	movq	%rdx, %r8
	movl	$1374389535, %edx
	mull	%edx
	movl	%edx, %eax
	movabs	$2951479051793528259, %rdx
	shrl	$5, %eax
	imull	$100, %eax, %eax
	subl	%eax, %r9d
	imulq	$365, %rcx, %rax
	shrq	$2, %rcx
	leaq	1721119(%r8,%r9), %r8
	addq	%rax, %r8
	movq	%rcx, %rax
	mulq	%rdx
	addq	%rcx, %r8
	addq	%r11, %r8
	movq	%rdx, %rcx
	shrq	$2, %rcx
	subq	%rcx, %r8
	salq	$32, %r8
.Lhrdbfw_9748:
	movq	72(%rsp), %rcx
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_ts
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
	.p2align 4,,10
.Lhrdbfw_10007:
	cmpb	$64, %r8b
	je	.Lhrdbfw_9701
	jmp	.Lhrdbfw_9702
	.p2align 4,,10
.Lhrdbfw_9687:
	movq	%r10, 64(%rsp)
	movl	%r9d, 72(%rsp)
	call	hrdbf_app_require_writable
	movq	64(%rsp), %r10
	movl	72(%rsp), %r9d
	jmp	.Lhrdbfw_9690
	.p2align 4,,10
.Lhrdbfw_10003:
	leal	-67(%r8), %eax
	cmpb	$11, %al
	ja	.Lhrdbfw_9696
	movl	$2627, %r9d
	btq	%rax, %r9
	jc	.Lhrdbfw_9695
.Lhrdbfw_9696:
	leaq	.Lhrdbfw_C360(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9703:
	leal	-2(%r9), %r15d
	andl	$-3, %r15d
	jne	.Lhrdbfw_9750
	movl	121872(%rax), %r9d
	movq	-8(%r13), %rdx
	testl	%r9d, %r9d
	jne	.Lhrdbfw_10009
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	addq	%rsi, %rax
	movzwl	14(%rax), %ecx
	movzbl	12(%rax), %eax
	addq	72(%rsp), %rcx
	cmpq	%rax, %rdx
	cmova	%rax, %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_9734
	leaq	0(%r13,%rdx), %r9
	movq	%rcx, %r8
	subq	%r13, %r8
	.p2align 4,,10
.Lhrdbfw_9735:
	movzbl	0(%r13), %eax
	movb	%al, (%r8,%r13)
	addq	$1, %r13
	cmpq	%r13, %r9
	jne	.Lhrdbfw_9735
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	12(%rsi,%rax), %eax
.Lhrdbfw_9734:
	cmpq	%rax, %rdx
	jnb	.Lhrdbfw_9732
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %r8
	salq	$4, %r8
	addq	%rsi, %r8
	.p2align 4,,10
.Lhrdbfw_9736:
	movb	$32, (%rcx,%rdx)
	movzbl	12(%r8), %eax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.Lhrdbfw_9736
.Lhrdbfw_9732:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	11(%rsi,%rax), %eax
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.Lhrdbfw_9752
.Lhrdbfw_9800:
	imulq	$126432, %r12, %rax
	cmpl	$3, 34020(%rsi,%rax)
	je	.Lhrdbfw_9753
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119268(%rsi,%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_9753
.Lhrdbfw_9801:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %r15
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	11(%rsi,%rax), %eax
	cmpb	$67, %al
	je	.Lhrdbfw_9836
	cmpb	$78, %al
	jne	.Lhrdbfw_9814
	movl	hrdbf_wa_cur(%rip), %edi
	xorl	%r13d, %r13d
	imulq	$126432, %rdi, %rdi
	addq	%rsi, %rdi
	movl	119268(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_9814
	leal	-1(%rbx), %r11d
	movq	%r15, 64(%rsp)
	movq	%rdi, %r15
	movq	%rbx, 16(%rbp)
	movl	%r11d, %ebx
	movq	%r10, 56(%rsp)
	jmp	.Lhrdbfw_9813
	.p2align 4,,10
.Lhrdbfw_9812:
	addl	$1, %r13d
	addq	$1928, %rdi
	cmpl	%r13d, 119268(%r15)
	jbe	.Lhrdbfw_9984
.Lhrdbfw_9813:
	cmpl	$7, 34336(%rdi)
	jne	.Lhrdbfw_9812
	movzwl	34238(%rdi), %eax
	cmpl	%ebx, %eax
	jne	.Lhrdbfw_9812
	movq	64(%rsp), %rax
	leaq	80(%rsp), %r8
	movq	%r14, %rcx
	salq	$4, %rax
	movzwl	14(%rsi,%rax), %edx
	addq	72(%rsp), %rdx
	call	hrdbfw_local_nxnum_record
	testl	%eax, %eax
	jne	.Lhrdbfw_9812
	leaq	.Lhrdbfw_C366(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9707:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	12(%rsi,%rax), %eax
	cmpb	$8, %al
	je	.Lhrdbfw_10010
	cmpl	$12, %r9d
	je	.Lhrdbfw_10011
	testl	%r9d, %r9d
	je	.Lhrdbfw_9865
	cmpl	$9, %r9d
	je	.Lhrdbfw_9865
	cmpl	$5, %r9d
	jne	.Lhrdbfw_9702
	testq	%r15, %r15
	jns	.Lhrdbfw_9773
	movq	0(%r13), %r13
.Lhrdbfw_9773:
	cmpb	$4, %al
	jne	.Lhrdbfw_9702
	movq	72(%rsp), %rcx
	movq	%r13, %xmm2
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_int32_double.part.46
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
	.p2align 4,,10
.Lhrdbfw_9699:
	cmpl	$12, %r9d
	je	.Lhrdbfw_10012
	testl	%r9d, %r9d
	je	.Lhrdbfw_9863
	cmpl	$9, %r9d
	je	.Lhrdbfw_9863
	cmpl	$5, %r9d
	jne	.Lhrdbfw_9702
	testq	%r15, %r15
	jns	.Lhrdbfw_9762
	movq	0(%r13), %r13
.Lhrdbfw_9762:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	cmpb	$8, 12(%rdx)
	jne	.Lhrdbfw_9702
	movzwl	14(%rdx), %edx
	xorl	%eax, %eax
	addq	72(%rsp), %rdx
.Lhrdbfw_9763:
	movq	%r13, %r15
	leal	0(,%rax,8), %ecx
	shrq	%cl, %r15
	movb	%r15b, (%rdx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_9763
	jmp	.Lhrdbfw_9732
	.p2align 4,,10
.Lhrdbfw_9697:
	cmpl	$12, %r9d
	je	.Lhrdbfw_10013
	testl	%r9d, %r9d
	je	.Lhrdbfw_9862
	cmpl	$9, %r9d
	je	.Lhrdbfw_9862
	cmpl	$5, %r9d
	jne	.Lhrdbfw_9750
	testq	%r15, %r15
	jns	.Lhrdbfw_9744
	movq	0(%r13), %r13
.Lhrdbfw_9744:
	movq	72(%rsp), %rcx
	movq	%r13, %xmm2
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_number_double
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
	.p2align 4,,10
.Lhrdbfw_9705:
	leal	-2(%r9), %edx
	andl	$-3, %edx
	movl	%edx, 64(%rsp)
	jne	.Lhrdbfw_9774
	movq	-8(%r13), %r11
	testq	%r11, %r11
	je	.Lhrdbfw_9996
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbfw_9779
	movq	(%rax), %rcx
	movl	%ebx, %edx
	sall	$5, %edx
	addl	$18, %edx
	testb	$4, (%rcx,%rdx)
	jne	.Lhrdbfw_9779
	movl	121872(%rax), %r15d
	testl	%r15d, %r15d
	je	.Lhrdbfw_9779
	cmpq	$1073741824, %r11
	ja	.Lhrdbfw_9781
	xorl	%ecx, %ecx
	movq	%r10, 40(%rsp)
	movl	$4, %r9d
	movq	%r11, %rdx
	movl	$12288, %r8d
	movq	%r11, 48(%rsp)
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, 56(%rsp)
	je	.Lhrdbfw_9781
	imulq	$126432, %r12, %rax
	addq	%rsi, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_9782
	movq	(%rax), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_9782
	cmpq	$31, 8(%rax)
	jbe	.Lhrdbfw_9782
	movzbl	29(%rdx), %eax
	movq	48(%rsp), %r11
	movq	40(%rsp), %r10
	cmpl	$1, %eax
	je	.Lhrdbfw_10014
	cmpl	$2, %eax
	je	.Lhrdbfw_10015
	cmpl	$3, %eax
	je	.Lhrdbfw_10016
.Lhrdbfw_9782:
	movq	56(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	leaq	.Lhrdbfw_C362(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_9774:
	cmpl	$1, %r9d
	jne	.Lhrdbfw_9702
.Lhrdbfw_9996:
	movq	72(%rsp), %rcx
	xorl	%r8d, %r8d
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_memo_ptr
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
.Lhrdbfw_10006:
	movq	72(%rsp), %rcx
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_blank
	movq	64(%rsp), %r10
	.p2align 4,,10
.Lhrdbfw_9739:
	testl	%eax, %eax
	je	.Lhrdbfw_9732
	cmpl	$3, %eax
	je	.Lhrdbfw_9702
	jmp	.Lhrdbfw_9715
	.p2align 4,,10
.Lhrdbfw_9753:
	imulq	$7902, %r12, %rax
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	leaq	80(%rsp), %r8
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzwl	14(%rsi,%rax), %ecx
	addq	72(%rsp), %rcx
	call	hrdbf_number
	movq	64(%rsp), %r10
	testl	%eax, %eax
	je	.Lhrdbfw_9801
	leaq	.Lhrdbfw_C365(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_10018:
	addq	$1928, %rdx
	cmpq	%rbx, %rdx
	jne	.Lhrdbfw_9805
.Lhrdbfw_9984:
	movq	56(%rsp), %r10
	movq	16(%rbp), %rbx
.Lhrdbfw_9814:
	imulq	$126432, %r12, %r12
	movq	%r10, %rcx
	movq	24(%rsi,%r12), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbfw_9825
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$126432, %rdi, %r11
	addq	%rsi, %r11
	movl	119268(%r11), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_9820
	cmpl	$1, 36080(%r11)
	ja	.Lhrdbfw_9815
	leal	-1(%rax), %r12d
	imulq	$1928, %r12, %r12
	leal	-1(%rbx), %r13d
	addq	%r11, %r12
	.p2align 4,,10
.Lhrdbfw_9826:
	leaq	34208(%r11), %rcx
	movl	%ebx, %edx
	call	hrntx_filter_uses
	testl	%eax, %eax
	jne	.Lhrdbfw_9815
	cmpl	$8, 34336(%r11)
	jne	.Lhrdbfw_9816
	movl	34356(%r11), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_9817
	movzwl	34360(%r11), %eax
	cmpl	%eax, %r13d
	je	.Lhrdbfw_9815
	movq	%r11, %rdx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_9818
	.p2align 4,,10
.Lhrdbfw_9819:
	movzwl	34366(%rdx), %ecx
	addq	$6, %rdx
	cmpl	%ecx, %r13d
	je	.Lhrdbfw_9815
.Lhrdbfw_9818:
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_9819
.Lhrdbfw_9817:
	cmpq	%r11, %r12
	je	.Lhrdbfw_9820
	addq	$1928, %r11
	cmpl	$1, 36080(%r11)
	jbe	.Lhrdbfw_9826
	.p2align 4,,10
.Lhrdbfw_9815:
	call	hrdbf_app_rebuild_index
	movl	hrdbf_wa_cur(%rip), %edi
.Lhrdbfw_9820:
	imulq	$126432, %rdi, %rdi
	xorl	%eax, %eax
	addq	%rdi, %rsi
	.p2align 4,,10
.Lhrdbfw_9824:
	cmpl	%ebx, 122160(%rsi,%rax,4)
	je	.Lhrdbfw_10017
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_9824
.Lhrdbfw_9686:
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
.Lhrdbfw_9816:
	movzwl	34238(%r11), %eax
	cmpl	%eax, %r13d
	jne	.Lhrdbfw_9817
	jmp	.Lhrdbfw_9815
	.p2align 4,,10
.Lhrdbfw_10017:
	call	hrdbf_app_sync_relation
	jmp	.Lhrdbfw_9686
.Lhrdbfw_10005:
	cmpq	$1, %r13
	movq	72(%rsp), %r15
	sbbl	%edx, %edx
	imulq	$7902, %r12, %rax
	andl	$-14, %edx
	addl	$84, %edx
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	addq	%rsi, %rax
	movzwl	14(%rax), %ecx
	movb	%dl, (%r15,%rcx)
	movzbl	11(%rax), %eax
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbfw_9800
.Lhrdbfw_9752:
	cmpb	$67, %al
	jne	.Lhrdbfw_9814
.Lhrdbfw_9836:
	imulq	$126432, %r12, %rax
	movq	(%rsi,%rax), %rax
	cmpb	$3, 29(%rax)
	jne	.Lhrdbfw_9814
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119268(%rsi,%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_9814
	leal	-1(%rcx), %r8d
	movq	$-34208, %r13
	movq	%rbx, 16(%rbp)
	imulq	$1928, %r8, %r8
	subq	%rsi, %r13
	movq	%r10, 56(%rsp)
	leaq	hrdbf_wa_tab+36136(%rip), %rcx
	leaq	34208(%rsi,%rax), %rdx
	addq	%rcx, %rax
	leaq	34416(%rsi), %r15
	leaq	hrdbf_es1_ranks(%rip), %r14
	leaq	(%r8,%rax), %rcx
	imulq	$7902, %r12, %rax
	leal	-1(%rbx), %r8d
	movq	%rcx, %rbx
	leaq	4(%rdi,%rax), %rax
	movl	%r8d, %edi
	salq	$4, %rax
	addq	%rsi, %rax
	movq	%rax, 64(%rsp)
	.p2align 4,,10
.Lhrdbfw_9805:
	movl	1872(%rdx), %r8d
	leaq	0(%r13,%rdx), %rcx
	leaq	(%r15,%rcx), %r9
	movl	$1, %ecx
	leaq	208(%rdx), %rax
	testl	%r8d, %r8d
	cmovne	%r8, %rcx
	imulq	$208, %rcx, %rcx
	addq	%r9, %rcx
	jmp	.Lhrdbfw_9811
	.p2align 4,,10
.Lhrdbfw_9807:
	addq	$208, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_10018
.Lhrdbfw_9811:
	cmpl	$1, %r8d
	movq	%rdx, %r9
	cmova	%rax, %r9
	cmpl	$8, 128(%r9)
	jne	.Lhrdbfw_9807
	cmpl	$1, 148(%r9)
	jne	.Lhrdbfw_9807
	cmpb	$5, 156(%r9)
	jne	.Lhrdbfw_9807
	movzwl	30(%r9), %r9d
	cmpl	%edi, %r9d
	jne	.Lhrdbfw_9807
	movq	64(%rsp), %r11
	movzbl	12(%r11), %r10d
	movzwl	14(%r11), %r11d
	testq	%r10, %r10
	je	.Lhrdbfw_9807
	movq	72(%rsp), %r9
	movzbl	(%r9,%r11), %r9d
	cmpb	$-1, 512(%r14,%r9)
	je	.Lhrdbfw_9808
	movq	72(%rsp), %r9
	addq	%r11, %r10
	leaq	1(%r9,%r11), %r9
	movq	72(%rsp), %r11
	addq	%r10, %r11
	.p2align 4,,10
.Lhrdbfw_9809:
	cmpq	%r9, %r11
	je	.Lhrdbfw_9807
	movzbl	(%r9), %r10d
	addq	$1, %r9
	cmpb	$-1, 512(%r14,%r10)
	jne	.Lhrdbfw_9809
.Lhrdbfw_9808:
	leaq	.Lhrdbfw_C370(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_10011:
	cmpb	$4, %al
	movq	%r10, 64(%rsp)
	jne	.Lhrdbfw_9702
	movl	%r15d, %eax
	movzbl	%ah, %eax
	movl	%eax, %r9d
.Lhrdbfw_9995:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	call	hrdbf_write_int32_scaled.part.45
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
.Lhrdbfw_10008:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_ts
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
.Lhrdbfw_9863:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	cmpb	$8, 12(%rdx)
	jne	.Lhrdbfw_9702
	pxor	%xmm3, %xmm3
	cvtsi2sdq	%r13, %xmm3
	movzwl	14(%rdx), %r8d
	xorl	%eax, %eax
	addq	72(%rsp), %r8
	movq	%xmm3, %r13
.Lhrdbfw_9761:
	leal	0(,%rax,8), %ecx
	movq	%r13, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_9761
	jmp	.Lhrdbfw_9732
.Lhrdbfw_10009:
	cmpb	$0, 40(%rax)
	jne	.Lhrdbfw_10019
.Lhrdbfw_9715:
	leaq	.Lhrdbfw_C368(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.Lhrdbfw_10012:
	movl	%r15d, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%r13, %xmm0
	movzbl	%ah, %edx
	leal	-1(%rdx), %eax
	testl	%edx, %edx
	je	.Lhrdbfw_9756
	movsd	.Lhrdbfw_C1(%rip), %xmm1
	.p2align 4,,10
.Lhrdbfw_9757:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	cmpl	$-1, %eax
	jne	.Lhrdbfw_9757
.Lhrdbfw_9756:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rcx
	salq	$4, %rcx
	addq	%rsi, %rcx
	cmpb	$8, 12(%rcx)
	jne	.Lhrdbfw_9702
	movzwl	14(%rcx), %r8d
	movq	%xmm0, %rdx
	xorl	%eax, %eax
	addq	72(%rsp), %r8
.Lhrdbfw_9758:
	movq	%rdx, %r15
	leal	0(,%rax,8), %ecx
	shrq	%cl, %r15
	movb	%r15b, (%r8,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbfw_9758
	jmp	.Lhrdbfw_9732
.Lhrdbfw_10010:
	cmpl	$12, %r9d
	je	.Lhrdbfw_10020
	testl	%r9d, %r9d
	je	.Lhrdbfw_9864
	cmpl	$9, %r9d
	je	.Lhrdbfw_9864
	cmpl	$5, %r9d
	jne	.Lhrdbfw_9702
	testq	%r15, %r15
	jns	.Lhrdbfw_9769
	movq	0(%r13), %r13
.Lhrdbfw_9769:
	movq	72(%rsp), %rcx
	movq	%r13, %xmm2
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_int64_double.part.44
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
	.p2align 4,,10
.Lhrdbfw_9779:
	movq	%r10, %rcx
	movq	%r11, %r8
	movq	%r13, %rdx
	movq	%r10, 64(%rsp)
	leaq	80(%rsp), %r9
	call	hrdbf_file_write_memo
	movq	64(%rsp), %r10
.Lhrdbfw_9777:
	cmpl	$6, %eax
	je	.Lhrdbfw_10021
	testl	%eax, %eax
	jne	.Lhrdbfw_10022
	movl	80(%rsp), %r8d
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	movq	72(%rsp), %rcx
	call	hrdbf_write_memo_ptr
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
.Lhrdbfw_9862:
	movq	%r10, 64(%rsp)
	xorl	%r9d, %r9d
.Lhrdbfw_9993:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	call	hrdbf_write_number_scaled
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
.Lhrdbfw_9865:
	cmpb	$4, %al
	movq	%r10, 64(%rsp)
	jne	.Lhrdbfw_9702
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_9995
.Lhrdbfw_10013:
	movl	%r15d, %eax
	movq	%r10, 64(%rsp)
	movzbl	%ah, %eax
	movl	%eax, %r9d
	jmp	.Lhrdbfw_9993
.Lhrdbfw_9864:
	movq	%r10, 64(%rsp)
	xorl	%r9d, %r9d
.Lhrdbfw_9994:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	call	hrdbf_write_int64_scaled.part.43
	movq	64(%rsp), %r10
	jmp	.Lhrdbfw_9739
.Lhrdbfw_10020:
	movl	%r15d, %eax
	movq	%r10, 64(%rsp)
	movzbl	%ah, %eax
	cmpl	$17, %eax
	movl	%eax, %r9d
	jbe	.Lhrdbfw_9994
	jmp	.Lhrdbfw_9715
.Lhrdbfw_10019:
	movq	(%rax), %r11
	xorl	%r8d, %r8d
	testq	%r11, %r11
	je	.Lhrdbfw_9712
	cmpq	$31, 8(%rax)
	movl	%r15d, %r8d
	jbe	.Lhrdbfw_9712
	movzbl	29(%r11), %eax
	movl	$437, %r8d
	cmpl	$1, %eax
	je	.Lhrdbfw_9712
	cmpl	$2, %eax
	movl	$850, %r8d
	je	.Lhrdbfw_9712
	cmpl	$3, %eax
	movl	$0, %r8d
	movl	$1252, %eax
	cmove	%eax, %r8d
.Lhrdbfw_9712:
	cmpl	%ecx, %ebx
	ja	.Lhrdbfw_9702
	imulq	$7902, %r12, %rax
	leal	-1(%rbx), %ecx
	leaq	4(%rcx,%rax), %rax
	salq	$4, %rax
	addq	%rsi, %rax
	cmpb	$67, 11(%rax)
	jne	.Lhrdbfw_9702
	movzbl	12(%rax), %eax
	cmpq	%rax, %rdx
	ja	.Lhrdbfw_9715
	cmpl	$437, %r9d
	je	.Lhrdbfw_9843
	cmpl	$850, %r9d
	je	.Lhrdbfw_9844
	leaq	hrdbf_cp1252(%rip), %r11
	cmpl	$1252, %r9d
	jne	.Lhrdbfw_9715
.Lhrdbfw_9716:
	leaq	hrdbf_cp437(%rip), %r9
	cmpl	$437, %r8d
	je	.Lhrdbfw_9833
	leaq	hrdbf_cp850(%rip), %r9
	cmpl	$850, %r8d
	je	.Lhrdbfw_9833
	cmpl	$1252, %r8d
	jne	.Lhrdbfw_9715
	leaq	hrdbf_cp1252(%rip), %r9
.Lhrdbfw_9833:
	testq	%r13, %r13
	jne	.Lhrdbfw_9861
	testq	%rdx, %rdx
	jne	.Lhrdbfw_9715
.Lhrdbfw_9861:
	leaq	0(%r13,%rdx), %rax
	movq	%rdi, 48(%rsp)
	movq	%rax, 64(%rsp)
	leaq	80(%rsp), %rax
	subq	%r13, %rax
	movq	%rax, 56(%rsp)
.Lhrdbfw_9719:
	testq	%rdx, %rdx
	movq	%r13, %rcx
	jne	.Lhrdbfw_9726
	jmp	.Lhrdbfw_9729
	.p2align 4,,10
.Lhrdbfw_9721:
	movzwl	%ax, %edi
.Lhrdbfw_9723:
	testl	%r15d, %r15d
	je	.Lhrdbfw_9725
	movq	56(%rsp), %rax
	movb	%dil, (%rax,%rcx)
.Lhrdbfw_9725:
	addq	$1, %rcx
	cmpq	%rcx, 64(%rsp)
	je	.Lhrdbfw_9729
.Lhrdbfw_9726:
	movzbl	(%rcx), %eax
	testb	%al, %al
	jns	.Lhrdbfw_9721
	movzwl	-256(%r11,%rax,2), %eax
	cmpw	$-1, %ax
	je	.Lhrdbfw_9715
	cmpw	$127, %ax
	movl	$128, %r8d
	ja	.Lhrdbfw_9722
	jmp	.Lhrdbfw_9721
	.p2align 4,,10
.Lhrdbfw_9724:
	addq	$1, %r8
	cmpq	$256, %r8
	je	.Lhrdbfw_9715
.Lhrdbfw_9722:
	cmpw	-256(%r9,%r8,2), %ax
	movl	%r8d, %edi
	jne	.Lhrdbfw_9724
	jmp	.Lhrdbfw_9723
.Lhrdbfw_9749:
	movq	%rcx, %r11
	subq	$457, %r8
	movabs	$737869762948382065, %rdx
	shrq	$4, %r11
	movq	%r11, %rax
	mulq	%rdx
	imulq	$400, %rdx, %rax
	movq	%rdx, %r11
	subq	%rax, %rcx
	jmp	.Lhrdbfw_9991
.Lhrdbfw_9691:
	leaq	.Lhrdbfw_C358(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10002:
	leaq	.Lhrdbfw_C251(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10000:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9729:
	subl	$1, %r15d
	jne	.Lhrdbfw_10023
	imulq	$7902, %r12, %rax
	movq	48(%rsp), %rdi
	leaq	80(%rsp), %r9
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	addq	%rsi, %rax
	movzwl	14(%rax), %ecx
	movzbl	12(%rax), %eax
	addq	72(%rsp), %rcx
	cmpq	%rdx, %rax
	cmovbe	%rax, %rdx
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.Lhrdbfw_9831
.Lhrdbfw_9730:
	movzbl	(%r9,%rax), %r8d
	movb	%r8b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_9730
.Lhrdbfw_9831:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	addq	%rsi, %rax
	movzbl	12(%rax), %r8d
	cmpq	%r8, %rdx
	jnb	.Lhrdbfw_9732
.Lhrdbfw_9731:
	movb	$32, (%rcx,%rdx)
	movzbl	12(%rax), %r8d
	addq	$1, %rdx
	cmpq	%r8, %rdx
	jb	.Lhrdbfw_9731
	jmp	.Lhrdbfw_9732
.Lhrdbfw_10023:
	movl	$1, %r15d
	jmp	.Lhrdbfw_9719
.Lhrdbfw_9844:
	leaq	hrdbf_cp850(%rip), %r11
	jmp	.Lhrdbfw_9716
.Lhrdbfw_9843:
	leaq	hrdbf_cp437(%rip), %r11
	jmp	.Lhrdbfw_9716
.Lhrdbfw_10016:
	cmpl	$437, %r15d
	je	.Lhrdbfw_9855
	cmpl	$850, %r15d
	je	.Lhrdbfw_9856
	leaq	hrdbf_cp1252(%rip), %rcx
	cmpl	$1252, %r15d
	jne	.Lhrdbfw_9782
.Lhrdbfw_9787:
	leaq	hrdbf_cp1252(%rip), %r15
.Lhrdbfw_9786:
	testq	%r13, %r13
	je	.Lhrdbfw_9782
	leaq	0(%r13,%r11), %rax
	movq	%rax, 48(%rsp)
	movq	56(%rsp), %rax
	subq	%r13, %rax
	movq	%rax, 40(%rsp)
.Lhrdbfw_9788:
	movq	%r13, %r8
	jmp	.Lhrdbfw_9795
.Lhrdbfw_9790:
	movzwl	%dx, %r9d
.Lhrdbfw_9792:
	movl	64(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_9794
	movq	40(%rsp), %rax
	movb	%r9b, (%rax,%r8)
.Lhrdbfw_9794:
	addq	$1, %r8
	cmpq	48(%rsp), %r8
	je	.Lhrdbfw_10024
.Lhrdbfw_9795:
	movzbl	(%r8), %edx
	testb	%dl, %dl
	jns	.Lhrdbfw_9790
	movzwl	-256(%rcx,%rdx,2), %edx
	cmpw	$-1, %dx
	je	.Lhrdbfw_9782
	cmpw	$127, %dx
	movl	$128, %eax
	ja	.Lhrdbfw_9791
	jmp	.Lhrdbfw_9790
	.p2align 4,,10
.Lhrdbfw_9793:
	addq	$1, %rax
	cmpq	$256, %rax
	je	.Lhrdbfw_9782
.Lhrdbfw_9791:
	cmpw	-256(%r15,%rax,2), %dx
	movl	%eax, %r9d
	jne	.Lhrdbfw_9793
	jmp	.Lhrdbfw_9792
.Lhrdbfw_10024:
	cmpl	$1, 64(%rsp)
	jne	.Lhrdbfw_10025
	movq	56(%rsp), %r15
	movq	%r10, %rcx
	movq	%r11, %r8
	movq	%r10, 56(%rsp)
	leaq	80(%rsp), %r9
	movq	%r15, %rdx
	call	hrdbf_file_write_memo
	movq	%r15, %rcx
	movl	%eax, 64(%rsp)
	call	hrdbf_transfer_release.isra.61
	movl	64(%rsp), %eax
	movq	56(%rsp), %r10
	jmp	.Lhrdbfw_9777
.Lhrdbfw_9856:
	leaq	hrdbf_cp850(%rip), %rcx
	jmp	.Lhrdbfw_9787
.Lhrdbfw_10015:
	cmpl	$437, %r15d
	je	.Lhrdbfw_9852
	cmpl	$850, %r15d
	je	.Lhrdbfw_9853
	cmpl	$1252, %r15d
	jne	.Lhrdbfw_9782
	leaq	hrdbf_cp850(%rip), %r15
	leaq	hrdbf_cp1252(%rip), %rcx
	jmp	.Lhrdbfw_9786
.Lhrdbfw_10014:
	cmpl	$437, %r15d
	je	.Lhrdbfw_9849
	cmpl	$850, %r15d
	je	.Lhrdbfw_9850
	leaq	hrdbf_cp1252(%rip), %rcx
	cmpl	$1252, %r15d
	jne	.Lhrdbfw_9782
.Lhrdbfw_9784:
	leaq	hrdbf_cp437(%rip), %r15
	jmp	.Lhrdbfw_9786
.Lhrdbfw_9853:
	leaq	hrdbf_cp850(%rip), %r15
	movq	%r15, %rcx
	jmp	.Lhrdbfw_9786
.Lhrdbfw_9852:
	leaq	hrdbf_cp850(%rip), %r15
	leaq	hrdbf_cp437(%rip), %rcx
	jmp	.Lhrdbfw_9786
.Lhrdbfw_9855:
	leaq	hrdbf_cp437(%rip), %rcx
	jmp	.Lhrdbfw_9787
.Lhrdbfw_10025:
	movl	$1, 64(%rsp)
	jmp	.Lhrdbfw_9788
.Lhrdbfw_9850:
	leaq	hrdbf_cp850(%rip), %rcx
	jmp	.Lhrdbfw_9784
.Lhrdbfw_9849:
	leaq	hrdbf_cp437(%rip), %rcx
	jmp	.Lhrdbfw_9784
.Lhrdbfw_9825:
	leaq	.Lhrdbfw_C369(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9781:
	leaq	.Lhrdbfw_C361(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10022:
	leaq	.Lhrdbfw_C364(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10021:
	leaq	.Lhrdbfw_C363(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10001:
	leaq	.Lhrdbfw_C152(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_9693:
	leaq	.Lhrdbfw_C359(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C371:

.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_delete
hrdbfw_app_delete:
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$40, %rsp
	call	hrdbf_app_require_flag_writable
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rcx
	addq	%rcx, %rbx
	movq	24(%rbx), %rsi
	movl	16(%rbx), %eax
	cmpq	%rax, %rsi
	jbe	.Lhrdbfw_10035
.Lhrdbfw_10026:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_10035:
	call	hrdbf_app_guard_record_layout
	movzwl	34(%rbx), %eax
	subq	$1, %rsi
	movq	%rbx, %rcx
	imulq	%rax, %rsi
	movzwl	32(%rbx), %eax
	addq	32960(%rbx), %rsi
	movb	$42, (%rsi,%rax)
	movq	24(%rbx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbfw_10036
	call	hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.Lhrdbfw_10026
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_rebuild_index
.Lhrdbfw_10036:
	leaq	.Lhrdbfw_C371(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C372:

.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_recall
hrdbfw_app_recall:
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$40, %rsp
	call	hrdbf_app_require_flag_writable
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rcx
	addq	%rcx, %rbx
	movq	24(%rbx), %rsi
	movl	16(%rbx), %eax
	cmpq	%rax, %rsi
	jbe	.Lhrdbfw_10046
.Lhrdbfw_10037:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.Lhrdbfw_10046:
	call	hrdbf_app_guard_record_layout
	movzwl	34(%rbx), %eax
	subq	$1, %rsi
	movq	%rbx, %rcx
	imulq	%rax, %rsi
	movzwl	32(%rbx), %eax
	addq	32960(%rbx), %rsi
	movb	$32, (%rsi,%rax)
	movq	24(%rbx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbfw_10047
	call	hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.Lhrdbfw_10037
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_rebuild_index
.Lhrdbfw_10047:
	leaq	.Lhrdbfw_C372(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_commit
hrdbfw_app_commit:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_10053
	movl	$1, %ecx
	jmp	hrdbf_app_commit_current
.Lhrdbfw_10053:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_commit_all
hrdbfw_app_commit_all:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	movl	hrdbf_wa_cur(%rip), %esi
	testl	%ebx, %ebx
	jne	.Lhrdbfw_10061
	.p2align 4,,10
.Lhrdbfw_10055:
	movl	%ebx, hrdbf_wa_cur(%rip)
	xorl	%ecx, %ecx
	addl	$1, %ebx
	call	hrdbf_app_commit_current
	cmpl	$8, %ebx
	jne	.Lhrdbfw_10055
	movl	%esi, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_10061:
	leaq	.Lhrdbfw_C169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C373:

.byte 104,98,99,58,32,68,66,70,32,101,120,112,111,114,116,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,105,110,99,111,109,112,108,101,116,101,32,110,101,119,32,112,97,116,104,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_copy_snapshot
hrdbfw_app_copy_snapshot:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_10127
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	leaq	hrdbf_wa_tab(%rip), %r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$2704, %rsp
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$126432, %rdi, %rbx
	addq	%r13, %rbx
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_10065
	movq	32960(%rbx), %rax
	testq	%rax, %rax
	je	.Lhrdbfw_10065
	movl	121876(%rbx), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbfw_10065
	cmpb	$3, (%rax)
	movl	%r8d, %esi
	movq	%rdx, %r15
	movq	%rcx, %r14
	jne	.Lhrdbfw_10066
	movzbl	28(%rax), %eax
	testb	$-2, %al
	jne	.Lhrdbfw_10066
	cmpq	$0, 48(%rbx)
	je	.Lhrdbfw_10067
	.p2align 4,,10
.Lhrdbfw_10066:
	movq	%rbx, %rcx
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	je	.Lhrdbfw_10065
.Lhrdbfw_10067:
	leaq	-5(%r15), %rax
	cmpq	$254, %rax
	ja	.Lhrdbfw_10065
	cmpb	$46, -4(%r14,%r15)
	leaq	-4(%r15), %r11
	jne	.Lhrdbfw_10065
	movzbl	-3(%r14,%r15), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.Lhrdbfw_10065
	movzbl	-2(%r14,%r15), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.Lhrdbfw_10065
	movzbl	-1(%r14,%r15), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.Lhrdbfw_10065
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_10071:
	movzbl	(%r14,%rax), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_10065
	movb	%dl, 64(%rsp,%rax)
	leaq	64(%rsp), %r10
	addq	$1, %rax
	cmpq	%rax, %r15
	jne	.Lhrdbfw_10071
	movb	$0, 64(%rsp,%r15)
	leaq	1120(%rsp), %r15
	movq	%r10, %rcx
	movq	%r15, %rdx
	movq	%r11, 40(%rsp)
	movq	%r10, 48(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_10065
	imulq	$126432, %rdi, %rdx
	addq	%r13, %rdx
	movzwl	34(%rdx), %r9d
	movl	16(%rdx), %eax
	movzwl	32(%rdx), %ecx
	imulq	%r9, %rax
	addq	%rcx, %rax
	cmpq	%rax, 32968(%rdx)
	setb	%r9b
	cmpq	$1073741823, %rax
	seta	%dl
	orb	%dl, %r9b
	jne	.Lhrdbfw_10065
	cmpw	$32, %cx
	jbe	.Lhrdbfw_10065
	addq	$1, %rax
	testl	%esi, %esi
	movq	48(%rsp), %r10
	movq	%rax, 56(%rsp)
	movq	40(%rsp), %r11
	je	.Lhrdbfw_10073
	leaq	1(%rcx), %rax
	movq	%rax, 56(%rsp)
.Lhrdbfw_10073:
	xorl	%ecx, %ecx
	movq	%r10, 40(%rsp)
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	%r11, 48(%rsp)
	movq	56(%rsp), %rdx
	call VirtualAlloc
	testq	%rax, %rax
	movq	%rax, %r14
	je	.Lhrdbfw_10065
	movq	56(%rsp), %r8
	movq	48(%rsp), %r11
	movq	40(%rsp), %r10
	subq	$1, %r8
	je	.Lhrdbfw_10074
	imulq	$126432, %rdi, %rcx
	xorl	%eax, %eax
	addq	%r13, %rcx
.Lhrdbfw_10075:
	movq	32960(%rcx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	%r8, %rax
	jne	.Lhrdbfw_10075
.Lhrdbfw_10074:
	testl	%esi, %esi
	je	.Lhrdbfw_10076
	movl	$0, 4(%r14)
.Lhrdbfw_10076:
	imulq	$126432, %rdi, %rdi
	movb	$0, 28(%r14)
	movb	$26, (%r14,%r8)
	cmpq	$0, 48(%r13,%rdi)
	je	.Lhrdbfw_10077
	leaq	608(%rsp), %rdx
	movl	$64, %ecx
	xorl	%eax, %eax
	movq	32976(%rbx), %r15
	movq	%rdx, %rdi
	movq	32984(%rbx), %rbx
	rep stosq
	leaq	336(%rsp), %r8
	jmp	.Lhrdbfw_10078
.Lhrdbfw_10091:
	movq	%rcx, %rax
.Lhrdbfw_10078:
	movzbl	(%r10,%rax), %ecx
	movb	%cl, (%r8,%rax)
	leaq	1(%rax), %rcx
	cmpq	%rcx, %r11
	ja	.Lhrdbfw_10091
	movb	$46, 336(%rsp,%rcx)
	leaq	2(%rax), %r9
	leaq	4(%rax), %r11
	leaq	5(%rax), %rcx
	addq	$3, %rax
	cmpb	$-11, (%r14)
	je	.Lhrdbfw_10128
	movb	$100, 336(%rsp,%r9)
	testl	%esi, %esi
	movb	$98, 336(%rsp,%rax)
	movb	$116, 336(%rsp,%r11)
	movb	$0, 336(%rsp,%rcx)
	je	.Lhrdbfw_10081
	movb	$1, 608(%rsp)
	movl	$512, %ebx
	movq	%rdx, %r15
	movb	$2, 613(%rsp)
.Lhrdbfw_10081:
	leaq	1648(%rsp), %rsi
	movq	%r10, %rcx
	movq	%r8, 48(%rsp)
	movq	%rsi, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_10087
	movq	48(%rsp), %r8
	leaq	2176(%rsp), %rdi
	movq	%rdi, %rdx
	movq	%r8, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_10087
	movl	%ebx, %r8d
	movq	%r15, %rdx
	movq	%rdi, %rcx
	call	hrdbfw_create_new
	cmpl	$1, %eax
	movl	%eax, %r12d
	je	.Lhrdbfw_10129
.Lhrdbfw_10087:
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%r14, %rcx
	call VirtualFree
	testl	%r12d, %r12d
	js	.Lhrdbfw_10130
.Lhrdbfw_10088:
	xorl	%eax, %eax
	subl	$1, %r12d
	sete	%al
	jmp	.Lhrdbfw_10062
	.p2align 4,,10
.Lhrdbfw_10065:
	xorl	%eax, %eax
.Lhrdbfw_10062:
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
.Lhrdbfw_10127:
	xorl	%eax, %eax
	ret
.Lhrdbfw_10077:
	movl	56(%rsp), %r8d
	movq	%r14, %rdx
	movq	%r15, %rcx
	call	hrdbfw_create_new
	movl	%eax, %r12d
	jmp	.Lhrdbfw_10087
.Lhrdbfw_10128:
	movb	$102, 336(%rsp,%r9)
	testl	%esi, %esi
	movb	$112, 336(%rsp,%rax)
	movb	$116, 336(%rsp,%r11)
	movb	$0, 336(%rsp,%rcx)
	je	.Lhrdbfw_10081
	movb	$8, 611(%rsp)
	movl	$512, %ebx
	movq	%rdx, %r15
	movb	$64, 615(%rsp)
	jmp	.Lhrdbfw_10081
.Lhrdbfw_10130:
	leaq	.Lhrdbfw_C373(%rip), %rcx
	call	hrdbf_app_write
	jmp	.Lhrdbfw_10088
.Lhrdbfw_10129:
	movl	56(%rsp), %r8d
	movq	%r14, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_create_new
	cmpl	$1, %eax
	movl	%eax, %r12d
	je	.Lhrdbfw_10087
	movq	%rdi, %rcx
	call DeleteFileW
	testl	%eax, %eax
	movl	$-1, %eax
	cmove	%eax, %r12d
	jmp	.Lhrdbfw_10087
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C374:

.byte 104,98,99,58,32,67,79,80,89,32,84,79,32,68,69,76,73,77,73,84,69,68,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,32,97,110,100,32,110,101,119,32,67,83,86,47,84,88,84,32,112,97,116,104,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_export_csv
hrdbfw_app_export_csv:
	pushq	%rbx
	xorl	%r9d, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_export_text_impl
	testq	%rax, %rax
	jne	.Lhrdbfw_10131
	testl	%ebx, %ebx
	jne	.Lhrdbfw_10140
.Lhrdbfw_10131:
	addq	$48, %rsp
	popq	%rbx
	ret
.Lhrdbfw_10140:
	leaq	.Lhrdbfw_C374(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C375:

.byte 104,98,99,58,32,67,79,80,89,32,84,79,32,83,68,70,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,32,97,110,100,32,110,101,119,32,83,68,70,47,84,88,84,32,112,97,116,104,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_export_sdf
hrdbfw_app_export_sdf:
	pushq	%rbx
	movl	$1, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_export_text_impl
	testq	%rax, %rax
	jne	.Lhrdbfw_10141
	testl	%ebx, %ebx
	jne	.Lhrdbfw_10150
.Lhrdbfw_10141:
	addq	$48, %rsp
	popq	%rbx
	ret
.Lhrdbfw_10150:
	leaq	.Lhrdbfw_C375(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C376:

.byte 104,98,99,58,32,115,99,111,112,101,100,32,67,79,80,89,32,84,79,32,114,101,106,101,99,116,101,100,32,40,105,110,118,97,108,105,100,32,102,105,101,108,100,115,44,32,115,99,111,112,101,44,32,112,97,116,104,32,111,114,32,118,105,101,119,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_export_text_scope
hrdbfw_app_export_text_scope:
	subq	$56, %rsp
	testq	%r8, %r8
	je	.Lhrdbfw_10152
	movq	%r8, 32(%rsp)
	movl	48(%r8), %r9d
	movl	$1, %r8d
	call	hrdbf_app_export_text_impl
	testq	%rax, %rax
	je	.Lhrdbfw_10152
	movl	$1, %eax
	addq	$56, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_10152:
	leaq	.Lhrdbfw_C376(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C377:

.byte 104,98,99,58,32,65,80,80,69,78,68,32,70,82,79,77,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,99,111,109,112,97,116,105,98,108,101,32,68,66,70,32,119,105,116,104,32,101,120,99,108,117,115,105,118,101,32,100,101,115,116,105,110,97,116,105,111,110,32,97,110,100,32,109,97,105,110,116,97,105,110,101,100,32,105,110,100,101,120,101,115,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_append_from
hrdbfw_app_append_from:
	pushq	%rbx
	movl	%r8d, %ebx
	subq	$32, %rsp
	call	hrdbf_app_append_from_impl
	testq	%rax, %rax
	jne	.Lhrdbfw_10161
	testl	%ebx, %ebx
	jne	.Lhrdbfw_10170
.Lhrdbfw_10161:
	addq	$32, %rsp
	popq	%rbx
	ret
.Lhrdbfw_10170:
	leaq	.Lhrdbfw_C377(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C378:

.byte 104,98,99,58,32,65,80,80,69,78,68,32,70,82,79,77,32,68,69,76,73,77,73,84,69,68,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,118,97,108,105,100,32,67,83,86,47,84,88,84,32,97,110,100,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,117,110,105,110,100,101,120,101,100,32,68,66,70,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_import_csv
hrdbfw_app_import_csv:
	pushq	%rbx
	xorl	%r9d, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_import_text_impl
	testq	%rax, %rax
	jne	.Lhrdbfw_10171
	testl	%ebx, %ebx
	jne	.Lhrdbfw_10180
.Lhrdbfw_10171:
	addq	$48, %rsp
	popq	%rbx
	ret
.Lhrdbfw_10180:
	leaq	.Lhrdbfw_C378(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C379:

.byte 104,98,99,58,32,65,80,80,69,78,68,32,70,82,79,77,32,83,68,70,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,118,97,108,105,100,32,83,68,70,47,84,88,84,32,97,110,100,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,117,110,105,110,100,101,120,101,100,32,68,66,70,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_import_sdf
hrdbfw_app_import_sdf:
	pushq	%rbx
	movl	$1, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_import_text_impl
	testq	%rax, %rax
	jne	.Lhrdbfw_10181
	testl	%ebx, %ebx
	jne	.Lhrdbfw_10190
.Lhrdbfw_10181:
	addq	$48, %rsp
	popq	%rbx
	ret
.Lhrdbfw_10190:
	leaq	.Lhrdbfw_C379(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C380:

.byte 104,98,99,58,32,115,99,111,112,101,100,32,65,80,80,69,78,68,32,70,82,79,77,32,114,101,106,101,99,116,101,100,32,40,105,110,118,97,108,105,100,32,102,105,101,108,100,115,44,32,115,99,111,112,101,44,32,105,110,112,117,116,32,111,114,32,100,101,115,116,105,110,97,116,105,111,110,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_import_text_scope
hrdbfw_app_import_text_scope:
	subq	$56, %rsp
	testq	%r8, %r8
	je	.Lhrdbfw_10192
	movq	%r8, 32(%rsp)
	movl	48(%r8), %r9d
	movl	$1, %r8d
	call	hrdbf_app_import_text_impl
	testq	%rax, %rax
	je	.Lhrdbfw_10192
	movl	$1, %eax
	addq	$56, %rsp
	ret
	.p2align 4,,10
.Lhrdbfw_10192:
	leaq	.Lhrdbfw_C380(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C381:

.byte 104,98,99,58,32,83,79,82,84,32,84,79,32,114,101,106,101,99,116,101,100,32,40,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,44,32,102,105,101,108,100,32,107,101,121,115,32,97,110,100,32,110,101,119,32,68,66,70,32,112,97,116,104,32,114,101,113,117,105,114,101,100,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_sort_to
hrdbfw_app_sort_to:
	subq	$56, %rsp
	movl	$0, 32(%rsp)
	call	hrdbf_sort_total_impl
	testq	%rax, %rax
	jne	.Lhrdbfw_10201
	movl	96(%rsp), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_10210
.Lhrdbfw_10201:
	addq	$56, %rsp
	ret
.Lhrdbfw_10210:
	leaq	.Lhrdbfw_C381(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C382:

.byte 104,98,99,58,32,84,79,84,65,76,32,84,79,32,114,101,106,101,99,116,101,100,32,40,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,44,32,107,101,121,32,97,110,100,32,110,117,109,101,114,105,99,32,70,73,69,76,68,83,44,32,110,111,110,45,111,118,101,114,102,108,111,119,105,110,103,32,115,117,109,32,97,110,100,32,110,101,119,32,68,66,70,32,112,97,116,104,32,114,101,113,117,105,114,101,100,41,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_total_to
hrdbfw_app_total_to:
	subq	$56, %rsp
	movl	$1, 32(%rsp)
	call	hrdbf_sort_total_impl
	testq	%rax, %rax
	jne	.Lhrdbfw_10211
	movl	96(%rsp), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_10220
.Lhrdbfw_10211:
	addq	$56, %rsp
	ret
.Lhrdbfw_10220:
	leaq	.Lhrdbfw_C382(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_pack
hrdbfw_app_pack:
	xorl	%ecx, %ecx
	jmp	hrdbf_app_compact
	.p2align 4,,15
	.globl	hrdbfw_app_zap
hrdbfw_app_zap:
	movl	$1, %ecx
	jmp	hrdbf_app_compact
	.p2align 4,,15
	.globl	hrdbfw_app_reindex
hrdbfw_app_reindex:
	subq	$40, %rsp
	call	hrdbf_app_maintenance_guard
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$126432, %rcx, %rcx
	addq	%rax, %rcx
	call	hrdbf_app_maintenance_rebuild
	addq	$40, %rsp
	jmp	hrdbf_app_maintenance_publish
	.p2align 4,,15
	.globl	hrdbfw_app_set_name
hrdbfw_app_set_name:
	pushq	%r12
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	movq	%r9, %rsi
	pushq	%rbx
	movq	%r8, %rbx
	subq	$32, %rsp
	call	hrdbf_app_require_writable
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$126432, %rax, %rdx
	movzwl	36(%r8,%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_10226
	imulq	$7902, %rax, %rax
	xorl	%r12d, %r12d
	addq	$4, %rax
	salq	$4, %rax
	addq	%rax, %r8
	.p2align 4,,10
.Lhrdbfw_10236:
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_10227:
	cmpb	$0, (%r8,%rax)
	je	.Lhrdbfw_10228
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_10227
.Lhrdbfw_10228:
	cmpq	%rbp, %rax
	je	.Lhrdbfw_10249
.Lhrdbfw_10230:
	addl	$1, %r12d
	addq	$16, %r8
	cmpl	%r12d, %ecx
	jne	.Lhrdbfw_10236
.Lhrdbfw_10226:
	movq	%rbp, %rdx
	movq	%rdi, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
.Lhrdbfw_10249:
	testq	%rbp, %rbp
	je	.Lhrdbfw_10231
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_10235
	.p2align 4,,10
.Lhrdbfw_10250:
	addq	$1, %r11
	cmpq	%r11, %rbp
	je	.Lhrdbfw_10231
.Lhrdbfw_10235:
	movzbl	(%rdi,%r11), %eax
	movzbl	(%r8,%r11), %r10d
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	leal	-97(%r10), %r9d
	cmovb	%edx, %eax
	cmpb	$26, %r9b
	leal	-32(%r10), %edx
	cmovb	%edx, %r10d
	cmpb	%al, %r10b
	je	.Lhrdbfw_10250
	cmpq	%r11, %rbp
	jne	.Lhrdbfw_10230
.Lhrdbfw_10231:
	addq	$32, %rsp
	movl	%r12d, %ecx
	movq	%rsi, %r8
	movq	%rbx, %rdx
	popq	%rbx
	addq	$1, %rcx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbfw_app_fieldput
	.p2align 4,,15
	.globl	hrdbfw_app_append
hrdbfw_app_append:
	xorl	%ecx, %ecx
	jmp	hrdbf_app_append_impl
	.p2align 4,,15
	.globl	hrdbfw_app_try_append
hrdbfw_app_try_append:
	subq	$40, %rsp
	movl	$1, %ecx
	call	hrdbf_app_append_impl
	testq	%rax, %rax
	setne	%al
	addq	$40, %rsp
	movzbl	%al, %eax
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C383:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,114,101,110,100,101,114,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_render
hrdbfw_app_render:
	pushq	%rbp
	movq	%r8, %rax
	movl	$256, %r8d
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$64, %rsp
	movq	%rcx, 32(%rsp)
	leaq	56(%rsp), %r9
	movq	%rdx, 40(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rax, %rdx
	movq	$0, 56(%rsp)
	call	hrv_render
	testl	%eax, %eax
	jne	.Lhrdbfw_10257
	movq	56(%rsp), %rax
	leave
	ret
.Lhrdbfw_10257:
	leaq	.Lhrdbfw_C383(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C384:

.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbfw_C385:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_integer
hrdbfw_app_integer:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$64, %rsp
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	leaq	56(%rsp), %rdx
	call	hrv_i64
	cmpl	$2, %eax
	je	.Lhrdbfw_10262
	testl	%eax, %eax
	jne	.Lhrdbfw_10263
	movq	56(%rsp), %rax
	leave
	ret
.Lhrdbfw_10262:
	leaq	.Lhrdbfw_C384(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10263:
	leaq	.Lhrdbfw_C385(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C386:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,111,109,112,97,114,105,115,111,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.text
	.p2align 4,,15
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
	jne	.Lhrdbfw_10267
	movslq	76(%rsp), %rax
	leave
	ret
.Lhrdbfw_10267:
	leaq	.Lhrdbfw_C386(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C387:

.byte 104,98,99,58,32,68,66,70,32,105,110,118,97,108,105,100,32,68,97,116,101,32,99,111,109,112,97,114,105,115,111,110,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_compare
hrdbfw_app_compare:
	pushq	%rbp
	movq	%rdx, %r11
	movq	%rsp, %rbp
	pushq	%rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	cmpb	$11, %cl
	jne	.Lhrdbfw_10269
	cmpb	$11, %r8b
	je	.Lhrdbfw_10276
.Lhrdbfw_10269:
	movq	%rcx, 48(%rsp)
	leaq	32(%rsp), %rdx
	movq	%r8, 32(%rsp)
	leaq	48(%rsp), %rcx
	leaq	72(%rsp), %r8
	movq	%r11, 56(%rsp)
	movq	%r9, 40(%rsp)
	call	hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbfw_10277
	movq	72(%rsp), %rax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_10276:
	leaq	48(%rsp), %rbx
	movq	%rcx, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r9, 40(%rbp)
	movq	%r8, 32(%rbp)
	movq	%rdx, 56(%rsp)
	call	hrv_validate
	movq	32(%rbp), %r8
	testl	%eax, %eax
	movq	40(%rbp), %r9
	jne	.Lhrdbfw_10271
	movq	%rbx, %rcx
	movq	%r8, 48(%rsp)
	movq	%r9, 56(%rsp)
	movq	%r9, 40(%rbp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_10271
	movq	40(%rbp), %r9
	xorl	%eax, %eax
	movq	$-1, %rdx
	movq	-8(%rbp), %rbx
	leave
	cmpq	%r9, %r11
	seta	%al
	cmovb	%rdx, %rax
	ret
.Lhrdbfw_10277:
	leaq	.Lhrdbfw_C386(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10271:
	leaq	.Lhrdbfw_C387(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C388:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,69,109,112,116,121,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_empty
hrdbfw_app_empty:
	movzbl	%cl, %eax
	leal	-2(%rax), %r8d
	andl	$-3, %r8d
	jne	.Lhrdbfw_10279
	movq	-8(%rdx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_10288
	movzbl	(%rdx), %r9d
	xorl	%eax, %eax
	cmpb	$32, %r9b
	ja	.Lhrdbfw_10297
	movabs	$4294977024, %r8
	btq	%r9, %r8
	jnc	.Lhrdbfw_10297
	leaq	1(%rdx), %rax
	addq	%rcx, %rdx
	.p2align 4,,10
.Lhrdbfw_10281:
	cmpq	%rdx, %rax
	je	.Lhrdbfw_10288
	movzbl	(%rax), %ecx
	cmpb	$32, %cl
	ja	.Lhrdbfw_10294
	addq	$1, %rax
	btq	%rcx, %r8
	jc	.Lhrdbfw_10281
.Lhrdbfw_10294:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_10279:
	cmpl	$8, %eax
	je	.Lhrdbfw_10300
	cmpl	$5, %eax
	je	.Lhrdbfw_10301
	cmpl	$7, %eax
	je	.Lhrdbfw_10294
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$64, %rsp
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	leaq	60(%rsp), %rdx
	call	hrv_empty
	testl	%eax, %eax
	jne	.Lhrdbfw_10302
	movslq	60(%rsp), %rax
	leave
	ret
	.p2align 4,,10
.Lhrdbfw_10288:
	movl	$1, %eax
	ret
	.p2align 4,,10
.Lhrdbfw_10297:
	ret
	.p2align 4,,10
.Lhrdbfw_10300:
	testq	%rdx, %rdx
	movl	$1, %eax
	je	.Lhrdbfw_10297
	xorl	%eax, %eax
	cmpq	$0, -8(%rdx)
	sete	%al
	ret
	.p2align 4,,10
.Lhrdbfw_10301:
	testq	%rcx, %rcx
	js	.Lhrdbfw_10303
.Lhrdbfw_10286:
	movq	%rdx, %xmm0
	pxor	%xmm1, %xmm1
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	%xmm1, %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.Lhrdbfw_10303:
	movq	(%rdx), %rdx
	jmp	.Lhrdbfw_10286
.Lhrdbfw_10302:
	leaq	.Lhrdbfw_C388(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C389:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbfw_C390:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
.Lhrdbfw_C391:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_arith
hrdbfw_app_arith:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	%rcx, %rbx
	movq	%rdx, %rcx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	48(%rbp), %rax
	movq	%r8, 48(%rsp)
	leaq	48(%rsp), %rdx
	movq	%r9, 56(%rsp)
	leaq	32(%rsp), %r8
	leaq	64(%rsp), %r9
	movq	%rax, 32(%rsp)
	movq	56(%rbp), %rax
	movq	%rax, 40(%rsp)
	call	hrv_arith
	cmpl	$5, %eax
	je	.Lhrdbfw_10309
	cmpl	$1, %eax
	je	.Lhrdbfw_10310
	testl	%eax, %eax
	jne	.Lhrdbfw_10311
	movdqa	64(%rsp), %xmm0
	movq	%rbx, %rax
	movups	%xmm0, (%rbx)
	movq	-8(%rbp), %rbx
	leave
	ret
.Lhrdbfw_10309:
	leaq	.Lhrdbfw_C389(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10311:
	leaq	.Lhrdbfw_C391(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_10310:
	leaq	.Lhrdbfw_C390(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C392:

.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_unsupported
hrdbfw_app_unsupported:
	leaq	.Lhrdbfw_C392(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_fieldpos
hrdbfw_app_fieldpos:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %rax, %r8
	addq	%r9, %r8
	cmpb	$0, 40(%r8)
	je	.Lhrdbfw_10328
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzwl	36(%r8), %edi
	testl	%edi, %edi
	je	.Lhrdbfw_10329
	imulq	$7902, %rax, %r11
	xorl	%ebp, %ebp
	addq	$4, %r11
	salq	$4, %r11
	addq	%r9, %r11
	.p2align 4,,10
.Lhrdbfw_10327:
	xorl	%eax, %eax
	.p2align 4,,10
.Lhrdbfw_10316:
	cmpb	$0, (%r11,%rax)
	je	.Lhrdbfw_10336
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_10316
	cmpq	$11, %rdx
	movq	%rdx, %rax
	je	.Lhrdbfw_10320
.Lhrdbfw_10319:
	addl	$1, %ebp
	addq	$16, %r11
	cmpl	%ebp, %edi
	jne	.Lhrdbfw_10327
.Lhrdbfw_10329:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.Lhrdbfw_10336:
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_10319
	testq	%rdx, %rdx
	je	.Lhrdbfw_10326
.Lhrdbfw_10320:
	xorl	%r10d, %r10d
	jmp	.Lhrdbfw_10321
	.p2align 4,,10
.Lhrdbfw_10325:
	addq	$1, %r10
	cmpq	%rax, %r10
	jnb	.Lhrdbfw_10322
.Lhrdbfw_10321:
	movzbl	(%r11,%r10), %r8d
	leal	-97(%r8), %ebx
	leal	-32(%r8), %r9d
	cmpb	$26, %bl
	cmovb	%r9d, %r8d
	movzbl	(%rcx,%r10), %r9d
	leal	-97(%r9), %esi
	leal	-32(%r9), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r9d
	cmpb	%r8b, %r9b
	je	.Lhrdbfw_10325
.Lhrdbfw_10322:
	cmpq	%r10, %rax
	jne	.Lhrdbfw_10319
.Lhrdbfw_10326:
	movl	%ebp, %eax
	popq	%rbx
	addq	$1, %rax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
.Lhrdbfw_10328:
	movq	$-1, %rax
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_metadata
hrdbfw_app_metadata:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	leaq	32(%rsp), %rcx
	call	hrdbf_app_fieldmeta
	movq	32(%rsp), %rax
	movq	%rax, (%rbx)
	movq	40(%rsp), %rax
	movq	%rax, 8(%rbx)
	movq	-8(%rbp), %rbx
	leave
	ret
	.section .rdata,"dr"
	.align 16
hrdbfw_local_CSWTCH.1663:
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
hrdbf_metadata_empty.94945:
	.space 1
	.align 32
hrdbfw_local_days.1950:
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
hrdbfw_local_days.1810:
	.byte	31
	.byte	28
	.byte	31
	.byte	30
	.byte	31
	.byte	30
	.byte	31
	.byte	31
	.byte	30
	.byte	31
	.byte	30
	.byte	31

.bss
.balign 32
hrdbf_import_source:
.zero 34208
.text

.bss
.balign 32
hrdbf_maintenance_view:
.zero 32960
.text
	.align 32
hrdbf_app_pre_field:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,110,111,116,32,102,111,117,110,100,32,105,110,32,116,104,101,32,111,112,101,110,32,97,114,101,97,58,32,0
hrdbf_app_vt_t:
	.byte	84
hrdbf_app_vt_n:
	.byte	78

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
hrdbf_neterr:
.zero 4
.text

.bss
.balign 32
hrdbf_app_data_stem:
.zero 2080
.text

.bss
.balign 32
hrdbf_app_struct_path:
.zero 2080
.text

.bss
.balign 4
hrdbf_callback_mode:
.zero 4
.text

.bss
.balign 4
hrdbf_default_cdx:
.zero 4
.text

.bss
.balign 4
hrdbf_wa_cur:
.zero 4
.text

.bss
.balign 32
hrdbf_wa_tab:
.zero 1011456
.text
	.align 32
hrdbf_es1_ranks:
	.byte	0
	.byte	1
	.byte	2
	.byte	3
	.byte	4
	.byte	5
	.byte	6
	.byte	7
	.byte	8
	.byte	9
	.byte	10
	.byte	11
	.byte	12
	.byte	13
	.byte	14
	.byte	15
	.byte	16
	.byte	17
	.byte	18
	.byte	19
	.byte	20
	.byte	21
	.byte	22
	.byte	23
	.byte	24
	.byte	25
	.byte	26
	.byte	27
	.byte	28
	.byte	29
	.byte	30
	.byte	31
	.byte	32
	.byte	33
	.byte	34
	.byte	35
	.byte	36
	.byte	37
	.byte	38
	.byte	39
	.byte	40
	.byte	41
	.byte	42
	.byte	43
	.byte	44
	.byte	45
	.byte	46
	.byte	47
	.byte	48
	.byte	49
	.byte	50
	.byte	51
	.byte	52
	.byte	53
	.byte	54
	.byte	55
	.byte	56
	.byte	57
	.byte	58
	.byte	59
	.byte	60
	.byte	61
	.byte	62
	.byte	63
	.byte	64
	.byte	71
	.byte	72
	.byte	73
	.byte	74
	.byte	75
	.byte	76
	.byte	77
	.byte	78
	.byte	79
	.byte	80
	.byte	81
	.byte	82
	.byte	83
	.byte	84
	.byte	86
	.byte	87
	.byte	88
	.byte	89
	.byte	90
	.byte	91
	.byte	92
	.byte	93
	.byte	94
	.byte	95
	.byte	96
	.byte	97
	.byte	65
	.byte	66
	.byte	67
	.byte	68
	.byte	69
	.byte	70
	.byte	71
	.byte	72
	.byte	73
	.byte	74
	.byte	75
	.byte	76
	.byte	77
	.byte	78
	.byte	79
	.byte	80
	.byte	81
	.byte	82
	.byte	83
	.byte	84
	.byte	86
	.byte	87
	.byte	88
	.byte	89
	.byte	90
	.byte	91
	.byte	92
	.byte	93
	.byte	94
	.byte	95
	.byte	96
	.byte	97
	.byte	98
	.byte	99
	.byte	100
	.byte	101
	.byte	102
	.byte	124
	.byte	92
	.byte	75
	.byte	-128
	.byte	-127
	.byte	127
	.byte	-126
	.byte	-124
	.byte	-122
	.byte	-121
	.byte	-123
	.byte	-118
	.byte	-119
	.byte	-120
	.byte	121
	.byte	122
	.byte	75
	.byte	-125
	.byte	123
	.byte	-116
	.byte	-115
	.byte	-117
	.byte	-112
	.byte	-113
	.byte	-111
	.byte	125
	.byte	92
	.byte	105
	.byte	106
	.byte	107
	.byte	-96
	.byte	-110
	.byte	71
	.byte	79
	.byte	86
	.byte	92
	.byte	85
	.byte	85
	.byte	108
	.byte	116
	.byte	120
	.byte	-87
	.byte	110
	.byte	119
	.byte	118
	.byte	104
	.byte	109
	.byte	117
	.byte	-39
	.byte	-38
	.byte	-37
	.byte	-83
	.byte	-77
	.byte	-56
	.byte	-55
	.byte	-67
	.byte	-68
	.byte	-54
	.byte	-72
	.byte	-66
	.byte	-60
	.byte	-61
	.byte	-62
	.byte	-81
	.byte	-80
	.byte	-75
	.byte	-76
	.byte	-78
	.byte	-84
	.byte	-74
	.byte	-59
	.byte	-58
	.byte	-63
	.byte	-69
	.byte	-48
	.byte	-51
	.byte	-57
	.byte	-73
	.byte	-45
	.byte	-50
	.byte	-49
	.byte	-53
	.byte	-52
	.byte	-64
	.byte	-65
	.byte	-71
	.byte	-70
	.byte	-46
	.byte	-47
	.byte	-79
	.byte	-82
	.byte	-42
	.byte	-43
	.byte	-41
	.byte	-40
	.byte	-44
	.byte	-104
	.byte	126
	.byte	-109
	.byte	-101
	.byte	-107
	.byte	-100
	.byte	114
	.byte	-99
	.byte	-106
	.byte	-108
	.byte	-105
	.byte	-103
	.byte	-93
	.byte	-98
	.byte	-102
	.byte	-92
	.byte	-90
	.byte	112
	.byte	-88
	.byte	-89
	.byte	-86
	.byte	-85
	.byte	-114
	.byte	-91
	.byte	111
	.byte	-95
	.byte	115
	.byte	-94
	.byte	-97
	.byte	113
	.byte	-36
	.byte	103
	.byte	0
	.byte	1
	.byte	2
	.byte	3
	.byte	4
	.byte	5
	.byte	6
	.byte	7
	.byte	8
	.byte	9
	.byte	10
	.byte	11
	.byte	12
	.byte	13
	.byte	14
	.byte	15
	.byte	16
	.byte	17
	.byte	18
	.byte	19
	.byte	20
	.byte	21
	.byte	22
	.byte	23
	.byte	24
	.byte	25
	.byte	26
	.byte	27
	.byte	28
	.byte	29
	.byte	30
	.byte	31
	.byte	32
	.byte	33
	.byte	34
	.byte	35
	.byte	36
	.byte	37
	.byte	38
	.byte	39
	.byte	40
	.byte	41
	.byte	42
	.byte	43
	.byte	44
	.byte	45
	.byte	46
	.byte	47
	.byte	48
	.byte	49
	.byte	50
	.byte	51
	.byte	52
	.byte	53
	.byte	54
	.byte	55
	.byte	56
	.byte	57
	.byte	58
	.byte	59
	.byte	60
	.byte	61
	.byte	62
	.byte	63
	.byte	64
	.byte	71
	.byte	72
	.byte	73
	.byte	74
	.byte	75
	.byte	76
	.byte	77
	.byte	78
	.byte	79
	.byte	80
	.byte	81
	.byte	82
	.byte	83
	.byte	84
	.byte	86
	.byte	87
	.byte	88
	.byte	89
	.byte	90
	.byte	91
	.byte	92
	.byte	93
	.byte	94
	.byte	95
	.byte	96
	.byte	97
	.byte	65
	.byte	66
	.byte	67
	.byte	68
	.byte	69
	.byte	70
	.byte	71
	.byte	72
	.byte	73
	.byte	74
	.byte	75
	.byte	76
	.byte	77
	.byte	78
	.byte	79
	.byte	80
	.byte	81
	.byte	82
	.byte	83
	.byte	84
	.byte	86
	.byte	87
	.byte	88
	.byte	89
	.byte	90
	.byte	91
	.byte	92
	.byte	93
	.byte	94
	.byte	95
	.byte	96
	.byte	97
	.byte	98
	.byte	99
	.byte	100
	.byte	101
	.byte	102
	.byte	-115
	.byte	92
	.byte	75
	.byte	-95
	.byte	-93
	.byte	-96
	.byte	-92
	.byte	-90
	.byte	-88
	.byte	-87
	.byte	-89
	.byte	-84
	.byte	-85
	.byte	-86
	.byte	-118
	.byte	-117
	.byte	75
	.byte	-91
	.byte	-116
	.byte	-81
	.byte	-79
	.byte	-82
	.byte	-75
	.byte	-76
	.byte	-72
	.byte	-104
	.byte	92
	.byte	-77
	.byte	106
	.byte	-102
	.byte	-103
	.byte	-70
	.byte	71
	.byte	79
	.byte	86
	.byte	92
	.byte	85
	.byte	85
	.byte	113
	.byte	-127
	.byte	-122
	.byte	117
	.byte	115
	.byte	-124
	.byte	-125
	.byte	104
	.byte	114
	.byte	-126
	.byte	-43
	.byte	-42
	.byte	-41
	.byte	-67
	.byte	-61
	.byte	71
	.byte	-120
	.byte	-121
	.byte	112
	.byte	-50
	.byte	-56
	.byte	-54
	.byte	-52
	.byte	105
	.byte	108
	.byte	-65
	.byte	-64
	.byte	-59
	.byte	-60
	.byte	-62
	.byte	-68
	.byte	-58
	.byte	-94
	.byte	-119
	.byte	-53
	.byte	-55
	.byte	-48
	.byte	-49
	.byte	-51
	.byte	-57
	.byte	-47
	.byte	107
	.byte	-83
	.byte	-108
	.byte	-113
	.byte	-112
	.byte	-114
	.byte	-71
	.byte	79
	.byte	-110
	.byte	-109
	.byte	-63
	.byte	-66
	.byte	-44
	.byte	-45
	.byte	109
	.byte	-111
	.byte	-46
	.byte	86
	.byte	-97
	.byte	-106
	.byte	-107
	.byte	-80
	.byte	-105
	.byte	124
	.byte	-73
	.byte	-98
	.byte	92
	.byte	-100
	.byte	-101
	.byte	-74
	.byte	-99
	.byte	118
	.byte	123
	.byte	116
	.byte	120
	.byte	-69
	.byte	-123
	.byte	125
	.byte	110
	.byte	-78
	.byte	127
	.byte	119
	.byte	111
	.byte	126
	.byte	-128
	.byte	122
	.byte	121
	.byte	-40
	.byte	103
	.byte	0
	.byte	1
	.byte	2
	.byte	3
	.byte	4
	.byte	5
	.byte	6
	.byte	7
	.byte	8
	.byte	9
	.byte	10
	.byte	11
	.byte	12
	.byte	13
	.byte	14
	.byte	15
	.byte	16
	.byte	17
	.byte	18
	.byte	19
	.byte	20
	.byte	21
	.byte	22
	.byte	23
	.byte	24
	.byte	25
	.byte	26
	.byte	27
	.byte	28
	.byte	29
	.byte	30
	.byte	31
	.byte	32
	.byte	33
	.byte	34
	.byte	35
	.byte	36
	.byte	37
	.byte	38
	.byte	39
	.byte	40
	.byte	41
	.byte	42
	.byte	43
	.byte	44
	.byte	45
	.byte	46
	.byte	47
	.byte	48
	.byte	49
	.byte	50
	.byte	51
	.byte	52
	.byte	53
	.byte	54
	.byte	55
	.byte	56
	.byte	57
	.byte	58
	.byte	59
	.byte	60
	.byte	61
	.byte	62
	.byte	63
	.byte	64
	.byte	71
	.byte	72
	.byte	73
	.byte	74
	.byte	75
	.byte	76
	.byte	77
	.byte	78
	.byte	79
	.byte	80
	.byte	81
	.byte	82
	.byte	83
	.byte	84
	.byte	86
	.byte	87
	.byte	88
	.byte	89
	.byte	90
	.byte	91
	.byte	92
	.byte	93
	.byte	94
	.byte	95
	.byte	96
	.byte	97
	.byte	65
	.byte	66
	.byte	67
	.byte	68
	.byte	69
	.byte	70
	.byte	71
	.byte	72
	.byte	73
	.byte	74
	.byte	75
	.byte	76
	.byte	77
	.byte	78
	.byte	79
	.byte	80
	.byte	81
	.byte	82
	.byte	83
	.byte	84
	.byte	86
	.byte	87
	.byte	88
	.byte	89
	.byte	90
	.byte	91
	.byte	92
	.byte	93
	.byte	94
	.byte	95
	.byte	96
	.byte	97
	.byte	98
	.byte	99
	.byte	100
	.byte	101
	.byte	102
	.byte	-46
	.byte	-1
	.byte	-57
	.byte	-64
	.byte	-54
	.byte	-50
	.byte	-53
	.byte	-52
	.byte	-63
	.byte	-49
	.byte	-69
	.byte	-48
	.byte	-71
	.byte	-1
	.byte	-66
	.byte	-1
	.byte	-1
	.byte	-59
	.byte	-58
	.byte	-56
	.byte	-55
	.byte	-51
	.byte	-61
	.byte	-60
	.byte	-62
	.byte	-45
	.byte	-68
	.byte	-47
	.byte	-70
	.byte	-1
	.byte	-65
	.byte	-67
	.byte	103
	.byte	104
	.byte	105
	.byte	106
	.byte	107
	.byte	108
	.byte	109
	.byte	110
	.byte	111
	.byte	112
	.byte	113
	.byte	114
	.byte	115
	.byte	116
	.byte	117
	.byte	118
	.byte	119
	.byte	120
	.byte	121
	.byte	122
	.byte	123
	.byte	124
	.byte	125
	.byte	126
	.byte	127
	.byte	-128
	.byte	-127
	.byte	-126
	.byte	-125
	.byte	-124
	.byte	-123
	.byte	-122
	.byte	-121
	.byte	71
	.byte	-120
	.byte	-119
	.byte	-118
	.byte	-117
	.byte	-116
	.byte	-115
	.byte	-114
	.byte	75
	.byte	-113
	.byte	-112
	.byte	-111
	.byte	79
	.byte	-110
	.byte	-109
	.byte	-108
	.byte	85
	.byte	-107
	.byte	86
	.byte	-106
	.byte	-105
	.byte	-104
	.byte	-103
	.byte	-102
	.byte	-101
	.byte	92
	.byte	-100
	.byte	92
	.byte	-99
	.byte	-98
	.byte	-97
	.byte	-96
	.byte	71
	.byte	-95
	.byte	-94
	.byte	-93
	.byte	-92
	.byte	-91
	.byte	-90
	.byte	-89
	.byte	75
	.byte	-88
	.byte	-87
	.byte	-86
	.byte	79
	.byte	-85
	.byte	-84
	.byte	-83
	.byte	85
	.byte	-82
	.byte	86
	.byte	-81
	.byte	-80
	.byte	-79
	.byte	-78
	.byte	-77
	.byte	-76
	.byte	92
	.byte	-75
	.byte	92
	.byte	-74
	.byte	-73
	.byte	-72
	.align 32
hrdbf_cp1252:
	.word	8364
	.word	-1
	.word	8218
	.word	402
	.word	8222
	.word	8230
	.word	8224
	.word	8225
	.word	710
	.word	8240
	.word	352
	.word	8249
	.word	338
	.word	-1
	.word	381
	.word	-1
	.word	-1
	.word	8216
	.word	8217
	.word	8220
	.word	8221
	.word	8226
	.word	8211
	.word	8212
	.word	732
	.word	8482
	.word	353
	.word	8250
	.word	339
	.word	-1
	.word	382
	.word	376
	.word	160
	.word	161
	.word	162
	.word	163
	.word	164
	.word	165
	.word	166
	.word	167
	.word	168
	.word	169
	.word	170
	.word	171
	.word	172
	.word	173
	.word	174
	.word	175
	.word	176
	.word	177
	.word	178
	.word	179
	.word	180
	.word	181
	.word	182
	.word	183
	.word	184
	.word	185
	.word	186
	.word	187
	.word	188
	.word	189
	.word	190
	.word	191
	.word	192
	.word	193
	.word	194
	.word	195
	.word	196
	.word	197
	.word	198
	.word	199
	.word	200
	.word	201
	.word	202
	.word	203
	.word	204
	.word	205
	.word	206
	.word	207
	.word	208
	.word	209
	.word	210
	.word	211
	.word	212
	.word	213
	.word	214
	.word	215
	.word	216
	.word	217
	.word	218
	.word	219
	.word	220
	.word	221
	.word	222
	.word	223
	.word	224
	.word	225
	.word	226
	.word	227
	.word	228
	.word	229
	.word	230
	.word	231
	.word	232
	.word	233
	.word	234
	.word	235
	.word	236
	.word	237
	.word	238
	.word	239
	.word	240
	.word	241
	.word	242
	.word	243
	.word	244
	.word	245
	.word	246
	.word	247
	.word	248
	.word	249
	.word	250
	.word	251
	.word	252
	.word	253
	.word	254
	.word	255
	.align 32
hrdbf_cp850:
	.word	199
	.word	252
	.word	233
	.word	226
	.word	228
	.word	224
	.word	229
	.word	231
	.word	234
	.word	235
	.word	232
	.word	239
	.word	238
	.word	236
	.word	196
	.word	197
	.word	201
	.word	230
	.word	198
	.word	244
	.word	246
	.word	242
	.word	251
	.word	249
	.word	255
	.word	214
	.word	220
	.word	248
	.word	163
	.word	216
	.word	215
	.word	402
	.word	225
	.word	237
	.word	243
	.word	250
	.word	241
	.word	209
	.word	170
	.word	186
	.word	191
	.word	174
	.word	172
	.word	189
	.word	188
	.word	161
	.word	171
	.word	187
	.word	9617
	.word	9618
	.word	9619
	.word	9474
	.word	9508
	.word	193
	.word	194
	.word	192
	.word	169
	.word	9571
	.word	9553
	.word	9559
	.word	9565
	.word	162
	.word	165
	.word	9488
	.word	9492
	.word	9524
	.word	9516
	.word	9500
	.word	9472
	.word	9532
	.word	227
	.word	195
	.word	9562
	.word	9556
	.word	9577
	.word	9574
	.word	9568
	.word	9552
	.word	9580
	.word	164
	.word	240
	.word	208
	.word	202
	.word	203
	.word	200
	.word	305
	.word	205
	.word	206
	.word	207
	.word	9496
	.word	9484
	.word	9608
	.word	9604
	.word	166
	.word	204
	.word	9600
	.word	211
	.word	223
	.word	212
	.word	210
	.word	245
	.word	213
	.word	181
	.word	254
	.word	222
	.word	218
	.word	219
	.word	217
	.word	253
	.word	221
	.word	175
	.word	180
	.word	173
	.word	177
	.word	8215
	.word	190
	.word	182
	.word	167
	.word	247
	.word	184
	.word	176
	.word	168
	.word	183
	.word	185
	.word	179
	.word	178
	.word	9632
	.word	160
	.align 32
hrdbf_cp437:
	.word	199
	.word	252
	.word	233
	.word	226
	.word	228
	.word	224
	.word	229
	.word	231
	.word	234
	.word	235
	.word	232
	.word	239
	.word	238
	.word	236
	.word	196
	.word	197
	.word	201
	.word	230
	.word	198
	.word	244
	.word	246
	.word	242
	.word	251
	.word	249
	.word	255
	.word	214
	.word	220
	.word	162
	.word	163
	.word	165
	.word	8359
	.word	402
	.word	225
	.word	237
	.word	243
	.word	250
	.word	241
	.word	209
	.word	170
	.word	186
	.word	191
	.word	8976
	.word	172
	.word	189
	.word	188
	.word	161
	.word	171
	.word	187
	.word	9617
	.word	9618
	.word	9619
	.word	9474
	.word	9508
	.word	9569
	.word	9570
	.word	9558
	.word	9557
	.word	9571
	.word	9553
	.word	9559
	.word	9565
	.word	9564
	.word	9563
	.word	9488
	.word	9492
	.word	9524
	.word	9516
	.word	9500
	.word	9472
	.word	9532
	.word	9566
	.word	9567
	.word	9562
	.word	9556
	.word	9577
	.word	9574
	.word	9568
	.word	9552
	.word	9580
	.word	9575
	.word	9576
	.word	9572
	.word	9573
	.word	9561
	.word	9560
	.word	9554
	.word	9555
	.word	9579
	.word	9578
	.word	9496
	.word	9484
	.word	9608
	.word	9604
	.word	9612
	.word	9616
	.word	9600
	.word	945
	.word	223
	.word	915
	.word	960
	.word	931
	.word	963
	.word	181
	.word	964
	.word	934
	.word	920
	.word	937
	.word	948
	.word	8734
	.word	966
	.word	949
	.word	8745
	.word	8801
	.word	177
	.word	8805
	.word	8804
	.word	8992
	.word	8993
	.word	247
	.word	8776
	.word	176
	.word	8729
	.word	183
	.word	8730
	.word	8319
	.word	178
	.word	9632
	.word	160
	.align 32
hrdbfw_empty_fpt:
	.byte	0
	.byte	0
	.byte	0
	.byte	8
	.byte	0
	.byte	0
	.byte	0
	.byte	64
	.space 504
	.align 32
hrdbfw_empty_dbt:
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	2
	.byte	0
	.byte	0
	.byte	72
	.byte	97
	.byte	114
	.byte	98
	.byte	111
	.byte	117
	.byte	114
	.space 497

.bss
.balign 4
hrdbf_open_conflict:
.zero 4
.text

.bss
.balign 4
hrdbfw_snapshot_conflict:
.zero 4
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
.Lhrdbfw_C1:
	.long	0
	.long	1076101120
	.align 8
.Lhrdbfw_C19:
	.long	0
	.long	1138753536
	.align 8
.Lhrdbfw_C20:
	.long	0
	.long	-1008730112
	.align 8
.Lhrdbfw_C21:
	.long	0
	.long	1071644672
	.align 8
.Lhrdbfw_C22:
	.long	0
	.long	-1075838976
	.align 8
.Lhrdbfw_C23:
	.long	-4194304
	.long	1105199103
	.align 8
.Lhrdbfw_C24:
	.long	0
	.long	-1042284544
	.align 8
.Lhrdbfw_C61:
	.long	0
	.long	0
	.align 8
.Lhrdbfw_C62:
	.long	-798530048
	.long	1138748221
	.align 8
.Lhrdbfw_C63:
	.long	-798530048
	.long	-1008735427
	.align 8
.Lhrdbfw_C147:
	.long	-1
	.long	2146435071
	.align 8
.Lhrdbfw_C148:
	.long	-1
	.long	-1048577
	.align 8
.Lhrdbfw_C187:
	.long	0
	.long	1072693248
	.align 16
.Lhrdbfw_C188:
	.long	0
	.long	-2147483648
	.long	0
	.long	0

.text
hrdbfw_crt_memset:
    push %rdi
    mov %rcx, %r9
    mov %rcx, %rdi
    mov %r8, %rcx
    mov %edx, %eax
    rep stosb
    mov %r9, %rax
    pop %rdi
    ret

.text

hrdbf_app_codepage:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_codepage
    leave
    ret

hrdbf_app_sort_to:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_sort_to
    leave
    ret

hrdbf_app_total_to:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_total_to
    leave
    ret

hrdbf_app_export_text_scope:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_export_text_scope
    leave
    ret

hrdbf_app_import_text_scope:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_import_text_scope
    leave
    ret

hrdbf_app_copy_snapshot:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_copy_snapshot
    leave
    ret

hrdbf_app_export_sdf:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_export_sdf
    leave
    ret

hrdbf_app_export_csv:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_export_csv
    leave
    ret

hrdbf_app_import_sdf:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_import_sdf
    leave
    ret

hrdbf_app_import_csv:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_import_csv
    leave
    ret

hrdbf_app_append_from:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_append_from
    leave
    ret

hrdbf_app_filter_block:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_filter_block
    leave
    ret

hrdbf_app_filter_block_text:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_filter_block_text
    leave
    ret

hrdbf_app_dbstruct:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_dbstruct
    leave
    ret

hrdbf_app_rddlist:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_rddlist
    leave
    ret

hrdbf_app_relation_add:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_relation_add
    leave
    ret

hrdbf_app_eval:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r9, 40(%rsp)
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_eval
    leave
    ret

hrdbf_app_filter:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_filter
    leave
    ret

hrdbf_app_relation:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_relation
    leave
    ret

hrdbf_app_refresh:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_refresh
    leave
    ret

hrdbf_app_rlock:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_rlock
    leave
    ret

hrdbf_app_rlock_at:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_rlock_at
    leave
    ret

hrdbf_app_runlock_at:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_runlock_at
    leave
    ret

hrdbf_app_rlock_list:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_rlock_list
    leave
    ret

hrdbf_app_flock:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_flock
    leave
    ret

hrdbf_app_unlock:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_unlock
    leave
    ret

hrdbf_app_unlock_all:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_unlock_all
    leave
    ret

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

hrdbf_app_try_open:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_try_open
    leave
    ret

hrdbf_app_try_append:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_try_append
    leave
    ret

hrdbf_app_neterr:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_neterr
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

hrdbf_app_ordskipunique:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_ordskipunique
    leave
    ret

hrdbf_app_orddestroy:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_orddestroy
    leave
    ret

hrdbf_app_orddestroy_last:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_orddestroy_last
    leave
    ret

hrdbf_app_ordcondset:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_ordcondset
    leave
    ret

hrdbf_app_ordkeychange:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_ordkeychange
    leave
    ret

hrdbf_app_orddescend_set:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_orddescend_set
    leave
    ret

hrdbf_app_ordkeycount_raw:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_ordkeycount_raw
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

hrdbf_app_createindex:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_createindex
    leave
    ret

hrdbf_app_ordcreate:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r9, 40(%rsp)
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_ordcreate
    leave
    ret

hrdbf_app_ordcreate_replace:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r9, 40(%rsp)
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_ordcreate_replace
    leave
    ret

hrdbf_app_indextag:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_indextag
    leave
    ret

hrdbf_app_indextag_ex:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_indextag_ex
    leave
    ret

hrdbf_app_indextag_opts:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r9, 40(%rsp)
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_indextag_opts
    leave
    ret

hrdbf_app_indexon:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_indexon
    leave
    ret

hrdbf_app_indexon_opts:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r9, 40(%rsp)
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_indexon_opts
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

hrdbf_app_ordkeycount:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_ordkeycount
    leave
    ret

hrdbf_app_ordkeyno:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_ordkeyno
    leave
    ret

hrdbf_app_ordkeygoto:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_ordkeygoto
    leave
    ret

hrdbf_app_ordnumber:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_ordnumber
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

hrdbf_app_commit_all:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_commit_all
    leave
    ret

hrdbf_app_pack:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_pack
    leave
    ret

hrdbf_app_zap:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_zap
    leave
    ret

hrdbf_app_reindex:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_reindex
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

hrdbf_app_driver_mode:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_driver_mode
    leave
    ret

hrdbf_app_rdddefault:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_rdddefault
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

hrdbf_app_metadata:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %esi, %r8d
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    call hrdbfw_app_metadata
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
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
hrdbf_app_dbinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_dbinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_relmeta:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_relmeta
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_rddinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_rddinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_fieldinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_fieldinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_recordinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_recordinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_ordname:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_ordname
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_ordmeta:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    lea hrdbfw_copy_callback(%rip), %rax
    mov %rax, 32(%rsp)
    mov %rdx, %r9
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 48(%rsp), %rcx
    call hrdbfw_app_ordmeta
    mov 48(%rsp), %rax
    mov 56(%rsp), %rdx
    leave
    ret
hrdbf_app_ordscope:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rcx, 32(%rsp)
    lea hrdbfw_copy_callback(%rip), %rax
    mov %rax, 40(%rsp)
    mov %rdx, %r9
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 48(%rsp), %rcx
    call hrdbfw_app_ordscope
    mov 48(%rsp), %rax
    mov 56(%rsp), %rdx
    leave
    ret
hrdbf_app_ordsetfocus:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdx, 48(%rsp)
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_ordsetfocus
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

# HRDBF_B16B1_ORDER_METADATA
# HRDBF_B16B2_KEY_POSITION
# HRDBF_B16B3_BOTH_SCOPES
# HRDBF_B16C_RELATION_META
# HRDBF_B16C_DEFAULT_DRIVER
# HRDBF_B16B4_ORDCREATE
# HRDBF_B16D_EXPORT
# HRDBF_B16B6_SKIPUNIQUE
# HRDBF_B16B5_DESTROY
# HRDBF_B16B6_OPTIONS
# HRDBF_V0052_CUSTOM
# HRDBF_V0052B_ORDERS
# HRDBF_V0053_IMPORT
# HRDBF_V0053_IMPORT_FIX01
# HRDBF_V0054A_RDDINFO
# HRDBF_V0054B_METADATA
# HRDBF_V0054C_NETERR
# HRDBF_V0055A_CSV
# HRDBF_V0055B_CSV_IMPORT
# HRDBF_V0056A_SDF
# HRDBF_V0056B_SDF_IMPORT
# HRDBF_V0057_TRANSFER
# HRDBF_V0059_SORT_TOTAL
# HRDBF_V0062B2B_CODEPAGE
