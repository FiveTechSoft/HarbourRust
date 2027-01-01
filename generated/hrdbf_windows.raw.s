	.file	"hrdbf_embedded_windows.c"
	.text
	.p2align 4,,15
	.def	dset;	.scl	3;	.type	32;	.endef
dset:
	leaq	32800(%rcx), %rax
	addq	$32959, %rcx
	jmp	.L8
	.p2align 4,,10
.L10:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.L2
.L8:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.L10
.L2:
	movb	$0, (%rax)
	ret
	.p2align 4,,15
	.def	dcat;	.scl	3;	.type	32;	.endef
dcat:
	cmpb	$0, 32800(%rcx)
	leaq	32800(%rcx), %rax
	leaq	32959(%rcx), %r8
	je	.L12
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.L13
	.p2align 4,,10
.L21:
	cmpb	$0, (%rax)
	je	.L12
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.L21
.L13:
	movb	$0, (%rax)
	ret
	.p2align 4,,10
.L15:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jnb	.L13
.L12:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L15
	movb	$0, (%rax)
	ret
	.p2align 4,,15
	.def	ddec;	.scl	3;	.type	32;	.endef
ddec:
	pushq	%rbp
	movq	%rdx, %r9
	xorl	%r10d, %r10d
	movq	%rsp, %rbp
	pushq	%rbx
	movabsq	$-3689348814741910323, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	.p2align 4,,10
.L23:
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
	jne	.L23
	leaq	32959(%rcx), %r9
	leaq	32800(%rcx), %rbx
	.p2align 4,,10
.L29:
	cmpb	$0, 32800(%rcx)
	leal	-1(%r10), %r11d
	movb	%r8b, 14(%rsp)
	movq	%rbx, %rax
	movb	$0, 15(%rsp)
	je	.L24
	.p2align 4,,10
.L26:
	addq	$1, %rax
	cmpq	%r9, %rax
	jnb	.L25
	cmpb	$0, (%rax)
	jne	.L26
.L24:
	leaq	14(%rsp), %rdx
	testb	%r8b, %r8b
	je	.L25
	.p2align 4,,10
.L27:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r9, %rax
	jnb	.L25
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.L27
.L25:
	testl	%r11d, %r11d
	movb	$0, (%rax)
	je	.L22
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %r8d
	jmp	.L29
.L22:
	movq	-8(%rbp), %rbx
	leave
	ret
	.section .rdata,"dr"
.LC0:
	.ascii "0123456789ABCDEF\0"
	.text
	.p2align 4,,15
	.def	dhex;	.scl	3;	.type	32;	.endef
dhex:
	pushq	%rbx
	leaq	.LC0(%rip), %rbx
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
	je	.L38
	.p2align 4,,10
.L40:
	addq	$1, %r8
	cmpq	%r9, %r8
	jnb	.L39
	cmpb	$0, (%r8)
	jne	.L40
.L38:
	leaq	14(%rsp), %r11
	testb	%r10b, %r10b
	je	.L39
	.p2align 4,,10
.L41:
	movb	%r10b, (%r8)
	addq	$1, %r8
	addq	$1, %r11
	cmpq	%r9, %r8
	jnb	.L39
	movzbl	(%r11), %r10d
	testb	%r10b, %r10b
	jne	.L41
.L39:
	andl	$15, %edx
	movb	$0, (%r8)
	cmpb	$0, 32800(%rcx)
	movzbl	(%rbx,%rdx), %edx
	movb	%dl, 14(%rsp)
	je	.L44
	.p2align 4,,10
.L43:
	addq	$1, %rax
	cmpq	%r9, %rax
	jnb	.L42
	cmpb	$0, (%rax)
	jne	.L43
.L44:
	leaq	14(%rsp), %rcx
	testb	%dl, %dl
	je	.L42
	.p2align 4,,10
.L45:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r9, %rax
	jnb	.L42
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.L45
.L42:
	movb	$0, (%rax)
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,15
	.def	dname;	.scl	3;	.type	32;	.endef
dname:
	pushq	%rbx
	leaq	32959(%rcx), %r10
	xorl	%r11d, %r11d
	movl	$63, %ebx
	subq	$16, %rsp
	.p2align 4,,10
.L59:
	movl	%r11d, %eax
	movzbl	(%rdx,%rax), %r8d
	testb	%r8b, %r8b
	je	.L58
	leal	-32(%r8), %eax
	movb	$0, 15(%rsp)
	cmpb	$95, %al
	cmovnb	%ebx, %r8d
	cmpb	$0, 32800(%rcx)
	movb	%r8b, 14(%rsp)
	leaq	32800(%rcx), %rax
	je	.L67
	.p2align 4,,10
.L62:
	addq	$1, %rax
	cmpq	%r10, %rax
	jnb	.L61
	cmpb	$0, (%rax)
	jne	.L62
	movzbl	14(%rsp), %r8d
	testb	%r8b, %r8b
	je	.L61
.L67:
	leaq	14(%rsp), %r9
	.p2align 4,,10
.L64:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %r9
	cmpq	%r10, %rax
	jnb	.L61
	movzbl	(%r9), %r8d
	testb	%r8b, %r8b
	jne	.L64
.L61:
	addl	$1, %r11d
	movb	$0, (%rax)
	cmpl	$11, %r11d
	jne	.L59
.L58:
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,15
	.def	hrv_to_double;	.scl	3;	.type	32;	.endef
hrv_to_double:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	(%rcx), %rbx
	andq	$-16, %rsp
	movq	8(%rcx), %rcx
	movl	%ebx, %r9d
	andl	$255, %r9d
	je	.L86
	cmpl	$9, %r9d
	je	.L86
	cmpl	$12, %r9d
	je	.L92
	cmpl	$5, %r9d
	movl	$1, %eax
	je	.L93
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L86:
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	xorl	%eax, %eax
	movq	-8(%rbp), %rbx
	movsd	%xmm0, (%rdx)
	movl	$0, (%r8)
	leave
	ret
	.p2align 4,,10
.L93:
	testq	%rbx, %rbx
	movq	%rcx, %r10
	js	.L94
	shrq	$8, %rbx
	movl	$2, %eax
	testl	%ebx, %ebx
	cmove	%eax, %ebx
.L84:
	movq	%r10, (%rdx)
	xorl	%eax, %eax
	movl	%ebx, (%r8)
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L92:
	movzbl	%bh, %ebx
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	testl	%ebx, %ebx
	je	.L81
	movsd	.LC1(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
.L82:
	divsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%ebx, %eax
	jne	.L82
.L81:
	movsd	%xmm0, (%rdx)
	xorl	%eax, %eax
	movl	%ebx, (%r8)
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L94:
	movq	(%rcx), %r10
	movzwl	8(%rcx), %ebx
	jmp	.L84
	.p2align 4,,15
	.def	bn_shl;	.scl	3;	.type	32;	.endef
bn_shl:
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
	ja	.L95
	movl	%edx, %esi
	movq	%rcx, %r9
	andl	$31, %esi
	je	.L98
	testl	%edi, %edi
	je	.L99
	movl	$32, %ebp
	movq	%rcx, %rax
	xorl	%r11d, %r11d
	leal	-1(%rdi), %ecx
	subl	%esi, %ebp
	leaq	4(%r9,%rcx,4), %r12
	.p2align 4,,10
.L100:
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
	jne	.L100
	testl	%r11d, %r11d
	je	.L101
	leal	1(%rdi), %eax
	movl	%eax, 288(%r9)
	movl	%r11d, (%r9,%rdi,4)
.L101:
	cmpl	$31, %edx
	jbe	.L95
	movl	288(%r9), %r10d
	leal	-1(%r10), %edx
	addl	%ebx, %r10d
	jmp	.L108
	.p2align 4,,10
.L99:
	cmpl	$31, %edx
	jbe	.L95
	movl	%ebx, %r10d
	.p2align 4,,10
.L103:
	testl	%ebx, %ebx
	je	.L107
	leal	-1(%rbx), %edx
	movq	%r9, %rax
	leaq	4(%r9,%rdx,4), %rdx
	.p2align 4,,10
.L106:
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rdx, %rax
	jne	.L106
.L107:
	movl	%r10d, 288(%r9)
.L95:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.L98:
	cmpl	$31, %edx
	jbe	.L95
	leal	-1(%rdi), %edx
	testl	%edi, %edi
	je	.L103
.L108:
	movl	%edx, %eax
	addl	%ebx, %edx
	leaq	(%r9,%rax,4), %rax
	jmp	.L104
	.p2align 4,,10
.L110:
	movq	%rcx, %rax
.L104:
	movl	(%rax), %r8d
	movl	%edx, %ecx
	subl	$1, %edx
	cmpq	%r9, %rax
	movl	%r8d, (%r9,%rcx,4)
	leaq	-4(%rax), %rcx
	jne	.L110
	jmp	.L103
	.p2align 4,,15
	.def	put_number;	.scl	3;	.type	32;	.endef
put_number:
	movzbl	11(%rdx), %r10d
	movzwl	14(%rdx), %eax
	andl	$-9, %r10d
	addq	%rax, %rcx
	cmpb	$70, %r10b
	movl	$3, %eax
	jne	.L121
	movzbl	12(%rdx), %eax
	cmpl	%r9d, %eax
	jb	.L140
	subl	%r9d, %eax
	movl	%eax, %edx
	je	.L127
	leal	-1(%rdx), %r10d
	movq	%rcx, %rax
	leaq	1(%rcx,%r10), %r10
	.p2align 4,,10
.L128:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.L128
.L127:
	testl	%r9d, %r9d
	je	.L126
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %r10
	movl	%edx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
.L129:
	movzbl	(%r8), %r9d
	leal	(%rax,%r8), %edx
	addq	$1, %r8
	cmpq	%r10, %r8
	movb	%r9b, (%rcx,%rdx)
	jne	.L129
.L126:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L121:
	ret
	.p2align 4,,10
.L140:
	leal	-1(%rax), %edx
	addq	%rcx, %rdx
	testl	%eax, %eax
	jne	.L125
	jmp	.L126
	.p2align 4,,10
.L131:
	movq	%rax, %rcx
.L125:
	movb	$42, (%rcx)
	leaq	1(%rcx), %rax
	cmpq	%rcx, %rdx
	jne	.L131
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.def	hrdbfw_device_eq;	.scl	3;	.type	32;	.endef
hrdbfw_device_eq:
	testq	%rdx, %rdx
	movzbl	(%r8), %r9d
	je	.L154
	testb	%r9b, %r9b
	je	.L147
	pushq	%rbx
	xorl	%r10d, %r10d
	jmp	.L146
	.p2align 4,,10
.L158:
	addq	$1, %r10
	cmpq	%r10, %rdx
	je	.L145
	movzbl	(%r8,%r10), %r9d
	testb	%r9b, %r9b
	je	.L148
.L146:
	movzwl	(%rcx,%r10,2), %eax
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpl	$26, %ebx
	cmovb	%r11d, %eax
	cmpl	%eax, %r9d
	je	.L158
.L148:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L145:
	movzbl	(%r8,%rdx), %r9d
	xorl	%eax, %eax
	popq	%rbx
	testb	%r9b, %r9b
	sete	%al
	ret
.L147:
	xorl	%eax, %eax
	ret
.L154:
	xorl	%eax, %eax
	testb	%r9b, %r9b
	sete	%al
	ret
	.p2align 4,,15
	.def	fset;	.scl	3;	.type	32;	.endef
fset:
	leaq	fsink(%rip), %r9
	leaq	159(%r9), %r8
	movq	%r9, %rax
	jmp	.L160
	.p2align 4,,10
.L162:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.L161
.L160:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.L162
.L161:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, fsink_len(%rip)
	ret
	.p2align 4,,15
	.def	fdec;	.scl	3;	.type	32;	.endef
fdec:
	movabsq	$-3689348814741910323, %r11
	pushq	%rbp
	xorl	%r9d, %r9d
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$48, %rsp
	.p2align 4,,10
.L164:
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
	jne	.L164
	movl	fsink_len(%rip), %edx
	leaq	fsink(%rip), %r11
	leaq	159(%r11), %rcx
	.p2align 4,,10
.L168:
	leal	-1(%r9), %r10d
	movl	%edx, %eax
	movb	%r8b, 14(%rsp)
	addq	%r11, %rax
	movb	$0, 15(%rsp)
	cmpq	%rcx, %rax
	jnb	.L165
	testb	%r8b, %r8b
	je	.L165
	leaq	14(%rsp), %rdx
	jmp	.L166
	.p2align 4,,10
.L175:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	je	.L165
.L166:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jb	.L175
.L165:
	movb	$0, (%rax)
	subq	%r11, %rax
	testl	%r10d, %r10d
	movl	%eax, %edx
	movl	%eax, fsink_len(%rip)
	je	.L163
	leal	-2(%r9), %eax
	movl	%r10d, %r9d
	movzbl	16(%rsp,%rax), %r8d
	jmp	.L168
	.p2align 4,,10
.L163:
	leave
	ret
	.section .rdata,"dr"
.LC2:
	.ascii " (win32 error \0"
	.text
	.p2align 4,,15
	.def	werr;	.scl	3;	.type	32;	.endef
werr:
	pushq	%rsi
	leaq	fsink(%rip), %rsi
	pushq	%rbx
	leaq	159(%rsi), %rbx
	movq	%rsi, %rax
	subq	$40, %rsp
	jmp	.L177
	.p2align 4,,10
.L179:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.L178
.L177:
	movzbl	(%rcx), %r8d
	testb	%r8b, %r8b
	jne	.L179
.L178:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, %ecx
	movl	%eax, %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.L180
	leaq	.LC2(%rip), %r8
	movl	$32, %r9d
	jmp	.L182
	.p2align 4,,10
.L181:
	movzbl	(%r8), %r9d
	testb	%r9b, %r9b
	je	.L186
.L182:
	movb	%r9b, (%rax)
	addq	$1, %rax
	addq	$1, %r8
	cmpq	%rbx, %rax
	jb	.L181
.L186:
	movl	%eax, %ecx
	subl	%esi, %ecx
.L180:
	movb	$0, (%rax)
	movl	%ecx, fsink_len(%rip)
	movl	%edx, %ecx
	call	fdec
	movl	fsink_len(%rip), %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.L183
	movb	$41, (%rax)
	addq	$1, %rax
.L183:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, fsink_len(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
	.def	cxtok;	.scl	3;	.type	32;	.endef
cxtok:
	movq	16(%rcx), %r9
	movq	8(%rcx), %r11
	cmpq	%r9, %r11
	jbe	.L188
	pushq	%rsi
	pushq	%rbx
	movq	(%rcx), %rbx
	movzbl	(%rbx,%r9), %eax
	cmpb	$32, %al
	je	.L204
	cmpb	$9, %al
	jne	.L189
.L204:
	addq	$1, %r9
	jmp	.L194
	.p2align 4,,10
.L191:
	movzbl	(%rbx,%r9), %eax
	leaq	1(%r9), %r8
	cmpb	$32, %al
	je	.L203
	cmpb	$9, %al
	jne	.L215
.L203:
	movq	%r8, %r9
.L194:
	cmpq	%r11, %r9
	movq	%r9, 16(%rcx)
	jne	.L191
	cmpb	$0, (%rdx)
	jne	.L196
.L200:
	movl	$1, %eax
	popq	%rbx
	movq	%r11, 16(%rcx)
	popq	%rsi
	ret
	.p2align 4,,10
.L215:
	movzbl	(%rdx), %r10d
	testb	%r10b, %r10b
	je	.L214
.L201:
	subq	%r9, %rdx
	jmp	.L197
	.p2align 4,,10
.L217:
	movzbl	(%rdx,%r8), %r10d
	testb	%r10b, %r10b
	je	.L216
	cmpq	%r11, %r8
	jnb	.L196
	movzbl	(%rbx,%r8), %eax
	addq	$1, %r8
.L197:
	leal	-97(%rax), %esi
	leal	-32(%rax), %r9d
	cmpb	$26, %sil
	cmovb	%r9d, %eax
	cmpb	%al, %r10b
	je	.L217
.L196:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L216:
	movq	%r8, %r11
	jmp	.L200
.L189:
	movzbl	(%rdx), %r10d
	testb	%r10b, %r10b
	je	.L214
	leaq	1(%r9), %r8
	jmp	.L201
.L188:
	cmpb	$0, (%rdx)
	je	.L218
	xorl	%eax, %eax
	ret
.L214:
	movq	%r9, %r11
	jmp	.L200
.L218:
	movq	%r9, 16(%rcx)
	movl	$1, %eax
	ret
	.p2align 4,,15
	.def	nxkchar;	.scl	3;	.type	32;	.endef
nxkchar:
	movq	16(%rcx), %rax
	movq	8(%rcx), %r10
	cmpq	%rax, %r10
	jbe	.L224
	movq	(%rcx), %r11
	movzbl	(%r11,%rax), %r8d
	cmpb	$32, %r8b
	je	.L228
	cmpb	$9, %r8b
	jne	.L222
.L228:
	addq	$1, %rax
	jmp	.L225
	.p2align 4,,10
.L232:
	movzbl	(%r11,%rax), %r8d
	leaq	1(%rax), %r9
	cmpb	$32, %r8b
	je	.L227
	cmpb	$9, %r8b
	jne	.L222
.L227:
	movq	%r9, %rax
.L225:
	cmpq	%r10, %rax
	movq	%rax, 16(%rcx)
	jne	.L232
.L224:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L222:
	cmpl	%edx, %r8d
	jne	.L224
	addq	$1, %rax
	movq	%rax, 16(%rcx)
	movl	$1, %eax
	ret
	.p2align 4,,15
	.def	nxknum;	.scl	3;	.type	32;	.endef
nxknum:
	pushq	%rsi
	movq	16(%rcx), %rax
	pushq	%rbx
	movq	8(%rcx), %rbx
	cmpq	%rax, %rbx
	jbe	.L242
	movq	(%rcx), %rsi
	movzbl	(%rsi,%rax), %r8d
	cmpb	$9, %r8b
	je	.L244
	cmpb	$32, %r8b
	jne	.L235
.L244:
	addq	$1, %rax
	jmp	.L237
	.p2align 4,,10
.L250:
	movzbl	(%rsi,%rax), %r8d
	leaq	1(%rax), %r9
	cmpb	$32, %r8b
	je	.L243
	cmpb	$9, %r8b
	jne	.L235
.L243:
	movq	%r9, %rax
.L237:
	cmpq	%rax, %rbx
	movq	%rax, 16(%rcx)
	jne	.L250
.L242:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L235:
	movq	%rax, %r8
	xorl	%r10d, %r10d
	jmp	.L238
	.p2align 4,,10
.L241:
	leal	(%r10,%r10,4), %r10d
	addq	$1, %r8
	movq	%r8, 16(%rcx)
	movzbl	(%r11), %r9d
	leal	-48(%r9,%r10,2), %r10d
	cmpl	$255, %r10d
	ja	.L242
.L238:
	cmpq	%rbx, %r8
	jnb	.L240
	leaq	(%rsi,%r8), %r11
	movzbl	(%r11), %r9d
	subl	$48, %r9d
	cmpb	$9, %r9b
	jbe	.L241
.L240:
	cmpq	%rax, %r8
	je	.L242
	testl	%r10d, %r10d
	je	.L242
	movl	$1, %eax
	popq	%rbx
	movl	%r10d, (%rdx)
	popq	%rsi
	ret
	.p2align 4,,15
	.def	nxputslot;	.scl	3;	.type	32;	.endef
nxputslot:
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
	je	.L251
	.p2align 4,,10
.L252:
	xorl	%edx, %edx
	testq	%r10, %r10
	je	.L253
	movzbl	(%r10,%rax), %edx
.L253:
	movb	%dl, 8(%r9,%rax)
	addq	$1, %rax
	cmpl	%eax, %ecx
	ja	.L252
.L251:
	ret
	.p2align 4,,15
	.def	nxlayout;	.scl	3;	.type	32;	.endef
nxlayout:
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
	ja	.L261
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
	je	.L300
	movl	%edi, %ebp
	addq	%r14, %rbp
	je	.L265
	leaq	2(%rbp), %rcx
	movl	%r15d, %r8d
	leaq	4(%rbp,%rax,2), %r11
	.p2align 4,,10
.L266:
	movl	%r8d, %r10d
	movb	%r8b, (%rcx)
	addq	$2, %rcx
	addl	%edx, %r8d
	shrw	$8, %r10w
	movb	%r10b, -1(%rcx)
	cmpq	%rcx, %r11
	jne	.L266
	cmpq	%rax, %rsi
	jbe	.L277
.L264:
	leaq	1(%rax), %rdx
	movq	%r9, %rcx
	addq	$1, %rsi
	imulq	%rdx, %rcx
	cmpq	%rcx, %rsi
	ja	.L271
	jmp	.L301
	.p2align 4,,10
.L279:
	movq	%rax, %rcx
.L271:
	movq	%r9, %rax
	imulq	%rcx, %rax
	cmpq	%rsi, %rax
	jb	.L279
	leaq	-1(%rcx), %rax
.L278:
	addq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rcx
	cmpq	$1, %rax
	movq	%rax, 64(%rsp)
	jbe	.L261
	cmpq	%rax, %r9
	jb	.L261
	subq	%rax, %rsi
	testq	%rbp, %rbp
	je	.L272
	subl	$1, %eax
	movw	%ax, 0(%rbp)
.L272:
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
.L276:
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
	call	nxlayout
	testl	%eax, %eax
	je	.L261
	addq	%r15, %rsi
	testq	%rbp, %rbp
	leaq	1(%rdi), %r15
	je	.L274
	cmpq	%r15, 64(%rsp)
	jbe	.L281
	movq	%rsi, %rdx
	salq	$4, %rdx
	addq	%rbx, %rdx
	movq	8(%rdx), %rcx
	movl	(%rdx), %edx
.L275:
	movq	72(%rsp), %r9
	movq	%rcx, 48(%rsp)
	movq	%rbp, %rcx
	movq	96(%rsp), %r8
	movl	%edx, 40(%rsp)
	movq	%rdi, %rdx
	movl	%r12d, 56(%rsp)
	movl	%eax, 32(%rsp)
	call	nxputslot
.L274:
	cmpq	%r15, 64(%rsp)
	jbe	.L297
	addq	$1, %rsi
	movq	%r15, %rdi
	jmp	.L276
	.p2align 4,,10
.L261:
	xorl	%edi, %edi
.L260:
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
.L297:
	movl	108(%rsp), %edi
	jmp	.L260
	.p2align 4,,10
.L281:
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	jmp	.L275
	.p2align 4,,10
.L300:
	xorl	%ebp, %ebp
	cmpq	%rax, %r8
	ja	.L264
	jmp	.L260
	.p2align 4,,10
.L277:
	xorl	%r13d, %r13d
	testq	%rsi, %rsi
	movw	%si, 0(%rbp)
	movq	72(%rsp), %r14
	je	.L270
	.p2align 4,,10
.L269:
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
	call	nxputslot
	cmpq	%r13, %rsi
	jne	.L269
.L270:
	movq	72(%rsp), %r9
	movl	%r12d, 56(%rsp)
	movq	%r15, %r8
	movq	%rsi, %rdx
	movq	$0, 48(%rsp)
	movq	%rbp, %rcx
	movl	$0, 40(%rsp)
	movl	$0, 32(%rsp)
	call	nxputslot
	jmp	.L260
	.p2align 4,,10
.L265:
	cmpq	%rax, %r8
	ja	.L264
	jmp	.L260
	.p2align 4,,10
.L301:
	movq	%rdx, %rcx
	jmp	.L278
	.p2align 4,,15
	.def	hrntx_tree_capacity;	.scl	3;	.type	32;	.endef
hrntx_tree_capacity:
	subq	$72, %rsp
	cmpl	$1, %edx
	movq	$1, 56(%rsp)
	jbe	.L306
	movl	$4294967295, %eax
	cmpq	%rax, %rcx
	ja	.L306
	leaq	56(%rsp), %rax
	movl	%edx, %r9d
	movq	%rcx, %r8
	movl	$0, 32(%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	movq	%rax, 40(%rsp)
	call	nxlayout
	testl	%eax, %eax
	je	.L306
	movq	56(%rsp), %rax
	addq	$72, %rsp
	salq	$10, %rax
	ret
	.p2align 4,,10
.L306:
	xorl	%eax, %eax
	addq	$72, %rsp
	ret
	.p2align 4,,15
	.def	nxsort_sift;	.scl	3;	.type	32;	.endef
nxsort_sift:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%r8, %r12
	pushq	%rdi
	shrq	%r12
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$16, %rsp
	movl	48(%rbp), %eax
	cmpq	%r12, %rdx
	movl	%eax, 12(%rsp)
	jnb	.L311
	movq	%rdx, %rax
	movl	%r9d, %r9d
	salq	$4, %rax
	movq	8(%rcx,%rax), %r11
	.p2align 4,,10
.L327:
	leaq	(%rdx,%rdx), %rsi
	leaq	1(%rsi), %rdi
	addq	$2, %rsi
	leaq	1(%rdx), %r15
	movq	%rdi, %rbx
	salq	$4, %rbx
	addq	%rcx, %rbx
	cmpq	%r8, %rsi
	movq	8(%rbx), %r10
	jnb	.L313
	movl	12(%rsp), %r13d
	salq	$5, %r15
	xorl	%eax, %eax
	addq	%rcx, %r15
	movq	8(%r15), %r14
	testl	%r13d, %r13d
	je	.L314
	.p2align 4,,10
.L317:
	movzbl	(%r14,%rax), %r13d
	cmpb	%r13b, (%r10,%rax)
	jne	.L344
	addq	$1, %rax
	cmpq	%r9, %rax
	jne	.L317
	movl	(%rbx), %eax
	cmpl	(%r15), %eax
	cmovb	%r14, %r10
	cmovb	%r15, %rbx
	cmovb	%rsi, %rdi
.L316:
	xorl	%eax, %eax
	.p2align 4,,10
.L323:
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, (%r11,%rax)
	jne	.L345
	addq	$1, %rax
	cmpq	%r9, %rax
	jne	.L323
.L342:
	movq	%rdx, %rax
	movl	(%rbx), %ebx
	salq	$4, %rax
	cmpl	%ebx, (%rcx,%rax)
	setnb	%al
	testb	%al, %al
	jne	.L311
.L322:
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
	jb	.L327
.L311:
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
.L314:
	movzbl	(%r14,%rax), %r13d
	cmpb	%r13b, (%r10,%rax)
	jne	.L341
	addq	$1, %rax
	cmpq	%r9, %rax
	jne	.L314
	movl	(%rbx), %eax
	cmpl	(%r15), %eax
.L341:
	cmovb	%r14, %r10
	cmovb	%r15, %rbx
	cmovb	%rsi, %rdi
.L319:
	xorl	%eax, %eax
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, (%r11,%rax)
	jne	.L346
	.p2align 4,,10
.L325:
	addq	$1, %rax
	cmpq	%r9, %rax
	je	.L342
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, (%r11,%rax)
	je	.L325
.L346:
	jb	.L322
	jmp	.L311
	.p2align 4,,10
.L313:
	movl	12(%rsp), %eax
	testl	%eax, %eax
	je	.L319
	jmp	.L316
	.p2align 4,,10
.L345:
	jb	.L311
	jmp	.L322
	.p2align 4,,10
.L344:
	cmovnb	%r14, %r10
	cmovnb	%r15, %rbx
	cmovnb	%rsi, %rdi
	jmp	.L316
	.p2align 4,,15
	.def	cxleaf_header;	.scl	3;	.type	32;	.endef
cxleaf_header:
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
	jne	.L353
	movl	%ebp, %ecx
	subl	$1, %ecx
	cmpb	$5, %cl
	jbe	.L355
.L353:
	movl	$1, %eax
.L347:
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
.L355:
	movl	%edi, %ebx
	addl	%r11d, %edi
	movl	%r15d, %esi
	leal	0(,%rbp,8), %ecx
	addl	%edi, %r15d
	movl	$1, %eax
	cmpl	%ecx, %r15d
	jne	.L347
	movl	$1, %r8d
	movl	%r11d, %ecx
	salq	%cl, %r8
	subl	$1, %r8d
	cmpl	%r12d, %r8d
	jne	.L347
	movl	%ebx, %ecx
	movl	%eax, %edi
	sall	%cl, %edi
	movl	%edi, %ecx
	subl	$1, %ecx
	cmpl	%ecx, %r13d
	jne	.L347
	movl	%esi, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r14d, %eax
	setne	%cl
	cmpl	%edx, %r13d
	setb	%al
	orb	%al, %cl
	jne	.L353
	cmpl	%edx, %r14d
	jb	.L353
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
	jmp	.L347
	.p2align 4,,15
	.def	cxkey;	.scl	3;	.type	32;	.endef
cxkey:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	16(%rdx), %r10d
	movq	%rcx, %rbx
	movq	72(%rsp), %rdi
	movq	80(%rsp), %rsi
	testl	%r10d, %r10d
	je	.L357
	movl	%r8d, %ecx
	xorl	%r11d, %r11d
	imull	%r10d, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%r10), %ebp
	xorl	%ecx, %ecx
	.p2align 4,,10
.L358:
	movl	%eax, %r10d
	addl	$1, %eax
	movzbl	(%rbx,%r10), %r10d
	salq	%cl, %r10
	addl	$8, %ecx
	orq	%r10, %r11
	cmpl	%ebp, %eax
	jne	.L358
	movl	20(%rdx), %eax
	movq	%r11, %r10
	movq	88(%rsp), %rcx
	andl	%r11d, %eax
	movl	%eax, (%rcx)
	movl	4(%rdx), %ecx
	shrq	%cl, %r10
	andl	24(%rdx), %r10d
	testl	%r8d, %r8d
	jne	.L359
	testl	%r10d, %r10d
	je	.L359
.L361:
	popq	%rbx
	movl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L359:
	addl	8(%rdx), %ecx
	shrq	%cl, %r11
	andl	28(%rdx), %r11d
	leal	(%r10,%r11), %eax
	cmpl	%eax, %r9d
	jb	.L361
.L367:
	movq	(%rsi), %rcx
	movl	%r9d, %r8d
	subl	%eax, %r8d
	movl	%r8d, %eax
	cmpq	%rax, %rcx
	jb	.L361
	subq	%rax, %rcx
	movzwl	(%rdx), %eax
	movl	16(%rdx), %edx
	imulq	%rdx, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.L361
	testl	%r8d, %r8d
	movq	%rcx, (%rsi)
	je	.L362
	subl	$1, %r8d
	xorl	%eax, %eax
	jmp	.L363
	.p2align 4,,10
.L380:
	movq	(%rsi), %rcx
	movq	%rdx, %rax
.L363:
	leaq	(%rbx,%rax), %rdx
	cmpq	%rax, %r8
	movzbl	(%rdx,%rcx), %ecx
	leal	(%r10,%rax), %edx
	movb	%cl, (%rdi,%rdx)
	leaq	1(%rax), %rdx
	jne	.L380
.L362:
	movl	%r9d, %eax
	subl	%r11d, %eax
	cmpl	%eax, %r9d
	jbe	.L366
	leal	-1(%r11), %ecx
	movl	%eax, %edx
	leaq	(%rdi,%rdx), %rax
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
.L365:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L365
.L366:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L357:
	movq	88(%rsp), %rax
	xorl	%r11d, %r11d
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.L367
	.p2align 4,,15
	.def	cxjulian;	.scl	3;	.type	32;	.endef
cxjulian:
	xorl	%eax, %eax
	testl	%ecx, %ecx
	je	.L381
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
	movabsq	$3074457345618258603, %rdx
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
	movabsq	$737869762948382065, %r11
	sarq	%rdx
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
	movabsq	$2951479051793528259, %rdx
	mulq	%rdx
	leaq	(%r9,%r9,2), %rax
	leaq	-3(%r10,%rax,4), %r8
	imulq	$153, %r8, %r8
	shrq	$2, %rdx
	subl	%edx, %ecx
	movabsq	$7378697629483820647, %rdx
	addq	$2, %r8
	movq	%r8, %rax
	sarq	$63, %r8
	imulq	%rdx
	sarq	%rdx
	subq	%r8, %rdx
	leal	(%rcx,%rdx), %eax
.L381:
	ret
	.p2align 4,,15
	.def	cxheader;	.scl	3;	.type	32;	.endef
cxheader:
	movzbl	14(%rcx), %r10d
	movl	%r10d, %eax
	movl	%r10d, %r11d
	andl	$-14, %eax
	testl	%r8d, %r8d
	cmove	%eax, %r10d
	movl	$2, %eax
	cmpl	%edx, %r10d
	jne	.L417
	cmpb	$1, 15(%rcx)
	jne	.L417
	movzbl	503(%rcx), %r10d
	pushq	%rbx
	movl	%r8d, %edx
	xorl	$1, %edx
	movl	%r10d, %ebx
	movzbl	502(%rcx), %r10d
	sall	$8, %ebx
	orl	%ebx, %r10d
	cmpw	%dx, %r10w
	ja	.L385
	movzbl	17(%rcx), %r10d
	movl	%r10d, %ebx
	movzbl	16(%rcx), %r10d
	sall	$8, %ebx
	orl	%ebx, %r10d
	testl	%r9d, %r9d
	jne	.L422
	cmpw	$1024, %r10w
	jne	.L385
	movzbl	19(%rcx), %r10d
	movl	%r10d, %ebx
	movzbl	18(%rcx), %r10d
	sall	$8, %ebx
	orl	%ebx, %r10d
	cmpw	$512, %r10w
	jne	.L385
.L420:
	movl	$20, %eax
	andl	$1, %edx
	jmp	.L391
	.p2align 4,,10
.L424:
	cmpl	$23, %eax
	ja	.L401
.L390:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.L423
.L391:
	cmpb	$0, (%rcx,%rax)
	je	.L390
	testl	%r9d, %r9d
	setne	%r10b
	orb	%dl, %r10b
	je	.L424
.L401:
	movl	$2, %eax
.L385:
	popq	%rbx
	ret
	.p2align 4,,10
.L417:
	ret
	.p2align 4,,10
.L422:
	testw	%r10w, %r10w
	jne	.L385
	movzbl	19(%rcx), %r10d
	movzbl	18(%rcx), %ebx
	sall	$8, %r10d
	orw	%r10w, %bx
	je	.L420
	popq	%rbx
	ret
.L423:
	testl	%r9d, %r9d
	jne	.L392
	andl	$1, %r8d
	je	.L392
	cmpb	$82, 20(%rcx)
	movl	$2, %eax
	jne	.L385
	cmpb	$67, 21(%rcx)
	jne	.L385
	cmpb	$72, 22(%rcx)
	jne	.L385
	cmpb	$66, 23(%rcx)
	jne	.L385
.L392:
	andl	$8, %r11d
	jne	.L393
	movzbl	507(%rcx), %edx
	movl	%edx, %eax
	movzbl	506(%rcx), %edx
	sall	$8, %eax
	orl	%eax, %edx
	movl	$2, %eax
	cmpw	$1, %dx
	jne	.L385
.L393:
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
	jne	.L385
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
	.def	cxsort_sift;	.scl	3;	.type	32;	.endef
cxsort_sift:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	movq	%r8, %rdi
	pushq	%rsi
	shrq	%rdi
	pushq	%rbx
	andq	$-16, %rsp
	cmpq	%rdi, %rdx
	jnb	.L425
	movq	%rdx, %rax
	movl	%r9d, %r10d
	salq	$4, %rax
	movq	8(%rcx,%rax), %r11
	.p2align 4,,10
.L434:
	leaq	(%rdx,%rdx), %rax
	leaq	1(%rax), %rsi
	leaq	2(%rax), %r12
	movq	%rsi, %rbx
	leaq	1(%rdx), %r13
	salq	$4, %rbx
	addq	%rcx, %rbx
	cmpq	%r8, %r12
	movq	8(%rbx), %r9
	jb	.L443
.L427:
	salq	$4, %rdx
	xorl	%eax, %eax
	addq	%rcx, %rdx
	.p2align 4,,10
.L433:
	movzbl	(%r9,%rax), %r14d
	cmpb	%r14b, (%r11,%rax)
	jne	.L442
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.L433
	movl	(%rbx), %eax
	cmpl	%eax, (%rdx)
.L442:
	jnb	.L425
	movl	(%rdx), %eax
	cmpq	%rdi, %rsi
	movdqu	(%rbx), %xmm0
	movups	%xmm0, (%rdx)
	movq	%rsi, %rdx
	movl	%eax, (%rbx)
	movq	%r11, 8(%rbx)
	jb	.L434
.L425:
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
.L443:
	salq	$5, %r13
	xorl	%eax, %eax
	addq	%rcx, %r13
	movq	8(%r13), %r14
	.p2align 4,,10
.L429:
	movzbl	(%r14,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.L441
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.L429
	movl	(%rbx), %eax
	cmpl	0(%r13), %eax
.L441:
	cmovb	%r14, %r9
	cmovb	%r13, %rbx
	cmovb	%r12, %rsi
	jmp	.L427
	.p2align 4,,15
	.def	hrntx_reverse_view;	.scl	3;	.type	32;	.endef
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
	shrl	%r8d
	je	.L445
	movq	16(%rcx), %r9
	leal	-1(%rax), %ecx
	movl	%ecx, %esi
	subl	%r8d, %esi
	movq	%r9, %rax
	.p2align 4,,10
.L446:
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
	jne	.L446
	xorl	%ecx, %ecx
	testl	%edx, %edx
	jne	.L445
	movq	%r15, 96(%rsp)
	.p2align 4,,10
.L457:
	leal	1(%rcx), %edi
	cmpl	12(%rsp), %edi
	jnb	.L477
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
.L449:
	testq	%r13, %r13
	movl	(%r12), %ebx
	je	.L452
	movzbl	(%r14), %eax
	cmpb	%al, 0(%rbp,%rbx)
	jne	.L453
	leaq	0(%rbp,%r15), %rax
	jmp	.L454
	.p2align 4,,10
.L455:
	movzbl	(%rax), %r8d
	addq	$1, %rax
	movq	%rax, %rdx
	subq	%r10, %rdx
	cmpb	-1(%rdx,%rbx), %r8b
	jne	.L453
.L454:
	cmpq	%rax, %r11
	jne	.L455
.L452:
	addl	$1, %edi
	addq	$8, %r12
	cmpl	12(%rsp), %edi
	jb	.L449
	movl	%edi, %r11d
	subl	%ecx, %r11d
	shrl	%r11d
	je	.L477
	.p2align 4,,10
.L450:
	leal	-1(%rdi,%rcx), %ebx
	addl	%ecx, %r11d
	movl	%ecx, %eax
	jmp	.L456
	.p2align 4,,10
.L478:
	movl	%ecx, %eax
	movl	4(%r9,%rax,8), %esi
.L456:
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
	jne	.L478
	cmpl	12(%rsp), %edi
	movl	%edi, %ecx
	jb	.L457
.L477:
	movq	96(%rsp), %r15
.L445:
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
.L453:
	movl	%edi, %r11d
	subl	%ecx, %r11d
	shrl	%r11d
	jne	.L450
	cmpl	12(%rsp), %edi
	movl	%edi, %ecx
	jb	.L457
	jmp	.L477
	.p2align 4,,15
	.def	hrdbf_app_find_bag;	.scl	3;	.type	32;	.endef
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
	je	.L479
	movzbl	(%rcx), %esi
	leaq	119784(%r8,%rdx), %r11
	xorl	%ebx, %ebx
	.p2align 4,,10
.L488:
	movzbl	(%r11), %eax
	testb	%al, %al
	je	.L492
	testb	%sil, %sil
	je	.L482
	movl	%esi, %edx
	xorl	%r8d, %r8d
	jmp	.L487
	.p2align 4,,10
.L510:
	leal	-97(%rax), %r9d
	cmpb	$25, %r9b
	ja	.L484
	subl	$32, %eax
	cmpb	$92, %dl
	je	.L482
.L485:
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
.L486:
	cmpb	%al, %dl
	jne	.L482
.L490:
	addq	$1, %r8
	movzbl	(%r11,%r8), %eax
	movzbl	(%rcx,%r8), %edx
	testb	%al, %al
	je	.L481
	testb	%dl, %dl
	je	.L482
.L487:
	cmpb	$92, %al
	jne	.L510
	cmpb	$92, %dl
	movl	$47, %eax
	jne	.L485
	jmp	.L490
	.p2align 4,,10
.L484:
	cmpb	$92, %dl
	jne	.L485
	movl	$47, %edx
	jmp	.L486
.L492:
	movl	%esi, %edx
	.p2align 4,,10
.L481:
	testb	%dl, %dl
	je	.L511
.L482:
	addl	$1, %ebx
	addq	$260, %r11
	cmpl	%edi, %ebx
	jne	.L488
	movl	$-1, %eax
.L479:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.L511:
	movl	%ebx, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,15
	.def	hrdbf_app_clear_view;	.scl	3;	.type	32;	.endef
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
.L513:
	movl	$0, 122160(%rdx,%rax,4)
	movl	$0, 122192(%rdx,%rax,4)
	movb	$0, 122224(%rdx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L513
	leaq	32+hrdbf_wa_tab(%rip), %rcx
	leaq	1011456(%rcx), %r11
	leaq	0(,%r10,4), %r9
	.p2align 4,,10
.L517:
	movl	122160(%r9,%rcx), %r8d
	movl	$0, 122128(%r9,%rcx)
	movl	$0, 122160(%r9,%rcx)
	movb	$0, 122192(%r10,%rcx)
	testl	%r8d, %r8d
	je	.L514
	leaq	-32(%rcx), %rax
	.p2align 4,,10
.L516:
	movl	122192(%rax), %edx
	cmpl	%edx, %r8d
	jnb	.L515
	subl	$1, %edx
	movl	%edx, 122192(%rax)
.L515:
	addq	$4, %rax
	cmpq	%rcx, %rax
	jne	.L516
.L514:
	addq	$126432, %rcx
	cmpq	%r11, %rcx
	jne	.L517
	ret
	.p2align 4,,15
	.def	hrdbf_app_order_sync;	.scl	3;	.type	32;	.endef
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
	jnb	.L525
	movq	34224(%rax), %rax
	movl	(%rax,%r9,8), %eax
.L526:
	imulq	$126432, %rcx, %rcx
	addq	%rcx, %rdx
	cmpq	%r10, %r9
	setnb	39(%rdx)
	movq	%rax, 24(%rdx)
	ret
	.p2align 4,,10
.L525:
	movl	16(%r8), %eax
	addq	$1, %rax
	jmp	.L526
	.p2align 4,,15
	.def	hrdbf_app_scope_active;	.scl	3;	.type	32;	.endef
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
	je	.L528
	movl	36084(%rax), %r8d
.L528:
	imulq	$126432, %rdx, %rdx
	xorl	%eax, %eax
	movl	119284(%rcx,%rdx), %r10d
	testl	%r10d, %r10d
	je	.L527
	imulq	$1928, %r9, %r10
	addq	%rdx, %r10
	cmpq	$0, 34208(%rcx,%r10)
	je	.L527
	imulq	$1088, %r8, %r8
	movl	$1, %eax
	imulq	$8704, %r9, %r9
	addq	%r8, %rdx
	addq	%r9, %rdx
	addq	%rdx, %rcx
	movl	49648(%rcx), %r8d
	testl	%r8d, %r8d
	je	.L534
.L527:
	ret
	.p2align 4,,10
.L534:
	movl	50192(%rcx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	setne	%al
	ret
	.p2align 4,,15
	.def	hrdbf_app_view_place;	.scl	3;	.type	32;	.endef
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
	je	.L537
	movl	119264(%rax), %r8d
	imulq	$1928, %r8, %r8
	addq	%r9, %r8
	cmpq	$0, 34208(%rbx,%r8)
	je	.L537
	movq	%rcx, 119272(%rax)
	call	hrdbf_app_order_sync
	jmp	.L538
	.p2align 4,,10
.L537:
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
.L538:
	imulq	$126432, %r11, %r11
	movb	%sil, 38(%rbx,%r11)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
	.def	hrdbf_app_pad_ll;	.scl	3;	.type	32;	.endef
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
	js	.L565
	jne	.L546
	cmpl	$1, %edi
	movb	$48, (%rsp)
	movl	%edx, %edx
	jbe	.L566
	movl	$1, %ebx
	xorl	%eax, %eax
	movl	$1, %r11d
.L547:
	subq	%rbx, %rdx
	movq	%rdx, %r9
	je	.L548
	leaq	(%r8,%rax), %rdx
	leaq	(%rdx,%r9), %rcx
	.p2align 4,,10
.L552:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L552
	addq	%r9, %rax
	jmp	.L548
	.p2align 4,,10
.L566:
	xorl	%eax, %eax
	movl	$1, %r11d
.L548:
	movq	%rsp, %r9
	addq	%rax, %r8
	leaq	(%r9,%r11), %rdx
	.p2align 4,,10
.L553:
	movzbl	-1(%rdx), %ecx
	subq	$1, %rdx
	addq	$1, %r8
	movb	%cl, -1(%r8)
	cmpq	%r9, %rdx
	jne	.L553
	leaq	-32(%rbp), %rsp
	addq	%r11, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.L565:
	negq	%r9
.L546:
	leaq	-1(%rsp), %r12
	xorl	%ebx, %ebx
	movabsq	$-3689348814741910323, %rsi
	jmp	.L549
	.p2align 4,,10
.L555:
	movq	%rdx, %r9
	movq	%r11, %rbx
.L549:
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
	ja	.L555
	testq	%rcx, %rcx
	jns	.L556
	movb	$45, (%r8)
	addq	$2, %rbx
	movl	$1, %eax
.L550:
	movl	%edi, %edx
	cmpq	%rbx, %rdx
	jbe	.L548
	jmp	.L547
.L556:
	movq	%r11, %rbx
	xorl	%eax, %eax
	jmp	.L550
	.p2align 4,,15
	.def	hrdbf_app_relation_shape;	.scl	3;	.type	32;	.endef
hrdbf_app_relation_shape:
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L567
	movzwl	36(%rcx), %r9d
	cmpl	%edx, %r9d
	jb	.L567
	movl	119284(%r8), %r9d
	subl	$1, %edx
	testl	%r9d, %r9d
	je	.L569
	movl	119264(%r8), %r11d
	imulq	$1928, %r11, %r9
	addq	%r8, %r9
	cmpq	$0, 34208(%r9)
	je	.L569
	movzwl	34238(%r9), %r10d
	cmpw	36(%r8), %r10w
	jnb	.L567
	salq	$4, %rdx
	addq	%rdx, %rcx
	movzbl	75(%rcx), %edx
	cmpb	$67, %dl
	je	.L584
	cmpb	$78, %dl
	jne	.L567
	cmpb	$16, 76(%rcx)
	ja	.L567
	salq	$4, %r10
	leaq	(%r8,%r10), %rdx
	cmpb	$78, 75(%rdx)
	jne	.L567
	movzbl	77(%rcx), %ecx
	cmpb	%cl, 77(%rdx)
	jne	.L567
	imulq	$1928, %r11, %r11
	movl	34336(%r8,%r11), %edx
	cmpl	$2, %edx
	sete	%al
	cmpl	$7, %edx
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
.L567:
	ret
	.p2align 4,,10
.L569:
	salq	$4, %rdx
	xorl	%eax, %eax
	addq	%rdx, %rcx
	cmpb	$78, 75(%rcx)
	jne	.L567
	cmpb	$0, 77(%rcx)
	jne	.L567
	xorl	%eax, %eax
	cmpb	$16, 76(%rcx)
	setbe	%al
	ret
	.p2align 4,,10
.L584:
	addq	$4, %r10
	salq	$4, %r10
	cmpb	$67, 11(%r8,%r10)
	jne	.L567
	movzbl	76(%rcx), %edx
	cmpw	%dx, 34236(%r9)
	jne	.L567
	movl	34336(%r9), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	sete	%al
	ret
	.p2align 4,,15
	.def	hrdbf_app_relation_reaches;	.scl	3;	.type	32;	.endef
hrdbf_app_relation_reaches:
	cmpl	%edx, %ecx
	movl	$1, %eax
	je	.L594
	xorl	%eax, %eax
	btl	%ecx, %r8d
	jc	.L594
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
	jmp	.L588
	.p2align 4,,10
.L587:
	addq	$1, %rbx
	cmpq	$8, %rbx
	je	.L597
.L588:
	movl	122160(%rsi,%rbx,4), %eax
	testl	%eax, %eax
	je	.L587
	movl	%edi, %r8d
	movl	%ebp, %edx
	movl	%ebx, %ecx
	call	hrdbf_app_relation_reaches
	testl	%eax, %eax
	je	.L587
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L597:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L594:
	ret
	.p2align 4,,15
	.def	hrdbf_app_bag_parts;	.scl	3;	.type	32;	.endef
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
	je	.L605
	xorl	%r10d, %r10d
	jmp	.L603
	.p2align 4,,10
.L600:
	cmpb	$46, %al
	jne	.L602
	movq	%r10, (%r8)
.L602:
	movzbl	(%r11,%rcx), %eax
	movq	%rcx, %r10
	testb	%al, %al
	je	.L599
.L603:
	leaq	1(%r10), %rcx
	cmpb	$47, %al
	je	.L606
	cmpb	$92, %al
	jne	.L600
.L606:
	movq	%rcx, (%rdx)
	movq	%rcx, %r10
	movq	$0, (%r8)
	movzbl	(%r11,%rcx), %eax
	testb	%al, %al
	jne	.L603
.L599:
	cmpq	$0, (%r8)
	jne	.L604
	movq	%rcx, (%r8)
.L604:
	movq	%rcx, (%r9)
	ret
	.p2align 4,,10
.L605:
	xorl	%ecx, %ecx
	jmp	.L599
	.p2align 4,,15
	.def	hrdbf_app_fieldmeta;	.scl	3;	.type	32;	.endef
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
	je	.L610
	testq	%rdx, %rdx
	je	.L610
	movzwl	36(%r10), %r10d
	cmpq	%rdx, %r10
	jb	.L610
	subq	$1, %rdx
	cmpl	$1, %r8d
	je	.L613
	testl	%r8d, %r8d
	je	.L614
	cmpl	$2, %r8d
	je	.L615
	cmpl	$3, %r8d
	je	.L616
.L623:
	xorl	%ecx, %ecx
.L617:
	movq	%r9, (%rax)
	movq	%rcx, 8(%rax)
	ret
	.p2align 4,,10
.L610:
	movq	%r9, (%rax)
	movq	$0, 8(%rax)
	ret
	.p2align 4,,10
.L616:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %rdx
	salq	$4, %rdx
	movzbl	13(%r11,%rdx), %r9d
	jmp	.L623
	.p2align 4,,10
.L615:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %rdx
	xorl	%ecx, %ecx
	salq	$4, %rdx
	movzbl	12(%r11,%rdx), %r9d
	jmp	.L617
	.p2align 4,,10
.L614:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %r9
	addq	%rcx, %rdx
	xorl	%ecx, %ecx
	salq	$4, %r9
	salq	$4, %rdx
	addq	%r11, %r9
	addq	%r11, %rdx
	.p2align 4,,10
.L618:
	cmpb	$0, 64(%rdx,%rcx)
	je	.L617
	addq	$1, %rcx
	cmpq	$11, %rcx
	jne	.L618
	jmp	.L617
	.p2align 4,,10
.L613:
	imulq	$7902, %rcx, %rcx
	leaq	4(%rdx,%rcx), %rdx
	movl	$1, %ecx
	salq	$4, %rdx
	leaq	11(%r11,%rdx), %r9
	jmp	.L617
	.p2align 4,,15
	.def	hrdbf_transfer_memo_profile;	.scl	3;	.type	32;	.endef
hrdbf_transfer_memo_profile:
	xorl	%eax, %eax
	cmpb	$0, 40(%rcx)
	je	.L683
	movq	32960(%rcx), %r9
	testq	%r9, %r9
	je	.L683
	movq	48(%rcx), %rdx
	testq	%rdx, %rdx
	je	.L683
	cmpq	32976(%rcx), %rdx
	je	.L688
.L683:
	ret
	.p2align 4,,10
.L688:
	movq	32984(%rcx), %r8
	cmpq	$511, %r8
	jbe	.L683
	cmpb	$0, 14(%r9)
	jne	.L683
	cmpb	$0, 15(%r9)
	jne	.L683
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
	jne	.L624
	movzbl	(%r9), %r11d
	cmpb	$-125, %r11b
	je	.L689
	cmpb	$-11, %r11b
	movl	%esi, %eax
	jne	.L624
	movzwl	6(%rdx), %eax
	movl	(%rdx), %r10d
	rolw	$8, %ax
	movzwl	%ax, %r15d
	bswap	%r10d
	movl	%r10d, %r10d
	testq	%r15, %r15
	sete	%al
.L627:
	testq	%r10, %r10
	je	.L666
	testb	%al, %al
	jne	.L666
	movq	%r10, %rax
	imulq	%r15, %rax
	cmpq	$1073741824, %rax
	ja	.L666
	cmpq	%rax, %r8
	ja	.L666
	movzwl	36(%rcx), %ebp
	cmpb	$-125, %r11b
	movl	$4, %ebx
	movl	$10, %r12d
	cmovne	%ebx, %r12d
	movl	$2571, %r13d
	xorl	%eax, %eax
	movzwl	%bp, %edi
	salq	$4, %rdi
	jmp	.L628
	.p2align 4,,10
.L629:
	subl	$67, %ebx
	cmpb	$11, %bl
	ja	.L666
	btq	%rbx, %r13
	jnc	.L666
.L630:
	addq	$16, %rax
.L628:
	cmpq	%rdi, %rax
	je	.L690
	cmpb	$0, 50(%r9,%rax,2)
	jne	.L666
	movzbl	75(%rcx,%rax), %ebx
	cmpb	$77, %bl
	jne	.L629
	movzbl	76(%rcx,%rax), %ebx
	cmpl	%r12d, %ebx
	jne	.L666
	movl	$1, %esi
	jmp	.L630
.L661:
	xorl	%ebx, %ebx
	jmp	.L633
	.p2align 4,,10
.L637:
	addq	$1, %rbx
	cmpq	$10, %rbx
	je	.L635
	movzbl	(%rdi,%rbx), %eax
.L633:
	cmpb	$32, %al
	movl	%ebx, %r9d
	je	.L637
	leal	-48(%rax), %ebx
	cmpb	$9, %bl
	ja	.L666
	leal	1(%r9), %esi
	movl	$9, %ebp
	leaq	(%rdi,%rsi), %rbx
	subl	%r9d, %ebp
	movq	%rbp, %r9
	addq	%rsi, %r9
	leaq	(%r9,%rdi), %rbp
	xorl	%r9d, %r9d
	.p2align 4,,10
.L636:
	leaq	(%r9,%r9,4), %r9
	cmpq	%rbp, %rbx
	leaq	-48(%rax,%r9,2), %r9
	je	.L634
	movzbl	(%rbx), %eax
	addq	$1, %rbx
	leal	-48(%rax), %esi
	cmpb	$9, %sil
	jbe	.L636
	.p2align 4,,10
.L666:
	xorl	%eax, %eax
.L624:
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
.L689:
	movl	(%rdx), %r10d
	movl	$512, %r15d
	jmp	.L627
.L690:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L624
	testl	%ebp, %ebp
	je	.L660
	leal	-1(%rbp), %eax
	leaq	75(%rcx), %r14
	salq	$4, %rax
	leaq	91(%rcx,%rax), %rax
	movq	%rax, 8(%rsp)
	jmp	.L643
	.p2align 4,,10
.L632:
	addq	$16, %r14
	cmpq	8(%rsp), %r14
	je	.L660
.L643:
	cmpb	$77, (%r14)
	jne	.L632
	movl	16(%rcx), %eax
	testl	%eax, %eax
	movl	%eax, 28(%rsp)
	je	.L632
	movzwl	34(%rcx), %eax
	xorl	%r12d, %r12d
	movzwl	32(%rcx), %edi
	movzbl	1(%r14), %r13d
	movq	%rax, 16(%rsp)
	movzwl	3(%r14), %eax
	addq	%rax, %rdi
	addq	(%rcx), %rdi
.L642:
	cmpb	$4, %r13b
	movzbl	(%rdi), %eax
	jne	.L661
	movl	(%rdi), %r9d
.L634:
	testq	%r9, %r9
	je	.L635
	cmpq	%r9, %r10
	jbe	.L666
	imulq	%r15, %r9
	cmpq	%r9, %r8
	jbe	.L666
	cmpq	$511, %r9
	jbe	.L666
	cmpb	$-125, %r11b
	je	.L686
.L635:
	addl	$1, %r12d
	addq	16(%rsp), %rdi
	cmpl	28(%rsp), %r12d
	jne	.L642
	jmp	.L632
	.p2align 4,,10
.L686:
	cmpb	$26, (%rdx,%r9)
	je	.L635
	addq	$1, %r9
	cmpq	%r9, %r8
	ja	.L686
	jne	.L635
	xorl	%eax, %eax
	jmp	.L624
.L660:
	movl	$1, %eax
	jmp	.L624
	.p2align 4,,15
	.def	hrdbf_transfer_plain_profile;	.scl	3;	.type	32;	.endef
hrdbf_transfer_plain_profile:
	xorl	%eax, %eax
	cmpb	$0, 40(%rcx)
	je	.L691
	movq	32960(%rcx), %r8
	testq	%r8, %r8
	je	.L691
	cmpb	$3, (%r8)
	je	.L705
.L691:
	ret
	.p2align 4,,10
.L705:
	cmpb	$0, 14(%r8)
	jne	.L691
	cmpb	$0, 15(%r8)
	jne	.L691
	movzbl	28(%r8), %r9d
	notl	%edx
	andl	%r9d, %edx
	jne	.L691
	cmpq	$0, 48(%rcx)
	movl	%edx, %eax
	jne	.L691
	movzwl	36(%rcx), %r9d
	xorl	%eax, %eax
	movl	$2571, %r10d
	salq	$4, %r9
	jmp	.L693
	.p2align 4,,10
.L707:
	btq	%rdx, %r10
	jnc	.L704
	addq	$16, %rax
	cmpb	$0, 18(%r8,%rax,2)
	jne	.L704
.L693:
	cmpq	%r9, %rax
	je	.L706
	movzbl	75(%rcx,%rax), %edx
	subl	$67, %edx
	cmpb	$11, %dl
	jbe	.L707
.L704:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L706:
	movl	$1, %eax
	ret
	.p2align 4,,15
	.def	hrdbf_transfer_project;	.scl	3;	.type	32;	.endef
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
	je	.L709
	movq	8(%rcx), %r13
	testq	%r13, %r13
	je	.L709
	cmpq	$3072, %r13
	movq	(%rcx), %r14
	ja	.L710
	testq	%r14, %r14
	je	.L710
	xorl	%eax, %eax
	movq	%r8, 112(%rsp)
.L711:
	leaq	(%r14,%rax), %rsi
	movzbl	(%rsi), %r15d
	cmpb	$44, %r15b
	je	.L710
	movq	%rax, %rbp
	jmp	.L713
	.p2align 4,,10
.L748:
	cmpb	$44, 1(%r14,%rbp)
	je	.L712
	movq	%rdi, %rbp
.L713:
	leaq	1(%rbp), %rdi
	cmpq	%rdi, %r13
	ja	.L748
.L712:
	cmpq	%rdi, %rax
	je	.L710
	movq	%rdi, %r11
	subq	%rax, %r11
	cmpq	$11, %r11
	ja	.L710
	movq	112(%rsp), %rax
	movl	512(%rax), %eax
	cmpl	$255, %eax
	movl	%eax, 12(%rsp)
	ja	.L710
	movq	104(%rsp), %rax
	movzwl	36(%rax), %r12d
	testl	%r12d, %r12d
	je	.L710
	leaq	64(%rax), %r8
	xorl	%ebx, %ebx
	.p2align 4,,10
.L725:
	xorl	%eax, %eax
	.p2align 4,,10
.L714:
	cmpb	$0, (%r8,%rax)
	je	.L715
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L714
.L715:
	cmpq	%r11, %rax
	je	.L749
.L717:
	addl	$1, %ebx
	addq	$16, %r8
	cmpl	%r12d, %ebx
	jne	.L725
.L710:
	xorl	%eax, %eax
.L708:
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
.L749:
	movl	%r15d, %eax
	xorl	%ecx, %ecx
	jmp	.L722
	.p2align 4,,10
.L750:
	movzbl	(%rsi,%rcx), %eax
.L722:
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
	jne	.L720
	addq	$1, %rcx
	cmpq	%rcx, %r11
	jne	.L750
.L721:
	movl	12(%rsp), %esi
	testl	%esi, %esi
	je	.L723
	movq	112(%rsp), %rax
	leal	1(%rbx), %ecx
	movzwl	(%rax), %eax
	cmpl	%eax, %ecx
	je	.L710
	movq	112(%rsp), %rax
	leal	-1(%rsi), %edx
	addq	$2, %rax
	leaq	(%rax,%rdx,2), %r8
	jmp	.L724
	.p2align 4,,10
.L726:
	movzwl	(%rax), %edx
	addq	$2, %rax
	cmpl	%ecx, %edx
	je	.L710
.L724:
	cmpq	%rax, %r8
	jne	.L726
.L723:
	movl	12(%rsp), %esi
	addl	$1, %ebx
	cmpq	%rdi, %r13
	movq	112(%rsp), %rcx
	leal	1(%rsi), %eax
	movl	%eax, 512(%rcx)
	movl	%esi, %eax
	movw	%bx, (%rcx,%rax,2)
	je	.L709
	leaq	2(%rbp), %rax
	cmpq	%rax, %r13
	je	.L710
	ja	.L711
.L709:
	movl	$1, %eax
	jmp	.L708
	.p2align 4,,10
.L720:
	cmpq	%rcx, %r11
	jne	.L717
	jmp	.L721
	.p2align 4,,15
	.def	hrdbf_transfer_options_ok;	.scl	3;	.type	32;	.endef
hrdbf_transfer_options_ok:
	testq	%rcx, %rcx
	movl	$1, %eax
	je	.L751
	xorl	%eax, %eax
	cmpq	$1, 48(%rcx)
	jbe	.L761
.L751:
	ret
	.p2align 4,,10
.L761:
	movq	32(%rcx), %rdx
	cmpq	$3, %rdx
	ja	.L751
	movq	40(%rcx), %r8
	testq	%r8, %r8
	js	.L751
	cmpq	$2, %rdx
	je	.L762
	cmpq	$1, %rdx
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	ret
	.p2align 4,,10
.L762:
	testq	%r8, %r8
	je	.L751
	xorl	%eax, %eax
	cmpq	$0, 24(%rcx)
	sete	%al
	ret
	.section .rdata,"dr"
.LC3:
	.ascii ".txt\0"
.LC4:
	.ascii ".sdf\0"
.LC5:
	.ascii ".csv\0"
	.text
	.p2align 4,,15
	.def	hrdbf_text_path;	.scl	3;	.type	32;	.endef
hrdbf_text_path:
	leaq	-1(%rdx), %rax
	xorl	%r10d, %r10d
	movq	%rdx, %r11
	cmpq	$258, %rax
	jbe	.L764
	jmp	.L805
	.p2align 4,,10
.L810:
	cmpb	$46, %al
	leaq	1(%r10), %rax
	cmove	%r10, %r11
	cmpq	%rax, %rdx
	je	.L809
.L788:
	movq	%rax, %r10
.L764:
	movzbl	(%rcx,%r10), %eax
	testb	%al, %al
	je	.L805
	cmpb	$47, %al
	movb	%al, (%r9,%r10)
	je	.L787
	cmpb	$92, %al
	jne	.L810
.L787:
	leaq	1(%r10), %rax
	movq	%rdx, %r11
	cmpq	%rax, %rdx
	jne	.L788
.L809:
	movzbl	-1(%rcx,%rax), %edx
	cmpb	$47, %dl
	je	.L805
	cmpb	$92, %dl
	je	.L805
	cmpq	%rax, %r11
	pushq	%rsi
	pushq	%rbx
	je	.L811
	movq	%rax, %rdx
	subq	%r11, %rdx
	cmpq	$4, %rdx
	jne	.L766
	movl	56(%rsp), %r10d
	movzbl	1(%rcx,%r11), %edx
	testl	%r10d, %r10d
	leal	-97(%rdx), %r8d
	jne	.L812
	cmpb	$25, %r8b
	ja	.L779
	cmpb	$99, %dl
	jne	.L808
.L780:
	movzbl	2(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$83, %r10b
	je	.L813
.L777:
	cmpb	$25, %r8b
	ja	.L783
.L808:
	subl	$32, %edx
.L783:
	cmpb	$84, %dl
	jne	.L766
	movzbl	2(%rcx,%r11), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	cmpb	$88, %dl
	jne	.L766
	movzbl	3(%rcx,%r11), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
	cmpb	$84, %dl
	jne	.L766
.L791:
	movq	%rax, %r10
.L771:
	movl	$1, %eax
	popq	%rbx
	movb	$0, (%r9,%r10)
	popq	%rsi
	ret
	.p2align 4,,10
.L811:
	leaq	.LC3(%rip), %rcx
	testl	%r8d, %r8d
	je	.L814
.L769:
	addq	$5, %r10
	cmpq	$259, %r10
	ja	.L766
	leaq	(%r9,%rax), %r8
	xorl	%edx, %edx
.L770:
	movzbl	(%rcx,%rdx), %eax
	movb	%al, (%r8,%rdx)
	addq	$1, %rdx
	cmpq	$4, %rdx
	jne	.L770
	jmp	.L771
	.p2align 4,,10
.L766:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L805:
	xorl	%eax, %eax
	ret
.L814:
	movl	56(%rsp), %r11d
	leaq	.LC4(%rip), %rcx
	leaq	.LC5(%rip), %rdx
	testl	%r11d, %r11d
	cmove	%rdx, %rcx
	jmp	.L769
.L812:
	cmpb	$25, %r8b
	ja	.L773
	cmpb	$115, %dl
	jne	.L808
.L774:
	movzbl	2(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$68, %r10b
	jne	.L777
	movzbl	3(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$70, %r10b
	jne	.L777
	jmp	.L791
	.p2align 4,,10
.L779:
	cmpb	$67, %dl
	je	.L780
	jmp	.L783
.L773:
	cmpb	$83, %dl
	jne	.L783
	jmp	.L774
.L813:
	movzbl	3(%rcx,%r11), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %r10d
	cmpb	$86, %r10b
	jne	.L777
	jmp	.L791
	.p2align 4,,15
	.def	hrdbf_sort_field;	.scl	3;	.type	32;	.endef
hrdbf_sort_field:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	(%r9), %rbx
	cmpq	%r8, %rbx
	jnb	.L816
	movzbl	(%rdx,%rbx), %r10d
	cmpb	$32, %r10b
	je	.L834
	cmpb	$9, %r10b
	jne	.L820
.L834:
	addq	$1, %rbx
	jmp	.L819
	.p2align 4,,10
.L841:
	movzbl	(%rdx,%rbx), %r10d
	leaq	1(%rbx), %rax
	cmpb	$32, %r10b
	je	.L833
	cmpb	$9, %r10b
	jne	.L820
.L833:
	movq	%rax, %rbx
.L819:
	cmpq	%rbx, %r8
	movq	%rbx, (%r9)
	jne	.L841
.L816:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	ret
.L820:
	movq	%rbx, %rax
	jmp	.L822
	.p2align 4,,10
.L842:
	movzbl	(%rdx,%rax), %r10d
.L822:
	movl	%r10d, %r11d
	andl	$-33, %r11d
	subl	$65, %r11d
	cmpb	$25, %r11b
	jbe	.L823
	leal	-48(%r10), %r11d
	cmpb	$9, %r11b
	jbe	.L823
	cmpb	$95, %r10b
	jne	.L821
.L823:
	addq	$1, %rax
	cmpq	%r8, %rax
	movq	%rax, (%r9)
	jb	.L842
.L821:
	cmpq	%rbx, %rax
	je	.L816
	subq	%rbx, %rax
	cmpq	$10, %rax
	movq	%rax, %r9
	ja	.L816
	movzwl	36(%rcx), %edi
	testq	%rdi, %rdi
	je	.L816
	xorl	%esi, %esi
	addq	%rdx, %rbx
	.p2align 4,,10
.L832:
	xorl	%r8d, %r8d
	.p2align 4,,10
.L829:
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
	jne	.L828
	addq	$1, %r8
	cmpq	%r8, %r9
	jne	.L829
.L830:
	cmpb	$0, 64(%rcx,%r9)
	je	.L843
.L831:
	addq	$1, %rsi
	addq	$16, %rcx
	cmpq	%rdi, %rsi
	jne	.L832
	jmp	.L816
	.p2align 4,,10
.L828:
	cmpq	%r8, %r9
	jne	.L831
	jmp	.L830
	.p2align 4,,10
.L843:
	leal	1(%rsi), %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,15
	.def	hrntx_file_close;	.scl	3;	.type	32;	.endef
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
	je	.L847
	movq	$0, 1912(%rbx)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L859
.L847:
	xorl	%esi, %esi
.L846:
	movq	1880(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L848
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	jne	.L860
	movl	$7, %esi
.L848:
	movq	1888(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L844
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L851
	movq	$0, 1888(%rbx)
	movq	$0, 1904(%rbx)
.L844:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L860:
	movq	$0, 1880(%rbx)
	movq	$0, 1896(%rbx)
	jmp	.L848
	.p2align 4,,10
.L859:
	movl	$7, %esi
	jmp	.L846
	.p2align 4,,10
.L851:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
	.def	hrdbfw_unlock_native;	.scl	3;	.type	32;	.endef
hrdbfw_unlock_native:
	pushq	%rbp
	xorl	%r9d, %r9d
	xorl	%edx, %edx
	movl	$1, %r8d
	movabsq	$9223372036854775792, %rax
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	%rax, 64(%rsp)
	leaq	48(%rsp), %rax
	movq	$0, 48(%rsp)
	movq	$0, 56(%rsp)
	movq	$0, 72(%rsp)
	movq	%rax, 32(%rsp)
	call	*__imp_UnlockFileEx(%rip)
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,15
	.def	hrdbf_refresh_bytes;	.scl	3;	.type	32;	.endef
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
	call	*__imp_GetFileSizeEx(%rip)
	testl	%eax, %eax
	je	.L883
	movq	56(%rsp), %rax
	cmpq	$1073741824, %rax
	jg	.L883
	cmpq	%rbx, %rax
	jl	.L883
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L883
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	56(%rsp), %rdx
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %rsi
	je	.L883
	movq	56(%rsp), %r8
	testq	%r8, %r8
	je	.L871
	leaq	52(%rsp), %r12
	xorl	%ebx, %ebx
	movq	__imp_ReadFile(%rip), %rbp
	jmp	.L870
	.p2align 4,,10
.L884:
	movl	52(%rsp), %eax
	testl	%eax, %eax
	je	.L868
	movq	56(%rsp), %r8
	addq	%rax, %rbx
	cmpq	%rbx, %r8
	movq	%r8, %rax
	jbe	.L867
.L870:
	subl	%ebx, %r8d
	movq	%r12, %r9
	movq	%rdi, %rcx
	movl	$0, 52(%rsp)
	movq	$0, 32(%rsp)
	leaq	(%rsi,%rbx), %rdx
	call	*%rbp
	testl	%eax, %eax
	jne	.L884
.L868:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call	*__imp_VirtualFree(%rip)
.L883:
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
.L871:
	xorl	%eax, %eax
.L867:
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
	.def	hrdbf_file_stamp;	.scl	3;	.type	32;	.endef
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
	call	*__imp_GetSystemTime(%rip)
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
	.def	hrdbf_app_write;	.scl	3;	.type	32;	.endef
hrdbf_app_write:
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	subq	$72, %rsp
	cmpb	$0, (%rcx)
	je	.L890
	xorl	%r8d, %r8d
	.p2align 4,,10
.L889:
	addq	$1, %r8
	cmpb	$0, (%rsi,%r8)
	jne	.L889
	movl	%r8d, %ebx
.L888:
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
	.p2align 4,,10
.L890:
	xorl	%ebx, %ebx
	jmp	.L888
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
	.p2align 4,,15
	.def	hrdbfw_path;	.scl	3;	.type	32;	.endef
hrdbfw_path:
	movzbl	(%rcx), %eax
	testb	%al, %al
	je	.L948
	cmpb	$92, %al
	je	.L950
	cmpb	$47, %al
	jne	.L944
	cmpb	$47, 1(%rcx)
	movl	$47, %eax
	je	.L948
.L898:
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
	jmp	.L899
	.p2align 4,,10
.L900:
	cmpb	$47, %al
	cmove	%r9d, %eax
	movw	%ax, (%rdx,%rbx,2)
	addq	$1, %rbx
	movzbl	(%rcx,%rbx), %eax
	testb	%al, %al
	je	.L902
	cmpq	$259, %rbx
	je	.L897
.L901:
	cmpb	$31, %al
	jle	.L897
	movl	%eax, %r8d
	andl	$-9, %r8d
	cmpb	$34, %r8b
	je	.L897
	cmpb	$63, %al
	je	.L897
.L899:
	movl	%eax, %r8d
	andl	$-3, %r8d
	cmpb	$60, %r8b
	je	.L897
	cmpb	$124, %al
	je	.L897
	cmpb	$58, %al
	jne	.L900
	cmpq	$1, %rbx
	jne	.L897
	movzbl	(%rcx), %eax
	andl	$-33, %eax
	subl	$65, %eax
	cmpb	$25, %al
	ja	.L897
	movl	$58, %r8d
	movl	$2, %ebx
	movw	%r8w, 2(%rdx)
	movzbl	2(%rcx), %eax
	testb	%al, %al
	jne	.L901
.L902:
	xorl	%eax, %eax
	movq	%rdx, %rsi
	xorl	%r15d, %r15d
	movw	%ax, (%rdx,%rbx,2)
	leaq	.LC6(%rip), %rdi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %rbp
	leaq	.LC8(%rip), %r12
	jmp	.L918
	.p2align 4,,10
.L952:
	addq	$1, %r15
.L906:
	cmpq	%r15, %rbx
	jb	.L951
.L918:
	cmpq	%r15, %rbx
	je	.L905
	cmpw	$92, (%rsi,%r15,2)
	jne	.L952
.L905:
	movq	%r15, %r13
	subq	%rax, %r13
	je	.L907
	movzwl	-2(%rsi,%r15,2), %edx
	cmpw	$32, %dx
	je	.L908
	cmpw	$46, %dx
	je	.L908
	leaq	(%rsi,%rax,2), %r14
	movzwl	(%r14), %edx
.L909:
	xorl	%eax, %eax
	jmp	.L911
	.p2align 4,,10
.L912:
	movzwl	(%r14,%rax,2), %edx
.L911:
	cmpw	$46, %dx
	je	.L953
	addq	$1, %rax
	leaq	(%rax,%rax), %rdx
	cmpq	%rax, %r13
	jne	.L912
.L913:
	cmpw	$32, -2(%r14,%rdx)
	je	.L915
	jmp	.L914
	.p2align 4,,10
.L954:
	cmpw	$32, -2(%r14,%r13,2)
	jne	.L914
.L915:
	subq	$1, %r13
	jne	.L954
.L914:
	movq	%rdi, %r8
	movq	%r13, %rdx
	movq	%r14, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	movq	%rbp, %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	movq	%r12, %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	leaq	.LC9(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	leaq	.LC10(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	leaq	.LC11(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	leaq	.LC12(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	cmpq	$4, %r13
	jne	.L907
	movzwl	6(%r14), %eax
	subl	$48, %eax
	cmpw	$9, %ax
	ja	.L907
	leaq	.LC13(%rip), %r8
	movl	$3, %edx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L897
	leaq	.LC14(%rip), %r8
	movl	$3, %edx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	je	.L907
	.p2align 4,,10
.L897:
	xorl	%eax, %eax
.L893:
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
.L950:
	cmpb	$92, 1(%rcx)
	jne	.L898
.L948:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L944:
	testb	%al, %al
	js	.L948
	cmpb	$63, %al
	ja	.L898
	movabsq	$-9223367617333428225, %r8
	btq	%rax, %r8
	jnc	.L898
	jmp	.L948
	.p2align 4,,10
.L907:
	addq	$1, %r15
	movq	%r15, %rax
	jmp	.L906
	.p2align 4,,10
.L908:
	cmpq	$1, %r13
	je	.L955
	cmpq	$2, %r13
	jne	.L897
	addq	%rax, %rax
	leaq	(%rsi,%rax), %r14
	cmpw	$46, (%r14)
	jne	.L897
	movzwl	2(%rsi,%rax), %edx
	cmpw	$46, %dx
	je	.L909
	jmp	.L897
	.p2align 4,,10
.L953:
	testq	%rax, %rax
	je	.L923
	leaq	(%rax,%rax), %rdx
	movq	%rax, %r13
	jmp	.L913
	.p2align 4,,10
.L955:
	leaq	(%rsi,%rax,2), %r14
	movzwl	(%r14), %edx
	cmpw	$46, %dx
	jne	.L897
	jmp	.L909
.L951:
	cmpw	$92, (%rsi)
	je	.L897
	cmpq	$1, %rbx
	movl	$1, %eax
	je	.L893
	cmpw	$58, 2(%rsi)
	jne	.L893
	cmpq	$2, %rbx
	je	.L897
	cmpw	$92, 4(%rsi)
	jne	.L897
	jmp	.L893
	.p2align 4,,10
.L923:
	xorl	%r13d, %r13d
	jmp	.L914
	.p2align 4,,15
	.def	fpt_plan.part.7;	.scl	3;	.type	32;	.endef
fpt_plan.part.7:
	movzwl	6(%rcx), %r10d
	movl	(%rcx), %ecx
	rolw	$8, %r10w
	movzwl	%r10w, %r10d
	bswap	%ecx
	movl	%ecx, (%r9)
	testq	%r10, %r10
	je	.L964
	testl	%ecx, %ecx
	je	.L964
	movl	$1073741824, %r9d
	pushq	%rsi
	movl	%ecx, %r11d
	movq	%rdx, %rsi
	movq	%r9, %rax
	xorl	%edx, %edx
	pushq	%rbx
	divq	%r10
	cmpq	%rax, %r11
	ja	.L960
	movq	%r11, %rbx
	movq	64(%rsp), %rax
	imulq	%r10, %rbx
	cmpq	%rsi, %rbx
	movq	%rbx, (%rax)
	jb	.L960
	cmpq	$1073741816, %r8
	movl	$4, %r11d
	ja	.L956
	leaq	7(%r10,%r8), %rax
	xorl	%edx, %edx
	divq	%r10
	movq	%rax, %r8
	movq	%r9, %rax
	xorl	%edx, %edx
	subq	%rbx, %rax
	divq	%r10
	cmpq	%rax, %r8
	ja	.L956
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
.L964:
	movl	$1, %r11d
	movl	%r11d, %eax
	ret
	.p2align 4,,10
.L960:
	movl	$1, %r11d
.L956:
	movl	%r11d, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,15
	.def	fpt_fill.part.8;	.scl	3;	.type	32;	.endef
fpt_fill.part.8:
	movb	$1, 3(%rcx,%rdx)
	movb	$0, 2(%rcx,%rdx)
	movb	$0, 1(%rcx,%rdx)
	addq	%rcx, %rdx
	movl	%r8d, %ecx
	movb	$0, (%rdx)
	leaq	-4(%rdx), %r10
	movq	%rdx, %rax
.L967:
	movb	%cl, 7(%rax)
	subq	$1, %rax
	shrl	$8, %ecx
	cmpq	%rax, %r10
	jne	.L967
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.L966
	.p2align 4,,10
.L968:
	movzbl	(%r9,%rax), %ecx
	movb	%cl, 8(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.L968
.L966:
	ret
	.p2align 4,,15
	.def	hrntx_ts_key;	.scl	3;	.type	32;	.endef
hrntx_ts_key:
	movl	%ecx, %eax
	orl	%edx, %eax
	je	.L984
	movabsq	$4137408090565272301, %r11
	movl	%ecx, %ecx
	pushq	%r13
	subq	$1721120, %rcx
	pushq	%r12
	movq	%rcx, %rax
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movabsq	$3234497591006606311, %rsi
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
	movabsq	$-1896998432287073591, %rcx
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
	movabsq	$7429236654343298871, %rdx
	subq	%rcx, %r9
	movq	%r9, %rax
	movq	%r9, %rcx
	shrq	$2, %r9
	mulq	%rdx
	movq	%r9, %rax
	subq	%rdx, %rcx
	shrq	%rcx
	addq	%rdx, %rcx
	movabsq	$2070078458244228039, %rdx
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
	movabsq	$3858142551364089227, %rcx
	leaq	2(%r9,%r9,4), %r10
	movq	%r10, %rax
	mulq	%rcx
	movq	%rdx, %rcx
	movabsq	$-3689348814741910323, %rdx
	shrq	$5, %rcx
	addq	$1, %r9
	imulq	$153, %rcx, %rax
	addq	$2, %rax
	mulq	%rdx
	shrq	$2, %rdx
	subq	%rdx, %r9
	cmpq	$1529, %r10
	jbe	.L985
	subq	$9, %rcx
	cmpq	$3, %rcx
	adcq	$0, %r11
.L979:
	movl	%ebx, %eax
	movl	$274877907, %edx
	movl	$-2004318071, %r10d
	movabsq	$2361183241434822607, %r12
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
	movabsq	$2951479051793528259, %r12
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
	movabsq	$-3689348814741910323, %r12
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
.L985:
	addq	$3, %rcx
	jmp	.L979
	.p2align 4,,10
.L984:
	leaq	17(%r8), %rax
	.p2align 4,,10
.L976:
	movb	$48, (%r8)
	addq	$1, %r8
	cmpq	%r8, %rax
	jne	.L976
	ret
	.p2align 4,,15
	.def	hrcdx_tree_capacity.part.16;	.scl	3;	.type	32;	.endef
hrcdx_tree_capacity.part.16:
	testq	%rcx, %rcx
	movl	%edx, %r9d
	movl	$512, %eax
	je	.L986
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
	jbe	.L992
	addl	$8, %r9d
	movl	$500, %eax
	xorl	%edx, %edx
	divl	%r9d
	movq	%rcx, %r8
	movl	%eax, %r9d
	leaq	-1(%r9), %r10
	.p2align 4,,10
.L989:
	addq	%r10, %rcx
	xorl	%edx, %edx
	movq	%rcx, %rax
	divq	%r9
	addq	%rax, %r8
	cmpq	$1, %rax
	movq	%rax, %rcx
	ja	.L989
	xorl	%eax, %eax
	cmpq	$131072, %r8
	jbe	.L988
.L986:
	ret
.L992:
	movq	%rax, %r8
.L988:
	movq	%r8, %rax
	salq	$9, %rax
	ret
	.p2align 4,,15
	.def	hrcdx_options.isra.17;	.scl	3;	.type	32;	.endef
hrcdx_options.isra.17:
	movl	36(%rdx), %r11d
	movl	40(%rdx), %r9d
	testl	%r11d, %r11d
	setne	%al
	addl	$96, %eax
	testl	%r9d, %r9d
	je	.L998
	orl	$4, %eax
.L998:
	movl	44(%rdx), %r10d
	testl	%r10d, %r10d
	je	.L999
	orl	$8, %eax
.L999:
	movb	%al, 14(%rcx)
	movl	44(%rdx), %r9d
	testl	%r9d, %r9d
	je	.L1004
	movl	56(%rdx), %eax
	testl	%eax, %eax
	je	.L1004
	leaq	(%rcx,%r8), %r9
	xorl	%eax, %eax
	.p2align 4,,10
.L1001:
	movq	48(%rdx), %r8
	movzbl	(%r8,%rax), %r8d
	movb	%r8b, 513(%r9,%rax)
	movl	56(%rdx), %r8d
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.L1001
	addl	$1, %eax
	movl	%eax, %edx
	movzbl	%ah, %eax
	movb	%dl, 506(%rcx)
	movb	%al, 507(%rcx)
	ret
	.p2align 4,,10
.L1004:
	xorl	%eax, %eax
	movl	$1, %edx
	movb	%dl, 506(%rcx)
	movb	%al, 507(%rcx)
	ret
	.p2align 4,,15
	.def	hrntx_file_has_custom.part.20;	.scl	3;	.type	32;	.endef
hrntx_file_has_custom.part.20:
	movl	1872(%rcx), %edx
	cmpl	$1, %edx
	je	.L1007
	testl	%edx, %edx
	je	.L1011
	movl	248(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.L1013
	leaq	456(%rcx), %rax
	subl	$2, %edx
	imulq	$208, %rdx, %rdx
	leaq	664(%rcx,%rdx), %rdx
	.p2align 4,,10
.L1010:
	movl	(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L1013
	addq	$208, %rax
	cmpq	%rdx, %rax
	jne	.L1010
.L1011:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L1013:
	movl	$1, %eax
	ret
	.p2align 4,,10
.L1007:
	movl	40(%rcx), %r8d
	xorl	%eax, %eax
	testl	%r8d, %r8d
	setne	%al
	ret
	.section .rdata,"dr"
.LC15:
	.ascii "DBFNTX\0"
.LC16:
	.ascii "DBFCDX\0"
	.text
	.p2align 4,,15
	.def	hrdbf_driver_mode.part.21;	.scl	3;	.type	32;	.endef
hrdbf_driver_mode.part.21:
	pushq	%r12
	movl	$1, %eax
	movl	$1, %r9d
	xorl	%r8d, %r8d
	pushq	%rbp
	leaq	.LC15(%rip), %r12
	xorl	%r10d, %r10d
	pushq	%rdi
	leaq	.LC16(%rip), %rbp
	movl	$68, %edi
	pushq	%rsi
	movl	$68, %esi
	pushq	%rbx
	jmp	.L1021
	.p2align 4,,10
.L1025:
	movzbl	(%r12,%r8), %esi
	movzbl	0(%rbp,%r8), %edi
.L1021:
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
	jne	.L1025
	testl	%r9d, %r9d
	jne	.L1023
	testl	%eax, %eax
	je	.L1026
.L1016:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.L1023:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.L1026:
	movl	$-1, %eax
	jmp	.L1016
	.p2align 4,,15
	.def	hrdbf_app_scope_match.part.22;	.scl	3;	.type	32;	.endef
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
	jne	.L1056
.L1028:
	addq	$544, %rdx
	cmpl	$1, %esi
	jne	.L1042
	movl	$1, %eax
.L1027:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.L1042:
	movl	-12(%rdx), %r9d
	movl	$1, %esi
	testl	%r9d, %r9d
	je	.L1028
.L1056:
	movl	-8(%rdx), %ebx
	movq	16(%rcx), %rax
	movq	(%rcx), %r11
	testq	%rbx, %rbx
	movl	4(%rax,%r8), %eax
	je	.L1029
	addq	%rax, %r11
	movzbl	(%rdx), %r9d
	movzbl	(%r11), %r10d
	cmpb	%r9b, %r10b
	jne	.L1030
	xorl	%eax, %eax
	jmp	.L1031
	.p2align 4,,10
.L1034:
	movzbl	(%r11,%rax), %r10d
	movzbl	(%rdx,%rax), %r9d
	cmpb	%r9b, %r10b
	jne	.L1030
.L1031:
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L1034
.L1029:
	movl	204(%rcx), %eax
	testl	%eax, %eax
	je	.L1028
	xorl	%eax, %eax
.L1040:
	testl	%eax, %eax
	setg	%al
.L1039:
	testl	%esi, %esi
	je	.L1028
	testb	%al, %al
	je	.L1028
.L1045:
	xorl	%eax, %eax
	jmp	.L1027
	.p2align 4,,10
.L1030:
	cmpb	%r9b, %r10b
	movl	204(%rcx), %eax
	jnb	.L1057
	testl	%eax, %eax
	je	.L1035
	movl	$1, %eax
	jmp	.L1040
	.p2align 4,,10
.L1057:
	testl	%eax, %eax
	je	.L1043
	cmpl	$1, %esi
	jne	.L1045
	movl	%edi, %eax
	jmp	.L1040
	.p2align 4,,10
.L1043:
	movl	$1, %eax
	jmp	.L1039
	.p2align 4,,10
.L1035:
	cmpl	$1, %esi
	je	.L1028
	xorl	%eax, %eax
	jmp	.L1027
	.p2align 4,,15
	.def	hrdbf_app_view_active;	.scl	3;	.type	32;	.endef
hrdbf_app_view_active:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	movl	$1, %eax
	imulq	$126432, %rdx, %rdx
	leaq	(%r8,%rdx), %rcx
	cmpq	$0, 122320(%rcx)
	jne	.L1065
	movl	121996(%rcx), %r11d
	testl	%r11d, %r11d
	je	.L1067
.L1065:
	ret
	.p2align 4,,10
.L1067:
	movl	hrdbf_app_set_del(%rip), %r10d
	testl	%r10d, %r10d
	je	.L1060
	movl	119284(%rcx), %r9d
	testl	%r9d, %r9d
	je	.L1060
	movl	119264(%rcx), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%r8,%rdx)
	jne	.L1065
.L1060:
	subq	$40, %rsp
	call	hrdbf_app_scope_active
	testl	%eax, %eax
	setne	%al
	addq	$40, %rsp
	movzbl	%al, %eax
	ret
	.p2align 4,,15
	.def	hrdbf_app_meta_eq.part.24;	.scl	3;	.type	32;	.endef
hrdbf_app_meta_eq.part.24:
	testq	%rdx, %rdx
	je	.L1101
	xorl	%r9d, %r9d
.L1085:
	movzbl	(%rcx,%r9), %r10d
	movzbl	(%r8,%r9), %eax
	cmpb	$92, %r10b
	je	.L1086
	leal	-97(%r10), %r11d
	cmpb	$25, %r11b
	ja	.L1089
	subl	$32, %r10d
	cmpb	$92, %al
	je	.L1094
.L1099:
	pushq	%rbx
	.p2align 4,,10
.L1072:
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpb	$26, %bl
	cmovb	%r11d, %eax
.L1073:
	cmpb	%r10b, %al
	jne	.L1079
.L1075:
	addq	$1, %r9
	cmpq	%rdx, %r9
	je	.L1102
	movzbl	(%rcx,%r9), %r10d
	movzbl	(%r8,%r9), %eax
	cmpb	$92, %r10b
	je	.L1070
	leal	-97(%r10), %r11d
	cmpb	$25, %r11b
	ja	.L1071
	subl	$32, %r10d
	cmpb	$92, %al
	jne	.L1072
.L1079:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L1070:
	cmpb	$92, %al
	je	.L1075
	movl	$47, %r10d
	jmp	.L1072
	.p2align 4,,10
.L1071:
	cmpb	$92, %al
	jne	.L1072
	movl	$47, %eax
	jmp	.L1073
	.p2align 4,,10
.L1086:
	cmpb	$92, %al
	jne	.L1103
.L1095:
	addq	$1, %r9
	cmpq	%rdx, %r9
	jne	.L1085
.L1101:
	movl	$1, %eax
	ret
	.p2align 4,,10
.L1103:
	movl	$47, %r10d
	jmp	.L1099
	.p2align 4,,10
.L1102:
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L1089:
	cmpb	$92, %al
	jne	.L1099
	movl	$47, %eax
	cmpb	%r10b, %al
	je	.L1095
.L1094:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.def	hrntx_file_missing;	.scl	3;	.type	32;	.endef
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
	jne	.L1111
.L1104:
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L1111:
	xorl	%r9d, %r9d
	movl	$-2147483648, %edx
	movq	%rbx, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1, %r8d
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	cmpq	$-1, %rax
	je	.L1112
	movq	%rax, %rcx
	call	*__imp_CloseHandle(%rip)
	xorl	%eax, %eax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L1112:
	call	*__imp_GetLastError(%rip)
	subl	$2, %eax
	cmpl	$1, %eax
	setbe	%al
	movzbl	%al, %eax
	jmp	.L1104
	.section .rdata,"dr"
.LC17:
	.ascii "cdx\0"
.LC18:
	.ascii "ntx\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_has_unopened_sibling;	.scl	3;	.type	32;	.endef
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
	ja	.L1114
	testq	%rbx, %rbx
	je	.L1139
	imulq	$260, %rdx, %rdx
	leaq	hrdbf_app_data_stem(%rip), %rax
	leaq	32(%rsp), %rsi
	leaq	(%rsi,%rbx), %r8
	addq	%rax, %rdx
	movq	%rsi, %rax
	.p2align 4,,10
.L1117:
	movzbl	(%rdx), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rax)
	cmpq	%r8, %rax
	jne	.L1117
.L1118:
	movb	$46, 32(%rsp,%rbx)
	xorl	%edi, %edi
	addq	%rsi, %rbx
	movb	$0, 32(%rsp,%r9)
	leaq	.LC17(%rip), %r13
	leaq	.LC18(%rip), %r12
.L1116:
	testl	%edi, %edi
	movq	%r12, %r15
	cmovne	%r13, %r15
	xorl	%r14d, %r14d
	.p2align 4,,10
.L1123:
	xorl	%eax, %eax
.L1121:
	btl	%eax, %r14d
	movzbl	(%r15,%rax), %edx
	jnc	.L1119
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
.L1119:
	movb	%dl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	jne	.L1121
	movq	%rsi, %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	js	.L1122
.L1125:
	addl	$1, %r14d
	cmpl	$8, %r14d
	jne	.L1123
	cmpl	$1, %edi
	jne	.L1140
	xorl	%eax, %eax
.L1113:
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
.L1122:
	call	hrntx_file_missing
	testl	%eax, %eax
	jne	.L1125
.L1114:
	movl	$1, %eax
	jmp	.L1113
	.p2align 4,,10
.L1140:
	movl	$1, %edi
	jmp	.L1116
.L1139:
	leaq	32(%rsp), %rsi
	jmp	.L1118
	.p2align 4,,15
	.def	hrdbf_guard_take.isra.28;	.scl	3;	.type	32;	.endef
hrdbf_guard_take.isra.28:
	pushq	%rbp
	movl	$1, %r9d
	movabsq	$9223372036854775792, %rax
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
	call	*__imp_LockFileEx(%rip)
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,15
	.def	hrdbf_record_range.isra.30;	.scl	3;	.type	32;	.endef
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
	jne	.L1152
	movq	%rdx, 40(%rsp)
	xorl	%r8d, %r8d
	movl	$3, %edx
	movl	%r9d, 32(%rsp)
	movl	%eax, %r9d
	call	*__imp_LockFileEx(%rip)
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,10
.L1152:
	movq	%rdx, 32(%rsp)
	movl	%eax, %r8d
	xorl	%edx, %edx
	call	*__imp_UnlockFileEx(%rip)
	leave
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,15
	.def	write_handle;	.scl	3;	.type	32;	.endef
write_handle:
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
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L1156
	leaq	60(%rsp), %r12
	testq	%rbx, %rbx
	movq	__imp_WriteFile(%rip), %rbp
	jne	.L1157
	jmp	.L1158
	.p2align 4,,10
.L1169:
	movl	60(%rsp), %eax
	cmpq	%rax, %rbx
	jb	.L1156
	testl	%eax, %eax
	je	.L1156
	addq	%rax, %rsi
	subq	%rax, %rbx
	je	.L1158
.L1157:
	movl	$0, 60(%rsp)
	movq	%r12, %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movq	$0, 32(%rsp)
	movq	%rdi, %rcx
	call	*%rbp
	testl	%eax, %eax
	jne	.L1169
.L1156:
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
.L1158:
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
	.def	hrdbf_file_write_memo_locked.part.33;	.scl	3;	.type	32;	.endef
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
	je	.L1173
	movq	32984(%rcx), %r10
	cmpq	$511, %r10
	jbe	.L1173
	movq	%rdx, %rdi
	movq	(%rcx), %rdx
	movq	%r9, %r12
	movq	%r8, %rsi
	movq	%rcx, %rbx
	movzbl	(%rdx), %edx
	cmpb	$-11, %dl
	je	.L1215
	cmpb	$-125, %dl
	jne	.L1173
	movl	(%rax), %eax
	leal	-1(%rax), %edx
	movl	%eax, 72(%rsp)
	cmpl	$2097151, %edx
	ja	.L1173
	salq	$9, %rax
	cmpq	%rax, %r10
	movq	%rax, 80(%rsp)
	ja	.L1173
	cmpq	$1073741822, %rax
	movl	$4, %ebp
	ja	.L1170
	movl	$1073741822, %edx
	subq	%rax, %rdx
	cmpq	%rdx, %r8
	ja	.L1170
	leaq	2(%r8), %rbp
	xorl	%ecx, %ecx
	movl	$4, %r9d
	leaq	0(%rbp,%rax), %rdx
	movl	$12288, %r8d
	movq	%rdx, 88(%rsp)
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %r13
	je	.L1180
	xorl	%eax, %eax
	cmpq	$0, 32984(%rbx)
	je	.L1184
	.p2align 4,,10
.L1181:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	32984(%rbx), %rax
	jb	.L1181
.L1184:
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L1183
	.p2align 4,,10
.L1182:
	movzbl	(%rdi,%rax), %ecx
	leaq	0(%r13,%rax), %rdx
	addq	$1, %rax
	addq	80(%rsp), %rdx
	cmpq	%rax, %rsi
	movb	%cl, (%rdx)
	jne	.L1182
.L1183:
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
	jmp	.L1214
	.p2align 4,,10
.L1173:
	movl	$1, %ebp
.L1170:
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
.L1215:
	leaq	88(%rsp), %rdx
	movq	%rax, %rcx
	movq	%rdx, 48(%rsp)
	leaq	80(%rsp), %rdx
	movq	%rdx, 40(%rsp)
	leaq	76(%rsp), %rdx
	movq	%rdx, 32(%rsp)
	leaq	72(%rsp), %r9
	movq	%r10, %rdx
	call	fpt_plan.part.7
	testl	%eax, %eax
	movl	%eax, %ebp
	jne	.L1170
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	88(%rsp), %rdx
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %r13
	je	.L1180
	xorl	%eax, %eax
	cmpq	$0, 32984(%rbx)
	je	.L1179
	.p2align 4,,10
.L1176:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	32984(%rbx), %rax
	jb	.L1176
.L1179:
	movl	76(%rsp), %eax
	movq	%rdi, %r9
	movq	%r13, %rcx
	movq	%rsi, %r8
	movq	80(%rsp), %rdx
	bswap	%eax
	movl	%eax, 0(%r13)
	call	fpt_fill.part.8
	movq	80(%rsp), %rdx
	movq	88(%rsp), %r9
	movq	34032(%rbx), %rcx
	subq	%rdx, %r9
.L1214:
	leaq	0(%r13,%rdx), %r8
	call	write_handle
	movq	__imp_VirtualFree(%rip), %rsi
	testl	%eax, %eax
	movl	%eax, %ebp
	jne	.L1177
	movq	34032(%rbx), %rcx
	xorl	%edx, %edx
	movl	$4, %r9d
	movq	%r13, %r8
	call	write_handle
	testl	%eax, %eax
	movl	%eax, %ebp
	jne	.L1177
	xorl	%edx, %edx
	movq	32976(%rbx), %rcx
	movl	$32768, %r8d
	call	*%rsi
	testl	%eax, %eax
	je	.L1192
	movq	88(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movl	72(%rsp), %eax
	movl	%eax, (%r12)
	jmp	.L1170
	.p2align 4,,10
.L1180:
	movl	$8, %ebp
	jmp	.L1170
.L1192:
	movl	$7, %ebp
	.p2align 4,,10
.L1177:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	*%rsi
	jmp	.L1170
	.p2align 4,,15
	.def	hrdbfw_create_new;	.scl	3;	.type	32;	.endef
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
	call	*__imp_CreateFileW(%rip)
	movl	$0, 76(%rsp)
	movq	%rax, %rbx
	xorl	%eax, %eax
	cmpq	$-1, %rbx
	je	.L1216
	movq	%rbx, %rcx
	movl	%edi, %r8d
	movq	%rbp, %rdx
	movq	$0, 32(%rsp)
	leaq	76(%rsp), %r9
	call	*__imp_WriteFile(%rip)
	movq	%rbx, %rcx
	testl	%eax, %eax
	jne	.L1229
.L1218:
	call	*__imp_CloseHandle(%rip)
.L1219:
	movq	%rsi, %rcx
	call	*__imp_DeleteFileW(%rip)
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	negl	%eax
.L1216:
	addq	$88, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L1229:
	cmpl	%edi, 76(%rsp)
	jne	.L1218
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L1219
	movl	$1, %eax
	jmp	.L1216
	.p2align 4,,15
	.def	hrntx_file_flush.part.36;	.scl	3;	.type	32;	.endef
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
	je	.L1262
	movq	1912(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L1233
	movq	$0, 1912(%rsi)
	call	*__imp_CloseHandle(%rip)
.L1233:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%rbx, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1073741824, %edx
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	cmpq	$-1, %rax
	movq	%rax, %rdi
	je	.L1262
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L1238
	movq	%rdi, %rcx
	movq	__imp_SetEndOfFile(%rip), %r14
	call	*%r14
	testl	%eax, %eax
	je	.L1238
	movq	1896(%rsi), %r8
	testq	%r8, %r8
	je	.L1237
	leaq	76(%rsp), %r13
	xorl	%ebx, %ebx
	movq	__imp_WriteFile(%rip), %r12
	jmp	.L1236
	.p2align 4,,10
.L1264:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.L1238
	movq	1896(%rsi), %r8
	addq	%rax, %rbx
	cmpq	%rbx, %r8
	jbe	.L1237
.L1236:
	movq	1880(%rsi), %rdx
	subl	%ebx, %r8d
	movq	%r13, %r9
	movq	%rdi, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	addq	%rbx, %rdx
	call	*%r12
	testl	%eax, %eax
	jne	.L1264
.L1238:
	movq	%rdi, %rcx
.L1263:
	call	*__imp_CloseHandle(%rip)
.L1262:
	movl	$7, %eax
.L1230:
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
.L1237:
	movq	%rdi, %rcx
	call	*%r14
	movq	%rdi, %rcx
	testl	%eax, %eax
	je	.L1263
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L1262
	movl	$0, 1920(%rsi)
	xorl	%eax, %eax
	jmp	.L1230
	.p2align 4,,15
	.def	hrntx_file_flush;	.scl	3;	.type	32;	.endef
hrntx_file_flush:
	movl	1920(%rcx), %eax
	testl	%eax, %eax
	je	.L1265
	cmpq	$0, 1880(%rcx)
	je	.L1265
	cmpq	$0, 1896(%rcx)
	jne	.L1270
.L1265:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L1270:
	jmp	hrntx_file_flush.part.36
	.p2align 4,,15
	.def	hrdbf_file_replace_image;	.scl	3;	.type	32;	.endef
hrdbf_file_replace_image:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movl	$6, %esi
	pushq	%rbx
	subq	$40, %rsp
	cmpb	$0, 40(%rcx)
	je	.L1271
	movl	34028(%rcx), %eax
	testl	%eax, %eax
	je	.L1271
	cmpl	$1, 34020(%rcx)
	jne	.L1271
	movq	34040(%rcx), %r10
	testq	%r10, %r10
	je	.L1271
	movzwl	32(%rcx), %eax
	movl	$1, %esi
	cmpq	%r8, %rax
	jb	.L1284
.L1271:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L1284:
	movq	%r8, %r9
	movq	%r8, %rdi
	movq	%rdx, %rbp
	leaq	(%rdx,%rax), %r8
	subq	%rax, %r9
	movq	%rcx, %rbx
	movq	%rax, %rdx
	movq	%r10, %rcx
	call	write_handle
	testl	%eax, %eax
	movl	%eax, %esi
	jne	.L1271
	movq	34040(%rbx), %rcx
	xorl	%edx, %edx
	movq	%rbp, %r8
	movzwl	32(%rbx), %r9d
	call	write_handle
	testl	%eax, %eax
	movl	%eax, %esi
	jne	.L1271
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	34040(%rbx), %rcx
	movq	%rdi, %rdx
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L1274
	movq	34040(%rbx), %rcx
	call	*__imp_SetEndOfFile(%rip)
	testl	%eax, %eax
	jne	.L1271
.L1274:
	movl	$7, %esi
	jmp	.L1271
	.p2align 4,,15
	.def	hrntx_file_sync.isra.38.part.39;	.scl	3;	.type	32;	.endef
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
	je	.L1286
	movq	(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L1289
	movq	$0, (%rsi)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L1286
.L1289:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%rbx, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1073741824, %edx
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	cmpq	$-1, %rax
	movq	%rax, %rbx
	je	.L1286
	movq	%rax, %rcx
	call	*__imp_FlushFileBuffers(%rip)
	movq	%rbx, %rcx
	movl	%eax, %esi
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L1286
	xorl	%eax, %eax
	testl	%esi, %esi
	jne	.L1285
	.p2align 4,,10
.L1286:
	movl	$7, %eax
.L1285:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,15
	.def	hrdbf_skip.part.40;	.scl	3;	.type	32;	.endef
hrdbf_skip.part.40:
	testq	%rdx, %rdx
	movb	$0, 38(%rcx)
	movq	24(%rcx), %rax
	jle	.L1308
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
.L1310:
	testl	%r9d, %r9d
	movl	$1, %eax
	jne	.L1317
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L1317:
	cmpq	%r9, 24(%rcx)
	seta	%al
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L1308:
	movq	%rdx, %r8
	negq	%r8
	cmpq	%rax, %r8
	jb	.L1311
	xorl	%eax, %eax
	movq	$1, 24(%rcx)
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	movb	$1, 38(%rcx)
	ret
	.p2align 4,,10
.L1311:
	addq	%rdx, %rax
	movl	16(%rcx), %r9d
	movq	%rax, 24(%rcx)
	jmp	.L1310
	.p2align 4,,15
	.def	hrdbf_write_int64_scaled.part.43;	.scl	3;	.type	32;	.endef
hrdbf_write_int64_scaled.part.43:
	movzbl	13(%rdx), %eax
	movq	%rdx, %r11
	cmpl	%r9d, %eax
	jb	.L1319
	subl	%r9d, %eax
	movq	%r8, %rdx
	movl	%eax, %r9d
	je	.L1340
	movabsq	$1844674407370955160, %r10
	pushq	%rbx
	movabsq	$922337203685477580, %rbx
	leaq	(%r8,%rbx), %rax
	cmpq	%r10, %rax
	ja	.L1332
	xorl	%eax, %eax
	jmp	.L1322
	.p2align 4,,10
.L1327:
	leaq	(%r8,%rbx), %rdx
	cmpq	%r10, %rdx
	ja	.L1332
.L1322:
	leaq	(%r8,%r8,4), %r8
	addl	$1, %eax
	addq	%r8, %r8
	cmpl	%r9d, %eax
	movq	%r8, %rdx
	jne	.L1327
	movzwl	14(%r11), %r8d
	leaq	(%rcx,%r8), %rax
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.L1328:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.L1328
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L1319:
	subl	%eax, %r9d
	movl	$1, %r10d
	xorl	%eax, %eax
	.p2align 4,,10
.L1323:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%r9d, %eax
	jne	.L1323
	movq	%r8, %rax
	cqto
	idivq	%r10
	movq	%rdx, %r9
	sarq	$63, %r9
	xorq	%r9, %rdx
	subq	%r9, %rdx
	addq	%rdx, %rdx
	cmpq	%rdx, %r10
	jle	.L1347
.L1324:
	movzwl	14(%r11), %r8d
	leaq	(%rcx,%r8), %rdx
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.L1326:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.L1326
.L1341:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L1332:
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L1347:
	sarq	$63, %r8
	orq	$1, %r8
	addq	%r8, %rax
	jmp	.L1324
.L1340:
	movzwl	14(%r11), %r8d
	leaq	(%rcx,%r8), %rax
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.L1343:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.L1343
	jmp	.L1341
	.p2align 4,,15
	.def	hrdbf_write_int64_double.part.44;	.scl	3;	.type	32;	.endef
hrdbf_write_int64_double.part.44:
	movzbl	13(%rdx), %r8d
	testl	%r8d, %r8d
	je	.L1349
	movsd	.LC1(%rip), %xmm0
	xorl	%eax, %eax
	.p2align 4,,10
.L1350:
	mulsd	%xmm0, %xmm2
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.L1350
.L1349:
	comisd	.LC19(%rip), %xmm2
	movl	$4, %eax
	ja	.L1348
	movsd	.LC20(%rip), %xmm0
	comisd	%xmm2, %xmm0
	ja	.L1348
	cvttsd2siq	%xmm2, %rax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rax, %xmm0
	subsd	%xmm0, %xmm2
	comisd	.LC21(%rip), %xmm2
	jnb	.L1367
	movsd	.LC22(%rip), %xmm0
	comisd	%xmm2, %xmm0
	adcq	$-1, %rax
.L1354:
	movzwl	14(%rdx), %r8d
	movq	%rax, %rdx
	leaq	(%rcx,%r8), %rax
	leaq	8(%rcx,%r8), %rcx
	.p2align 4,,10
.L1356:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.L1356
	xorl	%eax, %eax
.L1348:
	ret
	.p2align 4,,10
.L1367:
	addq	$1, %rax
	jmp	.L1354
	.p2align 4,,15
	.def	hrdbf_write_int32_scaled.part.45;	.scl	3;	.type	32;	.endef
hrdbf_write_int32_scaled.part.45:
	cmpl	$17, %r9d
	pushq	%rsi
	pushq	%rbx
	movzbl	13(%rdx), %ebx
	ja	.L1384
	cmpb	$17, %bl
	ja	.L1384
	movq	%rdx, %r11
	movzbl	%bl, %edx
	cmpl	%edx, %r9d
	ja	.L1370
	subl	%r9d, %edx
	movq	%r8, %rsi
	je	.L1371
	movabsq	$922337203685477580, %rbx
	movabsq	$1844674407370955160, %r10
	leaq	(%r8,%rbx), %rax
	cmpq	%r10, %rax
	ja	.L1384
	xorl	%eax, %eax
	jmp	.L1372
	.p2align 4,,10
.L1378:
	leaq	(%r8,%rbx), %r9
	cmpq	%r10, %r9
	ja	.L1384
.L1372:
	leaq	(%r8,%r8,4), %r8
	addl	$1, %eax
	addq	%r8, %r8
	cmpl	%edx, %eax
	movq	%r8, %rsi
	jne	.L1378
.L1371:
	movzwl	14(%r11), %eax
	movl	$4294967295, %edx
	addq	%rax, %rcx
	movl	$2147483648, %eax
	addq	%rax, %rsi
	movl	$4, %eax
	cmpq	%rdx, %rsi
	ja	.L1368
	movl	%r8d, (%rcx)
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L1384:
	movl	$4, %eax
.L1368:
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L1370:
	subl	%edx, %r9d
	je	.L1373
	xorl	%eax, %eax
	movl	$1, %r10d
	.p2align 4,,10
.L1374:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%r9d, %eax
	jne	.L1374
	movq	%r8, %rax
	cqto
	idivq	%r10
	testb	%bl, %bl
	movq	%rax, %r9
	je	.L1375
	movq	%rdx, %rax
	sarq	$63, %rax
	xorq	%rax, %rdx
	subq	%rax, %rdx
	addq	%rdx, %rdx
	cmpq	%r10, %rdx
	jl	.L1375
	sarq	$63, %r8
	orq	$1, %r8
	addq	%r8, %r9
.L1375:
	movzwl	14(%r11), %eax
	movl	$2147483648, %edx
	movl	$4294967295, %r8d
	addq	%r9, %rdx
	addq	%rax, %rcx
	cmpq	%r8, %rdx
	movl	$4, %eax
	ja	.L1368
	movl	%r9d, (%rcx)
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L1373:
	movq	%r8, %r9
	jmp	.L1375
	.p2align 4,,15
	.def	hrdbf_write_int32_double.part.46;	.scl	3;	.type	32;	.endef
hrdbf_write_int32_double.part.46:
	movzbl	13(%rdx), %r8d
	xorl	%eax, %eax
	movsd	.LC1(%rip), %xmm0
	testl	%r8d, %r8d
	movl	%r8d, %r9d
	je	.L1417
	.p2align 4,,10
.L1397:
	mulsd	%xmm0, %xmm2
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.L1397
	comisd	.LC23(%rip), %xmm2
	movl	$4, %eax
	ja	.L1396
	movsd	.LC24(%rip), %xmm0
	comisd	%xmm2, %xmm0
	ja	.L1396
	cvttsd2siq	%xmm2, %r8
	testb	%r9b, %r9b
	je	.L1399
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%r8, %xmm0
	subsd	%xmm0, %xmm2
	comisd	.LC21(%rip), %xmm2
	jb	.L1416
	addq	$1, %r8
.L1399:
	movzwl	14(%rdx), %eax
	movl	$2147483648, %edx
	movl	$4294967295, %r9d
	addq	%r8, %rdx
	addq	%rax, %rcx
	cmpq	%r9, %rdx
	movl	$4, %eax
	ja	.L1396
	movl	%r8d, (%rcx)
	xorl	%eax, %eax
.L1396:
	ret
	.p2align 4,,10
.L1416:
	movsd	.LC22(%rip), %xmm0
	comisd	%xmm2, %xmm0
	adcq	$-1, %r8
	jmp	.L1399
	.p2align 4,,10
.L1417:
	comisd	.LC23(%rip), %xmm2
	movl	$4, %eax
	ja	.L1396
	movsd	.LC24(%rip), %xmm0
	comisd	%xmm2, %xmm0
	ja	.L1396
	cvttsd2siq	%xmm2, %r8
	jmp	.L1399
	.p2align 4,,15
	.def	hrntx_find_field.part.54;	.scl	3;	.type	32;	.endef
hrntx_find_field.part.54:
	movzwl	36(%rcx), %eax
	testl	%eax, %eax
	je	.L1442
	pushq	%r12
	pushq	%rbp
	xorl	%ebp, %ebp
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	pushq	%rbx
	.p2align 4,,10
.L1420:
	testq	%r8, %r8
	movl	%ebp, %r12d
	movzbl	64(%rdi), %r9d
	je	.L1426
	xorl	%r11d, %r11d
	testb	%r9b, %r9b
	jne	.L1427
	jmp	.L1422
	.p2align 4,,10
.L1425:
	addq	$1, %r11
	cmpq	%r8, %r11
	je	.L1421
	movzbl	64(%rdi,%r11), %r9d
	testb	%r9b, %r9b
	je	.L1422
.L1427:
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
	je	.L1425
.L1422:
	addq	$1, %rbp
	addq	$16, %rdi
	cmpl	%ebp, %eax
	ja	.L1420
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.L1421:
	cmpq	$11, %r8
	je	.L1429
	movl	%r12d, %r9d
	salq	$4, %r9
	addq	%rcx, %r9
	movzbl	64(%r8,%r9), %r9d
.L1426:
	testb	%r9b, %r9b
	jne	.L1422
.L1429:
	popq	%rbx
	movl	%r12d, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.L1442:
	ret
	.section .rdata,"dr"
.LC25:
	.ascii " exceeds the 1 GiB limit\0"
	.text
	.p2align 4,,15
	.def	fcat.constprop.77;	.scl	3;	.type	32;	.endef
fcat.constprop.77:
	movl	fsink_len(%rip), %eax
	leaq	fsink(%rip), %r9
	leaq	159(%r9), %r8
	addq	%r9, %rax
	cmpq	%r8, %rax
	jnb	.L1446
	leaq	.LC25(%rip), %rdx
	movl	$32, %ecx
	jmp	.L1447
	.p2align 4,,10
.L1449:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	je	.L1446
.L1447:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jb	.L1449
.L1446:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, fsink_len(%rip)
	ret
	.section .rdata,"dr"
	.align 8
.LC26:
	.ascii "path is not a supported plain file path (reserved device name or characters)\0"
	.align 8
.LC27:
	.ascii "OS open failed (2=missing, 5=access denied, 32=another program has it open)\0"
.LC28:
	.ascii "DBF sharing/lock conflict\0"
.LC29:
	.ascii "GetFileSizeEx failed\0"
	.align 8
.LC30:
	.ascii "file has fewer than the 33 header bytes\0"
.LC31:
	.ascii "file size \0"
	.align 8
.LC32:
	.ascii "file size is not a whole number of pages\0"
	.align 8
.LC33:
	.ascii "out of memory snapshotting the file\0"
.LC34:
	.ascii "OS read failed\0"
	.align 8
.LC35:
	.ascii "file changed size while being read\0"
	.text
	.p2align 4,,15
	.def	hrdbfw_snapshot_ex;	.scl	3;	.type	32;	.endef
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
	je	.L1509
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
	call	*__imp_CreateFileW(%rip)
	cmpq	$-1, %rax
	movq	%rax, %rbx
	je	.L1510
	cmpl	$1, 64(%rbp)
	movq	%rax, (%r12)
	jle	.L1456
	movabsq	$9223372036854775792, %rax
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
	call	*__imp_LockFileEx(%rip)
	testl	%eax, %eax
	je	.L1511
.L1456:
	leaq	72(%rsp), %rdx
	movq	%rbx, %rcx
	movq	__imp_GetFileSizeEx(%rip), %r14
	call	*%r14
	testl	%eax, %eax
	je	.L1512
	movq	72(%rsp), %rcx
	cmpq	48(%rbp), %rcx
	jl	.L1513
	cmpq	$1073741824, %rcx
	jg	.L1514
	movl	56(%rbp), %edx
	testl	%edx, %edx
	je	.L1460
	movl	56(%rbp), %r8d
	movq	%rcx, %rax
	cqto
	idivq	%r8
	testq	%rdx, %rdx
	jne	.L1515
.L1460:
	testq	%rcx, %rcx
	movq	%rcx, (%rdi)
	jne	.L1461
	movq	__imp_ReadFile(%rip), %r13
	movq	$0, (%rsi)
	leaq	68(%rsp), %r12
.L1462:
	movl	$0, 68(%rsp)
	leaq	67(%rsp), %rdx
	movq	%r12, %r9
	movq	%rbx, %rcx
	movq	$0, 32(%rsp)
	movl	$1, %r8d
	call	*%r13
	testl	%eax, %eax
	je	.L1516
	movl	68(%rsp), %eax
	testl	%eax, %eax
	jne	.L1474
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.L1474
	movq	72(%rsp), %rax
	cmpq	%rax, 80(%rsp)
	jne	.L1474
	cmpl	$1, 64(%rbp)
	jle	.L1475
	testb	$1, 72(%rbp)
	jne	.L1475
	movq	%rbx, %rcx
	call	hrdbfw_unlock_native
	movl	%eax, %edx
	movl	$7, %eax
	testl	%edx, %edx
	je	.L1450
.L1475:
	xorl	%eax, %eax
	jmp	.L1450
	.p2align 4,,10
.L1514:
	leaq	.LC31(%rip), %rcx
	call	fset
	movq	72(%rsp), %rcx
	call	fdec
	call	fcat.constprop.77
	movl	$1, %eax
.L1450:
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
.L1511:
	call	*__imp_GetLastError(%rip)
	leaq	.LC28(%rip), %rcx
	movl	%eax, %ebx
	movl	%eax, %edx
.L1507:
	call	werr
	subl	$32, %ebx
	xorl	%eax, %eax
	cmpl	$1, %ebx
	setbe	%al
	movl	%eax, hrdbfw_snapshot_conflict(%rip)
	movl	$7, %eax
	jmp	.L1450
	.p2align 4,,10
.L1474:
	leaq	.LC35(%rip), %rcx
	call	fset
	movl	$7, %eax
	jmp	.L1450
	.p2align 4,,10
.L1513:
	leaq	.LC30(%rip), %rcx
	call	fset
	movl	$1, %eax
	jmp	.L1450
	.p2align 4,,10
.L1461:
	movl	$12288, %r8d
	movq	%rcx, %rdx
	movl	$4, %r9d
	xorl	%ecx, %ecx
	call	*__imp_VirtualAlloc(%rip)
	movq	(%rdi), %r8
	testq	%rax, %rax
	movq	%rax, (%rsi)
	jne	.L1480
	testq	%r8, %r8
	jne	.L1463
.L1480:
	testq	%r8, %r8
	je	.L1517
	leaq	68(%rsp), %r12
	xorl	%r15d, %r15d
	movq	__imp_ReadFile(%rip), %r13
	jmp	.L1465
	.p2align 4,,10
.L1471:
	movl	68(%rsp), %eax
	testl	%eax, %eax
	je	.L1508
	movq	(%rdi), %r8
	movq	%r8, %rdx
	subq	%r15, %rdx
	cmpq	%rdx, %rax
	ja	.L1518
	addq	%rax, %r15
	cmpq	%r15, %r8
	jbe	.L1462
.L1465:
	movq	(%rsi), %rdx
	subl	%r15d, %r8d
	movq	%r12, %r9
	movq	%rbx, %rcx
	movl	$0, 68(%rsp)
	movq	$0, 32(%rsp)
	addq	%r15, %rdx
	call	*%r13
	testl	%eax, %eax
	jne	.L1471
	call	*__imp_GetLastError(%rip)
	testl	%eax, %eax
	je	.L1471
	.p2align 4,,10
.L1508:
	leaq	.LC34(%rip), %rcx
	movl	%eax, %edx
	call	werr
	movl	$7, %eax
	jmp	.L1450
	.p2align 4,,10
.L1509:
	leaq	.LC26(%rip), %rcx
	call	fset
	movl	$7, %eax
	jmp	.L1450
	.p2align 4,,10
.L1518:
	xorl	%eax, %eax
	jmp	.L1508
	.p2align 4,,10
.L1512:
	call	*__imp_GetLastError(%rip)
	leaq	.LC29(%rip), %rcx
	movl	%eax, %edx
	call	werr
	movl	$7, %eax
	jmp	.L1450
	.p2align 4,,10
.L1515:
	leaq	.LC32(%rip), %rcx
	call	fset
	movl	$1, %eax
	jmp	.L1450
.L1516:
	call	*__imp_GetLastError(%rip)
	jmp	.L1508
	.p2align 4,,10
.L1510:
	call	*__imp_GetLastError(%rip)
	leaq	.LC27(%rip), %rcx
	movl	%eax, %ebx
	movl	%eax, %edx
	jmp	.L1507
.L1463:
	leaq	.LC33(%rip), %rcx
	call	fset
	movl	$8, %eax
	jmp	.L1450
.L1517:
	leaq	68(%rsp), %r12
	movq	__imp_ReadFile(%rip), %r13
	jmp	.L1462
	.p2align 4,,15
	.def	nxkid;	.scl	3;	.type	32;	.endef
nxkid:
	movq	16(%rcx), %r8
	movq	8(%rcx), %r10
	cmpq	%r10, %r8
	jnb	.L1520
	movq	(%rcx), %r11
	movzbl	(%r11,%r8), %eax
	cmpb	$9, %al
	je	.L1527
	cmpb	$32, %al
	jne	.L1520
.L1527:
	addq	$1, %r8
	jmp	.L1522
	.p2align 4,,10
.L1533:
	movzbl	(%r11,%r8), %eax
	leaq	1(%r8), %r9
	cmpb	$32, %al
	je	.L1526
	cmpb	$9, %al
	jne	.L1520
.L1526:
	movq	%r9, %r8
.L1522:
	cmpq	%r8, %r10
	movq	%r8, 16(%rcx)
	jne	.L1533
.L1520:
	movq	%r8, (%rdx)
	movq	16(%rcx), %rax
	movq	8(%rcx), %r10
	cmpq	%rax, %r10
	jbe	.L1523
	movq	(%rcx), %r11
	.p2align 4,,10
.L1524:
	movzbl	(%r11,%rax), %r9d
	movl	%r9d, %r8d
	andl	$-33, %r8d
	subl	$65, %r8d
	cmpb	$25, %r8b
	jbe	.L1525
	leal	-48(%r9), %r8d
	cmpl	$9, %r8d
	jbe	.L1525
	cmpl	$95, %r9d
	je	.L1525
.L1532:
	movq	(%rdx), %r8
.L1523:
	subl	%r8d, %eax
	ret
	.p2align 4,,10
.L1525:
	addq	$1, %rax
	cmpq	%r10, %rax
	movq	%rax, 16(%rcx)
	jne	.L1524
	jmp	.L1532
	.p2align 4,,15
	.def	bn_shr_round;	.scl	3;	.type	32;	.endef
bn_shr_round:
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L1584
	pushq	%rdi
	movq	%rcx, %r10
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %ebx
	movl	%ebx, %r9d
	sall	$5, %r9d
	cmpl	%edx, %r9d
	jbe	.L1587
	leal	-1(%rdx), %r11d
	cmpl	%r11d, %r9d
	jbe	.L1542
	movl	%r11d, %eax
	shrl	$5, %eax
	movl	(%rcx,%rax,4), %eax
	movl	%r11d, %ecx
	shrl	%cl, %eax
	andl	$1, %eax
.L1542:
	xorl	%ecx, %ecx
	jmp	.L1543
	.p2align 4,,10
.L1546:
	cmpl	%ecx, %r9d
	jbe	.L1544
	movl	%ecx, %r8d
	shrl	$5, %r8d
	movl	(%r10,%r8,4), %r8d
	shrl	%cl, %r8d
	andl	$1, %r8d
	jne	.L1545
.L1544:
	addl	$1, %ecx
.L1543:
	cmpl	%ecx, %r11d
	jne	.L1546
	testl	%eax, %eax
	movl	$2, %ecx
	cmovne	%ecx, %eax
.L1559:
	cmpl	$31, %edx
	jbe	.L1552
	movl	%edx, %esi
	shrl	$5, %esi
	cmpl	%esi, %ebx
	jbe	.L1554
	leal	-1(%rbx), %r8d
	movq	%r10, %rcx
	movl	%esi, %r9d
	subl	%esi, %r8d
	leaq	4(%r10,%r8,4), %r11
	.p2align 4,,10
.L1553:
	movl	(%rcx,%r9,4), %r8d
	addq	$4, %rcx
	movl	%r8d, -4(%rcx)
	cmpq	%r11, %rcx
	jne	.L1553
.L1554:
	movl	%ebx, %ecx
	subl	%esi, %ecx
	cmpl	%ecx, %ebx
	movl	%ecx, 288(%r10)
	jbe	.L1552
	leal	-1(%rsi), %r9d
	movl	%ecx, %r8d
	leaq	(%r10,%r8,4), %rcx
	addq	%r9, %r8
	leaq	4(%r10,%r8,4), %r8
	.p2align 4,,10
.L1555:
	movl	$0, (%rcx)
	addq	$4, %rcx
	cmpq	%r8, %rcx
	jne	.L1555
.L1552:
	andl	$31, %edx
	je	.L1534
	movl	288(%r10), %ecx
	leal	-1(%rcx), %esi
	cmpl	$1, %ecx
	jbe	.L1556
	movl	$32, %r11d
	subl	$2, %ecx
	movq	%r10, %r8
	leaq	4(%r10,%rcx,4), %rbx
	subl	%edx, %r11d
	.p2align 4,,10
.L1557:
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
	jne	.L1557
	movl	%esi, %ecx
	leaq	(%r10,%rcx,4), %r8
	movl	%edx, %ecx
	movl	(%r8), %ebx
	shrl	%cl, %ebx
	testl	%ebx, %ebx
	movl	%ebx, (%r8)
	jne	.L1534
	movl	%esi, 288(%r10)
	jmp	.L1534
	.p2align 4,,10
.L1587:
	testl	%r9d, %r9d
	je	.L1537
	xorl	%r11d, %r11d
	xorl	%ecx, %ecx
	.p2align 4,,10
.L1539:
	movl	%ecx, %r8d
	shrl	$5, %r8d
	movl	(%r10,%r8,4), %r8d
	shrl	%cl, %r8d
	andl	$1, %r8d
	cmovne	%r8d, %eax
	cmovne	%ecx, %r11d
	addl	$1, %ecx
	cmpl	%ecx, %r9d
	jne	.L1539
	testl	%eax, %eax
	je	.L1537
	xorl	%ebx, %ebx
	xorl	%ecx, %ecx
	.p2align 4,,10
.L1540:
	movl	%ecx, %r8d
	shrl	$5, %r8d
	movl	(%r10,%r8,4), %r8d
	shrl	%cl, %r8d
	addl	$1, %ecx
	andl	$1, %r8d
	addl	%r8d, %ebx
	cmpl	%ecx, %r9d
	jne	.L1540
	subl	$1, %edx
	cmpl	%r11d, %edx
	ja	.L1537
	cmpl	$1, %ebx
	jne	.L1565
	cmpl	%r11d, %edx
	movl	$2, %eax
	je	.L1537
.L1565:
	movl	$3, %eax
	.p2align 4,,10
.L1537:
	movl	$1, 288(%r10)
	movl	$0, (%r10)
.L1534:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.L1584:
	ret
	.p2align 4,,10
.L1545:
	testl	%eax, %eax
	movl	$3, %eax
	cmove	%r8d, %eax
	jmp	.L1559
.L1556:
	movl	%edx, %ecx
	shrl	%cl, (%r10,%rsi,4)
	jmp	.L1534
	.p2align 4,,15
	.def	hrdbf_fmt_harbour.part.42;	.scl	3;	.type	32;	.endef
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
	je	.L1596
	movl	%edx, 48(%rsp)
	movq	%xmm2, %rsi
	movabsq	$4503599627370495, %rdx
	andq	%rdx, %rsi
	testq	%rax, %rax
	movl	%r9d, 52(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%rsi, 72(%rsp)
	je	.L1880
	btsq	$52, 72(%rsp)
	movq	72(%rsp), %rsi
	leal	-1075(%rax), %r15d
	leal	-735(%rax), %edx
	movq	%rsi, 80(%rsp)
	movl	$2, %esi
.L1594:
	movl	%esi, 368(%rsp)
	movl	$340, %r11d
	xorl	%edi, %edi
	leaq	80(%rsp), %rbx
	.p2align 4,,10
.L1599:
	leal	-1(%rsi), %eax
	movq	%rbx, %r9
	leaq	4(%rbx), %r8
	leaq	(%r8,%rax,4), %r10
	xorl	%eax, %eax
	jmp	.L1600
	.p2align 4,,10
.L1881:
	addq	$4, %r8
.L1600:
	movl	(%r9), %ecx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, (%r9)
	shrq	$32, %rax
	cmpq	%r10, %r8
	movq	%r8, %r9
	jne	.L1881
	testq	%rax, %rax
	je	.L1601
	movl	%esi, %ecx
	movl	$1, %edi
	addl	$1, %esi
	movl	%eax, 80(%rsp,%rcx,4)
.L1601:
	subl	$1, %r11d
	jne	.L1599
	testb	%dil, %dil
	je	.L1603
	movl	%esi, 368(%rsp)
.L1603:
	testl	%edx, %edx
	js	.L1604
	movq	%rbx, %rcx
	call	bn_shl
.L1878:
	movl	368(%rsp), %esi
.L1607:
	movabsq	$19342813113834067, %r11
	xorl	%edi, %edi
	xorl	%r12d, %r12d
	leal	-1(%rsi), %eax
	cmpl	$1, %esi
	movl	%edi, %r10d
	je	.L1882
	.p2align 4,,10
.L1614:
	cmpl	$80, %r10d
	je	.L1883
.L1617:
	testl	%esi, %esi
	movl	%eax, %r9d
	je	.L1884
.L1720:
	movl	%r9d, %r10d
	xorl	%ecx, %ecx
	leaq	(%rbx,%r10,4), %r8
	jmp	.L1611
	.p2align 4,,10
.L1724:
	movq	%rax, %r8
.L1611:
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
	jne	.L1724
	cmpl	$1, %esi
	je	.L1725
	movl	80(%rsp,%r10,4), %eax
	testl	%eax, %eax
	je	.L1613
	jmp	.L1885
	.p2align 4,,10
.L1886:
	leal	-1(%r9), %edx
	movl	80(%rsp,%rdx,4), %r14d
	movq	%rdx, %rax
	testl	%r14d, %r14d
	jne	.L1727
	movl	%eax, %r9d
.L1613:
	cmpl	$1, %r9d
	jne	.L1886
.L1727:
	movl	$1, %r12d
.L1612:
	movl	%r9d, %esi
	movl	%ecx, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
	leal	-1(%rsi), %eax
	cmpl	$1, %esi
	movl	%edi, %r10d
	jne	.L1614
.L1882:
	movl	80(%rsp), %r13d
	testl	%r13d, %r13d
	je	.L1887
	cmpl	$80, %edi
	je	.L1888
	xorl	%r9d, %r9d
	jmp	.L1720
.L1887:
	testb	%r12b, %r12b
	je	.L1620
	movl	$1, 368(%rsp)
.L1620:
	testl	%r10d, %r10d
	jne	.L1889
	movl	52(%rsp), %eax
	testl	%eax, %eax
	je	.L1595
	addl	$2, %eax
	cmpl	%eax, 48(%rsp)
	jnb	.L1890
.L1596:
	xorl	%eax, %eax
.L1588:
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
.L1880:
	testq	%rsi, %rsi
	jne	.L1891
	movl	52(%rsp), %eax
	testl	%eax, %eax
	je	.L1595
	addl	$2, %eax
	cmpl	%eax, 48(%rsp)
	jb	.L1596
	movq	56(%rsp), %rsi
	movl	$11824, %ecx
	movl	52(%rsp), %edi
	movw	%cx, (%rsi)
	leaq	2(%rsi), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rsi,%rcx), %rcx
.L1598:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L1598
	jmp	.L1588
.L1595:
	movl	48(%rsp), %eax
	testl	%eax, %eax
	je	.L1596
	movq	56(%rsp), %rax
	movb	$48, (%rax)
	movl	$1, %eax
	jmp	.L1588
.L1884:
	movl	$0, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%edi, %r10d
	cmpl	$80, %r10d
	jne	.L1617
.L1883:
	testb	%r12b, %r12b
	je	.L1618
	movl	%esi, 368(%rsp)
.L1618:
	movl	$79, %r10d
.L1619:
	movl	%r10d, %eax
	movl	$1, %r9d
	movl	$-858993459, %r11d
	leaq	992(%rsp), %rsi
	movl	1296(%rsp,%rax,4), %r8d
	movq	%rsi, %rcx
	subl	%esi, %r9d
	jmp	.L1624
.L1729:
	movl	%edx, %r8d
.L1624:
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
	ja	.L1729
	leaq	1616(%rsp), %rbx
	movl	%r13d, %ecx
	leal	-1(%r13,%rbx), %r8d
	addq	%rbx, %rcx
	movq	%rbx, %rdx
	jmp	.L1626
.L1892:
	movl	%r8d, %eax
	subl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.L1626:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L1892
	testl	%r10d, %r10d
	je	.L1627
	leaq	1296(%rsp), %rax
	movq	%rax, 64(%rsp)
	leal	-1(%r13), %r11d
	movq	%rax, %rdi
	leal	-1(%r10), %eax
	leaq	(%rdi,%rax,4), %r12
	movl	$-858993459, %edi
.L1629:
	movl	(%r12), %ecx
	leal	9(%r11), %r14d
	movl	%r14d, %r8d
	.p2align 4,,10
.L1628:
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
	jne	.L1628
	cmpq	%r12, 64(%rsp)
	leaq	-4(%r12), %rax
	movl	%r14d, %r11d
	je	.L1893
	movq	%rax, %r12
	jmp	.L1629
.L1885:
	movl	%esi, %r9d
	jmp	.L1612
.L1891:
	movq	72(%rsp), %rax
	movl	$-734, %edx
	movl	$-1074, %r15d
	movq	%rax, 80(%rsp)
	shrq	$32, %rax
	cmpq	$1, %rax
	sbbl	%esi, %esi
	addl	$2, %esi
	jmp	.L1594
.L1604:
	movl	$-340, %edx
	movq	%rbx, %rcx
	subl	%r15d, %edx
	call	bn_shr_round
	cmpl	$1, %eax
	jbe	.L1878
	movl	368(%rsp), %esi
	testl	%esi, %esi
	je	.L1723
	leal	-1(%rsi), %eax
	movq	%rbx, %rcx
	leaq	4(%rbx,%rax,4), %r8
	movl	$1, %eax
.L1609:
	movl	(%rcx), %edx
	addq	$4, %rcx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%r8, %rcx
	jne	.L1609
	testq	%rax, %rax
	je	.L1607
	leal	1(%rsi), %eax
.L1608:
	movl	$1, 80(%rsp,%rsi,4)
	movl	%eax, %esi
	movl	%eax, 368(%rsp)
	jmp	.L1607
.L1893:
	leal	(%r10,%r10,8), %eax
	addl	%eax, %r13d
.L1627:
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
.L1631:
	leal	-1(%rdi), %eax
	movq	%rcx, %r8
	leaq	4(%rcx), %rdx
	leaq	(%rdx,%rax,4), %r9
	xorl	%eax, %eax
	jmp	.L1632
	.p2align 4,,10
.L1894:
	addq	$4, %rdx
.L1632:
	movl	(%r8), %r10d
	leaq	(%r10,%r10,4), %r10
	addq	%r10, %rax
	movl	%eax, (%r8)
	shrq	$32, %rax
	cmpq	%rdx, %r9
	movq	%rdx, %r8
	jne	.L1894
	testq	%rax, %rax
	je	.L1633
	movl	%edi, %edx
	movl	$1, %r12d
	addl	$1, %edi
	movl	%eax, 384(%rsp,%rdx,4)
.L1633:
	subl	$1, %r11d
	jne	.L1631
	testb	%r12b, %r12b
	je	.L1635
	movl	%edi, 672(%rsp)
.L1635:
	leal	339(%r15), %eax
	movl	%eax, %edx
	movl	%eax, 36(%rsp)
	call	bn_shl
	cmpl	$-1074, %r15d
	movabsq	$4503599627370496, %rax
	setne	%r12b
	cmpq	%rax, 72(%rsp)
	sete	%al
	andb	%al, %r12b
	je	.L1636
	movl	$340, %r11d
	xorl	%r14d, %r14d
	movl	$2, %edi
	movl	$2, 976(%rsp)
	movabsq	$18014398509481983, %rax
	movq	%rax, 688(%rsp)
	leaq	688(%rsp), %rcx
	.p2align 4,,10
.L1637:
	leal	-1(%rdi), %eax
	movq	%rcx, %r8
	leaq	4(%rcx), %rdx
	leaq	(%rdx,%rax,4), %r9
	xorl	%eax, %eax
	jmp	.L1638
	.p2align 4,,10
.L1895:
	addq	$4, %rdx
.L1638:
	movl	(%r8), %r10d
	leaq	(%r10,%r10,4), %r10
	addq	%r10, %rax
	movl	%eax, (%r8)
	shrq	$32, %rax
	cmpq	%rdx, %r9
	movq	%rdx, %r8
	jne	.L1895
	testq	%rax, %rax
	je	.L1639
	movl	%edi, %edx
	movl	%r12d, %r14d
	addl	$1, %edi
	movl	%eax, 688(%rsp,%rdx,4)
.L1639:
	subl	$1, %r11d
	jne	.L1637
	testb	%r14b, %r14b
	je	.L1641
	movl	%edi, 976(%rsp)
.L1641:
	leal	338(%r15), %edx
	call	bn_shl
.L1642:
	cmpl	$1, %r13d
	je	.L1649
	leaq	1(%rbx), %rdi
	movl	$1, %r12d
.L1677:
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	.p2align 4,,10
.L1650:
	movzbl	(%rcx), %eax
	leaq	(%r8,%r8,4), %rdx
	addq	$1, %rcx
	subl	$48, %eax
	cmpq	%rcx, %rdi
	cltq
	leaq	(%rax,%rdx,2), %r8
	jne	.L1650
	cmpb	$53, (%rdi)
	ja	.L1651
	je	.L1896
.L1652:
	movl	%r13d, %r10d
	movq	%r8, %rcx
	movl	$1, %r9d
	subl	%r12d, %r10d
	cmpq	$9, %r8
	ja	.L1656
.L1655:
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
	je	.L1659
	.p2align 4,,10
.L1658:
	leal	-1(%r9), %eax
	movq	%rsi, %rcx
	leaq	4(%rsi), %rdx
	leaq	(%rdx,%rax,4), %r8
	xorl	%eax, %eax
	jmp	.L1660
	.p2align 4,,10
.L1897:
	addq	$4, %rdx
.L1660:
	movl	(%rcx), %r15d
	leaq	(%r15,%r15,4), %r15
	addq	%r15, %rax
	movl	%eax, (%rcx)
	shrq	$32, %rax
	cmpq	%rdx, %r8
	movq	%rdx, %rcx
	jne	.L1897
	testq	%rax, %rax
	je	.L1661
	movl	%r9d, %edx
	movl	$1, %r14d
	addl	$1, %r9d
	movl	%eax, 992(%rsp,%rdx,4)
.L1661:
	addl	$1, %r11d
	cmpl	%r10d, %r11d
	jne	.L1658
	testb	%r14b, %r14b
	je	.L1659
	movl	%r9d, 1280(%rsp)
.L1659:
	movl	%r10d, %edx
	movq	%rsi, %rcx
	call	bn_shl
	movl	1280(%rsp), %r8d
	cmpl	976(%rsp), %r8d
	je	.L1664
	jnb	.L1665
	cmpl	672(%rsp), %r8d
	jne	.L1666
	leal	-1(%r8), %eax
	movl	$-1, %ecx
	jmp	.L1673
	.p2align 4,,10
.L1676:
	movl	%eax, %edx
	subl	$1, %eax
	movl	384(%rsp,%rdx,4), %r14d
	cmpl	%r14d, 992(%rsp,%rdx,4)
	jne	.L1898
.L1673:
	cmpl	$-1, %eax
	jne	.L1676
.L1672:
	testb	$1, 72(%rsp)
	je	.L1679
.L1666:
	addl	$1, %r12d
	addq	$1, %rdi
	cmpl	$17, %r12d
	ja	.L1649
	cmpl	%r13d, %r12d
	jb	.L1677
.L1649:
	cmpl	$17, %r13d
	movl	$17, %r12d
	cmovbe	%r13d, %r12d
.L1679:
	xorl	%edx, %edx
	xorl	%r8d, %r8d
.L1680:
	movzbl	(%rbx,%rdx), %eax
	leaq	(%r8,%r8,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cmpl	%edx, %r12d
	cltq
	leaq	(%rax,%rcx,2), %r8
	ja	.L1680
	cmpl	%r13d, %r12d
	jnb	.L1681
	movl	%r12d, %eax
	cmpb	$53, 1616(%rsp,%rax)
	ja	.L1682
	jne	.L1681
	testb	$1, %r8b
	jne	.L1682
	leal	1(%r12), %eax
	cmpl	%r13d, %eax
	jnb	.L1681
	cmpb	$48, 1616(%rsp,%rax)
	jne	.L1682
	leal	2(%r12), %eax
	leal	-2(%r13), %edx
	addq	%rbx, %rax
	subl	%r12d, %edx
	addq	%rax, %rdx
.L1683:
	cmpq	%rax, %rdx
	je	.L1681
	addq	$1, %rax
	cmpb	$48, -1(%rax)
	je	.L1683
.L1682:
	addq	$1, %r8
.L1681:
	movabsq	$-3689348814741910323, %r10
	xorl	%ecx, %ecx
	jmp	.L1685
.L1738:
	movl	%r9d, %ecx
	movq	%rdx, %r8
.L1685:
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
	ja	.L1738
	cmpl	%r12d, %r9d
	jbe	.L1686
	leal	-340(%r13), %eax
	testl	%ecx, %ecx
	movl	%eax, 64(%rsp)
	je	.L1690
	leal	-1(%rcx), %eax
	movl	%ecx, %r9d
	movq	%rax, %rdx
	movzbl	992(%rsp,%rax), %eax
	movl	%edx, %ecx
.L1686:
	xorl	%edx, %edx
	jmp	.L1689
.L1899:
	movl	%ecx, %eax
	subl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.L1689:
	movb	%al, (%rbx,%rdx)
	addq	$1, %rdx
	cmpl	%edx, %r9d
	ja	.L1899
	cmpl	$1, %r9d
	je	.L1739
	movl	%ecx, %eax
	cmpb	$48, 1616(%rsp,%rax)
	je	.L1691
	jmp	.L1900
	.p2align 4,,10
.L1692:
	leal	-1(%rcx), %edx
	cmpb	$48, 1616(%rsp,%rdx)
	jne	.L1690
	movl	%edx, %ecx
.L1691:
	cmpl	$1, %ecx
	jne	.L1692
.L1690:
	movl	52(%rsp), %esi
	movl	64(%rsp), %eax
	leal	1(%rsi), %r8d
	addl	%r8d, %eax
	testl	%eax, %eax
	jle	.L1901
	cmpl	%ecx, %eax
	jge	.L1697
	movslq	%eax, %rdx
	cmpb	$52, 1616(%rsp,%rdx)
	ja	.L1902
.L1698:
	cmpl	$1, %eax
	je	.L1704
	leal	-1(%rax), %r9d
	movq	%r9, %rcx
.L1719:
	cmpb	$48, 1616(%rsp,%r9)
	je	.L1705
	jmp	.L1903
	.p2align 4,,10
.L1706:
	leal	-1(%rcx), %edx
	cmpb	$48, 1616(%rsp,%rdx)
	jne	.L1695
	movl	%edx, %ecx
.L1705:
	cmpl	$1, %ecx
	jne	.L1706
.L1704:
	cmpb	$48, 1616(%rsp)
	movl	$0, %eax
	cmovne	40(%rsp), %eax
	movl	%eax, 40(%rsp)
.L1879:
	movl	$1, %ecx
	jmp	.L1695
	.p2align 4,,10
.L1733:
	movq	%rdx, %rcx
.L1656:
	movabsq	$-3689348814741910323, %rax
	addl	$1, %r9d
	mulq	%rcx
	shrq	$3, %rdx
	cmpq	$99, %rcx
	ja	.L1733
	cmpl	%r12d, %r9d
	jbe	.L1655
	movabsq	$-3689348814741910323, %rax
	mulq	%r8
	leal	1(%r13), %r10d
	subl	%r12d, %r10d
	movq	%rdx, %r8
	shrq	$3, %r8
	jmp	.L1655
.L1664:
	leal	-1(%r8), %eax
	movl	%eax, %edx
	jmp	.L1669
	.p2align 4,,10
.L1671:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	688(%rsp,%rcx,4), %r14d
	cmpl	%r14d, 992(%rsp,%rcx,4)
	jne	.L1904
.L1669:
	cmpl	$-1, %edx
	jne	.L1671
	xorl	%ecx, %ecx
	cmpl	672(%rsp), %r8d
	je	.L1673
	jmp	.L1672
.L1896:
	testb	$1, %r8b
	jne	.L1651
	leal	1(%r12), %eax
	cmpl	%r13d, %eax
	jnb	.L1652
	cmpb	$48, 1(%rdi)
	jne	.L1651
	leal	-2(%r13), %edx
	leaq	2(%rdi), %rax
	subl	%r12d, %edx
	addq	%rax, %rdx
.L1653:
	cmpq	%rax, %rdx
	je	.L1652
	addq	$1, %rax
	cmpb	$48, -1(%rax)
	je	.L1653
.L1651:
	addq	$1, %r8
	jmp	.L1652
.L1898:
	jnb	.L1675
	cmpl	$1, %ecx
	je	.L1679
.L1675:
	testl	%ecx, %ecx
	jne	.L1666
	jmp	.L1672
.L1665:
	cmpl	672(%rsp), %r8d
	je	.L1736
	jb	.L1679
	jmp	.L1666
.L1904:
	jnb	.L1670
	cmpl	%r8d, 672(%rsp)
	movl	$-1, %ecx
	je	.L1673
	jmp	.L1666
.L1736:
	leal	-1(%r8), %eax
	movl	$1, %ecx
	jmp	.L1673
.L1670:
	cmpl	%r8d, 672(%rsp)
	je	.L1737
	ja	.L1679
	jmp	.L1666
.L1737:
	movl	$1, %ecx
	jmp	.L1673
.L1636:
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
.L1644:
	leal	-1(%rdi), %eax
	movq	%rcx, %r9
	leaq	4(%rcx), %r8
	leaq	(%r8,%rax,4), %r10
	xorl	%eax, %eax
	jmp	.L1645
	.p2align 4,,10
.L1905:
	addq	$4, %r8
.L1645:
	movl	(%r9), %edx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, (%r9)
	shrq	$32, %rax
	cmpq	%r10, %r8
	movq	%r8, %r9
	jne	.L1905
	testq	%rax, %rax
	je	.L1646
	movl	%edi, %edx
	movl	$1, %r12d
	addl	$1, %edi
	movl	%eax, 688(%rsp,%rdx,4)
.L1646:
	subl	$1, %r11d
	jne	.L1644
	testb	%r12b, %r12b
	je	.L1648
	movl	%edi, 976(%rsp)
.L1648:
	movl	36(%rsp), %edx
	call	bn_shl
	jmp	.L1642
.L1697:
	cmpl	$1, %ecx
	je	.L1704
.L1695:
	movl	64(%rsp), %esi
	movl	$1, %edx
	leal	1(%rsi), %eax
	testl	%esi, %esi
	cmovs	%edx, %eax
.L1707:
	movl	52(%rsp), %r10d
	movl	40(%rsp), %r11d
	leal	(%rax,%r8), %edx
	testl	%r10d, %r10d
	cmovne	%edx, %eax
	testl	%r11d, %r11d
	je	.L1906
	addl	$1, %eax
	cmpl	48(%rsp), %eax
	jg	.L1596
	cmpl	$400, %eax
	jg	.L1596
	movq	56(%rsp), %rax
	movb	$45, (%rax)
	leaq	1(%rax), %rdx
	movl	$2, %eax
.L1718:
	movl	64(%rsp), %esi
	testl	%esi, %esi
	js	.L1711
	movslq	%esi, %r10
	xorl	%eax, %eax
	jmp	.L1713
.L1744:
	movq	%rdx, %rax
.L1713:
	movl	40(%rsp), %edi
	cmpl	%ecx, %eax
	movl	$48, %r9d
	leal	(%rdi,%rax), %edx
	jnb	.L1712
	movzbl	(%rbx,%rax), %r9d
.L1712:
	movq	56(%rsp), %rsi
	cmpq	%rax, %r10
	movb	%r9b, (%rsi,%rdx)
	leaq	1(%rax), %rdx
	jne	.L1744
	movl	40(%rsp), %eax
	movl	64(%rsp), %edi
	leal	1(%rax,%rdi), %eax
.L1714:
	movl	52(%rsp), %r9d
	testl	%r9d, %r9d
	je	.L1588
	movl	64(%rsp), %esi
	movl	%eax, %edx
	movl	%eax, %r11d
	movq	56(%rsp), %rdi
	leal	(%r8,%rsi), %ebx
	subl	%esi, %r11d
	movb	$46, (%rdi,%rdx)
	leal	1(%rsi), %edx
	jmp	.L1716
.L1908:
	cmpl	%ecx, %edx
	jnb	.L1745
	movslq	%edx, %r10
	movzbl	1616(%rsp,%r10), %r10d
.L1715:
	movq	56(%rsp), %rsi
	addl	$1, %edx
	cmpl	%edx, %ebx
	movb	%r10b, (%rsi,%r9)
	je	.L1907
.L1716:
	leal	(%r11,%rdx), %r9d
	testl	%edx, %edx
	jns	.L1908
.L1745:
	movl	$48, %r10d
	jmp	.L1715
.L1906:
	cmpl	48(%rsp), %eax
	jg	.L1596
	cmpl	$400, %eax
	jg	.L1596
	movq	56(%rsp), %rdx
	movl	$1, %eax
	jmp	.L1718
.L1901:
	jne	.L1694
	cmpb	$52, 1616(%rsp)
	jbe	.L1694
	negl	%esi
	movb	$49, 1616(%rsp)
	movl	$1, %ecx
	movl	%esi, 64(%rsp)
	jmp	.L1695
.L1694:
	movb	$48, 1616(%rsp)
	movl	$1, %eax
	movl	$1, %ecx
	movl	$0, 40(%rsp)
	movl	$0, 64(%rsp)
	jmp	.L1707
.L1711:
	movb	$48, (%rdx)
	jmp	.L1714
.L1907:
	addl	%r8d, %eax
	jmp	.L1588
.L1888:
	testb	%r12b, %r12b
	je	.L1618
	movl	$1, 368(%rsp)
	jmp	.L1618
.L1902:
	leal	-1(%rax), %r9d
	movzbl	1616(%rsp,%r9), %edx
	leaq	(%rbx,%r9), %r10
	movq	%r9, %rcx
	movl	%r9d, %esi
	cmpb	$57, %dl
	je	.L1701
	jmp	.L1909
	.p2align 4,,10
.L1702:
	movl	%esi, %r11d
	subq	$1, %r10
	movzbl	1616(%rsp,%r11), %edx
	cmpb	$57, %dl
	jne	.L1699
.L1701:
	subl	$1, %esi
	cmpq	%rbx, %r10
	movb	$48, (%r10)
	jne	.L1702
	addl	$1, 64(%rsp)
	cmpl	$1, %eax
	movb	$49, 1616(%rsp)
	jne	.L1719
	jmp	.L1879
	.p2align 4,,10
.L1889:
	subl	$1, %r10d
	jmp	.L1619
.L1890:
	movl	52(%rsp), %edi
	movl	$11824, %edx
	movq	56(%rsp), %rsi
	leal	-1(%rdi), %ecx
	movw	%dx, (%rsi)
	leaq	3(%rsi,%rcx), %rcx
	leaq	2(%rsi), %rdx
.L1623:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L1623
	jmp	.L1588
.L1909:
	movq	%r9, %r11
.L1699:
	addl	$1, %edx
	movb	%dl, 1616(%rsp,%r11)
	jmp	.L1698
.L1903:
	movl	%eax, %ecx
	jmp	.L1695
.L1900:
	movl	%r9d, %ecx
	jmp	.L1690
.L1739:
	movl	$1, %ecx
	jmp	.L1690
	.p2align 4,,10
.L1723:
	movl	$1, %eax
	jmp	.L1608
.L1725:
	movl	$1, %r9d
	jmp	.L1612
	.section .rdata,"dr"
.LC36:
	.ascii ".NOT.\0"
.LC37:
	.ascii "!\0"
.LC38:
	.ascii "(\0"
.LC39:
	.ascii ")\0"
.LC40:
	.ascii ".T.\0"
.LC41:
	.ascii ".F.\0"
.LC42:
	.ascii "==\0"
.LC43:
	.ascii "<>\0"
.LC44:
	.ascii "!=\0"
.LC45:
	.ascii "<=\0"
.LC46:
	.ascii ">=\0"
.LC47:
	.ascii "=\0"
.LC48:
	.ascii "<\0"
.LC49:
	.ascii ">\0"
	.text
	.p2align 4,,15
	.def	cxprimary;	.scl	3;	.type	32;	.endef
cxprimary:
	movl	24(%rcx), %edx
	xorl	%eax, %eax
	cmpl	$15, %edx
	jbe	.L2089
	ret
	.p2align 4,,10
.L2089:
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
	leaq	.LC36(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L1915
	leaq	.LC37(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	je	.L2090
.L1915:
	movq	%rbx, %rcx
	call	cxprimary
	testl	%eax, %eax
	je	.L1985
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-128, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.L1917
.L2063:
	movzbl	(%rcx,%rdi), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.L2086
	movzbl	1(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.L1929
	subl	$32, %eax
.L1929:
	cmpb	$69, %al
	jne	.L2086
	movzbl	2(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.L1930
	subl	$32, %eax
.L1930:
	cmpb	$76, %al
	jne	.L2086
	movzbl	3(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.L1931
	subl	$32, %eax
.L1931:
	cmpb	$69, %al
	jne	.L2086
	movzbl	4(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.L1932
	subl	$32, %eax
.L1932:
	cmpb	$84, %al
	jne	.L2086
	movzbl	5(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.L1933
	subl	$32, %eax
.L1933:
	cmpb	$69, %al
	jne	.L2086
	movzbl	6(%rcx,%rdi), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.L1934
	subl	$32, %eax
.L1934:
	cmpb	$68, %al
	jne	.L2086
	leaq	.LC38(%rip), %rdx
	movq	%rbx, %rcx
	movq	%r8, 40(%rsp)
	call	cxtok
	movq	40(%rsp), %r8
	testl	%eax, %eax
	jne	.L2091
	cmpq	%rdi, %rsi
	movq	%rsi, 16(%rbx)
	ja	.L2087
	.p2align 4,,10
.L1985:
	xorl	%eax, %eax
.L1917:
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
.L2090:
	leaq	.LC38(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	je	.L1918
	call	cxand
	testl	%eax, %eax
	je	.L1985
	movq	%rbx, %rcx
	call	cxor.part.56
	testl	%eax, %eax
	je	.L1985
	leaq	.LC39(%rip), %rdx
	movq	%rbx, %rcx
	call	cxtok
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
	jmp	.L1917
	.p2align 4,,10
.L1918:
	leaq	.LC40(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	je	.L1919
	movq	32(%rcx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-125, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.L1917
	.p2align 4,,10
.L1919:
	leaq	.LC41(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L1920
	movq	16(%rcx), %r8
	movq	8(%rcx), %r9
	movq	%r8, %rdi
	cmpq	%r9, %r8
	jnb	.L1983
	movq	(%rcx), %rcx
	movzbl	(%rcx,%r8), %eax
	cmpb	$9, %al
	je	.L1922
	cmpb	$32, %al
	jne	.L1923
.L1922:
	leaq	1(%r8), %rdi
	jmp	.L1924
	.p2align 4,,10
.L2062:
	movzbl	(%rcx,%rdi), %eax
	leaq	1(%rdi), %rdx
	cmpb	$32, %al
	je	.L1984
	cmpb	$9, %al
	jne	.L1923
.L1984:
	movq	%rdx, %rdi
.L1924:
	cmpq	%r9, %rdi
	movq	%rdi, 16(%rbx)
	jne	.L2062
	movq	%r9, %r8
.L1921:
	movq	%r9, %rdi
.L1927:
	cmpq	%rdi, %r8
	jbe	.L1985
	subq	%rdi, %r8
	leaq	-1(%r8), %rax
	cmpq	$10, %rax
	ja	.L1985
.L2087:
	addq	(%rbx), %rdi
	movq	40(%rbx), %rbp
	movq	%rdi, %rdx
	movq	%rbp, %rcx
	call	hrntx_find_field.part.54
	movl	%eax, %esi
	movzwl	36(%rbp), %eax
	cmpl	%esi, %eax
	jbe	.L1985
	cmpl	$126, %esi
	ja	.L1985
	leaq	.LC42(%rip), %rdx
	movq	%rbx, %rcx
	call	cxtok
	testl	%eax, %eax
	jne	.L1938
	leaq	.LC43(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L1939
	leaq	.LC44(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L1939
	leaq	.LC45(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L1986
	leaq	.LC46(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	movl	%eax, %edi
	jne	.L1987
	leaq	.LC47(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L1940
	leaq	.LC48(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L1988
	leaq	.LC49(%rip), %rdx
	movl	$4, %edi
	call	cxtok
	testl	%eax, %eax
	je	.L2092
.L1940:
	movq	40(%rbx), %rbp
	movl	%esi, %eax
	leaq	4(%rax), %rdx
	salq	$4, %rdx
	cmpb	$78, 11(%rbp,%rdx)
	jne	.L1985
.L1979:
	salq	$4, %rax
	addq	%rbp, %rax
	cmpb	$16, 76(%rax)
	ja	.L1985
	movzbl	77(%rax), %r12d
	cmpb	$16, %r12b
	ja	.L1985
	movq	8(%rbx), %r11
	jmp	.L1943
.L2094:
	movq	(%rbx), %r9
	leaq	(%r9,%r8), %rdx
	movzbl	(%rdx), %eax
	cmpb	$32, %al
	je	.L1945
	cmpb	$9, %al
	jne	.L2093
.L1945:
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.L1943:
	movq	16(%rbx), %r8
	cmpq	%r11, %r8
	jb	.L2094
.L1944:
	movzbl	%r12b, %r10d
	jmp	.L1949
.L2096:
	movq	(%rbx), %rcx
	leaq	(%rcx,%r8), %rdx
	movzbl	(%rdx), %eax
	cmpb	$32, %al
	je	.L1951
	cmpb	$9, %al
	jne	.L2095
.L1951:
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.L1949:
	cmpq	%r8, %r11
	ja	.L2096
	jmp	.L1985
	.p2align 4,,10
.L1920:
	movq	32(%rcx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-124, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.L1917
.L1923:
	movq	%rdi, %rsi
	.p2align 4,,10
.L1981:
	movl	%eax, %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.L1926
	leal	-48(%rax), %edx
	cmpl	$9, %edx
	jbe	.L1926
	cmpl	$95, %eax
	je	.L1926
.L1925:
	movq	%rsi, %r8
	subq	%rdi, %r8
	cmpq	$7, %r8
	je	.L2063
.L2086:
	movq	16(%rbx), %r8
	jmp	.L1927
	.p2align 4,,10
.L1926:
	addq	$1, %rsi
	cmpq	%r9, %rsi
	movq	%rsi, 16(%rbx)
	jnb	.L1925
	movzbl	(%rcx,%rsi), %eax
	jmp	.L1981
.L1983:
	movq	%r8, %r9
	jmp	.L1921
.L2092:
	movl	%esi, %eax
	addq	$4, %rax
	salq	$4, %rax
	addq	40(%rbx), %rax
	cmpb	$76, 11(%rax)
	jne	.L1985
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L1985
	leal	1(%rax), %ecx
	addl	$1, %esi
	movl	%ecx, 60(%rdx)
	movb	%sil, 64(%rdx,%rax)
.L2088:
	movl	$1, %eax
	jmp	.L1917
.L1939:
	movl	$1, %edi
	jmp	.L1940
.L1986:
	movl	$3, %edi
	jmp	.L1940
.L1938:
	movq	40(%rbx), %rbp
	movl	%esi, %eax
	leaq	4(%rax), %rdx
	salq	$4, %rdx
	movzbl	11(%rbp,%rdx), %edx
	cmpb	$78, %dl
	je	.L2097
	cmpb	$67, %dl
	jne	.L1985
	movq	8(%rbx), %r9
	jmp	.L1966
.L2098:
	movq	(%rbx), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpb	$32, %dl
	je	.L1968
	cmpb	$9, %dl
	jne	.L1969
.L1968:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
.L1966:
	movq	16(%rbx), %rax
	cmpq	%r9, %rax
	jb	.L2098
	je	.L1985
	movq	(%rbx), %rcx
.L1969:
	leaq	(%rcx,%rax), %r11
	movzbl	(%r11), %edx
	cmpb	$39, %dl
	je	.L1992
	cmpb	$34, %dl
	jne	.L1985
.L1992:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
	movzbl	(%r11), %r10d
	jmp	.L1971
.L2099:
	movzbl	(%rcx,%r8), %edx
	cmpb	%dl, %r10b
	je	.L1974
	subl	$32, %edx
	cmpb	$94, %dl
	ja	.L1985
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.L1971:
	movq	16(%rbx), %r8
	cmpq	%r8, %r9
	ja	.L2099
	je	.L1985
.L1974:
	movq	%r8, %rdi
	subq	%rax, %rdi
	cmpq	$63, %rdi
	ja	.L1985
	movq	32(%rbx), %rcx
	movl	60(%rcx), %edx
	cmpl	$63, %edx
	ja	.L1985
	leal	1(%rdx), %r10d
	movl	%edx, %r9d
	cmpl	$64, %r10d
	movl	%r10d, 60(%rcx)
	movb	$-120, 64(%rcx,%r9)
	je	.L1985
	leal	2(%rdx), %r9d
	addl	$1, %esi
	cmpl	$64, %r9d
	movl	%r9d, 60(%rcx)
	movb	%sil, 64(%rcx,%r10)
	je	.L1985
	movl	%r8d, %esi
	addl	$3, %edx
	subl	%eax, %esi
	movl	%edx, 60(%rcx)
	xorl	%edx, %edx
	movb	%sil, 64(%rcx,%r9)
.L1975:
	cmpq	%rdi, %rdx
	je	.L2100
	movl	60(%rcx), %eax
	addq	$1, %rdx
	cmpl	$63, %eax
	ja	.L1985
	movzbl	(%r11,%rdx), %r9d
	leal	1(%rax), %r10d
	movl	%r10d, 60(%rcx)
	movb	%r9b, 64(%rcx,%rax)
	jmp	.L1975
.L2091:
	leaq	.LC39(%rip), %rdx
	call	cxtok
	testl	%eax, %eax
	je	.L1917
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L1985
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-123, 64(%rdx,%rax)
	movl	$1, %eax
	jmp	.L1917
.L2097:
	movl	$6, %edi
	jmp	.L1979
.L2100:
	leaq	1(%r8), %rax
	movq	%rax, 16(%rbx)
	movl	$1, %eax
	jmp	.L1917
.L1987:
	movl	$5, %edi
	jmp	.L1940
.L2093:
	movl	%eax, %ecx
	andl	$-33, %ecx
	subl	$65, %ecx
	cmpb	$25, %cl
	jbe	.L1991
	cmpb	$95, %al
	jne	.L1944
.L1991:
	movq	%r8, %rax
.L1978:
	movzbl	(%r9,%rax), %ecx
	movl	%ecx, %r10d
	andl	$-33, %r10d
	subl	$65, %r10d
	cmpb	$25, %r10b
	jbe	.L1948
	leal	-48(%rcx), %r10d
	cmpl	$9, %r10d
	jbe	.L1948
	cmpl	$95, %ecx
	je	.L1948
.L1947:
	subq	%r8, %rax
	movq	%rax, %r8
	leaq	-1(%rax), %rax
	cmpq	$10, %rax
	ja	.L1985
	movq	%rbp, %rcx
	call	hrntx_find_field.part.54
	movzwl	36(%rbp), %edx
	cmpl	%edx, %eax
	jnb	.L1985
	cmpl	$126, %eax
	ja	.L1985
	movl	%eax, %edx
	salq	$4, %rdx
	addq	%rdx, %rbp
	cmpb	$78, 75(%rbp)
	jne	.L1985
	cmpb	$16, 76(%rbp)
	ja	.L1985
	cmpb	77(%rbp), %r12b
	jne	.L1985
	movq	32(%rbx), %rdx
	movl	60(%rdx), %ecx
	cmpl	$63, %ecx
	ja	.L1985
	leal	1(%rcx), %r8d
	movl	%ecx, %r9d
	cmpl	$64, %r8d
	movl	%r8d, 60(%rdx)
	movb	$-121, 64(%rdx,%r9)
	je	.L1985
	leal	2(%rcx), %r9d
	addl	$1, %esi
	cmpl	$64, %r9d
	movl	%r9d, 60(%rdx)
	movb	%sil, 64(%rdx,%r8)
	je	.L1985
	leal	3(%rcx), %r8d
	cmpl	$64, %r8d
	movl	%r8d, 60(%rdx)
	movb	%dil, 64(%rdx,%r9)
	je	.L1985
	addl	$1, %eax
	addl	$4, %ecx
	movl	%ecx, 60(%rdx)
	movb	%al, 64(%rdx,%r8)
	movl	$1, %eax
	jmp	.L1917
.L1948:
	addq	$1, %rax
	cmpq	%rax, %r11
	movq	%rax, 16(%rbx)
	ja	.L1978
	jmp	.L1947
.L1988:
	movl	$2, %edi
	jmp	.L1940
.L2095:
	subl	$43, %eax
	xorl	%r13d, %r13d
	testb	$-3, %al
	jne	.L1955
	addq	$1, %r8
	xorl	%r13d, %r13d
	movq	%r8, 16(%rbx)
	cmpb	$45, (%rdx)
	sete	%r13b
	jmp	.L1953
.L2101:
	movzbl	(%rcx,%r8), %eax
	cmpb	$32, %al
	je	.L1954
	cmpb	$9, %al
	jne	.L1955
.L1954:
	addq	$1, %r8
	movq	%r8, 16(%rbx)
.L1953:
	movq	16(%rbx), %r8
	cmpq	%r8, %r11
	ja	.L2101
	jmp	.L1985
.L1955:
	xorl	%r12d, %r12d
	xorl	%eax, %eax
	xorl	%ebp, %ebp
	movabsq	$9223372036854775807, %r14
	xorl	%r9d, %r9d
.L1960:
	cmpq	%r8, %r11
	jbe	.L1957
	movzbl	(%rcx,%r8), %edx
	cmpl	$46, %edx
	jne	.L1956
	testl	%r12d, %r12d
	jne	.L1956
	leaq	1(%r8), %r12
	cmpq	%r12, %r11
	ja	.L2102
.L1957:
	testl	%eax, %eax
	je	.L1985
	movabsq	$922337203685477580, %rax
	jmp	.L1962
.L1963:
	cmpq	%rax, %r9
	ja	.L1985
	imulq	$10, %r9, %r9
	addl	$1, %ebp
.L1962:
	cmpl	%ebp, %r10d
	ja	.L1963
	testl	%r13d, %r13d
	je	.L1964
	negq	%r9
.L1964:
	movq	32(%rbx), %rax
	movl	60(%rax), %edx
	cmpl	$63, %edx
	ja	.L1985
	leal	1(%rdx), %r8d
	movl	%edx, %ecx
	cmpl	$64, %r8d
	movl	%r8d, 60(%rax)
	movb	$-122, 64(%rax,%rcx)
	je	.L1985
	leal	2(%rdx), %ecx
	addl	$1, %esi
	cmpl	$64, %ecx
	movl	%ecx, 60(%rax)
	movb	%sil, 64(%rax,%r8)
	je	.L1985
	addl	$3, %edx
	movl	%edx, 60(%rax)
	movb	%dil, 64(%rax,%rcx)
	xorl	%ecx, %ecx
.L1965:
	movl	60(%rax), %edx
	cmpl	$63, %edx
	ja	.L1985
	leal	1(%rdx), %r8d
	movl	%r8d, 60(%rax)
	movq	%r9, %r8
	shrq	%cl, %r8
	addl	$8, %ecx
	cmpl	$64, %ecx
	movb	%r8b, 64(%rax,%rdx)
	jne	.L1965
	jmp	.L2088
.L2102:
	movzbl	1(%rcx,%r8), %edx
	subl	$48, %edx
	cmpb	$9, %dl
	ja	.L1957
	movq	%r12, 16(%rbx)
	movl	$1, %r12d
.L1958:
	movq	16(%rbx), %r8
	jmp	.L1960
.L1956:
	leal	-48(%rdx), %r15d
	cmpl	$9, %r15d
	ja	.L1957
	addq	$1, %r8
	cmpl	%ebp, %r10d
	movq	%r8, 16(%rbx)
	ja	.L1959
	testl	%r12d, %r12d
	je	.L1959
	cmpl	$48, %edx
	jne	.L1985
	movl	$1, %r12d
	movl	$1, %eax
	jmp	.L1958
.L1959:
	movl	%r15d, %r8d
	movq	%r14, %rax
	xorl	%edx, %edx
	subq	%r8, %rax
	movl	$10, %r15d
	divq	%r15
	cmpq	%r9, %rax
	jb	.L1985
	imulq	$10, %r9, %r9
	movl	$1, %eax
	addq	%r8, %r9
	testl	%r12d, %r12d
	je	.L1958
	addl	$1, %ebp
	movl	%r12d, %eax
	jmp	.L1958
	.section .rdata,"dr"
.LC50:
	.ascii ".AND.\0"
	.text
	.p2align 4,,15
	.def	cxand;	.scl	3;	.type	32;	.endef
cxand:
	pushq	%rsi
	leaq	.LC50(%rip), %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$40, %rsp
	call	cxprimary
	testl	%eax, %eax
	je	.L2106
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	cxtok
	testl	%eax, %eax
	je	.L2114
.L2107:
	movq	%rbx, %rcx
	call	cxprimary
	testl	%eax, %eax
	je	.L2106
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L2106
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movq	%rbx, %rcx
	movb	$-127, 64(%rdx,%rax)
	movq	%rsi, %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L2107
.L2114:
	movl	$1, %eax
	jmp	.L2103
	.p2align 4,,10
.L2106:
	xorl	%eax, %eax
.L2103:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
.LC51:
	.ascii ".OR.\0"
	.text
	.p2align 4,,15
	.def	cxor.part.56;	.scl	3;	.type	32;	.endef
cxor.part.56:
	pushq	%rsi
	leaq	.LC51(%rip), %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	movq	%rsi, %rdx
	subq	$40, %rsp
	movq	%rbx, %rcx
	call	cxtok
	testl	%eax, %eax
	je	.L2124
.L2118:
	movq	%rbx, %rcx
	call	cxand
	testl	%eax, %eax
	je	.L2115
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.L2119
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movq	%rbx, %rcx
	movb	$-126, 64(%rdx,%rax)
	movq	%rsi, %rdx
	call	cxtok
	testl	%eax, %eax
	jne	.L2118
.L2124:
	movl	$1, %eax
.L2115:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L2119:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
.LC52:
	.ascii "UPPER\0"
.LC53:
	.ascii "LOWER\0"
.LC54:
	.ascii "DTOS\0"
.LC55:
	.ascii "LEFT\0"
.LC56:
	.ascii "RIGHT\0"
.LC57:
	.ascii "SUBSTR\0"
.LC58:
	.ascii "HRES1_437\0"
.LC59:
	.ascii "HRES1_850\0"
.LC60:
	.ascii "HRES1_1252\0"
	.text
	.p2align 4,,15
	.def	nxkcomponent;	.scl	3;	.type	32;	.endef
nxkcomponent:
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
	call	nxkid
	testl	%eax, %eax
	je	.L2128
	movl	%eax, %edi
	movq	32(%rcx), %rax
	cmpl	$7, 148(%rax)
	jbe	.L2242
.L2128:
	xorl	%eax, %eax
.L2125:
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
.L2242:
	movl	$40, %edx
	call	nxkchar
	movl	%edi, %r8d
	testl	%eax, %eax
	jne	.L2243
	xorl	%edi, %edi
.L2129:
	leaq	-1(%r8), %rax
	cmpq	$10, %rax
	ja	.L2128
	movq	24(%rbx), %rsi
	movq	40(%rsp), %rdx
	addq	(%rbx), %rdx
	movq	%rsi, %rcx
	call	hrntx_find_field.part.54
	movl	%eax, %ebp
	movzwl	36(%rsi), %eax
	cmpl	%ebp, %eax
	jbe	.L2128
	movl	%ebp, %eax
	salq	$4, %rax
	addq	%rsi, %rax
	movzbl	76(%rax), %r12d
	testl	%r12d, %r12d
	movq	%r12, %rdx
	je	.L2128
	cmpl	$3, %edi
	movzbl	75(%rax), %ecx
	je	.L2244
	cmpb	$67, %cl
	jne	.L2128
	leal	-1(%rdi), %ecx
	movl	%r12d, 32(%rsp)
	cmpl	$1, %ecx
	jbe	.L2203
	cmpl	$6, %edi
	jbe	.L2204
	cmpb	$0, 40(%rsi)
	je	.L2128
	movq	(%rsi), %r10
	testq	%r10, %r10
	je	.L2128
	cmpq	$31, 8(%rsi)
	jbe	.L2128
	movzbl	29(%r10), %r8d
	movl	%r8d, %ecx
	subl	$1, %ecx
	cmpb	$2, %cl
	ja	.L2128
	leal	-6(%rdi), %ecx
	cmpl	%r8d, %ecx
	jne	.L2128
	movq	32(%rbx), %r8
	movl	148(%r8), %r8d
	testl	%r8d, %r8d
	jne	.L2128
	leal	-4(%rdi), %r13d
	xorl	%edi, %edi
	cmpl	$3, %ecx
	je	.L2245
.L2169:
	movl	$41, %edx
	movq	%rbx, %rcx
	call	nxkchar
	testl	%eax, %eax
	je	.L2128
	movl	32(%rsp), %r12d
.L2175:
	movq	32(%rbx), %rax
	movzwl	28(%rax), %edx
	movl	%edx, %ecx
	addl	%r12d, %edx
	cmpl	40(%rbx), %edx
	ja	.L2128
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
	jne	.L2176
	movw	%bp, 30(%rax)
.L2176:
	addl	%r12d, %ecx
	movw	%cx, 28(%rax)
	movl	$1, %eax
	jmp	.L2125
	.p2align 4,,10
.L2243:
	movq	40(%rsp), %r11
	xorl	%ecx, %ecx
	movl	$85, %eax
	addq	(%rbx), %r11
	leaq	.LC52(%rip), %rdi
	jmp	.L2130
	.p2align 4,,10
.L2247:
	addq	$1, %rcx
	movzbl	(%rdi,%rcx), %eax
	testb	%al, %al
	je	.L2246
	cmpq	%r8, %rcx
	je	.L2180
.L2130:
	movzbl	(%r11,%rcx), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpb	%al, %dl
	je	.L2247
.L2180:
	leaq	.LC53(%rip), %rdi
	movl	$76, %ecx
	xorl	%edx, %edx
	jmp	.L2136
	.p2align 4,,10
.L2249:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L2248
	cmpq	%r8, %rdx
	je	.L2183
.L2136:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.L2249
.L2183:
	leaq	.LC54(%rip), %rdi
	movl	$68, %ecx
	xorl	%edx, %edx
	jmp	.L2140
	.p2align 4,,10
.L2251:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L2250
	cmpq	%r8, %rdx
	je	.L2186
.L2140:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.L2251
.L2186:
	leaq	.LC55(%rip), %rdi
	movl	$76, %ecx
	xorl	%edx, %edx
	jmp	.L2144
	.p2align 4,,10
.L2253:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L2252
	cmpq	%r8, %rdx
	je	.L2189
.L2144:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.L2253
.L2189:
	leaq	.LC56(%rip), %rdi
	movl	$82, %ecx
	xorl	%edx, %edx
	jmp	.L2148
	.p2align 4,,10
.L2255:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L2254
	cmpq	%r8, %rdx
	je	.L2192
.L2148:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.L2255
.L2192:
	leaq	.LC57(%rip), %rdi
	movl	$83, %ecx
	xorl	%edx, %edx
	jmp	.L2152
	.p2align 4,,10
.L2257:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L2256
	cmpq	%r8, %rdx
	je	.L2195
.L2152:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.L2257
.L2195:
	leaq	.LC58(%rip), %rdi
	movl	$72, %ecx
	xorl	%edx, %edx
	jmp	.L2156
	.p2align 4,,10
.L2259:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L2258
	cmpq	%r8, %rdx
	je	.L2198
.L2156:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.L2259
.L2198:
	leaq	.LC59(%rip), %rdi
	movl	$72, %ecx
	xorl	%edx, %edx
	jmp	.L2160
.L2261:
	addq	$1, %rdx
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.L2260
	cmpq	%r8, %rdx
	je	.L2201
.L2160:
	movzbl	(%r11,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %cl
	je	.L2261
.L2201:
	leaq	.LC60(%rip), %rdi
	movl	$72, %ecx
	xorl	%eax, %eax
	jmp	.L2163
.L2263:
	addq	$1, %rax
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.L2262
	cmpq	%r8, %rax
	je	.L2128
.L2163:
	movzbl	(%r11,%rax), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpb	%dl, %cl
	je	.L2263
	jmp	.L2128
	.p2align 4,,10
.L2246:
	cmpq	%r8, %rcx
	movl	$1, %edi
	jne	.L2180
.L2134:
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	nxkid
	movl	%eax, %r8d
	jmp	.L2129
	.p2align 4,,10
.L2248:
	cmpq	%r8, %rdx
	jne	.L2183
	movl	$2, %edi
	jmp	.L2134
	.p2align 4,,10
.L2203:
	movl	%edi, %r13d
.L2168:
	leal	-4(%rdi), %eax
	cmpl	$2, %eax
	jbe	.L2264
	testl	%edi, %edi
	je	.L2175
	xorl	%edi, %edi
	jmp	.L2169
	.p2align 4,,10
.L2244:
	cmpl	$8, %r12d
	jne	.L2128
	cmpb	$68, %cl
	jne	.L2128
	movl	$8, 32(%rsp)
	xorl	%r13d, %r13d
	xorl	%edi, %edi
	jmp	.L2169
	.p2align 4,,10
.L2250:
	cmpq	%r8, %rdx
	jne	.L2186
	movl	$3, %edi
	jmp	.L2134
.L2252:
	cmpq	%r8, %rdx
	jne	.L2189
	movl	$4, %edi
	jmp	.L2134
.L2264:
	movl	$44, %edx
	movq	%rbx, %rcx
	call	nxkchar
	testl	%eax, %eax
	je	.L2128
	leaq	36(%rsp), %rdx
	call	nxknum
	testl	%eax, %eax
	je	.L2128
	cmpl	$6, %edi
	movl	36(%rsp), %eax
	je	.L2265
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	subl	%eax, %r12d
	cmpl	$5, %edi
	movl	$0, %edi
	movl	%eax, 32(%rsp)
	cmove	%r12d, %edi
	jmp	.L2169
.L2254:
	cmpq	%r8, %rdx
	jne	.L2192
	movl	$5, %edi
	jmp	.L2134
.L2256:
	cmpq	%r8, %rdx
	jne	.L2195
	movl	$6, %edi
	jmp	.L2134
.L2258:
	cmpq	%r8, %rdx
	jne	.L2198
	movl	$7, %edi
	jmp	.L2134
.L2265:
	cmpl	%eax, %r12d
	jb	.L2128
	movl	$44, %edx
	call	nxkchar
	testl	%eax, %eax
	je	.L2128
	leaq	32(%rsp), %rdx
	call	nxknum
	testl	%eax, %eax
	je	.L2128
	movl	36(%rsp), %eax
	leal	-1(%rax), %edi
	subl	%edi, %r12d
	cmpl	32(%rsp), %r12d
	jnb	.L2169
	movl	%r12d, 32(%rsp)
	jmp	.L2169
	.p2align 4,,10
.L2245:
	movzwl	32(%rsi), %ecx
	movl	16(%rsi), %r12d
	addq	%rcx, %r10
	testq	%r12, %r12
	je	.L2169
	movzwl	78(%rax), %edi
	leaq	hrdbf_es1_ranks(%rip), %r9
	xorl	%r11d, %r11d
	leaq	1(%rdi), %r15
	leaq	(%rdi,%rdx), %r14
.L2177:
	testq	%rdx, %rdx
	je	.L2170
	movzbl	(%r10,%rdi), %eax
	cmpb	$-1, 512(%r9,%rax)
	je	.L2128
	leaq	(%r10,%r15), %rax
	leaq	(%r10,%r14), %r8
	jmp	.L2171
	.p2align 4,,10
.L2172:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	cmpb	$-1, 512(%r9,%rcx)
	je	.L2128
.L2171:
	cmpq	%rax, %r8
	jne	.L2172
.L2170:
	movzwl	34(%rsi), %eax
	addq	$1, %r11
	addq	%rax, %r10
	cmpq	%r11, %r12
	jne	.L2177
	xorl	%edi, %edi
	jmp	.L2169
.L2260:
	cmpq	%r8, %rdx
	movl	$8, %edi
	je	.L2134
	jmp	.L2201
.L2262:
	cmpq	%r8, %rax
	jne	.L2128
	movl	$9, %edi
	jmp	.L2134
.L2204:
	xorl	%r13d, %r13d
	jmp	.L2168
	.p2align 4,,15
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
	.p2align 4,,15
	.globl	hrdbf_number
	.def	hrdbf_number;	.scl	2;	.type	32;	.endef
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
	je	.L2268
	cmpb	$32, (%rcx)
	jne	.L2290
	leaq	1(%rcx), %rax
	xorl	%r9d, %r9d
	jmp	.L2270
	.p2align 4,,10
.L2319:
	addq	$1, %rax
	cmpb	$32, -1(%rax)
	jne	.L2269
.L2270:
	addl	$1, %r9d
	cmpl	%r9d, %edx
	jne	.L2319
.L2268:
	movq	$0, (%r8)
	xorl	%eax, %eax
.L2267:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L2290:
	xorl	%r9d, %r9d
	.p2align 4,,10
.L2269:
	leal	-1(%rdx), %eax
	cmpb	$32, (%rcx,%rax)
	movq	%rax, %rbx
	je	.L2289
	jmp	.L2320
	.p2align 4,,10
.L2322:
	movl	%edx, %ebx
.L2289:
	cmpl	%r9d, %ebx
	jbe	.L2321
	leal	-1(%rbx), %edx
	cmpb	$32, (%rcx,%rdx)
	je	.L2322
.L2271:
	movabsq	$9223372036854775807, %rdi
	movl	%r9d, %eax
	xorl	%r14d, %r14d
	movzbl	(%rcx,%rax), %r10d
	leal	-43(%r10), %eax
	testb	$-3, %al
	jne	.L2287
	cmpb	$45, %r10b
	sete	%al
.L2288:
	movl	%eax, %r14d
	addl	$1, %r9d
	movabsq	$-9223372036854775808, %rdi
	andl	$1, %r14d
	testb	%al, %al
	movabsq	$9223372036854775807, %rax
	cmove	%rax, %rdi
.L2275:
	cmpl	%ebx, %r9d
	jnb	.L2298
	movl	%r9d, %eax
	movzbl	(%rcx,%rax), %r10d
.L2287:
	leal	1(%r9), %eax
	xorl	%r11d, %r11d
	xorl	%esi, %esi
	movq	%rax, %r9
	addq	%rax, %rcx
	xorl	%edx, %edx
	movabsq	$-3689348814741910323, %r12
	xorl	%ebp, %ebp
	subl	%ecx, %r9d
	jmp	.L2279
	.p2align 4,,10
.L2323:
	testl	%esi, %esi
	jne	.L2304
	movl	$1, %esi
.L2276:
	leal	(%r9,%rcx), %eax
	cmpl	%ebx, %eax
	jnb	.L2278
.L2324:
	movzbl	(%rcx), %r10d
	addq	$1, %rcx
.L2279:
	movzbl	%r10b, %eax
	cmpl	$46, %eax
	je	.L2323
.L2304:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L2298
	movq	%rdi, %rdx
	subq	%rax, %rdx
	movq	%rdx, %rax
	mulq	%r12
	shrq	$3, %rdx
	cmpq	%r11, %rdx
	jb	.L2301
	leaq	(%r11,%r11,4), %rax
	testl	%esi, %esi
	movl	$1, %edx
	leaq	-48(%r10,%rax,2), %r11
	je	.L2276
	leal	(%r9,%rcx), %eax
	addl	$1, %ebp
	movl	%esi, %edx
	cmpl	%ebx, %eax
	jb	.L2324
.L2278:
	testl	%edx, %edx
	je	.L2298
	movzbl	13(%r13), %ecx
	movl	$5, %eax
	cmpl	%ebp, %ecx
	jb	.L2267
	leal	1(%rbp), %eax
	jbe	.L2280
	movabsq	$922337203685477580, %r9
	cmpq	%r9, %r11
	jbe	.L2281
.L2301:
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
.L2282:
	cmpq	%r9, %r11
	movl	%edx, %eax
	ja	.L2301
.L2281:
	leaq	(%r11,%r11,4), %r11
	leal	1(%rax), %edx
	addq	%r11, %r11
	cmpl	%eax, %ecx
	jne	.L2282
	testl	%r14d, %r14d
	jne	.L2286
.L2285:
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
.L2321:
	je	.L2268
	movabsq	$9223372036854775807, %rdi
	movl	%r9d, %eax
	xorl	%r14d, %r14d
	movzbl	(%rcx,%rax), %eax
	leal	-43(%rax), %edx
	andl	$253, %edx
	jne	.L2275
	cmpb	$45, %al
	sete	%al
	jmp	.L2288
	.p2align 4,,10
.L2298:
	popq	%rbx
	movl	$5, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L2280:
	testl	%r14d, %r14d
	je	.L2285
	movabsq	$-9223372036854775808, %rax
	cmpq	%rax, %r11
	je	.L2285
.L2286:
	negq	%r11
	jmp	.L2285
.L2320:
	movl	%edx, %ebx
	jmp	.L2271
	.p2align 4,,15
	.def	nxnum_record;	.scl	3;	.type	32;	.endef
nxnum_record:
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
	je	.L2326
.L2328:
	addq	$48, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.L2326:
	movzbl	12(%rdi), %r9d
	leal	-1(%r9), %esi
	cmpl	$15, %esi
	ja	.L2328
	movzbl	13(%rdi), %r11d
	testl	%r11d, %r11d
	jne	.L2350
.L2329:
	movq	40(%rsp), %r12
	leaq	(%rbx,%rsi), %r8
	movl	%r9d, %ebp
	movq	%rbx, %r10
	movabsq	$-3689348814741910323, %rdi
	subl	%r11d, %ebp
	subl	%r8d, %r9d
	movq	%r12, %rax
	sarq	$63, %rax
	movq	%rax, %rcx
	xorq	%r12, %rcx
	subq	%rax, %rcx
	jmp	.L2333
	.p2align 4,,10
.L2338:
	movq	%rax, %r8
.L2333:
	testl	%r11d, %r11d
	je	.L2331
	leal	(%r9,%r8), %eax
	cmpl	%eax, %ebp
	je	.L2351
.L2331:
	movq	%rcx, %rax
	mulq	%rdi
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	addl	$48, %ecx
	movb	%cl, (%r8)
	movq	%rdx, %rcx
.L2332:
	leaq	-1(%r8), %rax
	cmpq	%r8, %rbx
	jne	.L2338
	testq	%rcx, %rcx
	jne	.L2328
	testq	%r12, %r12
	js	.L2334
.L2337:
	addq	$48, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.L2350:
	leal	2(%r11), %eax
	cmpl	%eax, %r9d
	jnb	.L2329
	jmp	.L2328
	.p2align 4,,10
.L2351:
	movb	$46, (%r8)
	jmp	.L2332
	.p2align 4,,10
.L2334:
	leaq	1(%rbx,%rsi), %rdx
	movl	$92, %ecx
	.p2align 4,,10
.L2336:
	movzbl	(%r10), %eax
	cmpb	$46, %al
	je	.L2335
	movl	%ecx, %esi
	subl	%eax, %esi
	movb	%sil, (%r10)
.L2335:
	addq	$1, %r10
	cmpq	%rdx, %r10
	jne	.L2336
	jmp	.L2337
	.p2align 4,,15
	.globl	hrdbf_top
	.def	hrdbf_top;	.scl	2;	.type	32;	.endef
hrdbf_top:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.L2352
	movl	16(%rcx), %eax
	movq	$1, 24(%rcx)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rcx)
	movb	%al, 38(%rcx)
	xorl	%eax, %eax
.L2352:
	ret
	.p2align 4,,15
	.globl	hrdbf_skip
	.def	hrdbf_skip;	.scl	2;	.type	32;	.endef
hrdbf_skip:
	cmpb	$0, 40(%rcx)
	je	.L2357
	testq	%rdx, %rdx
	je	.L2358
	jmp	hrdbf_skip.part.40
	.p2align 4,,10
.L2358:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L2357:
	movl	$6, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_get
	.def	hrdbf_get;	.scl	2;	.type	32;	.endef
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
	je	.L2400
	testl	%edx, %edx
	je	.L2454
	movzwl	36(%rcx), %eax
	cmpl	%edx, %eax
	jb	.L2454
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
	ja	.L2418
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
	je	.L2458
	movl	%r9d, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L2459
	cmpb	$77, %r9b
	movzbl	(%rax), %edx
	je	.L2460
	cmpb	$68, %r9b
	je	.L2461
	cmpb	$73, %r9b
	je	.L2462
	cmpb	$89, %r9b
	je	.L2384
	cmpb	$66, %r9b
	je	.L2463
	subl	$61, %r9d
	cmpb	$23, %r9b
	ja	.L2397
	movl	$8388617, %ecx
	btq	%r9, %rcx
	jnc	.L2397
	movl	(%rax), %edx
	xorl	%r9d, %r9d
	movl	4(%rax), %eax
	salq	$32, %rdx
	orq	%rax, %rdx
	movq	%rdx, 48(%r8)
	jmp	.L2359
	.p2align 4,,10
.L2397:
	movl	%edx, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.L2398
	cmpb	$89, %al
	je	.L2398
	movl	%edx, %eax
	xorl	%r9d, %r9d
	andl	$-9, %eax
	cmpb	$102, %al
	je	.L2359
	subl	$32, %edx
	movl	$5, %r9d
	cmpb	$46, %dl
	ja	.L2359
	movabsq	$70645769568257, %rax
	btq	%rdx, %rax
	jnc	.L2359
	.p2align 4,,10
.L2418:
	xorl	%r9d, %r9d
.L2359:
	popq	%rbx
	movl	%r9d, %eax
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.L2400:
	movl	$6, %r9d
	movl	%r9d, %eax
	ret
	.p2align 4,,10
.L2454:
	xorl	%r9d, %r9d
	movl	%r9d, %eax
	ret
	.p2align 4,,10
.L2458:
	movq	%rax, 8(%r8)
	xorl	%r9d, %r9d
	jmp	.L2359
	.p2align 4,,10
.L2463:
	movsd	(%rax), %xmm2
	testl	%r10d, %r10d
	movapd	%xmm2, %xmm0
	je	.L2389
	movsd	.LC1(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
.L2390:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r10d, %eax
	jne	.L2390
.L2389:
	comisd	.LC62(%rip), %xmm0
	movb	$20, 1(%r8)
	ja	.L2391
	movsd	.LC63(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2391
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2464
	addsd	.LC21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
.L2396:
	movq	%rax, 16(%r8)
	xorl	%r9d, %r9d
	jmp	.L2359
	.p2align 4,,10
.L2462:
	cmpb	$4, %bl
	movslq	(%rax), %rdx
	je	.L2465
.L2384:
	movq	(%rax), %rax
	testb	%r10b, %r10b
	movl	$20, %edx
	movq	%rax, 16(%r8)
	leal	21(%r10), %eax
	cmove	%edx, %eax
	xorl	%r9d, %r9d
	movb	%al, 1(%r8)
	jmp	.L2359
	.p2align 4,,10
.L2459:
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
.L2398:
	movb	$1, 56(%r8)
	xorl	%r9d, %r9d
	jmp	.L2359
	.p2align 4,,10
.L2460:
	xorl	%r9d, %r9d
	cmpb	$4, %bl
	jne	.L2365
	jmp	.L2466
	.p2align 4,,10
.L2468:
	movzbl	(%rax,%r9), %edx
.L2365:
	cmpb	$32, %dl
	movl	%r9d, %r10d
	jne	.L2467
	addq	$1, %r9
	cmpq	$10, %r9
	jne	.L2468
	jmp	.L2418
	.p2align 4,,10
.L2391:
	movb	$1, 24(%r8)
	xorl	%r9d, %r9d
	movsd	%xmm2, 32(%r8)
	jmp	.L2359
	.p2align 4,,10
.L2461:
	leaq	1(%rax), %r10
	movl	%edx, %r9d
	addq	$8, %rax
	movq	%r10, %rcx
	jmp	.L2379
	.p2align 4,,10
.L2470:
	movzbl	(%rcx), %r9d
	addq	$1, %rcx
.L2379:
	cmpb	$32, %r9b
	jne	.L2469
	cmpq	%rax, %rcx
	jne	.L2470
	jmp	.L2418
.L2467:
	leal	-48(%rdx), %r9d
	cmpb	$9, %r9b
	ja	.L2419
	leal	1(%r10), %ebx
	movl	$9, %r11d
	leaq	(%rax,%rbx), %r9
	subl	%r10d, %r11d
	xorl	%r10d, %r10d
	addq	%rbx, %r11
	addq	%rax, %r11
	jmp	.L2367
	.p2align 4,,10
.L2370:
	movzbl	(%r9), %edx
	addq	$1, %r9
	leal	-48(%rdx), %eax
	cmpb	$9, %al
	ja	.L2419
.L2367:
	leaq	(%r10,%r10,4), %rax
	subl	$48, %edx
	cmpq	%r11, %r9
	movslq	%edx, %rdx
	leaq	(%rdx,%rax,2), %r10
	jne	.L2370
.L2366:
	testq	%r10, %r10
	je	.L2418
	movzbl	(%rsi), %eax
	movq	56(%rcx), %r11
	leal	-48(%rax), %edx
	cmpb	$2, %dl
	jbe	.L2429
	cmpb	$-11, %al
	je	.L2429
	movq	%r11, %rax
	xorl	%r9d, %r9d
	shrq	$9, %rax
	cmpq	%rax, %r10
	ja	.L2359
	salq	$9, %r10
	cmpq	%r10, %r11
	jbe	.L2359
	movq	48(%rcx), %rdx
	movq	%r10, %rax
	.p2align 4,,10
.L2373:
	cmpb	$26, (%rdx,%rax)
	je	.L2374
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.L2373
.L2374:
	addq	%r10, %rdx
	subq	%r10, %rax
	xorl	%r9d, %r9d
	movq	%rdx, 8(%r8)
	movq	%rax, 64(%r8)
	jmp	.L2359
.L2419:
	movl	$5, %r9d
	jmp	.L2359
.L2465:
	movq	%rdx, 16(%r8)
	leal	11(%r10), %eax
	testb	%r10b, %r10b
	movl	$10, %edx
	cmove	%edx, %eax
	xorl	%r9d, %r9d
	movb	%al, 1(%r8)
	jmp	.L2359
.L2469:
	leal	-48(%rdx), %ecx
	cmpb	$9, %cl
	ja	.L2419
	leal	-48(%rdx), %ecx
	.p2align 4,,10
.L2380:
	movzbl	(%r10), %edx
	leal	-48(%rdx), %r9d
	cmpb	$9, %r9b
	ja	.L2419
	leal	(%rcx,%rcx,4), %ecx
	addq	$1, %r10
	leal	-48(%rdx,%rcx,2), %ecx
	cmpq	%rax, %r10
	jne	.L2380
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
	jbe	.L2359
	cmpl	$11, %eax
	ja	.L2359
	testl	%r10d, %r10d
	je	.L2359
	leaq	days.1810(%rip), %r9
	cmpl	$2, %edx
	movzbl	(%r9,%rax), %r11d
	je	.L2471
.L2381:
	cmpl	%r11d, %r10d
	movl	$5, %r9d
	ja	.L2359
	movl	%ecx, 40(%r8)
	xorl	%r9d, %r9d
	jmp	.L2359
.L2466:
	movl	(%rax), %r10d
	jmp	.L2366
.L2429:
	cmpq	$511, %r11
	movl	$1, %r9d
	jbe	.L2359
	movq	48(%rcx), %rcx
	movl	$5, %r9d
	movzwl	6(%rcx), %eax
	rolw	$8, %ax
	testw	%ax, %ax
	movzwl	%ax, %ebx
	je	.L2359
	xorl	%edx, %edx
	movq	%r11, %rax
	divq	%rbx
	cmpq	%rax, %r10
	ja	.L2359
	movq	%r10, %rax
	imulq	%rbx, %rax
	cmpq	%rax, %r11
	jb	.L2419
	cmpq	$511, %rax
	jbe	.L2419
	subq	%rax, %r11
	cmpq	$7, %r11
	jbe	.L2359
	addq	%rcx, %rax
	cmpb	$0, (%rax)
	jne	.L2412
	cmpb	$0, 1(%rax)
	jne	.L2412
	cmpb	$0, 2(%rax)
	jne	.L2412
	cmpb	$1, 3(%rax)
	jne	.L2412
	movl	4(%rax), %edx
	subq	$8, %r11
	bswap	%edx
	movl	%edx, %edx
	cmpq	%r11, %rdx
	ja	.L2419
	addq	$8, %rax
	movq	%rdx, 64(%r8)
	xorl	%r9d, %r9d
	movq	%rax, 8(%r8)
	jmp	.L2359
	.p2align 4,,10
.L2464:
	subsd	.LC21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
	jmp	.L2396
.L2471:
	movl	$-776530087, %edx
	movl	%ecx, %eax
	mull	%edx
	shrl	$13, %edx
	testb	$3, %dl
	movl	%edx, %r9d
	jne	.L2381
	movl	%edx, %eax
	movl	$100, %ebx
	xorl	%edx, %edx
	divl	%ebx
	testl	%edx, %edx
	jne	.L2382
	xorl	%edx, %edx
	movl	$400, %ebx
	movl	%r9d, %eax
	divl	%ebx
	testl	%edx, %edx
	jne	.L2381
.L2382:
	addl	$1, %r11d
	jmp	.L2381
.L2412:
	movl	$3, %r9d
	jmp	.L2359
	.p2align 4,,15
	.def	hrdbf_sort_compare;	.scl	3;	.type	32;	.endef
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
	je	.L2511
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
	jmp	.L2491
	.p2align 4,,10
.L2513:
	movq	160(%rsp), %rax
	cmpq	%rax, 80(%rsp)
	jl	.L2496
	setg	%al
	movzbl	%al, %eax
.L2489:
	testl	%eax, %eax
	jne	.L2486
.L2481:
	addq	$4, %rsi
	cmpq	32(%rsp), %rsi
	je	.L2511
.L2491:
	movzwl	(%rsi), %edx
	movq	%rbx, %rcx
	movq	%r12, 24(%rbx)
	movq	56(%rsp), %r8
	call	hrdbf_get
	movq	%rdi, 24(%rbx)
	testl	%eax, %eax
	jne	.L2476
	movl	44(%rsp), %eax
	movq	%rbx, %rcx
	movzwl	(%rsi), %edx
	movq	48(%rsp), %r8
	movq	%rax, 24(%rbx)
	call	hrdbf_get
	movq	%rdi, 24(%rbx)
	testl	%eax, %eax
	jne	.L2476
	movzbl	64(%rsp), %eax
	cmpb	$67, %al
	je	.L2512
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L2513
	cmpb	$68, %al
	je	.L2514
	cmpb	$76, %al
	jne	.L2476
	movzbl	200(%rsp), %eax
	cmpb	%al, 120(%rsp)
	jb	.L2496
.L2510:
	seta	%al
	movzbl	%al, %eax
	jmp	.L2489
	.p2align 4,,10
.L2512:
	movzbl	65(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L2481
	movq	72(%rsp), %r14
	xorl	%eax, %eax
	movq	152(%rsp), %r13
	movzbl	3(%rsi), %r11d
	jmp	.L2487
	.p2align 4,,10
.L2485:
	addq	$1, %rax
	cmpl	%eax, %r10d
	jbe	.L2481
.L2487:
	movzbl	(%r14,%rax), %r9d
	testb	%r11b, %r11b
	movzbl	0(%r13,%rax), %r8d
	movl	%r9d, %ecx
	movl	%r8d, %edx
	je	.L2482
	leal	-97(%r9), %r15d
	cmpb	$25, %r15b
	ja	.L2483
	subl	$32, %ecx
	movzbl	%cl, %r9d
.L2483:
	leal	-97(%rdx), %ecx
	cmpb	$25, %cl
	ja	.L2482
	subl	$32, %edx
	movzbl	%dl, %r8d
.L2482:
	cmpl	%r8d, %r9d
	je	.L2485
	sbbl	%eax, %eax
	orl	$1, %eax
.L2486:
	cmpb	$0, 2(%rsi)
	je	.L2472
	negl	%eax
.L2472:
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
.L2514:
	movl	184(%rsp), %eax
	cmpl	%eax, 104(%rsp)
	jnb	.L2510
	.p2align 4,,10
.L2496:
	movl	$-1, %eax
	jmp	.L2486
	.p2align 4,,10
.L2476:
	movq	56(%rbp), %rax
	movl	$0, (%rax)
.L2511:
	xorl	%eax, %eax
	jmp	.L2472
	.p2align 4,,15
	.globl	hrdbf_deleted
	.def	hrdbf_deleted;	.scl	2;	.type	32;	.endef
hrdbf_deleted:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.L2515
	movq	24(%rcx), %rax
	xorl	%r8d, %r8d
	movl	16(%rcx), %r9d
	cmpq	%r9, %rax
	ja	.L2517
	movzwl	34(%rcx), %r8d
	subq	$1, %rax
	imulq	%r8, %rax
	movzwl	32(%rcx), %r8d
	addq	(%rcx), %rax
	cmpb	$42, (%rax,%r8)
	sete	%r8b
.L2517:
	movb	%r8b, (%rdx)
	xorl	%eax, %eax
.L2515:
	ret
	.section .rdata,"dr"
	.align 8
.LC64:
	.ascii "' numeric content overflows int64\0"
	.align 8
.LC65:
	.ascii "' content is not valid for its type\0"
.LC66:
	.ascii "version byte 0x\0"
	.align 8
.LC67:
	.ascii " is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)\0"
.LC68:
	.ascii "invalid FPT header\0"
	.align 8
.LC69:
	.ascii "unsupported VFP table flags (DBC or other)\0"
.LC70:
	.ascii "implausible header length \0"
.LC71:
	.ascii " or record length \0"
.LC72:
	.ascii " for file size \0"
.LC73:
	.ascii "field descriptor \0"
	.align 8
.LC74:
	.ascii " truncated before end of header\0"
	.align 8
.LC75:
	.ascii "more than 2046 field descriptors\0"
.LC76:
	.ascii " has an empty name\0"
	.align 8
.LC77:
	.ascii "unsupported VFP field flags or offset\0"
	.align 8
.LC78:
	.ascii "VFP memo requires FPT and four-byte pointer\0"
	.align 8
.LC79:
	.ascii "unsupported VFP integer layout\0"
.LC80:
	.ascii "unsupported VFP field type\0"
.LC81:
	.ascii "field '\0"
.LC82:
	.ascii "' has zero width\0"
.LC83:
	.ascii "C field '\0"
.LC84:
	.ascii "' declares decimals\0"
.LC85:
	.ascii "N field '\0"
.LC86:
	.ascii "' width \0"
.LC87:
	.ascii " / decimals \0"
.LC88:
	.ascii " outside supported range\0"
.LC89:
	.ascii "F field '\0"
.LC90:
	.ascii "L field '\0"
	.align 8
.LC91:
	.ascii "' width must be 1 with no decimals\0"
.LC92:
	.ascii "D field '\0"
	.align 8
.LC93:
	.ascii "' width must be 8 with no decimals\0"
.LC94:
	.ascii "M field '\0"
	.align 8
.LC95:
	.ascii "' width must be 4 or 10 with no decimals\0"
	.align 8
.LC96:
	.ascii "unsupported VFP currency layout\0"
.LC97:
	.ascii "I field '\0"
	.align 8
.LC98:
	.ascii "' width must be 4 or 8 with no more than 17 decimals (binary integer)\0"
.LC99:
	.ascii "B field '\0"
	.align 8
.LC100:
	.ascii "' width must be 8 with no more than 17 decimals (IEEE double)\0"
.LC101:
	.ascii "timestamp field '\0"
	.align 8
.LC102:
	.ascii "' width must be 8 (Julian day plus milliseconds)\0"
	.align 8
.LC103:
	.ascii "modification stamp must have width 8, decimals 0 and flag 4\0"
.LC104:
	.ascii "' has unsupported type '\0"
	.align 8
.LC105:
	.ascii "' (only C/N/D/L/F/I/B/@/T/=, no memo)\0"
	.align 8
.LC106:
	.ascii "field widths exceed the 65535 record limit\0"
	.align 8
.LC107:
	.ascii "field descriptors not terminated by 0x0D\0"
.LC108:
	.ascii "table declares no fields\0"
	.align 8
.LC109:
	.ascii "field widths plus delete flag sum to \0"
.LC110:
	.ascii " but header record length is \0"
	.align 8
.LC111:
	.ascii "VFP requires 263-byte backlink area\0"
	.align 8
.LC112:
	.ascii "nonzero byte between field descriptors and header end\0"
.LC113:
	.ascii "header record count \0"
.LC114:
	.ascii " exceeds the \0"
.LC115:
	.ascii " records physically present\0"
	.align 8
.LC116:
	.ascii "unexpected trailing bytes after the last record (no 0x1A terminator)\0"
.LC117:
	.ascii "record \0"
.LC118:
	.ascii " has delete flag 0x\0"
.LC119:
	.ascii " (expected space or '*')\0"
.LC120:
	.ascii " field '\0"
	.align 8
.LC121:
	.ascii " (logical byte must be T/F/Y/N/?/space)\0"
.LC122:
	.ascii " inside a deleted record\0"
.LC123:
	.ascii "duplicate field name '\0"
.LC124:
	.ascii "'\0"
	.text
	.p2align 4,,15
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
	subq	$160, %rsp
	cmpq	$32, %r8
	movq	%r8, 32(%rbp)
	movb	$0, 32800(%rcx)
	movb	$0, 32800+hrdbf_open_tmp(%rip)
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, 8+hrdbf_open_tmp(%rip)
	movl	$0, 16+hrdbf_open_tmp(%rip)
	movq	$0, 24+hrdbf_open_tmp(%rip)
	movq	$0, 48+hrdbf_open_tmp(%rip)
	movq	$0, 56+hrdbf_open_tmp(%rip)
	movl	$16842752, 36+hrdbf_open_tmp(%rip)
	movb	$0, 40+hrdbf_open_tmp(%rip)
	jbe	.L2700
	movzbl	(%rdx), %eax
	movq	%rdx, %rdi
	leal	-48(%rax), %edx
	cmpb	$2, %dl
	jbe	.L2523
	cmpb	$3, %al
	je	.L2523
	cmpb	$-125, %al
	setne	%r8b
	cmpb	$-11, %al
	setne	%cl
	testb	%cl, %r8b
	jne	.L2606
	testq	%r9, %r9
	je	.L2606
.L2523:
	cmpb	$-11, %al
	sete	%cl
	cmpb	$2, %dl
	jbe	.L2607
	testb	%cl, %cl
	jne	.L2607
.L2525:
	movq	48(%rbp), %rax
	movq	%r9, 48+hrdbf_open_tmp(%rip)
	movq	%rax, 56+hrdbf_open_tmp(%rip)
	movzwl	8(%rdi), %eax
	movw	%ax, 32+hrdbf_open_tmp(%rip)
	movzwl	10(%rdi), %ecx
	cmpw	$32, %ax
	movw	%cx, 34+hrdbf_open_tmp(%rip)
	movl	4(%rdi), %esi
	movw	%cx, 46(%rsp)
	movl	%ecx, 40(%rsp)
	movl	%esi, 56(%rsp)
	movl	%esi, 16+hrdbf_open_tmp(%rip)
	jbe	.L2531
	testl	%ecx, %ecx
	movq	%rax, 48(%rsp)
	je	.L2531
	cmpq	32(%rbp), %rax
	ja	.L2531
	movq	48(%rsp), %rax
	leaq	32(%rdi), %r12
	movl	$1, 60(%rsp)
	movq	$32, 72(%rsp)
	movq	%r9, 40(%rbp)
	subq	$32, %rax
	andq	$-32, %rax
	addq	$32, %rax
	movq	%rax, 32(%rsp)
.L2578:
	cmpb	$13, (%r12)
	je	.L2701
	movq	32(%rsp), %rsi
	cmpq	%rsi, 72(%rsp)
	je	.L2702
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	cmpw	$2046, %ax
	je	.L2703
	leal	1(%rax), %esi
	movq	%rax, %r10
	movzwl	%ax, %r15d
	movq	%rax, 64(%rsp)
	salq	$4, %r10
	movw	%si, 36+hrdbf_open_tmp(%rip)
	leaq	hrdbf_open_tmp(%rip), %rax
	leaq	(%rax,%r10), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.L2539:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 64(%rcx,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2539
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rcx
	salq	$4, %rax
	movzbl	(%rcx,%rax), %r13d
	testb	%r13b, %r13b
	je	.L2540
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
	jnb	.L2704
.L2603:
	movq	%r14, %rax
	movl	%r13d, %edx
	jmp	.L2544
	.p2align 4,,10
.L2706:
	movzbl	(%rax), %edx
	addq	$1, %rax
.L2544:
	leaq	(%r9,%rax), %rcx
	cmpb	%dl, -1(%rcx,%r8)
	jne	.L2705
	cmpq	%rax, %r10
	jne	.L2706
	leaq	.LC123(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	dname
	leaq	.LC124(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2607:
	cmpb	$-125, %al
	je	.L2527
	testb	%cl, %cl
	jne	.L2527
	movzbl	28(%rdi), %eax
	testb	$2, %al
	je	.L2528
.L2527:
	testq	%r9, %r9
	je	.L2529
	cmpq	$511, 48(%rbp)
	jbe	.L2529
	cmpb	$0, 6(%r9)
	jne	.L2530
	cmpb	$0, 7(%r9)
	je	.L2529
.L2530:
	cmpb	$2, %dl
	ja	.L2525
	movzbl	28(%rdi), %eax
.L2528:
	testb	$-4, %al
	je	.L2525
	leaq	.LC69(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$3, %eax
	jmp	.L2520
	.p2align 4,,10
.L2531:
	leaq	.LC70(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movzwl	32+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC71(%rip), %rdx
	call	dcat
	movzwl	34+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC72(%rip), %rdx
	call	dcat
	movq	32(%rbp), %rdx
	movq	%rbx, %rcx
	call	ddec
	movl	$1, %eax
.L2520:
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
.L2705:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%esi, %r11d
	jb	.L2603
.L2704:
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
	ja	.L2545
	subl	$49, %eax
	movzbl	18(%r12), %r10d
	cmpb	$1, %al
	ja	.L2546
	cmpb	$73, %cl
	jne	.L2546
	cmpb	$12, %r10b
	jne	.L2546
	cmpb	$0, 23(%r12)
	jne	.L2547
.L2548:
	leaq	.LC77(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$3, %eax
	jmp	.L2520
	.p2align 4,,10
.L2700:
	leaq	.LC30(%rip), %rdx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2606:
	leaq	.LC66(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movzbl	(%rdi), %edx
	movq	%rbx, %rcx
	call	dhex
	leaq	.LC67(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	$2, %eax
	jmp	.L2520
.L2529:
	leaq	.LC68(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2546:
	testb	%r10b, %r10b
	jne	.L2548
	movl	60(%rsp), %eax
	cmpl	%eax, 12(%r12)
	jne	.L2548
	cmpb	$77, %cl
	je	.L2707
	cmpb	$73, %cl
	je	.L2601
	cmpb	$64, %cl
	je	.L2609
	cmpb	$61, %cl
	jne	.L2545
.L2609:
	leaq	.LC80(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$3, %eax
	jmp	.L2520
	.p2align 4,,10
.L2545:
	testb	%dl, %dl
	je	.L2600
	cmpb	$67, %cl
	je	.L2708
	cmpb	$78, %cl
	je	.L2709
	cmpb	$70, %cl
	jne	.L2561
	cmpb	%r8b, %dl
	jbe	.L2611
	cmpb	$17, %r8b
	jbe	.L2558
.L2611:
	leaq	.LC89(%rip), %rdx
.L2699:
	leaq	hrdbf_open_tmp(%rip), %rdi
	movq	%rbx, %rcx
	movq	%r15, %rsi
	call	dset
	movq	64(%rsp), %rdx
	addq	$4, %rsi
	movq	%rbx, %rcx
	salq	$4, %rsi
	addq	%rdi, %rsi
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rdi, %rdx
	call	dname
	leaq	.LC86(%rip), %rdx
	call	dcat
	movzbl	12(%rsi), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC87(%rip), %rdx
	call	dcat
	movzbl	13(%rsi), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC88(%rip), %rdx
	call	dcat
	movl	$4, %eax
	jmp	.L2520
	.p2align 4,,10
.L2708:
	testb	%r8b, %r8b
	jne	.L2710
.L2558:
	addl	%edx, 60(%rsp)
	movl	60(%rsp), %eax
	cmpl	$65535, %eax
	ja	.L2711
	addq	$32, 72(%rsp)
	addq	$32, %r12
	movq	72(%rsp), %rax
	cmpq	%rax, 48(%rsp)
	ja	.L2578
	leaq	.LC107(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2709:
	cmpb	%r8b, %dl
	jbe	.L2610
	cmpb	$17, %r8b
	jbe	.L2558
.L2610:
	leaq	.LC85(%rip), %rdx
	jmp	.L2699
	.p2align 4,,10
.L2707:
	testb	$2, 28(%rdi)
	je	.L2608
	cmpb	$4, %dl
	jne	.L2608
	cmpq	$0, 40(%rbp)
	je	.L2696
.L2602:
	cmpb	$4, %dl
	setne	%cl
	cmpb	$10, %dl
	setne	%al
	testb	%al, %cl
	jne	.L2612
	testb	%r8b, %r8b
	je	.L2558
.L2612:
	leaq	.LC94(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	dname
	leaq	.LC95(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2547:
	movl	60(%rsp), %eax
	cmpl	%eax, 12(%r12)
	jne	.L2548
.L2601:
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$4, 12(%rsi,%rax)
	jne	.L2712
	testb	%dl, %dl
	je	.L2600
.L2564:
	cmpq	$0, 40(%rbp)
	je	.L2565
	cmpb	$77, %cl
	je	.L2602
.L2565:
	cmpb	$89, %cl
	jne	.L2567
	cmpb	$2, %r9b
	jbe	.L2713
.L2567:
	cmpb	$73, %cl
	jne	.L2568
	leal	-4(%rdx), %eax
	testb	$-5, %al
	jne	.L2613
	cmpb	$17, %r8b
	jbe	.L2558
.L2613:
	leaq	.LC97(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	dname
	leaq	.LC98(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2561:
	cmpb	$76, %cl
	jne	.L2563
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$1, 12(%rsi,%rax)
	je	.L2558
	leaq	.LC90(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	call	dname
	leaq	.LC91(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2563:
	cmpb	$68, %cl
	jne	.L2564
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$8, 12(%rsi,%rax)
	je	.L2558
	leaq	.LC92(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	call	dname
	leaq	.LC93(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2702:
	leaq	.LC73(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	movq	%rbx, %rcx
	leaq	1(%rax), %rdx
	call	ddec
	leaq	.LC74(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
.L2703:
	leaq	.LC75(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$4, %eax
	jmp	.L2520
.L2701:
	cmpw	$0, 36+hrdbf_open_tmp(%rip)
	je	.L2714
	movl	60(%rsp), %esi
	cmpl	%esi, 40(%rsp)
	jne	.L2715
	movq	72(%rsp), %rax
	leaq	1(%rax), %rdx
	movzbl	(%rdi), %eax
	subl	$48, %eax
	cmpb	$2, %al
	ja	.L2580
	movq	48(%rsp), %rax
	subq	%rdx, %rax
	cmpq	$263, %rax
	jne	.L2716
.L2580:
	movq	48(%rsp), %rsi
	cmpq	%rdx, %rsi
	jbe	.L2583
	movq	72(%rsp), %rax
	addq	$2, %rax
	cmpb	$0, (%rdi,%rdx)
	jne	.L2581
	leaq	(%rdi,%rsi), %rdx
	addq	%rdi, %rax
	jmp	.L2584
.L2582:
	addq	$1, %rax
	cmpb	$0, -1(%rax)
	jne	.L2581
.L2584:
	cmpq	%rax, %rdx
	jne	.L2582
.L2583:
	movl	56(%rsp), %r8d
	xorl	%edx, %edx
	movzwl	46(%rsp), %ecx
	movq	32(%rbp), %rax
	subq	48(%rsp), %rax
	divq	%rcx
	cmpq	%rax, %r8
	ja	.L2717
	movq	%r8, %rax
	imulq	%rcx, %rax
	addq	48(%rsp), %rax
	cmpq	%rax, 32(%rbp)
	je	.L2586
	movq	32(%rbp), %rdx
	subq	%rax, %rdx
	subq	$1, %rdx
	jne	.L2587
	cmpb	$26, (%rdi,%rax)
	je	.L2586
.L2587:
	leaq	.LC116(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2696:
	leaq	.LC81(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rdi
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rdi, %rdx
	call	dname
	leaq	.LC104(%rip), %rdx
	call	dcat
	movq	%r15, %rax
	movb	$0, 81(%rsp)
	addq	$4, %rax
	salq	$4, %rax
	movzbl	11(%rdi,%rax), %eax
	movb	%al, 80(%rsp)
	subl	$32, %eax
	cmpb	$94, %al
	jbe	.L2576
	movb	$63, 80(%rsp)
.L2576:
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	call	dcat
	leaq	.LC105(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	$3, %eax
	jmp	.L2520
	.p2align 4,,10
.L2540:
	leaq	.LC73(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movzwl	36+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC76(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
.L2600:
	leaq	.LC81(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	dname
	leaq	.LC82(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
.L2568:
	cmpb	$66, %cl
	jne	.L2570
	cmpb	$17, %r8b
	ja	.L2614
	cmpb	$8, %dl
	je	.L2558
.L2614:
	leaq	.LC99(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	dname
	leaq	.LC100(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2570:
	cmpb	$64, %cl
	je	.L2615
	cmpb	$84, %cl
	jne	.L2572
.L2615:
	cmpb	$8, %dl
	je	.L2558
	leaq	.LC101(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	dname
	leaq	.LC102(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2711:
	leaq	.LC106(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$4, %eax
	jmp	.L2520
.L2710:
	leaq	.LC83(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	64(%rsp), %rdx
	leaq	hrdbf_open_tmp(%rip), %rax
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	call	dname
	leaq	.LC84(%rip), %rdx
	call	dcat
	movl	$3, %eax
	jmp	.L2520
.L2713:
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$1032, 12(%rsi,%rax)
	je	.L2558
	leaq	.LC96(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$3, %eax
	jmp	.L2520
	.p2align 4,,10
.L2572:
	cmpb	$61, %cl
	jne	.L2696
	leaq	4(%r15), %rax
	leaq	hrdbf_open_tmp(%rip), %rsi
	salq	$4, %rax
	cmpw	$8, 12(%rsi,%rax)
	jne	.L2575
	cmpb	$4, 18(%r12)
	je	.L2558
.L2575:
	leaq	.LC103(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
	.p2align 4,,10
.L2715:
	leaq	.LC109(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	60(%rsp), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC110(%rip), %rdx
	call	dcat
	movzwl	34+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	movl	$1, %eax
	jmp	.L2520
.L2581:
	leaq	.LC112(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2714:
	leaq	.LC108(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2608:
	leaq	.LC78(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2716:
	leaq	.LC111(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L2520
.L2712:
	leaq	.LC79(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	$3, %eax
	jmp	.L2520
.L2586:
	movq	32(%rbp), %rax
	movq	%rdi, hrdbf_open_tmp(%rip)
	leaq	hrdbf_open_tmp(%rip), %r15
	cmpl	$0, 56(%rsp)
	movb	$1, 40+hrdbf_open_tmp(%rip)
	leaq	80(%rsp), %r14
	movl	16+hrdbf_open_tmp(%rip), %edx
	movq	$1, 24+hrdbf_open_tmp(%rip)
	movzwl	32+hrdbf_open_tmp(%rip), %ecx
	movq	%rax, 8+hrdbf_open_tmp(%rip)
	sete	%al
	xorl	%esi, %esi
	movb	%al, 39+hrdbf_open_tmp(%rip)
	movb	%al, 38+hrdbf_open_tmp(%rip)
.L2588:
	movl	%edx, %eax
	cmpq	%rsi, %rax
	jbe	.L2718
	movzwl	34+hrdbf_open_tmp(%rip), %eax
	movzwl	%cx, %r8d
	imulq	%rsi, %rax
	addq	$1, %rsi
	addq	%rdi, %rax
	movzbl	(%rax,%r8), %r12d
	cmpb	$32, %r12b
	je	.L2589
	cmpb	$42, %r12b
	jne	.L2719
.L2589:
	cmpw	$0, 36+hrdbf_open_tmp(%rip)
	movq	%rsi, 24+hrdbf_open_tmp(%rip)
	movl	$1, %r13d
	jne	.L2590
	jmp	.L2588
	.p2align 4,,10
.L2591:
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	addl	$1, %r13d
	cmpl	%r13d, %eax
	jb	.L2720
.L2590:
	leaq	hrdbf_open_tmp(%rip), %rcx
	movq	%r14, %r8
	movl	%r13d, %edx
	call	hrdbf_get
	testl	%eax, %eax
	je	.L2591
	leaq	.LC117(%rip), %rdx
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	dset
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	ddec
	leal	-1(%r13), %esi
	leaq	.LC120(%rip), %rdx
	addq	$4, %rsi
	call	dcat
	salq	$4, %rsi
	movq	%rbx, %rcx
	addq	%r15, %rsi
	movq	%rsi, %rdx
	call	dname
	movl	72(%rsp), %eax
	leaq	.LC65(%rip), %rcx
	leaq	.LC64(%rip), %rdx
	cmpl	$4, %eax
	cmovne	%rcx, %rdx
	movq	%rbx, %rcx
	call	dcat
	cmpb	$76, 11(%rsi)
	movl	72(%rsp), %eax
	je	.L2721
.L2593:
	cmpb	$42, %r12b
	jne	.L2520
	leaq	.LC122(%rip), %rdx
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	dcat
	movl	72(%rsp), %eax
	jmp	.L2520
.L2718:
	cmpb	$0, 40+hrdbf_open_tmp(%rip)
	je	.L2596
	movq	$1, 24+hrdbf_open_tmp(%rip)
	testl	%edx, %edx
	sete	%al
	movb	%al, 39+hrdbf_open_tmp(%rip)
	movb	%al, 38+hrdbf_open_tmp(%rip)
.L2596:
	movq	hrdbf_open_tmp(%rip), %rax
	movl	%edx, 16(%rbx)
	leaq	hrdbf_open_tmp(%rip), %rdx
	xorl	%r8d, %r8d
	movw	%cx, 32(%rbx)
	movq	%rax, (%rbx)
	movq	8+hrdbf_open_tmp(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	24+hrdbf_open_tmp(%rip), %rax
	movq	%rax, 24(%rbx)
	movzwl	34+hrdbf_open_tmp(%rip), %eax
	movw	%ax, 34(%rbx)
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	movw	%ax, 36(%rbx)
	movzbl	38+hrdbf_open_tmp(%rip), %eax
	movzwl	36+hrdbf_open_tmp(%rip), %r9d
	movb	%al, 38(%rbx)
	movzbl	39+hrdbf_open_tmp(%rip), %eax
	movb	%al, 39(%rbx)
	movq	48+hrdbf_open_tmp(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	56+hrdbf_open_tmp(%rip), %rax
	movq	%rax, 56(%rbx)
	movl	$75, %eax
.L2597:
	cmpl	%r8d, %r9d
	jbe	.L2722
	leaq	-11(%rax), %rcx
.L2598:
	movzbl	(%r15,%rcx), %r10d
	movb	%r10b, (%rbx,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.L2598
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
	jmp	.L2597
.L2720:
	movl	16+hrdbf_open_tmp(%rip), %edx
	movzwl	32+hrdbf_open_tmp(%rip), %ecx
	jmp	.L2588
.L2717:
	leaq	.LC113(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movl	16+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC114(%rip), %rdx
	call	dcat
	movzwl	32+hrdbf_open_tmp(%rip), %eax
	xorl	%edx, %edx
	movq	32(%rbp), %rdi
	movzwl	34+hrdbf_open_tmp(%rip), %ecx
	subq	%rax, %rdi
	movq	%rdi, %rax
	divq	%rcx
	movq	%rbx, %rcx
	movq	%rax, %rdx
	call	ddec
	leaq	.LC115(%rip), %rdx
	call	dcat
	movl	$1, %eax
	jmp	.L2520
.L2722:
	movb	$0, 32800(%rbx)
	xorl	%eax, %eax
	movb	$1, 40(%rbx)
	jmp	.L2520
.L2719:
	leaq	.LC117(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	%rbx, %rcx
	movq	%rsi, %rdx
	call	ddec
	leaq	.LC118(%rip), %rdx
	call	dcat
	movzbl	%r12b, %edx
	movq	%rbx, %rcx
	call	dhex
	leaq	.LC119(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	$5, %eax
	jmp	.L2520
.L2721:
	leaq	.LC121(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	72(%rsp), %eax
	jmp	.L2593
	.p2align 4,,15
	.globl	hrdbf_open
	.def	hrdbf_open;	.scl	2;	.type	32;	.endef
hrdbf_open:
	subq	$56, %rsp
	xorl	%r9d, %r9d
	movq	$0, 32(%rsp)
	call	hrdbf_open_memo
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.def	hrdbf_file_refresh_locked;	.scl	3;	.type	32;	.endef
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
	je	.L2761
	movq	32960(%rbx), %rdx
	movq	%rax, %rsi
	movzbl	(%rax), %ecx
	cmpb	(%rdx), %cl
	je	.L2762
.L2760:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call	*__imp_VirtualFree(%rip)
.L2761:
	movl	$7, %eax
.L2725:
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
.L2762:
	movzbl	28(%rax), %r9d
	cmpb	28(%rdx), %r9b
	jne	.L2760
	leal	-48(%rcx), %r11d
	movl	$-2, %eax
	movl	$-4, %r10d
	cmpb	$2, %r11b
	movzbl	%r9b, %r8d
	cmovbe	%r10d, %eax
	testl	%eax, %r8d
	jne	.L2760
	movzwl	32(%rbx), %r10d
	movq	48(%rsp), %r8
	cmpq	%r8, %r10
	ja	.L2760
	movl	$8, %eax
.L2733:
	movzbl	(%rdx,%rax), %r14d
	cmpb	%r14b, (%rsi,%rax)
	jne	.L2760
	addq	$1, %rax
	cmpq	$12, %rax
	jne	.L2733
	cmpq	$32, %r10
	jbe	.L2734
	movzbl	32(%rdx), %eax
	cmpb	%al, 32(%rsi)
	jne	.L2760
	movl	$32, %eax
	jmp	.L2735
	.p2align 4,,10
.L2736:
	movzbl	(%rdx,%rax), %r14d
	cmpb	%r14b, (%rsi,%rax)
	jne	.L2760
.L2735:
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.L2736
.L2734:
	movl	16(%rbx), %eax
	cmpl	%eax, 4(%rsi)
	jb	.L2760
	cmpb	$-125, %cl
	je	.L2738
	cmpb	$-11, %cl
	je	.L2738
	cmpb	$2, %r11b
	ja	.L2739
	andl	$2, %r9d
	jne	.L2738
.L2739:
	movq	56(%rsp), %rax
	xorl	%r9d, %r9d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	movq	%rax, 32(%rsp)
	call	hrdbf_open_memo
	testl	%eax, %eax
	jne	.L2748
	xorl	%r13d, %r13d
.L2747:
	movq	32960(%rbx), %rcx
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	__imp_VirtualFree(%rip), %r14
	call	*%r14
	movq	48(%rsp), %rax
	movq	%rsi, 32960(%rbx)
	movq	32976(%rbx), %rcx
	movq	%rax, 32968(%rbx)
	testq	%rcx, %rcx
	je	.L2743
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*%r14
.L2743:
	movq	56(%rsp), %rax
	testb	%dil, %dil
	movq	%r13, 32976(%rbx)
	movq	%rax, 32984(%rbx)
	movl	16(%rbx), %eax
	movq	%rax, %rdx
	jne	.L2744
	cmpq	%rax, %rbp
	jbe	.L2745
.L2744:
	leaq	1(%rax), %rbp
	movl	$1, %edi
.L2745:
	testb	%r12b, %r12b
	movq	%rbp, 24(%rbx)
	setne	%al
	testl	%edx, %edx
	movb	%dil, 39(%rbx)
	sete	%dl
	orl	%edx, %eax
	movb	%al, 38(%rbx)
	xorl	%eax, %eax
	jmp	.L2725
	.p2align 4,,10
.L2738:
	movq	34032(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L2760
	leaq	56(%rsp), %r8
	movl	$512, %edx
	call	hrdbf_refresh_bytes
	testq	%rax, %rax
	movq	%rax, %r13
	je	.L2760
	movq	56(%rsp), %rax
	movq	%r13, %r9
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	movq	48(%rsp), %r8
	movq	%rax, 32(%rsp)
	call	hrdbf_open_memo
	testl	%eax, %eax
	je	.L2747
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
	movq	__imp_VirtualFree(%rip), %rbx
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
.L2748:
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
	jmp	.L2760
	.p2align 4,,15
	.globl	hrv_date
	.def	hrv_date;	.scl	2;	.type	32;	.endef
hrv_date:
	movq	%rcx, %rax
	movq	$11, (%rcx)
	movl	%edx, %ecx
	movq	%rcx, 8(%rax)
	ret
	.p2align 4,,15
	.globl	hrv_number
	.def	hrv_number;	.scl	2;	.type	32;	.endef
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
	.def	hrv_validate;	.scl	2;	.type	32;	.endef
hrv_validate:
	pushq	%rbp
	movq	(%rcx), %rdx
	movq	8(%rcx), %r8
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movzbl	%dl, %ecx
	cmpl	$12, %ecx
	jbe	.L2787
	cmpl	$17, %ecx
	movl	$4, %eax
	jne	.L2765
.L2787:
	cmpl	$12, %ecx
	je	.L2800
	cmpl	$5, %ecx
	je	.L2770
	shrq	$8, %rdx
	movl	$4, %eax
	testq	%rdx, %rdx
	jne	.L2765
	xorl	%eax, %eax
	cmpl	$11, %ecx
	jne	.L2765
	cmpq	$99991231, %r8
	movl	$4, %eax
	ja	.L2765
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.L2765
	movabsq	$3777893186295716171, %rdx
	movq	%r8, %rax
	mulq	%rdx
	movl	$4, %eax
	shrq	$11, %rdx
	movq	%rdx, %rcx
	leal	-1(%rdx), %edx
	cmpl	$9998, %edx
	ja	.L2765
	movabsq	$2951479051793528259, %r10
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
	ja	.L2785
	testq	%r8, %r8
	je	.L2785
	leaq	days.1950(%rip), %r9
	cmpl	$2, %edx
	movl	(%r9,%rax,4), %r9d
	je	.L2801
.L2772:
	xorl	%eax, %eax
	cmpl	%r8d, %r9d
	setb	%al
	sall	$2, %eax
.L2765:
	leave
	ret
	.p2align 4,,10
.L2800:
	movq	%rdx, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	testq	%rcx, %rcx
	jne	.L2765
	movq	%rdx, %rcx
	shrq	$16, %rcx
	testq	%rcx, %rcx
	je	.L2765
	testb	$-1, %ch
	jne	.L2765
	movzbl	%dh, %edx
	cmpl	%ecx, %edx
	jnb	.L2785
	xorl	%eax, %eax
	cmpl	$17, %edx
	jbe	.L2765
.L2785:
	leave
	movl	$4, %eax
	ret
	.p2align 4,,10
.L2770:
	movabsq	$-9223372036854775803, %rax
	cmpq	%rax, %rdx
	je	.L2780
	testq	%rdx, %rdx
	js	.L2785
.L2780:
	leave
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L2801:
	testb	$3, %cl
	jne	.L2772
	movl	%ecx, %eax
	movl	$1374389535, %edx
	mull	%edx
	movl	%edx, %eax
	shrl	$5, %eax
	imull	$100, %eax, %eax
	cmpl	%ecx, %eax
	je	.L2773
	addl	$1, %r9d
	jmp	.L2772
.L2773:
	shrl	$7, %edx
	imull	$400, %edx, %eax
	subl	%eax, %ecx
	cmpl	$1, %ecx
	adcl	$0, %r9d
	jmp	.L2772
	.p2align 4,,15
	.globl	hrv_valtype
	.def	hrv_valtype;	.scl	2;	.type	32;	.endef
hrv_valtype:
	movzbl	(%rcx), %edx
	pushq	%rbp
	movl	$63, %eax
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$17, %edx
	ja	.L2802
	leaq	CSWTCH.1663(%rip), %rax
	movzbl	(%rax,%rdx), %eax
.L2802:
	leave
	ret
	.p2align 4,,15
	.globl	hrv_i64
	.def	hrv_i64;	.scl	2;	.type	32;	.endef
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
	jne	.L2807
	movzbl	%r11b, %edx
	cmpl	$12, %edx
	je	.L2818
	testl	%edx, %edx
	je	.L2810
	cmpl	$9, %edx
	je	.L2810
	movl	$1, %eax
.L2807:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L2818:
	testl	$65280, %r11d
	jne	.L2819
.L2810:
	movq	%rbx, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L2819:
	movl	$2, %eax
	jmp	.L2807
	.p2align 4,,15
	.globl	hrv_equal
	.def	hrv_equal;	.scl	2;	.type	32;	.endef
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
	jne	.L2820
	movq	%rbx, %rcx
	movq	%r12, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2820
	movzbl	%sil, %edx
	movzbl	%r12b, %ecx
	cmpl	$11, %edx
	jne	.L2822
	cmpl	$11, %ecx
	jne	.L2822
	xorl	%edx, %edx
	cmpq	%r13, %rdi
	sete	%dl
	movl	%edx, (%r14)
.L2820:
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
.L2822:
	cmpl	$1, %edx
	je	.L2828
	cmpl	$1, %ecx
	je	.L2828
	cmpl	$3, %edx
	jne	.L2825
	cmpl	$3, %ecx
	jne	.L2825
	testq	%rdi, %rdi
	sete	%dl
	testq	%r13, %r13
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%r14)
	jmp	.L2820
	.p2align 4,,10
.L2828:
	cmpl	%edx, %ecx
	sete	%dl
	movzbl	%dl, %edx
	movl	%edx, (%r14)
	jmp	.L2820
	.p2align 4,,10
.L2825:
	leaq	64(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.L2826
	leaq	72(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%r12, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.L2826
	xorl	%edx, %edx
	movq	72(%rsp), %rdi
	cmpq	%rdi, 64(%rsp)
	sete	%dl
	movl	%edx, (%r14)
	jmp	.L2820
	.p2align 4,,10
.L2826:
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%rsi, 32(%rsp)
	leaq	56(%rsp), %r8
	movq	%rdi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.L2842
.L2827:
	movl	$1, %eax
	jmp	.L2820
	.p2align 4,,10
.L2842:
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%r12, 32(%rsp)
	leaq	60(%rsp), %r8
	movq	%r13, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L2827
	xorl	%edx, %edx
	movsd	80(%rsp), %xmm0
	ucomisd	88(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%r14)
	jmp	.L2820
	.p2align 4,,15
	.globl	hrv_compare
	.def	hrv_compare;	.scl	2;	.type	32;	.endef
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
	jne	.L2843
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	je	.L2852
.L2843:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L2852:
	leaq	64(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.L2845
	leaq	72(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	jne	.L2845
	movq	72(%rsp), %rbx
	movq	$-1, %rdx
	cmpq	%rbx, 64(%rsp)
	jl	.L2848
	setg	%dl
	movzbl	%dl, %edx
.L2848:
	movq	%rdx, (%rsi)
	jmp	.L2843
	.p2align 4,,10
.L2845:
	leaq	80(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	leaq	56(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	je	.L2853
.L2847:
	leaq	-16(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L2853:
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	leaq	60(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L2847
	movsd	80(%rsp), %xmm1
	movq	$-1, %rdx
	movsd	88(%rsp), %xmm0
	comisd	%xmm1, %xmm0
	ja	.L2848
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
	jmp	.L2848
	.p2align 4,,15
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
	jne	.L2854
	movzbl	%r11b, %ecx
	cmpl	$17, %ecx
	ja	.L2858
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.L2856
	andl	$2, %edx
	je	.L2858
	movl	$1, (%rsi)
.L2854:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L2858:
	leaq	-16(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L2856:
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
	.def	hrv_render;	.scl	2;	.type	32;	.endef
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
	jne	.L2860
	movzbl	%bl, %eax
	cmpl	$11, %eax
	je	.L2907
	cmpl	$12, %eax
	jne	.L2886
	movl	%ebx, %r15d
	movq	%rsi, %r10
	movl	$1, %r8d
	shrl	$16, %r15d
	negq	%r10
	testq	%rsi, %rsi
	leaq	64(%rsp), %rcx
	movl	%r15d, 44(%rsp)
	movzbl	%bh, %ebx
	movabsq	$-3689348814741910323, %r9
	cmovns	%rsi, %r10
	subl	%ecx, %r8d
	jmp	.L2868
	.p2align 4,,10
.L2887:
	movq	%rdx, %r10
.L2868:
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
	ja	.L2887
	cmpl	%edi, %ebx
	jb	.L2908
	movl	$1, %r8d
.L2869:
	leal	1(%r8,%rbx), %eax
.L2870:
	movq	%rsi, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	44(%rsp), %edx
	cmpq	%r13, %rdx
	ja	.L2871
	cmpl	%edx, %eax
	movq	%rdx, (%r14)
	ja	.L2909
	movl	44(%rsp), %r15d
	subl	%eax, %r15d
	je	.L2879
	leal	-1(%r15), %edx
	movq	%r11, %rax
	leaq	1(%r11,%rdx), %rdx
	.p2align 4,,10
.L2878:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L2878
.L2879:
	testq	%rsi, %rsi
	jns	.L2877
	movl	%r15d, %eax
	addl	$1, %r15d
	movb	$45, (%r11,%rax)
.L2877:
	testl	%r8d, %r8d
	je	.L2880
	leal	-1(%r8,%rbx), %eax
	leal	(%r15,%rax), %r9d
	jmp	.L2882
	.p2align 4,,10
.L2891:
	movl	%edx, %eax
.L2882:
	movl	%r9d, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%edi, %eax
	jnb	.L2881
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.L2881:
	cmpl	%eax, %ebx
	movb	%cl, (%r11,%rdx)
	leal	-1(%rax), %edx
	jne	.L2891
	addl	%r8d, %r15d
.L2880:
	testl	%ebx, %ebx
	je	.L2860
	leal	(%r15,%rbx), %r8d
	movl	%r15d, %eax
	movb	$46, (%r11,%rax)
	leal	-1(%rbx), %eax
	.p2align 4,,10
.L2884:
	movl	%r8d, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%edi, %eax
	jnb	.L2883
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.L2883:
	subl	$1, %eax
	movb	%cl, (%r11,%rdx)
	cmpl	$-1, %eax
	jne	.L2884
.L2860:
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
.L2907:
	cmpq	$7, %r13
	jbe	.L2871
	testq	%rsi, %rsi
	movq	$8, (%r14)
	jne	.L2864
	xorl	%eax, %eax
	jmp	.L2866
	.p2align 4,,10
.L2865:
	movb	%dl, (%r11,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	je	.L2860
.L2866:
	cmpl	$2, %eax
	je	.L2885
	cmpl	$5, %eax
	movl	$32, %edx
	jne	.L2865
.L2885:
	movl	$47, %edx
	jmp	.L2865
	.p2align 4,,10
.L2886:
	movl	$1, %r12d
	jmp	.L2860
	.p2align 4,,10
.L2908:
	movl	%edi, %r8d
	subl	%ebx, %r8d
	testl	%ebx, %ebx
	jne	.L2869
	movl	%r8d, %eax
	jmp	.L2870
	.p2align 4,,10
.L2871:
	movl	$3, %r12d
	jmp	.L2860
	.p2align 4,,10
.L2864:
	movq	%rsi, %rax
	movb	$47, 2(%r11)
	movabsq	$3777893186295716171, %rdx
	movabsq	$2951479051793528259, %r9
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
	jmp	.L2860
	.p2align 4,,10
.L2909:
	testl	%edx, %edx
	movl	%edx, %eax
	je	.L2860
	subl	$1, %eax
	leaq	1(%r11,%rax), %rax
	.p2align 4,,10
.L2874:
	movb	$42, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	jne	.L2874
	jmp	.L2860
	.p2align 4,,15
	.globl	hrv_arith
	.def	hrv_arith;	.scl	2;	.type	32;	.endef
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
	jne	.L2910
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.L2910
	leal	-43(%rsi), %edi
	andl	$-3, %edi
	je	.L2944
	cmpl	$42, %esi
	je	.L2944
	cmpl	$47, %esi
	je	.L2955
	cmpl	$37, %esi
	je	.L2946
	cmpl	$94, %esi
	movl	$1, %edx
	je	.L2946
.L2910:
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
.L2944:
	leaq	80(%rsp), %r13
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	movq	%r13, %rdx
	call	hrv_i64
	testl	%eax, %eax
	je	.L2956
.L2918:
	leaq	64(%rsp), %r8
	movq	%r13, %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.L2910
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	leaq	72(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.L2910
	cmpl	$43, %esi
	movsd	88(%rsp), %xmm0
	je	.L2957
	testl	%edi, %edi
	je	.L2958
	cmpl	$42, %esi
	je	.L2959
	ucomisd	.LC61(%rip), %xmm0
	jp	.L2945
	jne	.L2945
	movl	$5, %edx
	jmp	.L2910
	.p2align 4,,10
.L2956:
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	call	hrv_i64
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.L2918
	cmpl	$43, %esi
	movq	$0, (%r12)
	movq	80(%rsp), %rax
	movq	88(%rsp), %rcx
	je	.L2960
	testl	%edi, %edi
	je	.L2961
	imulq	%rcx, %rax
	movq	%rax, 8(%r12)
	jmp	.L2910
	.p2align 4,,10
.L2955:
	leaq	80(%rsp), %r13
	jmp	.L2918
	.p2align 4,,10
.L2946:
	leaq	56(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm1, 32(%rsp)
	leaq	48(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.L2910
	leaq	64(%rsp), %rdx
	movq	%rbx, %rcx
	movaps	%xmm3, 32(%rsp)
	leaq	52(%rsp), %r8
	call	hrv_to_double
	testl	%eax, %eax
	movl	%eax, %edx
	jne	.L2910
	cmpl	$37, %esi
	movsd	64(%rsp), %xmm0
	jne	.L2928
	ucomisd	.LC61(%rip), %xmm0
	jp	.L2929
	jne	.L2929
	movq	$0, (%r12)
	movq	$0, 8(%r12)
	jmp	.L2910
	.p2align 4,,10
.L2959:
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
.L2922:
	movq	%rax, (%r12)
	movq	%rcx, 8(%r12)
	jmp	.L2910
	.p2align 4,,10
.L2945:
	movsd	80(%rsp), %xmm1
	movl	$517, %eax
	divsd	%xmm0, %xmm1
	movq	%xmm1, %rcx
	jmp	.L2922
	.p2align 4,,10
.L2957:
	addsd	80(%rsp), %xmm0
	movq	%xmm0, %rcx
.L2954:
	movl	64(%rsp), %eax
	cmpl	%eax, 72(%rsp)
	cmovnb	72(%rsp), %eax
	movl	%eax, %eax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L2922
	.p2align 4,,10
.L2958:
	movsd	80(%rsp), %xmm1
	subsd	%xmm0, %xmm1
	movq	%xmm1, %rcx
	jmp	.L2954
.L2960:
	addq	%rcx, %rax
	movq	%rax, 8(%r12)
	jmp	.L2910
.L2928:
	movq	56(%rsp), %r8
	movq	%xmm0, %r9
	movabsq	$9223372036854775807, %rax
	movq	%r8, %r10
	andq	%rax, %r10
	andq	%r9, %rax
	testq	%r8, %r8
	js	.L2962
	testq	%r10, %r10
	je	.L2933
	movq	%r8, 72(%rsp)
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
	movq	88(%rsp), %rcx
.L2931:
	movq	$517, (%r12)
	movq	%rcx, 8(%r12)
	jmp	.L2910
.L2961:
	subq	%rcx, %rax
	movq	%rax, 8(%r12)
	jmp	.L2910
.L2929:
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
	movq	88(%rsp), %rcx
	jmp	.L2931
.L2962:
	testq	%r10, %r10
	je	.L2933
	movabsq	$4841369599423283199, %rcx
	movq	%rax, %xmm1
	cmpq	%rcx, %rax
	ja	.L2934
	cvttsd2siq	%xmm1, %rcx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rcx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.L2941
	jne	.L2941
.L2934:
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
	movabsq	$4841369599423283199, %r8
	movq	88(%rsp), %rcx
	cmpq	%r8, %rax
	ja	.L2931
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.L2931
	movq	%rcx, %xmm4
	pxor	%xmm0, %xmm0
	subsd	%xmm4, %xmm0
	movq	%xmm0, %rcx
	jmp	.L2931
	.p2align 4,,10
.L2933:
	movabsq	$4607182418800017408, %rcx
	testq	%rax, %rax
	je	.L2931
	testq	%r9, %r9
	movl	$0, %ecx
	movabsq	$9218868437227405312, %rax
	cmovs	%rax, %rcx
	jmp	.L2931
.L2941:
	movl	$4095, %ecx
	salq	$51, %rcx
	jmp	.L2931
	.section .rdata,"dr"
.LC126:
	.ascii "DBF unknown value error\0"
.LC127:
	.ascii "ok\0"
	.align 8
.LC128:
	.ascii "DBF decimal numeric cannot enter I64 operation\0"
	.align 8
.LC129:
	.ascii "DBF value output buffer too short\0"
	.align 8
.LC130:
	.ascii "DBF value tag or metadata invalid\0"
	.align 8
.LC131:
	.ascii "DBF arithmetic division by zero\0"
	.align 8
.LC132:
	.ascii "DBF value type outside admitted operation\0"
	.text
	.p2align 4,,15
	.globl	hrv_error_name
	.def	hrv_error_name;	.scl	2;	.type	32;	.endef
hrv_error_name:
	leaq	.LC128(%rip), %rax
	cmpl	$2, %ecx
	je	.L2963
	jbe	.L2975
	leaq	.LC130(%rip), %rax
	cmpl	$4, %ecx
	je	.L2963
	leaq	.LC129(%rip), %rax
	jb	.L2963
	leaq	.LC131(%rip), %rax
	cmpl	$5, %ecx
	leaq	.LC126(%rip), %rdx
	cmovne	%rdx, %rax
.L2963:
	ret
	.p2align 4,,10
.L2975:
	leaq	.LC127(%rip), %rax
	testl	%ecx, %ecx
	je	.L2963
	leaq	.LC126(%rip), %rdx
	cmpl	$1, %ecx
	leaq	.LC132(%rip), %rax
	cmovne	%rdx, %rax
	ret
	.p2align 4,,15
	.globl	hrdbf_fmt_fixed
	.def	hrdbf_fmt_fixed;	.scl	2;	.type	32;	.endef
hrdbf_fmt_fixed:
	cmpl	$32, %r9d
	ja	.L3093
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
	je	.L2979
	movabsq	$4503599627370495, %r8
	andq	%r8, %rax
	testq	%r15, %r15
	je	.L3094
	btsq	$52, %rax
	subl	$1075, %r15d
	movl	$2, %r12d
	movq	%rax, 256(%rsp)
.L2983:
	testl	%r9d, %r9d
	movl	%r12d, 544(%rsp)
	leaq	256(%rsp), %rbx
	je	.L2990
	leaq	256(%rsp), %rbx
	xorl	%esi, %esi
	xorl	%r14d, %r14d
	.p2align 4,,10
.L2989:
	leal	-1(%r12), %eax
	movq	%rbx, %r11
	leaq	4(%rbx), %r10
	leaq	(%r10,%rax,4), %rdi
	xorl	%eax, %eax
	jmp	.L2991
	.p2align 4,,10
.L3095:
	addq	$4, %r10
.L2991:
	movl	(%r11), %r8d
	leaq	(%r8,%r8,4), %r8
	addq	%r8, %rax
	movl	%eax, (%r11)
	shrq	$32, %rax
	cmpq	%r10, %rdi
	movq	%r10, %r11
	jne	.L3095
	testq	%rax, %rax
	je	.L2992
	movl	%r12d, %r8d
	movl	$1, %esi
	addl	$1, %r12d
	movl	%eax, 256(%rsp,%r8,4)
.L2992:
	addl	$1, %r14d
	cmpl	%r14d, %r9d
	jne	.L2989
	testb	%sil, %sil
	je	.L2990
	movl	%r12d, 544(%rsp)
.L2990:
	movl	%edx, 32(%rsp)
	movl	%r15d, %edx
	movl	%r9d, %esi
	movq	%rcx, %r13
	addl	%r9d, %edx
	js	.L2995
	movq	%rbx, %rcx
	call	bn_shl
	movl	544(%rsp), %r11d
.L2996:
	movabsq	$19342813113834067, %r10
	xorl	%edi, %edi
	cmpl	$1, %r11d
	leal	-1(%r11), %eax
	movl	%edi, %ecx
	je	.L3096
	.p2align 4,,10
.L3007:
	cmpl	$48, %ecx
	je	.L3092
	testl	%r11d, %r11d
	movl	%eax, %r9d
	je	.L3097
.L3029:
	movl	%r9d, %r12d
	xorl	%ecx, %ecx
	leaq	(%rbx,%r12,4), %r8
	jmp	.L3004
	.p2align 4,,10
.L3035:
	movq	%rax, %r8
.L3004:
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
	jne	.L3035
	cmpl	$1, %r11d
	je	.L3036
	movl	256(%rsp,%r12,4), %r8d
	testl	%r8d, %r8d
	je	.L3006
	jmp	.L3098
	.p2align 4,,10
.L3099:
	leal	-1(%r9), %edx
	movq	%rdx, %rax
	movl	256(%rsp,%rdx,4), %edx
	testl	%edx, %edx
	jne	.L3005
	movl	%eax, %r9d
.L3006:
	cmpl	$1, %r9d
	jne	.L3099
.L3005:
	movl	%ecx, 64(%rsp,%rdi,4)
	movl	%r9d, %r11d
	addq	$1, %rdi
.L3105:
	leal	-1(%r11), %eax
	cmpl	$1, %r11d
	movl	%edi, %ecx
	jne	.L3007
.L3096:
	movl	256(%rsp), %eax
	testl	%eax, %eax
	je	.L3100
	cmpl	$48, %edi
	je	.L3092
	xorl	%r9d, %r9d
	jmp	.L3029
.L3094:
	testq	%rax, %rax
	jne	.L3101
	cmpq	$0, 40(%rsp)
	jne	.L3102
	xorl	%r8d, %r8d
.L2984:
	testl	%r9d, %r9d
	je	.L2985
	leal	2(%r8,%r9), %r10d
	cmpl	%r10d, %edx
	jb	.L2979
	leal	1(%r8), %edx
	movl	%r8d, %eax
	movb	$48, (%rcx,%rax)
	leal	2(%r8), %eax
	movb	$46, (%rcx,%rdx)
	movl	%eax, %edx
.L2987:
	movl	%edx, %r8d
	addl	$1, %edx
	cmpl	%r10d, %edx
	movb	$48, (%rcx,%r8)
	jne	.L2987
	addl	%r9d, %eax
	jmp	.L2976
.L2979:
	xorl	%eax, %eax
.L2976:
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
.L3093:
	xorl	%eax, %eax
	ret
.L3102:
	testl	%edx, %edx
	je	.L2979
	movb	$45, (%rcx)
	movl	$1, %r8d
	jmp	.L2984
.L2995:
	negl	%edx
	movq	%rbx, %rcx
	call	bn_shr_round
	movl	544(%rsp), %r11d
	cmpl	$3, %eax
	je	.L3103
	cmpl	$2, %eax
	jne	.L2996
	movl	256(%rsp), %edx
	movl	%edx, %ecx
	andl	$1, %ecx
	je	.L2996
	testl	%r11d, %r11d
	je	.L3034
.L2999:
	movq	%rbx, %rcx
	movl	$1, %eax
	xorl	%r8d, %r8d
	jmp	.L3001
.L3104:
	movl	(%rcx), %edx
.L3001:
	addq	%rdx, %rax
	addl	$1, %r8d
	addq	$4, %rcx
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpl	%r11d, %r8d
	jb	.L3104
	testq	%rax, %rax
	je	.L2996
	movl	%r11d, %eax
	addl	$1, %r11d
.L2998:
	movl	%r11d, 544(%rsp)
	movl	$1, 256(%rsp,%rax,4)
	jmp	.L2996
	.p2align 4,,10
.L3097:
	movl	$0, 64(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%edi, %ecx
	jmp	.L3007
.L3098:
	movl	%r11d, %r9d
	movl	%ecx, 64(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%r9d, %r11d
	jmp	.L3105
.L3092:
	movl	252(%rsp), %ecx
	movl	$47, 36(%rsp)
.L3011:
	leaq	54(%rsp), %r8
	movl	$1, %r9d
	movl	$-858993459, %r10d
	subl	%r8d, %r9d
	jmp	.L3013
	.p2align 4,,10
.L3039:
	movl	%edx, %ecx
.L3013:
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
	ja	.L3039
	leaq	560(%rsp), %r14
	movl	%r12d, %ecx
	leal	-1(%r12,%r14), %r8d
	addq	%r14, %rcx
	movq	%r14, %rdx
	jmp	.L3015
	.p2align 4,,10
.L3106:
	movl	%r8d, %eax
	subl	%edx, %eax
	movzbl	54(%rsp,%rax), %eax
.L3015:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L3106
	movl	36(%rsp), %eax
	testl	%eax, %eax
	je	.L3016
	leaq	64(%rsp), %r15
	subl	$1, %eax
	movl	$-858993459, %ecx
	leaq	(%r15,%rax,4), %rbx
	leal	-1(%r12), %r11d
	.p2align 4,,10
.L3018:
	movl	(%rbx), %r8d
	leal	9(%r11), %edi
	movl	%edi, %r9d
	.p2align 4,,10
.L3017:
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
	jne	.L3017
	leaq	-4(%rbx), %rax
	cmpq	%rbx, %r15
	movl	%edi, %r11d
	je	.L3107
	movq	%rax, %rbx
	jmp	.L3018
.L3107:
	movl	36(%rsp), %eax
	leal	(%rax,%rax,8), %eax
	addl	%eax, %r12d
.L3016:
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
	jb	.L2979
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L3021
	movb	$45, 0(%r13)
	movl	$1, %edx
.L3021:
	cmpl	%r12d, %esi
	jnb	.L3022
	testl	%eax, %eax
	je	.L3044
	addl	%edx, %eax
	.p2align 4,,10
.L3024:
	movzbl	(%r14), %r8d
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	cmpl	%eax, %edx
	movb	%r8b, 0(%r13,%rcx)
	jne	.L3024
.L3023:
	testl	%esi, %esi
	je	.L2976
.L3025:
	cmpl	%r12d, %esi
	movl	%r12d, %r9d
	movl	%eax, %edx
	cmovbe	%esi, %r9d
	movb	$46, 0(%r13,%rdx)
	leal	1(%rax), %ecx
	subl	%r9d, %esi
	je	.L3026
	leal	1(%rsi,%rax), %r8d
	movl	%ecx, %eax
	.p2align 4,,10
.L3027:
	movl	%eax, %edx
	addl	$1, %eax
	cmpl	%eax, %r8d
	movb	$48, 0(%r13,%rdx)
	jne	.L3027
	addl	%esi, %ecx
.L3026:
	leal	(%r9,%rcx), %eax
	movl	%r12d, %edx
	subl	%r9d, %edx
	subl	%ecx, %edx
	.p2align 4,,10
.L3028:
	leal	(%rdx,%rcx), %r9d
	movl	%ecx, %r8d
	addl	$1, %ecx
	movzbl	560(%rsp,%r9), %r9d
	cmpl	%eax, %ecx
	movb	%r9b, 0(%r13,%r8)
	jne	.L3028
	jmp	.L2976
.L3101:
	movq	%rax, 256(%rsp)
	shrq	$32, %rax
	movl	$-1074, %r15d
	cmpq	$1, %rax
	sbbl	%r12d, %r12d
	addl	$2, %r12d
	jmp	.L2983
.L3100:
	testl	%edi, %edi
	jne	.L3108
	movl	$0, 64(%rsp)
	movl	$0, 36(%rsp)
	jmp	.L3011
.L2985:
	leal	1(%r8), %eax
	cmpl	%edx, %eax
	ja	.L2979
	movb	$48, (%rcx,%r8)
	jmp	.L2976
.L3022:
	leal	1(%rdx), %eax
	movb	$48, 0(%r13,%rdx)
	jmp	.L3025
.L3103:
	testl	%r11d, %r11d
	je	.L3033
	movl	256(%rsp), %edx
	jmp	.L2999
.L3044:
	movl	%edx, %eax
	jmp	.L3023
.L3033:
	xorl	%eax, %eax
	movl	$1, %r11d
	jmp	.L2998
.L3108:
	leal	-1(%rdi), %eax
	movl	%eax, 36(%rsp)
	movl	64(%rsp,%rax,4), %ecx
	jmp	.L3011
	.p2align 4,,10
.L3034:
	xorl	%eax, %eax
	movl	%ecx, %r11d
	jmp	.L2998
.L3036:
	movl	$1, %r9d
	jmp	.L3005
	.p2align 4,,15
	.globl	hrdbf_fmt_harbour
	.def	hrdbf_fmt_harbour;	.scl	2;	.type	32;	.endef
hrdbf_fmt_harbour:
	cmpl	$32, %r9d
	ja	.L3110
	jmp	hrdbf_fmt_harbour.part.42
	.p2align 4,,10
.L3110:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_char
	.def	hrdbf_write_char;	.scl	2;	.type	32;	.endef
hrdbf_write_char:
	cmpb	$67, 11(%rdx)
	movl	$3, %eax
	jne	.L3111
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	movzbl	12(%rdx), %eax
	cmpq	%r9, %rax
	cmovbe	%rax, %r9
	testq	%r9, %r9
	je	.L3113
	xorl	%eax, %eax
	.p2align 4,,10
.L3114:
	movzbl	(%r8,%rax), %r10d
	movb	%r10b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.L3114
	movzbl	12(%rdx), %eax
.L3113:
	cmpq	%rax, %r9
	jnb	.L3116
	.p2align 4,,10
.L3115:
	movb	$32, (%rcx,%r9)
	movzbl	12(%rdx), %eax
	addq	$1, %r9
	cmpq	%r9, %rax
	ja	.L3115
.L3116:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L3111:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_number_scaled
	.def	hrdbf_write_number_scaled;	.scl	2;	.type	32;	.endef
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
	jne	.L3124
	movzbl	13(%rsi), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.L3124
	cmpl	$17, %r9d
	movzbl	12(%rsi), %edi
	ja	.L3151
	cmpb	%dil, %r14b
	jnb	.L3151
	xorl	%ebx, %ebx
	testq	%r8, %r8
	jns	.L3126
	negq	%r8
	movl	$1, %ebx
.L3126:
	movzbl	%r14b, %r13d
	cmpl	%r9d, %r13d
	jb	.L3179
	jbe	.L3130
	movl	%r13d, %eax
	subl	%r9d, %eax
	movl	%eax, %r9d
	je	.L3130
	movabsq	$1844674407370955161, %rdx
	cmpq	%rdx, %r8
	ja	.L3131
	xorl	%eax, %eax
	jmp	.L3132
	.p2align 4,,10
.L3134:
	cmpq	%rdx, %r8
	ja	.L3131
.L3132:
	leaq	(%r8,%r8,4), %r8
	addl	$1, %eax
	addq	%r8, %r8
	cmpl	%eax, %r9d
	jne	.L3134
	jmp	.L3130
	.p2align 4,,10
.L3151:
	movl	$4, %eax
.L3124:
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
.L3179:
	subl	%r13d, %r9d
	je	.L3128
	movl	$1, %r10d
	xorl	%eax, %eax
	.p2align 4,,10
.L3129:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%eax, %r9d
	jne	.L3129
	movq	%r8, %rax
	xorl	%edx, %edx
	divq	%r10
	shrq	%r10
	movq	%rax, %r8
	cmpq	%rdx, %r10
	ja	.L3130
.L3128:
	addq	$1, %r8
.L3130:
	leaq	32(%rsp), %r9
	xorl	%r11d, %r11d
	movabsq	$-3689348814741910323, %r12
	jmp	.L3135
	.p2align 4,,10
.L3153:
	movq	%rdx, %r8
	movl	%r10d, %r11d
.L3135:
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
	ja	.L3153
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
	jb	.L3180
	testl	%ebx, %ebx
	je	.L3141
	movb	$45, 80(%rsp)
.L3141:
	cmpl	%r10d, %r13d
	jnb	.L3142
	testl	%r9d, %r9d
	je	.L3156
	movl	%r8d, %r9d
	addl	%ebx, %r11d
	jmp	.L3144
	.p2align 4,,10
.L3181:
	movl	%r11d, %eax
	movl	%edx, %ebx
	subl	%edx, %eax
	movzbl	32(%rsp,%rax), %eax
.L3144:
	leal	1(%rbx), %edx
	movb	%al, 80(%rsp,%rbx)
	cmpl	%edx, %r8d
	jne	.L3181
.L3143:
	testb	%r14b, %r14b
	je	.L3145
	leal	1(%r9), %eax
	cmpl	%r10d, %r13d
	movl	%r9d, %edx
	cmovbe	%r13d, %r10d
	movb	$46, 80(%rsp,%rdx)
	subl	%r10d, %r13d
	je	.L3146
	leal	1(%r9,%r13), %r9d
	movl	%eax, %edx
	.p2align 4,,10
.L3147:
	movl	%edx, %r8d
	addl	$1, %edx
	cmpl	%edx, %r9d
	movb	$48, 80(%rsp,%r8)
	jne	.L3147
	addl	%r13d, %eax
.L3146:
	leal	(%r10,%rax), %r9d
	leal	-1(%r10,%rax), %r10d
	.p2align 4,,10
.L3148:
	movl	%r10d, %r8d
	movl	%eax, %edx
	subl	%eax, %r8d
	addl	$1, %eax
	movzbl	32(%rsp,%r8), %r8d
	cmpl	%r9d, %eax
	movb	%r8b, 80(%rsp,%rdx)
	jne	.L3148
.L3145:
	leaq	80(%rsp), %r8
	movq	%rsi, %rdx
	call	put_number
	jmp	.L3124
	.p2align 4,,10
.L3180:
	movzwl	14(%rsi), %edx
	xorl	%eax, %eax
	addq	%rcx, %rdx
	.p2align 4,,10
.L3139:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.L3139
	xorl	%eax, %eax
	jmp	.L3124
	.p2align 4,,10
.L3142:
	leal	1(%rbx), %r9d
	movb	$48, 80(%rsp,%rbx)
	jmp	.L3143
	.p2align 4,,10
.L3131:
	movzwl	14(%rsi), %edx
	xorl	%eax, %eax
	addq	%rcx, %rdx
	.p2align 4,,10
.L3133:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.L3133
	xorl	%eax, %eax
	jmp	.L3124
.L3156:
	movl	%ebx, %r9d
	jmp	.L3143
	.p2align 4,,15
	.def	hrdbf_total_store;	.scl	3;	.type	32;	.endef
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
	je	.L3183
	movq	%r8, %rdi
	movq	%rdx, %rbx
	movq	%rcx, %rsi
	leal	-1(%r9), %r12d
	xorl	%r14d, %r14d
	jmp	.L3185
	.p2align 4,,10
.L3193:
	movzwl	62(%r13), %eax
	cmpb	$42, (%rsi,%rax)
	je	.L3187
	leaq	1(%r14), %rax
	cmpq	%r14, %r12
	je	.L3183
	movq	%rax, %r14
.L3185:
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
	je	.L3193
.L3187:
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
.L3183:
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
	.def	hrdbf_write_number_double;	.scl	2;	.type	32;	.endef
hrdbf_write_number_double:
	movzbl	11(%rdx), %r8d
	movl	$3, %eax
	andl	$-9, %r8d
	cmpb	$70, %r8b
	jne	.L3205
	movzbl	13(%rdx), %r9d
	movl	$4, %eax
	cmpb	$17, %r9b
	ja	.L3205
	cmpb	12(%rdx), %r9b
	jnb	.L3205
	cmpl	$32, %r9d
	ja	.L3208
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
	je	.L3197
	movq	%rdi, %r8
	movq	%rbx, %rdx
	movq	%rsi, %rcx
	movl	%eax, %r9d
	call	put_number
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L3208:
	movl	$5, %eax
.L3205:
	ret
	.p2align 4,,10
.L3197:
	leaq	-24(%rbp), %rsp
	movl	$5, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,15
	.globl	hrdbf_write_date
	.def	hrdbf_write_date;	.scl	2;	.type	32;	.endef
hrdbf_write_date:
	cmpb	$68, 11(%rdx)
	movl	$3, %eax
	jne	.L3229
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	testl	%r8d, %r8d
	je	.L3231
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
	ja	.L3209
	cmpl	$9999, %r8d
	jbe	.L3209
	testl	%r11d, %r11d
	je	.L3209
	movl	$-776530087, %edx
	movl	%r8d, %eax
	mull	%edx
	movl	%edx, %ebx
	shrl	$13, %ebx
	cmpl	$2, %r10d
	je	.L3213
	movl	%r10d, %eax
	movl	$30, %r9d
	andl	$-3, %eax
	cmpl	$4, %eax
	je	.L3215
	xorl	%r9d, %r9d
	cmpl	$9, %eax
	setne	%r9b
	addl	$30, %r9d
.L3215:
	cmpl	%r11d, %r9d
	movl	$5, %eax
	jb	.L3209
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
.L3209:
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L3231:
	leaq	8(%rcx), %rax
	.p2align 4,,10
.L3212:
	movb	$32, (%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.L3212
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L3229:
	ret
	.p2align 4,,10
.L3213:
	testb	$3, %bl
	movl	$28, %r9d
	jne	.L3215
	movl	%ebx, %eax
	movl	$29, %r9d
	mull	%esi
	movl	%edx, %eax
	shrl	$5, %eax
	imull	$100, %eax, %eax
	cmpl	%eax, %ebx
	jne	.L3215
	shrl	$7, %edx
	xorl	%r9d, %r9d
	imull	$400, %edx, %eax
	cmpl	%eax, %ebx
	sete	%r9b
	addl	$28, %r9d
	jmp	.L3215
	.p2align 4,,15
	.globl	hrdbf_write_logical
	.def	hrdbf_write_logical;	.scl	2;	.type	32;	.endef
hrdbf_write_logical:
	cmpb	$76, 11(%rdx)
	movl	$3, %eax
	jne	.L3232
	cmpb	$1, %r8b
	movzwl	14(%rdx), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	xorl	%eax, %eax
.L3232:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_blank
	.def	hrdbf_write_blank;	.scl	2;	.type	32;	.endef
hrdbf_write_blank:
	movzbl	11(%rdx), %eax
	movq	%rcx, %r9
	movzwl	14(%rdx), %r8d
	leal	-64(%rax), %ecx
	movl	$3, %eax
	cmpb	$20, %cl
	ja	.L3237
	movl	$1069661, %r10d
	btq	%rcx, %r10
	jnc	.L3237
	movl	$1049093, %eax
	movzbl	12(%rdx), %r10d
	shrq	%cl, %rax
	testb	$1, %al
	sete	%cl
	sall	$5, %ecx
	testl	%r10d, %r10d
	je	.L3242
	leaq	1(%r9,%r8), %rdx
	leaq	(%r9,%r8), %rax
	leal	-1(%r10), %r8d
	addq	%r8, %rdx
	.p2align 4,,10
.L3241:
	movb	%cl, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L3241
.L3242:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L3237:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_ts
	.def	hrdbf_write_ts;	.scl	2;	.type	32;	.endef
hrdbf_write_ts:
	movzwl	14(%rdx), %eax
	movq	%r8, %r9
	movzbl	11(%rdx), %edx
	shrq	$32, %r9
	addq	%rax, %rcx
	cmpb	$64, %dl
	je	.L3252
	cmpb	$84, %dl
	movl	$3, %eax
	jne	.L3247
.L3252:
	leaq	4(%rcx), %rdx
	movq	%rcx, %rax
.L3250:
	movb	%r9b, (%rax)
	addq	$1, %rax
	shrq	$8, %r9
	cmpq	%rdx, %rax
	jne	.L3250
	movl	%r8d, 4(%rcx)
	xorl	%eax, %eax
.L3247:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_double_raw
	.def	hrdbf_write_double_raw;	.scl	2;	.type	32;	.endef
hrdbf_write_double_raw:
	cmpb	$66, 11(%rdx)
	movq	%xmm2, %r9
	movl	$3, %eax
	jne	.L3257
	cmpb	$8, 12(%rdx)
	jne	.L3257
	movzwl	14(%rdx), %r8d
	xorl	%eax, %eax
	addq	%rcx, %r8
	.p2align 4,,10
.L3259:
	leal	0(,%rax,8), %ecx
	movq	%r9, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L3259
	xorl	%eax, %eax
.L3257:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int64_scaled
	.def	hrdbf_write_int64_scaled;	.scl	2;	.type	32;	.endef
hrdbf_write_int64_scaled:
	cmpb	$73, 11(%rdx)
	jne	.L3266
	cmpb	$8, 12(%rdx)
	jne	.L3266
	cmpl	$17, %r9d
	ja	.L3267
	jmp	hrdbf_write_int64_scaled.part.43
	.p2align 4,,10
.L3266:
	movl	$3, %eax
	ret
	.p2align 4,,10
.L3267:
	movl	$4, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int64_double
	.def	hrdbf_write_int64_double;	.scl	2;	.type	32;	.endef
hrdbf_write_int64_double:
	cmpb	$73, 11(%rdx)
	jne	.L3268
	cmpb	$8, 12(%rdx)
	jne	.L3268
	jmp	hrdbf_write_int64_double.part.44
	.p2align 4,,10
.L3268:
	movl	$3, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int32_scaled
	.def	hrdbf_write_int32_scaled;	.scl	2;	.type	32;	.endef
hrdbf_write_int32_scaled:
	cmpb	$73, 11(%rdx)
	jne	.L3272
	cmpb	$4, 12(%rdx)
	jne	.L3272
	jmp	hrdbf_write_int32_scaled.part.45
	.p2align 4,,10
.L3272:
	movl	$3, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_int32_double
	.def	hrdbf_write_int32_double;	.scl	2;	.type	32;	.endef
hrdbf_write_int32_double:
	cmpb	$73, 11(%rdx)
	jne	.L3276
	cmpb	$4, 12(%rdx)
	jne	.L3276
	jmp	hrdbf_write_int32_double.part.46
	.p2align 4,,10
.L3276:
	movl	$3, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_write_memo_ptr
	.def	hrdbf_write_memo_ptr;	.scl	2;	.type	32;	.endef
hrdbf_write_memo_ptr:
	cmpb	$77, 11(%rdx)
	movl	$3, %eax
	jne	.L3296
	movzwl	14(%rdx), %r9d
	movzbl	12(%rdx), %edx
	addq	%r9, %rcx
	cmpb	$4, %dl
	je	.L3300
	cmpb	$10, %dl
	jne	.L3296
	leaq	10(%rcx), %rdx
	movq	%rcx, %rax
	.p2align 4,,10
.L3284:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L3284
	testl	%r8d, %r8d
	je	.L3297
	pushq	%rbx
	movl	$10, %r9d
	movl	$-858993459, %r11d
	.p2align 4,,10
.L3286:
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
	jne	.L3286
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L3300:
	leaq	4(%rcx), %rax
.L3283:
	movb	%r8b, (%rcx)
	addq	$1, %rcx
	shrl	$8, %r8d
	cmpq	%rcx, %rax
	jne	.L3283
.L3297:
	xorl	%eax, %eax
.L3296:
	ret
	.p2align 4,,15
	.globl	hrdbf_write_deleted
	.def	hrdbf_write_deleted;	.scl	2;	.type	32;	.endef
hrdbf_write_deleted:
	cmpb	$1, %dl
	sbbl	%eax, %eax
	andl	$-10, %eax
	addl	$42, %eax
	movb	%al, (%rcx)
	ret
	.p2align 4,,15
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
	movl	$0, 34020(%rcx)
	movq	$0, 34024(%rcx)
	movl	$0, 32992(%rcx)
	movq	34032(%rcx), %rcx
	testq	%rcx, %rcx
	je	.L3307
	movq	$0, 34032(%rbx)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L3323
.L3307:
	xorl	%esi, %esi
.L3306:
	movq	32976(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L3308
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	jne	.L3324
	movl	$7, %esi
.L3308:
	movq	34040(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L3309
	movq	$0, 34040(%rbx)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	movl	$7, %eax
	cmove	%eax, %esi
.L3309:
	movq	32960(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L3304
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L3312
	movq	$0, 32960(%rbx)
	movq	$0, 32968(%rbx)
.L3304:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L3324:
	movq	$0, 32976(%rbx)
	movq	$0, 32984(%rbx)
	jmp	.L3308
	.p2align 4,,10
.L3323:
	movl	$7, %esi
	jmp	.L3306
	.p2align 4,,10
.L3312:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
	.align 8
.LC133:
	.ascii "HRVFP requires a free 0x30 table without indexes or memos\0"
	.align 8
.LC134:
	.ascii "Visual FoxPro is read-only in V0061B\0"
	.align 8
.LC135:
	.ascii "shared write rejects unsupported DBF header flags\0"
.LC136:
	.ascii "memo path too long\0"
	.text
	.p2align 4,,15
	.def	hrdbf_file_open.part.47;	.scl	3;	.type	32;	.endef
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
	movb	$0, fsink(%rip)
	movl	$0, fsink_len(%rip)
	je	.L3384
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
	jne	.L3330
	movl	34028(%rbx), %eax
	movq	32960(%rbx), %rdx
	testl	%eax, %eax
	jne	.L3385
.L3331:
	cmpl	$3, %edi
	jne	.L3386
	movzbl	28(%rdx), %eax
	testb	$-2, %al
	jne	.L3332
	movzbl	(%rdx), %eax
	movl	$3, %r12d
.L3333:
	cmpb	$-125, %al
	je	.L3339
	cmpb	$-11, %al
	je	.L3339
	subl	$48, %eax
	cmpb	$2, %al
	jbe	.L3329
	.p2align 4,,10
.L3338:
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
	jne	.L3351
	testb	%al, %al
	je	.L3351
	movl	$4, 34020(%rbx)
	cmpl	$1, %r12d
	movl	$0, 34028(%rbx)
	jle	.L3354
.L3352:
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.L3354
	movq	%rbx, %rcx
	movl	$7, %r14d
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L3325
	movl	%esi, hrdbf_open_conflict(%rip)
	movl	%r14d, %eax
.L3325:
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
.L3332:
	leaq	.LC135(%rip), %rcx
	movl	$3, %r14d
	call	fset
.L3330:
	movzbl	fsink(%rip), %ecx
	leaq	34048(%rbx), %rdx
	testb	%cl, %cl
	je	.L3348
	leaq	fsink(%rip), %rax
	leaq	159(%rax), %r8
	.p2align 4,,10
.L3349:
	addq	$1, %rax
	movb	%cl, (%rdx)
	addq	$1, %rdx
	cmpq	%r8, %rax
	je	.L3348
	movzbl	(%rax), %ecx
	testb	%cl, %cl
	jne	.L3349
.L3348:
	movb	$0, (%rdx)
.L3350:
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L3325
	movl	%esi, hrdbf_open_conflict(%rip)
	movl	%r14d, %eax
	jmp	.L3325
	.p2align 4,,10
.L3384:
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
	jne	.L3330
	movq	32960(%rbx), %rdx
	cmpb	$48, (%rdx)
	jne	.L3328
	cmpb	$0, 28(%rdx)
	jne	.L3328
	movl	$1, %r12d
.L3329:
	testb	$2, 28(%rdx)
	je	.L3338
.L3339:
	movzbl	0(%r13), %r11d
	xorl	%r9d, %r9d
	movl	$4, %eax
	leaq	64(%rsp), %rcx
	testb	%r11b, %r11b
	je	.L3337
	movl	%r11d, %eax
	xorl	%r10d, %r10d
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	movl	$1, %r14d
	jmp	.L3336
	.p2align 4,,10
.L3388:
	leaq	1(%rcx), %r8
	cmpb	$46, %al
	movzbl	1(%r13,%rcx), %eax
	cmove	%rcx, %r9
	cmove	%r14d, %r10d
	testb	%al, %al
	je	.L3387
.L3361:
	movq	%r8, %rcx
.L3336:
	cmpb	$47, %al
	je	.L3360
	cmpb	$92, %al
	jne	.L3388
.L3360:
	movzbl	1(%r13,%rcx), %eax
	leaq	1(%rcx), %r8
	xorl	%r10d, %r10d
	testb	%al, %al
	jne	.L3361
.L3387:
	testl	%r10d, %r10d
	je	.L3341
	leaq	4(%r9), %rax
	cmpq	$259, %rax
	ja	.L3342
	testq	%r9, %r9
	je	.L3389
.L3344:
	leaq	64(%rsp), %rcx
	xorl	%r8d, %r8d
	jmp	.L3345
	.p2align 4,,10
.L3390:
	movzbl	0(%r13,%r8), %r11d
.L3345:
	movb	%r11b, (%rcx,%r8)
	addq	$1, %r8
	cmpq	%r9, %r8
	jne	.L3390
.L3337:
	movb	$46, 64(%rsp,%r9)
	movzbl	(%rdx), %r8d
	leal	-48(%r8), %r10d
	cmpb	$2, %r10b
	jbe	.L3362
	cmpb	$-11, %r8b
	je	.L3362
	movl	$100, %r8d
.L3346:
	movb	%r8b, 65(%rsp,%r9)
	movzbl	(%rdx), %edx
	leal	-48(%rdx), %r8d
	cmpb	$2, %r8b
	jbe	.L3363
	cmpb	$-11, %dl
	je	.L3363
	movl	$98, %edx
.L3347:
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
	jne	.L3330
	movq	32960(%rbx), %rdx
	jmp	.L3338
	.p2align 4,,10
.L3385:
	movzbl	(%rdx), %eax
	subl	$48, %eax
	cmpb	$2, %al
	ja	.L3331
	leaq	.LC134(%rip), %rcx
	movl	$3, %r14d
	call	fset
	jmp	.L3330
	.p2align 4,,10
.L3328:
	leaq	.LC133(%rip), %rcx
	movl	$3, %r14d
	call	fset
	jmp	.L3330
	.p2align 4,,10
.L3341:
	leaq	5(%rcx), %rax
	movq	%r8, %r9
	cmpq	$259, %rax
	jbe	.L3344
.L3342:
	leaq	.LC136(%rip), %rcx
	movl	$4, %r14d
	call	fset
	jmp	.L3330
.L3351:
	cmpl	$1, %r12d
	jle	.L3365
	testb	%al, %al
	jne	.L3352
.L3365:
	testl	%r14d, %r14d
	jne	.L3350
.L3354:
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
.L3363:
	movl	$112, %edx
	jmp	.L3347
	.p2align 4,,10
.L3362:
	movl	$102, %r8d
	jmp	.L3346
.L3386:
	movzbl	(%rdx), %eax
	movl	%edi, %r12d
	jmp	.L3333
.L3389:
	leaq	64(%rsp), %rcx
	jmp	.L3337
	.p2align 4,,15
	.def	hrdbf_app_exit;	.scl	3;	.type	32;	.endef
hrdbf_app_exit:
	pushq	%rdi
	pushq	%rsi
	leaq	49632+hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	leaq	1011456(%rsi), %rdi
	subq	$32, %rsp
	.p2align 4,,10
.L3392:
	leaq	-15424(%rsi), %rbx
	.p2align 4,,10
.L3393:
	movq	%rbx, %rcx
	addq	$1928, %rbx
	call	hrntx_file_close
	cmpq	%rsi, %rbx
	jne	.L3393
	leaq	-49632(%rbx), %rcx
	call	hrdbf_file_close
	leaq	126432(%rbx), %rsi
	cmpq	%rdi, %rsi
	jne	.L3392
	movl	$1, %ecx
	call	*__imp_ExitProcess(%rip)
	.p2align 4,,15
	.def	hrdbf_app_fail;	.scl	3;	.type	32;	.endef
hrdbf_app_fail:
	subq	$40, %rsp
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.section .rdata,"dr"
	.align 8
.LC137:
	.ascii "hbc: invalid or nested DBF callback\12\0"
	.align 8
.LC138:
	.ascii "hbc: DBF callback changed its current record or area\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_call_block;	.scl	3;	.type	32;	.endef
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
	je	.L3400
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L3400
	movl	%edx, hrdbf_callback_mode(%rip)
	call	*%rcx
	cmpl	%ebp, hrdbf_wa_cur(%rip)
	movl	$0, hrdbf_callback_mode(%rip)
	jne	.L3402
	cmpb	$0, 40(%rbx)
	je	.L3402
	cmpq	%r12, 24(%rbx)
	jne	.L3402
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
.L3402:
	leaq	.LC138(%rip), %rcx
	call	hrdbf_app_fail
.L3400:
	leaq	.LC137(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC139:
	.ascii "hbc: DBF maximum 8 index bags per area\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_new_order;	.scl	3;	.type	32;	.endef
hrdbf_app_new_order:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %rdx, %r8
	leaq	(%r9,%r8), %rdx
	movl	119268(%rdx), %ecx
	cmpl	$8, %ecx
	je	.L3415
	leal	1(%rcx), %eax
	movl	%ecx, 119264(%rdx)
	imulq	$8704, %rcx, %rcx
	movl	%eax, 119268(%rdx)
	leaq	8704+hrdbf_wa_tab(%rip), %rdx
	addq	%r8, %rdx
	leaq	(%rcx,%r8), %rax
	addq	%rcx, %rdx
	addq	%r9, %rax
	.p2align 4,,10
.L3410:
	movl	$0, 49648(%rax)
	addq	$1088, %rax
	movl	$0, 49104(%rax)
	cmpq	%rdx, %rax
	jne	.L3410
	ret
.L3415:
	leaq	.LC139(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC140:
	.ascii "hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\12\0"
	.align 8
.LC141:
	.ascii "hbc: structural CDX present but not admitted (one tag, subset, size or format)\12\0"
	.align 8
.LC142:
	.ascii "hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_struct_check;	.scl	3;	.type	32;	.endef
hrdbf_app_struct_check:
	leaq	hrdbf_wa_tab(%rip), %rdx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	121864(%rdx,%rax), %eax
	cmpl	$2, %eax
	je	.L3421
	cmpl	$3, %eax
	je	.L3422
	cmpl	$4, %eax
	je	.L3423
	addq	$40, %rsp
	ret
.L3421:
	leaq	.LC140(%rip), %rcx
	call	hrdbf_app_fail
.L3423:
	leaq	.LC142(%rip), %rcx
	call	hrdbf_app_fail
.L3422:
	leaq	.LC141(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC143:
	.ascii "hbc: OrdScope character bound requires character key and at most 255 bytes\12\0"
	.align 8
.LC144:
	.ascii "hbc: OrdScope codepage conversion failed\12\0"
	.align 8
.LC145:
	.ascii "hbc: invalid Spanish scope key\12\0"
	.align 8
.LC146:
	.ascii "hbc: OrdScope numeric index requires numeric bound\12\0"
	.align 8
.LC149:
	.ascii "hbc: OrdScope nonfinite numeric bound\12\0"
	.align 8
.LC150:
	.ascii "hbc: OrdScope numeric bound outside NTX width\12\0"
	.align 8
.LC151:
	.ascii "hbc: OrdScope bound type incompatible with current index\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_scope_encode;	.scl	3;	.type	32;	.endef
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
	jne	.L3425
	testq	%r8, %r8
	movq	%rsi, %rdi
	je	.L3426
	cmpl	$8, %r12d
	movq	-8(%r8), %r11
	je	.L3427
	testl	%r12d, %r12d
	jne	.L3428
	imulq	$7902, %r10, %rax
	leaq	4(%r14,%rax), %rax
	salq	$4, %rax
	cmpb	$67, 11(%r9,%rax)
	jne	.L3428
.L3427:
	cmpq	$255, %r11
	ja	.L3428
	cmpq	%r11, %rdi
	movl	%r11d, 24(%rbx)
	cmova	%r11d, %esi
	testq	%r11, %r11
	movl	%esi, 20(%rbx)
	je	.L3431
	movq	%rbx, %rdi
	addq	%r8, %r11
	movq	%r8, %rax
	subq	%r8, %rdi
	.p2align 4,,10
.L3432:
	movzbl	(%rax), %edx
	movb	%dl, 283(%rdi,%rax)
	addq	$1, %rax
	cmpq	%r11, %rax
	jne	.L3432
.L3431:
	imulq	$126432, %r10, %rax
	movl	121872(%r9,%rax), %edx
	testl	%edx, %edx
	jne	.L3433
	testl	%esi, %esi
	je	.L3435
	leal	-1(%rsi), %eax
	movq	%rbx, %rdx
	leaq	1(%r8,%rax), %rcx
	subq	%r8, %rdx
	.p2align 4,,10
.L3453:
	movzbl	(%r8), %eax
	movb	%al, 28(%rdx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rcx
	jne	.L3453
.L3435:
	cmpl	$8, %r12d
	je	.L3570
.L3454:
	movq	$4, (%rbx)
	movq	$0, 8(%rbx)
.L3458:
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
.L3425:
	cmpl	$7, %r12d
	je	.L3512
	cmpl	$2, %r12d
	je	.L3512
	cmpl	$11, %r11d
	jne	.L3482
	cmpl	$3, %r12d
	je	.L3483
	testl	%r12d, %r12d
	jne	.L3482
	imulq	$7902, %r10, %r10
	leaq	4(%r14,%r10), %rax
	salq	$4, %rax
	cmpb	$68, 11(%r9,%rax)
	jne	.L3482
	testq	%r8, %r8
	jne	.L3491
	movabsq	$2314885530818453536, %rax
	movq	%rax, 28(%rbx)
	jmp	.L3458
	.p2align 4,,10
.L3426:
	cmpl	$8, %r12d
	je	.L3493
	testl	%r12d, %r12d
	jne	.L3428
	imulq	$7902, %r10, %rax
	leaq	4(%r14,%rax), %rax
	salq	$4, %rax
	cmpb	$67, 11(%r9,%rax)
	jne	.L3428
.L3493:
	imulq	$126432, %r10, %rax
	testw	%di, %di
	movl	$0, 20(%rbx)
	movl	121872(%r9,%rax), %edx
	jne	.L3494
	xorl	%esi, %esi
	testl	%edx, %edx
	je	.L3435
.L3433:
	imulq	$126432, %r10, %rax
	addq	%r9, %rax
	cmpb	$0, 40(%rax)
	je	.L3436
	movq	(%rax), %r11
	testq	%r11, %r11
	je	.L3436
	cmpq	$31, 8(%rax)
	jbe	.L3436
	movzbl	29(%r11), %eax
	cmpl	$1, %eax
	je	.L3571
	cmpl	$2, %eax
	je	.L3572
	cmpl	$3, %eax
	jne	.L3436
	cmpl	$437, %edx
	je	.L3501
	cmpl	$850, %edx
	je	.L3502
	leaq	hrdbf_cp1252(%rip), %rax
	cmpl	$1252, %edx
	movq	%rax, 40(%rsp)
	jne	.L3436
.L3441:
	leaq	hrdbf_cp1252(%rip), %r12
.L3440:
	testq	%r8, %r8
	movl	%esi, %esi
	jne	.L3511
	testq	%rsi, %rsi
	jne	.L3436
.L3511:
	leaq	(%r8,%rsi), %r14
	movq	%rbx, %r15
	subq	%r8, %r15
.L3443:
	testq	%rsi, %rsi
	movq	%r8, %rdi
	jne	.L3450
	jmp	.L3452
	.p2align 4,,10
.L3445:
	movzwl	%dx, %r11d
.L3447:
	testl	%ecx, %ecx
	je	.L3449
	movb	%r11b, 28(%r15,%rdi)
.L3449:
	addq	$1, %rdi
	cmpq	%r14, %rdi
	je	.L3452
.L3450:
	movzbl	(%rdi), %edx
	testb	%dl, %dl
	jns	.L3445
	movq	40(%rsp), %rax
	movzwl	-256(%rax,%rdx,2), %edx
	cmpw	$-1, %dx
	je	.L3436
	cmpw	$127, %dx
	movl	$128, %eax
	jbe	.L3445
	.p2align 4,,10
.L3446:
	cmpw	-256(%r12,%rax,2), %dx
	movl	%eax, %r11d
	je	.L3447
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.L3446
	.p2align 4,,10
.L3436:
	leaq	.LC144(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L3512:
	testl	%r11d, %r11d
	sete	%cl
	cmpl	$9, %r11d
	sete	%al
	orb	%al, %cl
	je	.L3461
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%r8, %xmm2
.L3462:
	movsd	.LC147(%rip), %xmm0
	comisd	%xmm2, %xmm0
	jb	.L3467
	comisd	.LC148(%rip), %xmm2
	jb	.L3467
	cmpl	$2, %r12d
	je	.L3573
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
	jne	.L3574
	cmpl	$12, %r11d
	je	.L3575
	leaq	48(%rsp), %rsi
	leaq	64(%rsp), %rdi
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	call	hrdbf_write_number_double
.L3478:
	testl	%eax, %eax
	jne	.L3481
	leaq	28(%rbx), %r8
	movq	%rdi, %rdx
	movq	%rsi, %rcx
	call	nxnum_record
	testl	%eax, %eax
	jne	.L3458
.L3481:
	leaq	.LC150(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L3461:
	cmpl	$12, %r11d
	je	.L3576
	cmpl	$5, %r11d
	jne	.L3465
	testq	%rdx, %rdx
	movq	%r8, %rax
	js	.L3577
.L3466:
	movq	%rdx, %rsi
	movq	%rax, %xmm2
	movq	%rax, 8(%rbx)
	btrq	$63, %rsi
	movq	%rsi, (%rbx)
	jmp	.L3462
	.p2align 4,,10
.L3483:
	movl	%r8d, %ecx
	call	cxjulian
	movabsq	$-9223372036854775808, %r8
	testl	%eax, %eax
	je	.L3489
	movl	%eax, %eax
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rax, %xmm1
	movq	%xmm1, %rax
	movq	%xmm1, %r8
	testq	%rax, %rax
	notq	%r8
	js	.L3489
	btcq	$63, %rax
	movq	%rax, %r8
	.p2align 4,,10
.L3489:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 4,,10
.L3490:
	movq	%r8, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.L3490
	jmp	.L3458
	.p2align 4,,10
.L3494:
	testl	%edx, %edx
	je	.L3435
	xorl	%esi, %esi
	jmp	.L3433
	.p2align 4,,10
.L3570:
	imulq	$1928, %r13, %r13
	imulq	$126432, %r10, %r10
	addq	%r13, %r10
	addq	%r10, %r9
	cmpl	$1, 34356(%r9)
	jne	.L3454
	movzbl	34364(%r9), %eax
	cmpb	$2, %al
	jbe	.L3454
	subl	$3, %eax
	cmpl	$2, %eax
	ja	.L3455
	movl	20(%rbx), %r8d
	testq	%r8, %r8
	je	.L3454
	movzbl	28(%rbx), %edx
	leaq	hrdbf_es1_ranks(%rip), %rcx
	salq	$8, %rax
	addq	%rax, %rcx
	movzbl	(%rcx,%rdx), %edx
	cmpb	$-1, %dl
	je	.L3455
	leaq	28(%rbx), %rax
	leaq	27(%rbx,%r8), %r8
	.p2align 4,,10
.L3456:
	cmpq	%r8, %rax
	movb	%dl, (%rax)
	je	.L3454
	addq	$1, %rax
	movzbl	(%rax), %edx
	movzbl	(%rcx,%rdx), %edx
	cmpb	$-1, %dl
	jne	.L3456
.L3455:
	leaq	.LC145(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L3573:
	ucomisd	.LC61(%rip), %xmm2
	jp	.L3514
	movabsq	$-9223372036854775808, %r8
	jne	.L3514
.L3474:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 4,,10
.L3475:
	movq	%r8, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.L3475
	jmp	.L3458
	.p2align 4,,10
.L3491:
	leaq	35(%rbx), %rcx
	movl	$-858993459, %r9d
	leaq	27(%rbx), %r10
	.p2align 4,,10
.L3492:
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
	jne	.L3492
	jmp	.L3458
	.p2align 4,,10
.L3574:
	leaq	48(%rsp), %rsi
	xorl	%r9d, %r9d
	leaq	64(%rsp), %rdi
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	call	hrdbf_write_number_scaled
	jmp	.L3478
.L3514:
	movq	%xmm2, %rax
	movq	%xmm2, %r8
	testq	%rax, %rax
	notq	%r8
	js	.L3474
	btcq	$63, %rax
	movq	%rax, %r8
	jmp	.L3474
.L3577:
	movq	(%r8), %rax
	jmp	.L3466
.L3576:
	movzbl	%dh, %esi
	pxor	%xmm2, %xmm2
	leal	-1(%rsi), %eax
	testl	%esi, %esi
	cvtsi2sdq	%r8, %xmm2
	je	.L3462
	movsd	.LC1(%rip), %xmm0
	.p2align 4,,10
.L3464:
	divsd	%xmm0, %xmm2
	subl	$1, %eax
	cmpl	$-1, %eax
	jne	.L3464
	jmp	.L3462
.L3575:
	leaq	48(%rsp), %rsi
	movzbl	%dh, %eax
	leaq	64(%rsp), %rdi
	movl	%eax, %r9d
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	call	hrdbf_write_number_scaled
	jmp	.L3478
.L3452:
	cmpl	$1, %ecx
	jne	.L3505
	imulq	$1928, %r13, %rax
	imulq	$126432, %r10, %rdx
	addq	%rdx, %rax
	movl	34336(%r9,%rax), %r12d
	jmp	.L3435
.L3571:
	cmpl	$437, %edx
	je	.L3495
	cmpl	$850, %edx
	je	.L3496
	leaq	hrdbf_cp1252(%rip), %rax
	cmpl	$1252, %edx
	movq	%rax, 40(%rsp)
	jne	.L3436
.L3438:
	leaq	hrdbf_cp437(%rip), %r12
	jmp	.L3440
.L3572:
	leaq	hrdbf_cp850(%rip), %r12
	cmpl	$437, %edx
	je	.L3498
	cmpl	$850, %edx
	je	.L3499
	leaq	hrdbf_cp1252(%rip), %rax
	cmpl	$1252, %edx
	movq	%rax, 40(%rsp)
	je	.L3440
	jmp	.L3436
.L3495:
	leaq	hrdbf_cp437(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.L3438
.L3498:
	leaq	hrdbf_cp437(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.L3440
.L3496:
	leaq	hrdbf_cp850(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.L3438
.L3499:
	movq	%r12, 40(%rsp)
	jmp	.L3440
.L3501:
	leaq	hrdbf_cp437(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.L3441
.L3502:
	leaq	hrdbf_cp850(%rip), %rax
	movq	%rax, 40(%rsp)
	jmp	.L3441
.L3428:
	leaq	.LC143(%rip), %rcx
	call	hrdbf_app_fail
.L3482:
	leaq	.LC151(%rip), %rcx
	call	hrdbf_app_fail
.L3465:
	leaq	.LC146(%rip), %rcx
	call	hrdbf_app_fail
.L3505:
	movl	$1, %ecx
	jmp	.L3443
.L3467:
	leaq	.LC149(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC152:
	.ascii "hbc: DBF no workarea is open\12\0"
	.align 8
.LC153:
	.ascii "hbc: DBF field decoding failed\12\0"
	.align 8
.LC154:
	.ascii "hbc: DBF field string allocation failed\12\0"
	.align 8
.LC155:
	.ascii "hbc: DBF memo string allocation failed\12\0"
	.align 8
.LC156:
	.ascii "hbc: DBF memo codepage read failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbfw_app_get_ord;	.scl	3;	.type	32;	.endef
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
	je	.L3645
	testq	%rdx, %rdx
	movq	%rdx, %rsi
	jle	.L3580
	movzwl	36(%rcx), %eax
	cmpq	%rdx, %rax
	jge	.L3581
.L3580:
	movq	$1, (%rbx)
	movq	$0, 8(%rbx)
.L3578:
	leaq	-32(%rbp), %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.L3581:
	movq	%r8, %r12
	leaq	32(%rsp), %r8
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L3646
	movzbl	32(%rsp), %eax
	cmpb	$67, %al
	je	.L3647
	cmpb	$77, %al
	je	.L3648
	cmpb	$66, %al
	je	.L3649
	leal	-66(%rax), %edx
	cmpb	$23, %dl
	ja	.L3606
	movl	$8392849, %ecx
	btq	%rdx, %rcx
	jc	.L3650
	cmpb	$68, %al
	jne	.L3606
	movl	72(%rsp), %eax
	movq	$11, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L3578
	.p2align 4,,10
.L3648:
	movq	40(%rsp), %rcx
	leaq	112(%rsp), %rax
	movb	$0, 112(%rsp)
	movq	96(%rsp), %rdx
	testq	%rcx, %rcx
	cmove	%rax, %rcx
	call	*%r12
	testq	%rax, %rax
	je	.L3651
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.L3593
	movl	hrdbf_wa_cur(%rip), %edx
	sall	$5, %esi
	imulq	$126432, %rdx, %rdx
	addq	%rdx, %rdi
	movq	(%rdi), %rcx
	leal	18(%rsi), %edx
	testb	$4, (%rcx,%rdx)
	jne	.L3593
	movl	121872(%rdi), %edx
	testl	%edx, %edx
	je	.L3593
	movq	96(%rsp), %r11
	testq	%r11, %r11
	je	.L3593
	cmpb	$0, 40(%rdi)
	je	.L3594
	testq	%rcx, %rcx
	je	.L3594
	cmpq	$31, 8(%rdi)
	jbe	.L3594
	movzbl	29(%rcx), %ecx
	cmpl	$1, %ecx
	je	.L3612
	cmpl	$2, %ecx
	je	.L3613
	cmpl	$3, %ecx
	je	.L3652
	.p2align 4,,10
.L3594:
	leaq	.LC156(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L3647:
	movq	40(%rsp), %rcx
	movzbl	33(%rsp), %edx
	testq	%rcx, %rcx
	je	.L3653
.L3585:
	call	*%r12
	testq	%rax, %rax
	je	.L3654
.L3593:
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
.L3649:
	movzbl	34(%rsp), %eax
	salq	$8, %rax
	cmpb	$0, 56(%rsp)
	movq	%rax, %rdx
	jne	.L3655
.L3605:
	movzbl	33(%rsp), %eax
	salq	$16, %rax
	orq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, (%rbx)
	movq	48(%rsp), %rax
	movq	%rax, 8(%rbx)
	jmp	.L3578
	.p2align 4,,10
.L3655:
	orq	$5, %rax
	movq	%rax, (%rbx)
	movq	64(%rsp), %rax
	movq	%rax, 8(%rbx)
	jmp	.L3578
	.p2align 4,,10
.L3650:
	movzbl	34(%rsp), %eax
	salq	$8, %rax
	movq	%rax, %rdx
	jmp	.L3605
	.p2align 4,,10
.L3653:
	leaq	112(%rsp), %rcx
	testq	%rdx, %rdx
	leaq	(%rcx,%rdx), %r8
	movq	%rcx, %rax
	je	.L3588
	.p2align 4,,10
.L3587:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.L3587
.L3588:
	movq	%rcx, 40(%rsp)
	jmp	.L3585
	.p2align 4,,10
.L3606:
	subl	$61, %eax
	cmpb	$23, %al
	ja	.L3608
	movl	$8388617, %edx
	btq	%rax, %rdx
	jnc	.L3608
	movq	80(%rsp), %rax
	movq	$17, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L3578
	.p2align 4,,10
.L3608:
	movzbl	88(%rsp), %eax
	movq	$3, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L3578
.L3645:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L3612:
	leaq	hrdbf_cp437(%rip), %r12
.L3595:
	cmpl	$437, %edx
	je	.L3616
	leaq	hrdbf_cp850(%rip), %r10
	cmpl	$850, %edx
	je	.L3609
	leaq	hrdbf_cp1252(%rip), %r10
	cmpl	$1252, %edx
	jne	.L3594
.L3609:
	movq	40(%rsp), %rsi
	xorl	%edi, %edi
	testq	%rsi, %rsi
	je	.L3594
.L3596:
	xorl	%r9d, %r9d
	jmp	.L3603
	.p2align 4,,10
.L3598:
	movzwl	%cx, %r8d
.L3600:
	testl	%edi, %edi
	je	.L3602
	movb	%r8b, (%rax,%r9)
.L3602:
	addq	$1, %r9
	cmpq	%r9, %r11
	je	.L3656
.L3603:
	movzbl	(%rsi,%r9), %ecx
	testb	%cl, %cl
	jns	.L3598
	movzwl	-256(%r12,%rcx,2), %ecx
	cmpw	$-1, %cx
	je	.L3594
	cmpw	$127, %cx
	movl	$128, %edx
	ja	.L3599
	jmp	.L3598
	.p2align 4,,10
.L3601:
	addq	$1, %rdx
	cmpq	$256, %rdx
	je	.L3594
.L3599:
	cmpw	-256(%r10,%rdx,2), %cx
	movl	%edx, %r8d
	jne	.L3601
	jmp	.L3600
.L3616:
	leaq	hrdbf_cp437(%rip), %r10
	jmp	.L3609
.L3656:
	cmpl	$1, %edi
	je	.L3593
	movl	$1, %edi
	jmp	.L3596
.L3613:
	leaq	hrdbf_cp850(%rip), %r12
	jmp	.L3595
.L3652:
	leaq	hrdbf_cp1252(%rip), %r12
	jmp	.L3595
.L3646:
	leaq	.LC153(%rip), %rcx
	call	hrdbf_app_fail
.L3651:
	leaq	.LC155(%rip), %rcx
	call	hrdbf_app_fail
.L3654:
	leaq	.LC154(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC157:
	.ascii "hbc: DBF record mutation/maintenance with custom tags is not yet supported\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_guard_custom_write;	.scl	3;	.type	32;	.endef
hrdbf_app_guard_custom_write:
	movl	hrdbf_wa_cur(%rip), %r11d
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %r11, %rax
	movl	119268(%rcx,%rax), %edx
	testl	%edx, %edx
	je	.L3669
	leaq	36136(%rcx), %r11
	leaq	34208(%rcx,%rax), %r10
	addq	%rax, %r11
	leal	-1(%rdx), %eax
	imulq	$1928, %rax, %rax
	addq	%rax, %r11
	.p2align 4,,10
.L3670:
	movl	1924(%r10), %eax
	testl	%eax, %eax
	je	.L3675
	subq	$40, %rsp
.L3672:
	movq	%r10, %rcx
	call	hrntx_file_has_custom.part.20
	testl	%eax, %eax
	jne	.L3676
	addq	$1928, %r10
	cmpq	%r11, %r10
	je	.L3677
.L3660:
	movl	1924(%r10), %edx
	testl	%edx, %edx
	jne	.L3672
	addq	$1928, %r10
	cmpq	%r11, %r10
	jne	.L3660
.L3677:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.L3675:
	addq	$1928, %r10
	cmpq	%r11, %r10
	jne	.L3670
	ret
.L3669:
	ret
.L3676:
	leaq	.LC157(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC158:
	.ascii "hbc: DBF record mutation on a table with a modification stamp is outside this increment\12\0"
	.align 8
.LC159:
	.ascii "hbc: DBF record mutation on a table with a four-byte memo pointer is outside this increment\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_guard_record_layout;	.scl	3;	.type	32;	.endef
hrdbf_app_guard_record_layout:
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %r10, %rdx
	addq	%r9, %rdx
	movzwl	36(%rdx), %eax
	testl	%eax, %eax
	je	.L3695
	subq	$40, %rsp
	movzbl	75(%rdx), %ecx
	cmpb	$61, %cl
	je	.L3680
	imulq	$7902, %r10, %r8
	subl	$1, %eax
	addq	%rax, %r8
	movq	%rdx, %rax
	salq	$4, %r8
	addq	%r9, %r8
	jmp	.L3682
	.p2align 4,,10
.L3683:
	addq	$16, %rax
	cmpb	$61, 75(%rax)
	je	.L3680
.L3682:
	cmpq	%r8, %rax
	jne	.L3683
	imulq	$126432, %r10, %r10
	addq	%r10, %r9
	jmp	.L3685
	.p2align 4,,10
.L3684:
	cmpq	%rax, %rdx
	je	.L3678
	movzbl	91(%rdx), %ecx
	addq	$16, %rdx
.L3685:
	cmpb	$77, %cl
	jne	.L3684
	cmpb	$4, 76(%rdx)
	jne	.L3684
	movq	(%r9), %rcx
	cmpb	$-11, (%rcx)
	je	.L3684
	leaq	.LC159(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L3678:
	addq	$40, %rsp
	ret
.L3695:
	ret
.L3680:
	leaq	.LC158(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC160:
	.ascii "hbc: DBF predicate cannot write a record\12\0"
	.align 8
.LC161:
	.ascii "hbc: DBF field write requires a readonly=.F. open\12\0"
	.align 8
.LC162:
	.ascii "hbc: DBF production index missing\12\0"
	.align 8
.LC163:
	.ascii "hbc: shared production CDX writes require FLock\12\0"
	.align 8
.LC164:
	.ascii "hbc: shared DBF write requires RLock/FLock\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_require_writable;	.scl	3;	.type	32;	.endef
hrdbf_app_require_writable:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.L3714
	movl	hrdbf_wa_cur(%rip), %esi
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rsi, %rbp
	leaq	(%rdi,%rbp), %rbx
	cmpb	$0, 40(%rbx)
	je	.L3715
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.L3716
	call	hrdbf_app_struct_check
	call	hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.L3702
	cmpl	$1, 121864(%rbx)
	jne	.L3717
	cmpl	$3, 34020(%rbx)
	jne	.L3704
.L3709:
	imulq	$126432, %rsi, %rsi
	movl	34024(%rdi,%rsi), %eax
	testl	%eax, %eax
	jne	.L3704
	leaq	.LC163(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L3702:
	cmpl	$3, 34020(%rbx)
	je	.L3718
.L3704:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	jmp	hrdbf_app_guard_record_layout
	.p2align 4,,10
.L3718:
	cmpl	$1, 121864(%rbx)
	movl	34024(%rbx), %eax
	je	.L3709
	testl	%eax, %eax
	jne	.L3704
	movl	32992(%rbx), %edx
	movq	24(%rbx), %rcx
	testl	%edx, %edx
	je	.L3706
	movl	32996(%rbx), %eax
	cmpq	%rax, %rcx
	je	.L3704
	imulq	$31608, %rsi, %rsi
	subl	$1, %edx
	leaq	33000(%rdi,%rbp), %rax
	addq	%rdx, %rsi
	leaq	33000+hrdbf_wa_tab(%rip), %rdx
	leaq	(%rdx,%rsi,4), %r8
	jmp	.L3707
	.p2align 4,,10
.L3708:
	movl	(%rax), %edx
	addq	$4, %rax
	cmpq	%rdx, %rcx
	je	.L3704
.L3707:
	cmpq	%r8, %rax
	jne	.L3708
.L3706:
	leaq	.LC164(%rip), %rcx
	call	hrdbf_app_fail
.L3716:
	leaq	.LC161(%rip), %rcx
	call	hrdbf_app_fail
.L3715:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L3714:
	leaq	.LC160(%rip), %rcx
	call	hrdbf_app_fail
.L3717:
	leaq	.LC162(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC165:
	.ascii "hbc: DBF import snapshot release failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_transfer_release.isra.61;	.scl	3;	.type	32;	.endef
hrdbf_transfer_release.isra.61:
	subq	$40, %rsp
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L3722
	addq	$40, %rsp
	ret
.L3722:
	leaq	.LC165(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.def	hrdbf_csv_reserve;	.scl	3;	.type	32;	.endef
hrdbf_csv_reserve:
	movq	8(%rcx), %rax
	movl	$1073741824, %r8d
	subq	%rax, %r8
	cmpq	%rdx, %r8
	jb	.L3746
	pushq	%rdi
	addq	%rax, %rdx
	movl	$1, %eax
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movq	16(%rcx), %rbx
	cmpq	%rdx, %rbx
	jnb	.L3723
	testq	%rbx, %rbx
	jne	.L3728
	cmpq	$4096, %rdx
	movl	$4096, %ebx
	jbe	.L3727
	.p2align 4,,10
.L3728:
	addq	%rbx, %rbx
	cmpq	%rbx, %rdx
	ja	.L3728
.L3727:
	movq	%rcx, %rsi
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%rbx, %rdx
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %rdi
	je	.L3729
	cmpq	$0, 8(%rsi)
	je	.L3730
	xorl	%edx, %edx
	.p2align 4,,10
.L3731:
	movq	(%rsi), %rcx
	movzbl	(%rcx,%rdx), %ecx
	movb	%cl, (%rdi,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, 8(%rsi)
	ja	.L3731
.L3730:
	movq	(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L3732
	call	hrdbf_transfer_release.isra.61
.L3732:
	movq	%rdi, (%rsi)
	movl	$1, %eax
	movq	%rbx, 16(%rsi)
.L3723:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.L3729:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.L3746:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.def	hrdbf_csv_add;	.scl	3;	.type	32;	.endef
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
	je	.L3747
	leaq	(%rbx,%rdi), %r9
	testq	%rdi, %rdi
	movq	%rbx, %rdx
	je	.L3751
	.p2align 4,,10
.L3750:
	movq	8(%rsi), %rax
	addq	$1, %rdx
	movq	(%rsi), %rcx
	leaq	1(%rax), %r8
	movq	%r8, 8(%rsi)
	movzbl	-1(%rdx), %r8d
	cmpq	%r9, %rdx
	movb	%r8b, (%rcx,%rax)
	jne	.L3750
.L3751:
	movl	$1, %eax
.L3747:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.section .rdata,"dr"
	.align 8
.LC166:
	.ascii "hbc: DBF delete/recall requires a readonly=.F. open\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_require_flag_writable;	.scl	3;	.type	32;	.endef
hrdbf_app_require_flag_writable:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.L3774
	movl	hrdbf_wa_cur(%rip), %esi
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rsi, %rbp
	leaq	(%rdi,%rbp), %rbx
	cmpb	$0, 40(%rbx)
	je	.L3775
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.L3776
	call	hrdbf_app_struct_check
	call	hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.L3762
	cmpl	$1, 121864(%rbx)
	jne	.L3777
	cmpl	$3, 34020(%rbx)
	jne	.L3758
.L3769:
	imulq	$126432, %rsi, %rsi
	movl	34024(%rdi,%rsi), %eax
	testl	%eax, %eax
	jne	.L3758
	leaq	.LC163(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L3762:
	cmpl	$3, 34020(%rbx)
	je	.L3778
.L3758:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L3778:
	cmpl	$1, 121864(%rbx)
	movl	34024(%rbx), %eax
	je	.L3769
	testl	%eax, %eax
	jne	.L3758
	movl	32992(%rbx), %edx
	movq	24(%rbx), %rcx
	testl	%edx, %edx
	je	.L3766
	movl	32996(%rbx), %eax
	cmpq	%rax, %rcx
	je	.L3758
	imulq	$31608, %rsi, %rsi
	subl	$1, %edx
	leaq	33000(%rdi,%rbp), %rax
	addq	%rdx, %rsi
	leaq	33000+hrdbf_wa_tab(%rip), %rdx
	leaq	(%rdx,%rsi,4), %r8
	jmp	.L3767
	.p2align 4,,10
.L3768:
	movl	(%rax), %edx
	addq	$4, %rax
	cmpq	%rdx, %rcx
	je	.L3758
.L3767:
	cmpq	%r8, %rax
	jne	.L3768
.L3766:
	leaq	.LC164(%rip), %rcx
	call	hrdbf_app_fail
.L3776:
	leaq	.LC166(%rip), %rcx
	call	hrdbf_app_fail
.L3775:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L3774:
	leaq	.LC160(%rip), %rcx
	call	hrdbf_app_fail
.L3777:
	leaq	.LC162(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC167:
	.ascii "hbc: DBF commit guard failed\12\0"
.LC168:
	.ascii "hbc: DBF commit flush failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_commit_current;	.scl	3;	.type	32;	.endef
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
	je	.L3779
	movl	34028(%rsi), %edi
	movq	%rbp, %rax
	movl	34020(%rsi), %edx
	testl	%edi, %edi
	jne	.L3781
	cmpl	$4, %edx
	jne	.L3779
.L3782:
	imulq	$126432, %rax, %rdx
	movl	$1, %r12d
	movl	119268(%rbx,%rdx), %ecx
	testl	%ecx, %ecx
	je	.L3784
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	.p2align 4,,10
.L3786:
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
	ja	.L3786
.L3784:
	imulq	$126432, %rbp, %rax
	movq	__imp_FlushFileBuffers(%rip), %r13
	movq	34032(%rbx,%rax), %rcx
	testq	%rcx, %rcx
	je	.L3787
	call	*%r13
	testl	%eax, %eax
	movl	$0, %eax
	cmove	%eax, %r12d
.L3787:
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
	je	.L3789
	xorl	%ebp, %ebp
	.p2align 4,,10
.L3791:
	imulq	$126432, %rax, %rax
	movl	%ebp, %edx
	imulq	$1928, %rdx, %rcx
	leaq	34208(%rax,%rcx), %rcx
	addq	%rbx, %rcx
	cmpq	$0, 1880(%rcx)
	je	.L3790
	imulq	$260, %rdx, %rdx
	addq	$1912, %rcx
	leaq	119784(%rax,%rdx), %rdx
	addq	%rbx, %rdx
	call	hrntx_file_sync.isra.38.part.39
	movl	hrdbf_wa_cur(%rip), %r8d
	testl	%eax, %eax
	movl	$0, %eax
	cmovne	%eax, %r12d
.L3790:
	movl	%r8d, %eax
	addl	$1, %ebp
	imulq	$126432, %rax, %rdx
	cmpl	%ebp, 119268(%rbx,%rdx)
	ja	.L3791
.L3789:
	testl	%edi, %edi
	jne	.L3792
.L3794:
	testl	%r12d, %r12d
	je	.L3793
.L3779:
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
.L3781:
	xorl	%edi, %edi
	cmpl	$3, %edx
	jne	.L3782
	movl	34024(%rsi), %r8d
	testl	%r8d, %r8d
	jne	.L3782
	movl	%ecx, %r8d
	movq	34040(%rsi), %rcx
	movl	$1, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.L3783
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, %edi
	jmp	.L3782
	.p2align 4,,10
.L3792:
	movq	34040(%rsi), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.L3794
.L3793:
	leaq	.LC168(%rip), %rcx
	call	hrdbf_app_fail
.L3783:
	leaq	.LC167(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC169:
	.ascii "hbc: DBF navigation, area/lock or order changes inside callback are unsupported\12\0"
	.align 8
.LC170:
	.ascii "hbc: DBF maintenance requires exclusive writable open\12\0"
	.align 8
.LC171:
	.ascii "hbc: DBF maintenance cannot use previously closed index bags; reopen and attach all indexes\12\0"
	.align 8
.LC172:
	.ascii "hbc: DBF maintenance requires clearing active relations first\12\0"
	.align 8
.LC173:
	.ascii "hbc: DBF maintenance index sibling path too long\12\0"
	.align 8
.LC174:
	.ascii "hbc: DBF maintenance found unopened sibling index\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_maintenance_guard;	.scl	3;	.type	32;	.endef
hrdbf_app_maintenance_guard:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.L3825
	movl	hrdbf_wa_cur(%rip), %esi
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rsi, %rax
	leaq	(%rdi,%rax), %rbx
	cmpb	$0, 40(%rbx)
	je	.L3826
	movl	34028(%rbx), %r11d
	testl	%r11d, %r11d
	je	.L3815
	cmpl	$1, 34020(%rbx)
	jne	.L3815
	call	hrdbf_app_require_writable
	movl	121868(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.L3827
	leaq	1133616+hrdbf_wa_tab(%rip), %rcx
	movq	%rbx, %rax
	leaq	122160(%rdi,%rsi,4), %rdx
	leaq	(%rcx,%rsi,4), %rcx
	.p2align 4,,10
.L3820:
	movl	122160(%rax), %r9d
	testl	%r9d, %r9d
	jne	.L3818
	movl	(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.L3818
	addq	$126432, %rdx
	addq	$4, %rax
	cmpq	%rcx, %rdx
	jne	.L3820
	imulq	$126432, %rsi, %rsi
	movq	119776(%rdi,%rsi), %rax
	addq	$4, %rax
	cmpq	$259, %rax
	ja	.L3828
	call	hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	jne	.L3829
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.L3818:
	leaq	.LC172(%rip), %rcx
	call	hrdbf_app_fail
.L3815:
	leaq	.LC170(%rip), %rcx
	call	hrdbf_app_fail
.L3827:
	leaq	.LC171(%rip), %rcx
	call	hrdbf_app_fail
.L3826:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L3825:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L3829:
	leaq	.LC174(%rip), %rcx
	call	hrdbf_app_fail
.L3828:
	leaq	.LC173(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC175:
	.ascii "hbc: DBF index flush failed\12\0"
.LC176:
	.ascii "hbc: DBF index close failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_close_orders;	.scl	3;	.type	32;	.endef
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
	jbe	.L3831
	movl	$1, 121868(%rax)
	leaq	8704(%rbp), %rsi
	movl	%edi, %ebx
	.p2align 4,,10
.L3835:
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
	jne	.L3839
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	34208(%r14,%rax), %rcx
	addq	%rbp, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L3840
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
.L3834:
	movl	$0, 49648(%rax)
	addq	$1088, %rax
	movl	$0, 49104(%rax)
	cmpq	%rax, %rdx
	jne	.L3834
	imulq	$126432, %rcx, %rax
	addl	$1, %ebx
	cmpl	%ebx, 119268(%rbp,%rax)
	ja	.L3835
.L3831:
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
.L3839:
	leaq	.LC175(%rip), %rcx
	call	hrdbf_app_fail
.L3840:
	leaq	.LC176(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC177:
	.ascii "hbc: DBF maintenance index path rejected\12\0"
	.align 8
.LC178:
	.ascii "hbc: DBF maintenance index not writable\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_maintenance_rebuild.part.67;	.scl	3;	.type	32;	.endef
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
	je	.L3841
	movq	__imp_CreateFileW(%rip), %r12
	leaq	64(%rsp), %rdi
	xorl	%ebx, %ebx
	movq	__imp_CloseHandle(%rip), %r13
	.p2align 4,,10
.L3846:
	imulq	$126432, %rax, %rax
	movl	%ebx, %edx
	imulq	$260, %rdx, %rdx
	leaq	119784(%rax,%rdx), %rcx
	movq	%rdi, %rdx
	addq	%rsi, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L3852
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%rdi, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$1073741824, %edx
	movl	$3, 32(%rsp)
	call	*%r12
	cmpq	$-1, %rax
	je	.L3845
	movq	%rax, %rcx
	call	*%r13
	testl	%eax, %eax
	je	.L3845
	movl	hrdbf_wa_cur(%rip), %eax
	addl	$1, %ebx
	imulq	$126432, %rax, %rdx
	cmpl	119268(%rsi,%rdx), %ebx
	jb	.L3846
.L3841:
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%rbp
	ret
.L3845:
	leaq	.LC178(%rip), %rcx
	call	hrdbf_app_fail
.L3852:
	leaq	.LC177(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC179:
	.ascii "hbc: DBF import write failed; restore backup\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_import_text_impl;	.scl	3;	.type	32;	.endef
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
	jne	.L3863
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
	je	.L3863
	movl	34028(%r13), %eax
	testl	%eax, %eax
	je	.L3863
	cmpl	$1, 34020(%r13)
	jne	.L3863
	movl	121864(%r13), %eax
	testl	%eax, %eax
	jne	.L3863
	movl	119268(%r13), %eax
	testl	%eax, %eax
	jne	.L3863
	movl	121868(%r13), %eax
	testl	%eax, %eax
	jne	.L3863
	cmpq	$0, 122320(%r13)
	jne	.L3863
	movl	121996(%r13), %eax
	testl	%eax, %eax
	jne	.L3863
	call	hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	movl	%eax, 140(%rsp)
	jne	.L3863
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	1133616(%r14), %r8
	imulq	$126432, %rcx, %rdx
	leaq	122160(%r14,%rcx,4), %rax
	leaq	(%r8,%rcx,4), %rcx
	addq	%r14, %rdx
	.p2align 4,,10
.L3857:
	movl	122160(%rdx), %r12d
	testl	%r12d, %r12d
	jne	.L3863
	movl	(%rax), %r11d
	testl	%r11d, %r11d
	jne	.L3863
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.L3857
	movq	48(%rbp), %rcx
	call	hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.L3863
	movq	48(%rbp), %rcx
	leaq	1072(%rsp), %rax
	movq	%r13, %rdx
	movq	%rax, %r8
	movq	%rax, 200(%rsp)
	call	hrdbf_transfer_project
	testl	%eax, %eax
	je	.L3863
	movl	220(%rsp), %eax
	movl	%edi, %r8d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	leaq	800(%rsp), %r12
	movq	%r12, %r9
	movl	%eax, 32(%rsp)
	call	hrdbf_text_path
	testl	%eax, %eax
	je	.L3863
	movl	1584(%rsp), %eax
	testl	%eax, %eax
	movl	%eax, 216(%rsp)
	jne	.L3859
	movzwl	36(%r13), %eax
	movl	%eax, 216(%rsp)
.L3859:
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
	je	.L3860
	call	*__imp_CloseHandle(%rip)
	movq	232(%rsp), %rcx
	testl	%eax, %eax
	je	.L3861
.L3860:
	testl	%ebx, %ebx
	movq	232(%rsp), %rcx
	jne	.L3861
	movq	240(%rsp), %r12
	cmpq	$2, %r12
	jbe	.L3864
	cmpb	$-17, (%rcx)
	je	.L4124
.L3865:
	cmpb	$26, -1(%rcx,%r12)
	leaq	-1(%r12), %rax
	je	.L4125
.L3867:
	imulq	$126432, %r15, %rbx
	leaq	(%r14,%rbx), %rsi
	movzwl	34(%rsi), %eax
	movl	16(%rsi), %r8d
	imulq	%rax, %r8
	movzwl	32(%rsi), %eax
	addq	%rax, %r8
	cmpq	%r8, 32968(%rsi)
	jb	.L4122
	movq	32960(%rsi), %rdx
	leaq	256(%rsp), %rax
	movq	%rax, %rcx
	movq	%rax, 96(%rsp)
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.L4119
	testq	%r12, %r12
	movl	16(%rsi), %eax
	je	.L3986
	cmpl	$-1, %eax
	je	.L4119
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
	leaq	32+hrdbf_wa_tab(%rip), %rax
	addq	%rbx, %rax
	movq	%r12, 176(%rsp)
	movq	%rax, 64(%rsp)
	movq	%r13, 192(%rsp)
.L3871:
	movq	104(%rsp), %rax
	movq	96(%rsp), %rcx
	leaq	(%r14,%rax), %rbx
	movzwl	34(%rbx), %eax
	leaq	1(%rax), %rdx
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.L4123
	movq	264(%rsp), %rax
	movq	%rbx, %rcx
	addq	256(%rsp), %rax
	movq	%rax, 128(%rsp)
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	128(%rsp), %r8
	je	.L3876
	.p2align 4,,10
.L3873:
	movb	$32, (%r8,%rax)
	movzwl	34(%rcx), %edx
	addq	$1, %rax
	cmpq	%rax, %rdx
	ja	.L3873
.L3876:
	movl	216(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L3875
	movl	216(%rsp), %eax
	xorl	%r13d, %r13d
	movq	144(%rsp), %r12
	subl	$1, %eax
	movq	%rax, 152(%rsp)
	movq	88(%rsp), %rax
	addq	$4, %rax
	movq	%rax, 160(%rsp)
	.p2align 4,,10
.L3942:
	movl	1584(%rsp), %r9d
	movl	%r13d, %r11d
	movl	%r13d, %ebx
	testl	%r9d, %r9d
	je	.L3877
	movq	200(%rsp), %rax
	movzwl	(%rax,%r13,2), %ebx
	subl	$1, %ebx
.L3877:
	movq	160(%rsp), %rax
	movl	220(%rsp), %r8d
	movq	232(%rsp), %rdi
	addq	%rbx, %rax
	salq	$4, %rax
	addq	%r14, %rax
	testl	%r8d, %r8d
	movq	%rdi, %rcx
	movq	%rax, 168(%rsp)
	je	.L3878
	movq	208(%rsp), %rax
	movq	176(%rsp), %r8
	leaq	4(%rbx,%rax), %rdx
	salq	$4, %rdx
	subq	%r15, %r8
	addq	%r14, %rdx
	movzbl	12(%rdx), %eax
	cmpq	%r8, %rax
	ja	.L4005
	testq	%rax, %rax
	je	.L3879
	leaq	(%rdi,%r15), %r11
	xorl	%r9d, %r9d
.L3880:
	movzbl	(%r11,%r9), %r8d
	cmpl	$31, %r8d
	movl	%r8d, %r10d
	seta	%dl
	cmpl	$9, %r8d
	sete	%sil
	orb	%sil, %dl
	je	.L4005
	cmpl	$127, %r8d
	jne	.L4126
.L3992:
	movq	192(%rsp), %r13
	movl	%edx, %esi
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	movq	184(%rsp), %r15
	xorl	%edi, %edi
	.p2align 4,,10
.L3866:
	testq	%rcx, %rcx
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, 8+hrdbf_maintenance_view(%rip)
	movl	$0, 16+hrdbf_maintenance_view(%rip)
	movq	$0, 24+hrdbf_maintenance_view(%rip)
	movq	$0, 48+hrdbf_maintenance_view(%rip)
	movq	$0, 56+hrdbf_maintenance_view(%rip)
	movl	$16842752, 36+hrdbf_maintenance_view(%rip)
	movb	$0, 40+hrdbf_maintenance_view(%rip)
	je	.L3959
	call	hrdbf_transfer_release.isra.61
.L3959:
	movq	256(%rsp), %rcx
	testq	%rcx, %rcx
	je	.L3960
	call	hrdbf_transfer_release.isra.61
.L3960:
	testb	%sil, %sil
	je	.L3961
	testq	%rdi, %rdi
	je	.L3962
	movq	%rdi, %rcx
	call	hrdbf_transfer_release.isra.61
.L3962:
	movslq	140(%rsp), %rax
	jmp	.L3853
	.p2align 4,,10
.L3861:
	testq	%rcx, %rcx
	je	.L3863
	call	hrdbf_transfer_release.isra.61
	.p2align 4,,10
.L3863:
	xorl	%eax, %eax
.L3853:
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
.L3878:
	cmpq	176(%rsp), %r15
	jnb	.L3993
	movzbl	(%rdi,%r15), %r9d
	leaq	1(%r15), %r8
	cmpb	$34, %r9b
	je	.L4127
	cmpb	$44, %r9b
	movzbl	%r9b, %edx
	ja	.L3973
	movabsq	$17592186053632, %rax
	btq	%r9, %rax
	jc	.L3995
.L3973:
	cmpl	$34, %edx
	je	.L4109
	leaq	288(%rsp), %r10
	movq	%r15, %rsi
	movq	%r13, 120(%rsp)
	subq	%r15, %r10
	notq	%rsi
.L3895:
	cmpl	$31, %edx
	ja	.L3890
	cmpl	$9, %edx
	je	.L3890
	cmpl	$13, %edx
	je	.L3891
	cmpl	$10, %edx
	je	.L3891
.L4109:
	leal	1(%r11), %eax
	cmpl	%eax, 216(%rsp)
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	je	.L4007
.L3981:
	movq	%rdi, %rcx
	.p2align 4,,10
.L4007:
	movl	$0, 140(%rsp)
.L4122:
	movl	$1, %esi
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	jmp	.L3866
	.p2align 4,,10
.L4005:
	movq	192(%rsp), %r13
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	movq	184(%rsp), %r15
	movl	$1, %esi
	jmp	.L3866
	.p2align 4,,10
.L3890:
	cmpl	$127, %edx
	je	.L4109
.L3891:
	movq	%r8, %rax
	movb	%r9b, -1(%r10,%r8)
	subq	%r15, %rax
	cmpq	176(%rsp), %r8
	je	.L4128
	movzbl	(%rdi,%r8), %r9d
	cmpb	$44, %r9b
	jbe	.L3896
	addq	$1, %r8
	movzbl	%r9b, %edx
.L3897:
	leaq	(%rsi,%r8), %rax
	cmpq	$255, %rax
	sete	%r13b
	cmpl	$34, %edx
	sete	%al
	orb	%al, %r13b
	je	.L3895
	jmp	.L4109
	.p2align 4,,10
.L4126:
	cmpl	$13, %r8d
	sete	%dl
	cmpl	$10, %r8d
	sete	%r8b
	orb	%r8b, %dl
	jne	.L3992
	movb	%r10b, 288(%rsp,%r9)
	addq	$1, %r9
	leaq	288(%rsp), %r8
	cmpq	%r9, %rax
	jne	.L3880
	movq	208(%rsp), %rsi
	addq	%rax, %r15
	leaq	4(%rbx,%rsi), %rdx
	salq	$4, %rdx
	addq	%r14, %rdx
	movzbl	11(%rdx), %r10d
	cmpb	$67, %r10b
	je	.L4129
	.p2align 4,,10
.L3979:
	movl	%r10d, %r11d
	andl	$-9, %r11d
	testq	%rax, %rax
	je	.L3904
	leaq	288(%rsp), %r8
	xorl	%ecx, %ecx
	cmpb	$32, 288(%rsp)
	movq	%r8, %r9
	jne	.L3906
	leaq	1(%r8), %rdx
	xorl	%ecx, %ecx
	jmp	.L3914
	.p2align 4,,10
.L4130:
	addq	$1, %rdx
	cmpb	$32, -1(%rdx)
	jne	.L3906
.L3914:
	addq	$1, %rcx
	movq	%rdx, %r9
	cmpq	%rax, %rcx
	jne	.L4130
	xorl	%edx, %edx
	cmpb	$70, %r11b
	jne	.L3918
	movq	208(%rsp), %rax
	xorl	%edx, %edx
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r14,%rax), %ecx
.L3967:
	xorl	%eax, %eax
	testq	%rcx, %rcx
	je	.L3924
	.p2align 4,,10
.L3920:
	cmpq	%rdx, %rax
	movl	$32, %r8d
	jnb	.L3923
	movzbl	(%r9,%rax), %r8d
.L3923:
	movb	%r8b, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L3920
.L3924:
	movq	168(%rsp), %rdx
	leaq	248(%rsp), %r8
	movq	%r12, %rcx
	call	hrdbf_number
	testl	%eax, %eax
	jne	.L4121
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
	jne	.L4121
	movzwl	14(%rbx), %eax
	cmpb	$42, (%rsi,%rax)
	setne	%al
	movzbl	%al, %eax
.L3926:
	testl	%eax, %eax
	je	.L4123
.L3941:
	cmpq	%r13, 152(%rsp)
	leaq	1(%r13), %rax
	je	.L3875
	movq	%rax, %r13
	jmp	.L3942
	.p2align 4,,10
.L3906:
	leaq	-1(%rax), %rdx
	cmpb	$32, 288(%rsp,%rdx)
	je	.L3915
	jmp	.L4131
	.p2align 4,,10
.L4132:
	movq	%rax, %rdx
.L3915:
	cmpq	%rcx, %rdx
	jbe	.L3916
	cmpb	$32, -1(%r8,%rdx)
	leaq	-1(%rdx), %rax
	je	.L4132
.L3916:
	subq	%rcx, %rdx
	cmpb	$70, %r11b
	jne	.L3918
	movq	208(%rsp), %rax
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r14,%rax), %ecx
	cmpq	%rcx, %rdx
	jbe	.L3967
.L3919:
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	movq	184(%rsp), %r15
	movl	$1, %esi
	xorl	%edi, %edi
	jmp	.L3866
	.p2align 4,,10
.L3918:
	cmpb	$68, %r10b
	je	.L4133
	cmpb	$76, %r10b
	jne	.L3919
	testq	%rdx, %rdx
	je	.L3928
	movzbl	(%r9), %eax
	leal	-97(%rax), %r8d
	leal	-32(%rax), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %eax
	cmpq	$1, %rdx
	jne	.L3919
	movzbl	%al, %eax
	cmpl	$84, %eax
	setne	%sil
	cmpl	$70, %eax
	setne	%dl
	andb	%dl, %sil
	je	.L3938
	cmpl	$63, %eax
	jne	.L4134
.L3928:
	movq	208(%rsp), %rax
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzwl	14(%r14,%rax), %edx
	movl	$70, %eax
	addq	128(%rsp), %rdx
	movb	%al, (%rdx)
	jmp	.L3941
	.p2align 4,,10
.L3993:
	xorl	%eax, %eax
.L3882:
	cmpq	176(%rsp), %r15
	je	.L3893
	movzbl	(%rdi,%r15), %edx
	leaq	1(%r15), %r8
	.p2align 4,,10
.L3972:
	cmpl	$44, %edx
	je	.L3898
	cmpl	$13, %edx
	je	.L4135
	cmpl	$10, %edx
	jne	.L4109
	movq	%r8, %r15
.L3902:
	addl	$1, %r11d
	cmpl	%r11d, 216(%rsp)
	jne	.L3900
.L3970:
	movq	208(%rsp), %rsi
	leaq	4(%rbx,%rsi), %rdx
	salq	$4, %rdx
	addq	%r14, %rdx
	movzbl	11(%rdx), %r10d
	cmpb	$67, %r10b
	jne	.L3979
	movzbl	12(%rdx), %ecx
	cmpq	%rax, %rcx
	jnb	.L3907
	movq	192(%rsp), %r13
	movq	%rdi, %rcx
	movq	184(%rsp), %r15
	jmp	.L4007
.L3875:
	movl	220(%rsp), %edx
	testl	%edx, %edx
	je	.L3943
	cmpq	176(%rsp), %r15
	je	.L3943
	movq	232(%rsp), %rcx
	movzbl	(%rcx,%r15), %eax
	cmpb	$13, %al
	je	.L4136
.L3944:
	cmpb	$10, %al
	jne	.L4005
	addq	$1, %r15
.L3943:
	addq	$1, 80(%rsp)
	movq	104(%rsp), %rax
	cmpq	$0, 48(%rbp)
	movl	16(%r14,%rax), %esi
	je	.L3945
	movq	48(%rbp), %rax
	movq	32(%rax), %rax
	cmpq	$1, %rax
	je	.L4137
	cmpq	$2, %rax
	jne	.L3948
	movq	48(%rbp), %rax
	movq	80(%rsp), %rdi
	cmpq	%rdi, 40(%rax)
	je	.L3948
.L3947:
	cmpq	176(%rsp), %r15
	jnb	.L4138
	notl	%esi
	cmpl	136(%rsp), %esi
	jne	.L3871
	.p2align 4,,10
.L4121:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
.L4119:
	movq	232(%rsp), %rcx
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	movl	$1, %esi
	jmp	.L3866
	.p2align 4,,10
.L3896:
	movabsq	$17592186053632, %r13
	leaq	1(%r8), %rdx
	btq	%r9, %r13
	movq	%rdx, 112(%rsp)
	movzbl	%r9b, %edx
	jc	.L4139
	movq	112(%rsp), %r8
	jmp	.L3897
	.p2align 4,,10
.L3864:
	testq	%r12, %r12
	jne	.L3865
.L4120:
	movl	$1, %esi
	xorl	%ebx, %ebx
	xorl	%edi, %edi
	movl	$1, 140(%rsp)
	jmp	.L3866
	.p2align 4,,10
.L3961:
	movq	%r12, %r8
	movq	%rdi, %rdx
	movq	%r13, %rcx
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.L4140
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
	jmp	.L3853
	.p2align 4,,10
.L4133:
	testq	$-9, %rdx
	jne	.L3919
	testq	%rdx, %rdx
	je	.L4000
	movzbl	(%r9), %eax
	leal	-48(%rax), %ecx
	cmpb	$9, %cl
	ja	.L4115
	leaq	1(%r9), %rcx
	addq	%r9, %rdx
	xorl	%ebx, %ebx
	jmp	.L3933
	.p2align 4,,10
.L3934:
	movzbl	(%rcx), %eax
	addq	$1, %rcx
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.L4115
.L3933:
	leal	(%rbx,%rbx,4), %r8d
	cmpq	%rcx, %rdx
	leal	-48(%rax,%r8,2), %ebx
	jne	.L3934
	testl	%ebx, %ebx
	jne	.L3927
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%r12d, %r12d
	xorl	%edi, %edi
	movq	184(%rsp), %r15
	movl	$1, %esi
	jmp	.L3866
	.p2align 4,,10
.L4125:
	testq	%rax, %rax
	je	.L3984
	movq	%rax, %r12
	jmp	.L3867
	.p2align 4,,10
.L3907:
	movzwl	14(%rdx), %ecx
	leaq	288(%rsp), %r8
	addq	128(%rsp), %rcx
	testq	%rax, %rax
	je	.L3912
.L3908:
	xorl	%edx, %edx
	.p2align 4,,10
.L3911:
	movzbl	(%r8,%rdx), %r9d
	movb	%r9b, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jne	.L3911
.L3912:
	movq	208(%rsp), %rsi
	leaq	4(%rbx,%rsi), %r8
	salq	$4, %r8
	addq	%r14, %r8
	movzbl	12(%r8), %edx
	cmpq	%rax, %rdx
	jbe	.L3941
	.p2align 4,,10
.L3909:
	movb	$32, (%rcx,%rax)
	movzbl	12(%r8), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L3909
	jmp	.L3941
	.p2align 4,,10
.L4127:
	movq	176(%rsp), %rsi
	cmpq	%rsi, %r8
	jnb	.L4109
	leaq	287(%rsp), %r10
	xorl	%eax, %eax
.L3889:
	movzbl	(%rdi,%r8), %edx
	leaq	1(%r8), %r15
	cmpl	$34, %edx
	movl	%edx, %r9d
	je	.L4141
	cmpq	$255, %rax
	je	.L4109
	cmpl	$31, %edx
	ja	.L3888
	cmpl	$9, %edx
	je	.L3888
	cmpl	$13, %edx
	je	.L3994
	cmpl	$10, %edx
	jne	.L4109
.L3994:
	movq	%r15, %r8
.L3887:
	addq	$1, %rax
	cmpq	%rsi, %r8
	movb	%r9b, (%r10,%rax)
	jb	.L3889
	jmp	.L4109
	.p2align 4,,10
.L4141:
	cmpq	%rsi, %r15
	jnb	.L3882
	movzbl	(%rdi,%r15), %edx
	cmpb	$34, %dl
	jne	.L3886
	cmpq	$255, %rax
	je	.L4109
	addq	$2, %r8
	jmp	.L3887
	.p2align 4,,10
.L4124:
	cmpb	$-69, 1(%rcx)
	jne	.L3865
	cmpb	$-65, 2(%rcx)
	jne	.L3865
	jmp	.L4122
	.p2align 4,,10
.L3904:
	cmpb	$70, %r11b
	jne	.L4142
	movq	208(%rsp), %rax
	xorl	%edx, %edx
	leaq	288(%rsp), %r9
	leaq	4(%rbx,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r14,%rax), %ecx
	jmp	.L3967
.L4115:
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	movq	184(%rsp), %r15
	movl	$1, %esi
	xorl	%edi, %edi
	jmp	.L3866
.L3995:
	xorl	%eax, %eax
	jmp	.L3972
.L3888:
	cmpl	$127, %edx
	je	.L4109
	jmp	.L3994
	.p2align 4,,10
.L4139:
	leaq	1(%r8), %rsi
	movq	%r8, %r15
	movq	120(%rsp), %r13
	movq	%rsi, %r8
	jmp	.L3972
.L3900:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	jmp	.L3981
.L4142:
	cmpb	$68, %r10b
	je	.L4000
	cmpb	$76, %r10b
	jne	.L3919
	jmp	.L3928
.L4131:
	movq	%rax, %rdx
	jmp	.L3916
.L4144:
	movq	48(%rbp), %rax
	movq	16(%rax), %rcx
	testq	%rcx, %rcx
	jne	.L3951
	movq	%r8, (%rbx)
	movq	%r10, 8(%rbx)
	movl	%esi, 16(%rbx)
	movq	%r13, 24(%rbx)
	movb	%r12b, 38(%rbx)
	movb	%dil, 39(%rbx)
.L3945:
	movq	104(%rsp), %rax
	addl	$1, 136(%rsp)
	movzwl	34(%r14,%rax), %eax
	addq	%rax, 264(%rsp)
	jmp	.L3947
.L4135:
	cmpq	176(%rsp), %r8
	je	.L3900
	cmpb	$10, (%rdi,%r8)
	jne	.L3900
	addq	$2, %r15
	jmp	.L3902
.L4000:
	xorl	%ebx, %ebx
.L3927:
	movq	168(%rsp), %rdx
	movl	%ebx, %r8d
	movq	128(%rsp), %rcx
	call	hrdbf_write_date
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	jmp	.L3926
.L3938:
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
	jmp	.L3941
.L3898:
	addl	$1, %r11d
	cmpl	%r11d, 216(%rsp)
	je	.L3900
	movq	%r8, %r15
	jmp	.L3970
	.p2align 4,,10
.L4137:
	movq	48(%rbp), %rax
	movq	80(%rsp), %rdi
	cmpq	%rdi, 40(%rax)
	jb	.L3947
.L3948:
	cmpl	$1, 76(%rsp)
	je	.L3947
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
	je	.L4143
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
	jne	.L4144
	movq	%r8, (%rbx)
	movq	%r10, 8(%rbx)
	movl	%esi, 16(%rbx)
	movq	%r13, 24(%rbx)
	movb	%r12b, 38(%rbx)
	movb	%dil, 39(%rbx)
	movl	$1, 76(%rsp)
	jmp	.L3947
.L3879:
	movzbl	11(%rdx), %r10d
	movl	%r10d, %r11d
	andl	$-9, %r11d
	cmpb	$67, %r10b
	jne	.L3904
	movzwl	14(%rdx), %ecx
	addq	128(%rsp), %rcx
	jmp	.L3912
.L4128:
	movq	120(%rsp), %r13
.L3893:
	addl	$1, %r11d
	cmpl	%r11d, 216(%rsp)
	jne	.L3900
	movq	176(%rsp), %r15
	jmp	.L3970
.L4134:
	movq	%rdi, %rcx
	movq	192(%rsp), %r13
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
	movq	184(%rsp), %r15
	xorl	%edi, %edi
	jmp	.L3866
.L4136:
	addq	$1, %r15
	cmpq	176(%rsp), %r15
	je	.L4005
	movzbl	(%rcx,%r15), %eax
	jmp	.L3944
.L4143:
	movq	16(%rax), %rcx
	testq	%rcx, %rcx
	je	.L3945
	movq	256(%rsp), %rax
	movq	%rax, (%rbx)
	movzwl	34(%rbx), %eax
	addq	%rdx, %rax
	movq	%rax, 8(%rbx)
	movl	136(%rsp), %eax
	leal	1(%rax,%rsi), %eax
	movl	%eax, 16(%rbx)
	movq	%rax, 24(%rbx)
.L3951:
	movq	104(%rsp), %rbx
	leaq	32+hrdbf_wa_tab(%rip), %rax
	movl	$1, %edx
	movq	%r10, 160(%rsp)
	movq	%r8, 168(%rsp)
	movw	$0, 6(%rax,%rbx)
	call	hrdbf_app_call_block
	movq	168(%rsp), %r8
	testq	%rax, %rax
	movq	160(%rsp), %r10
	jne	.L3952
	leaq	(%r14,%rbx), %rax
	movq	%r8, (%rax)
	movq	%r10, 8(%rax)
	movl	%esi, 16(%rax)
	movq	%r13, 24(%rax)
	movb	%r12b, 38(%rax)
	movb	%dil, 39(%rax)
	jmp	.L3947
.L4129:
	movzwl	14(%rdx), %ecx
	addq	128(%rsp), %rcx
	jmp	.L3908
.L4123:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	movq	232(%rsp), %rcx
	jmp	.L4007
.L3986:
	movl	$0, 136(%rsp)
.L3869:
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
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %rdi
	je	.L3956
	xorl	%eax, %eax
	testq	%r12, %r12
	je	.L3958
.L3955:
	movq	256(%rsp), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.L3955
.L3958:
	movl	%ebx, %edx
	movq	%rdi, %rcx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.L3956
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
	jmp	.L3866
.L3956:
	movq	232(%rsp), %rcx
	movl	$1, %esi
	jmp	.L3866
.L3886:
	addq	$2, %r8
	jmp	.L3972
.L3952:
	movq	104(%rsp), %rax
	addq	%r14, %rax
	movq	%r8, (%rax)
	movq	%r10, 8(%rax)
	movl	%esi, 16(%rax)
	movq	%r13, 24(%rax)
	movb	%r12b, 38(%rax)
	movb	%dil, 39(%rax)
	jmp	.L3945
.L4138:
	movq	192(%rsp), %r13
	movq	184(%rsp), %r15
	jmp	.L3869
.L3984:
	xorl	%r12d, %r12d
	jmp	.L4120
.L4140:
	movq	%rdi, %rcx
	call	hrdbf_transfer_release.isra.61
	leaq	.LC179(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC180:
	.ascii "\12\0"
	.text
	.p2align 4,,15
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
	leaq	.LC180(%rip), %rdx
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
	call	*__imp_ExitProcess(%rip)
	.p2align 4,,15
	.globl	hrdbf_file_open
	.def	hrdbf_file_open;	.scl	2;	.type	32;	.endef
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
	movb	$0, fsink(%rip)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L4147
	addq	$32, %rsp
	movl	%edi, %r8d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	popq	%rbx
	popq	%rsi
	popq	%rdi
	jmp	hrdbf_file_open.part.47
	.p2align 4,,10
.L4147:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,15
	.globl	hrdbf_file_lock
	.def	hrdbf_file_lock;	.scl	2;	.type	32;	.endef
hrdbf_file_lock:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpb	$0, 40(%rcx)
	je	.L4164
	movl	34028(%rcx), %r8d
	testl	%r8d, %r8d
	je	.L4164
	movl	34020(%rcx), %esi
	cmpl	$1, %esi
	je	.L4150
	movl	34024(%rcx), %edx
	testl	%edx, %edx
	jne	.L4156
	cmpl	$3, %esi
	je	.L4165
	.p2align 4,,10
.L4164:
	xorl	%esi, %esi
.L4150:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L4165:
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	jne	.L4164
	movq	%rcx, %rbx
	movq	34040(%rcx), %rcx
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	je	.L4164
	movq	34040(%rbx), %rcx
	xorl	%r8d, %r8d
	movl	$1, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	movl	%eax, %esi
	je	.L4166
	movq	%rbx, %rcx
	call	hrdbf_file_refresh_locked
	testl	%eax, %eax
	jne	.L4167
	movl	$1, 34024(%rbx)
	movl	$1, %esi
	jmp	.L4150
	.p2align 4,,10
.L4156:
	movl	$1, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
.L4166:
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	xorl	%edx, %edx
	call	hrdbf_record_range.isra.30
	jmp	.L4150
.L4167:
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	xorl	%edx, %edx
	call	hrdbf_record_range.isra.30
	jmp	.L4164
	.p2align 4,,15
	.globl	hrdbf_file_rlock_at
	.def	hrdbf_file_rlock_at;	.scl	2;	.type	32;	.endef
hrdbf_file_rlock_at:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	cmpb	$0, 40(%rcx)
	je	.L4194
	movl	34028(%rcx), %r9d
	testl	%r9d, %r9d
	je	.L4194
	leaq	-1(%rdx), %r8
	movl	$4294967294, %eax
	cmpq	%rax, %r8
	ja	.L4194
	movl	34020(%rcx), %eax
	cmpl	$1, %eax
	je	.L4172
	movl	34024(%rcx), %r8d
	testl	%r8d, %r8d
	jne	.L4172
	cmpl	$3, %eax
	jne	.L4194
	movl	32992(%rcx), %r10d
	testl	%r10d, %r10d
	je	.L4174
	movl	32996(%rcx), %eax
	cmpq	%rax, %rdx
	je	.L4182
	leaq	33000(%rcx), %rax
	leal	-1(%r10), %r8d
	leaq	(%rax,%r8,4), %r9
	jmp	.L4175
	.p2align 4,,10
.L4176:
	movl	(%rax), %r8d
	addq	$4, %rax
	cmpq	%r8, %rdx
	je	.L4182
.L4175:
	cmpq	%r9, %rax
	jne	.L4176
	cmpl	$255, %r10d
	ja	.L4194
.L4174:
	movq	%rcx, %rbx
	movq	34040(%rcx), %rcx
	xorl	%r8d, %r8d
	movq	%rdx, %rsi
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	je	.L4194
	movq	34040(%rbx), %rcx
	xorl	%edx, %edx
	movl	$1, %r8d
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	movl	%eax, %edi
	je	.L4195
	movq	%rbx, %rcx
	call	hrdbf_file_refresh_locked
	movq	34040(%rbx), %rcx
	movl	%eax, %edi
	call	hrdbfw_unlock_native
	testl	%edi, %edi
	jne	.L4179
	testl	%eax, %eax
	je	.L4179
	cmpl	16(%rbx), %esi
	ja	.L4179
	movl	32992(%rbx), %eax
	movl	$1, %edi
	leal	1(%rax), %edx
	movl	%edx, 32992(%rbx)
	movl	%esi, 32996(%rbx,%rax,4)
	jmp	.L4168
.L4179:
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	movl	%esi, %edx
	call	hrdbf_record_range.isra.30
	.p2align 4,,10
.L4194:
	xorl	%edi, %edi
.L4168:
	addq	$32, %rsp
	movl	%edi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.L4172:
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
.L4182:
	movl	$1, %edi
	jmp	.L4168
.L4195:
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	movl	%esi, %edx
	call	hrdbf_record_range.isra.30
	jmp	.L4168
	.p2align 4,,15
	.globl	hrdbf_file_rlock
	.def	hrdbf_file_rlock;	.scl	2;	.type	32;	.endef
hrdbf_file_rlock:
	cmpb	$0, 39(%rcx)
	jne	.L4196
	movq	24(%rcx), %rdx
	testq	%rdx, %rdx
	je	.L4196
	movl	16(%rcx), %eax
	cmpq	%rax, %rdx
	ja	.L4196
	jmp	hrdbf_file_rlock_at
	.p2align 4,,10
.L4196:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.globl	hrdbf_file_runlock_at
	.def	hrdbf_file_runlock_at;	.scl	2;	.type	32;	.endef
hrdbf_file_runlock_at:
	xorl	%eax, %eax
	cmpl	$3, 34020(%rcx)
	je	.L4224
.L4221:
	ret
	.p2align 4,,10
.L4224:
	movl	34024(%rcx), %r8d
	testl	%r8d, %r8d
	jne	.L4221
	leaq	-1(%rdx), %r9
	movl	$4294967294, %r8d
	cmpq	%r8, %r9
	ja	.L4221
	movl	32992(%rcx), %r8d
	testl	%r8d, %r8d
	je	.L4221
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	32996(%rcx), %eax
	cmpq	%rdx, %rax
	je	.L4225
	leal	-1(%r8), %r9d
	movl	$1, %eax
	addq	$1, %r9
	jmp	.L4206
	.p2align 4,,10
.L4209:
	movl	32996(%rcx,%rax,4), %r8d
	addq	$1, %rax
	cmpq	%r8, %rdx
	je	.L4204
.L4206:
	cmpq	%r9, %rax
	movl	%eax, %esi
	jne	.L4209
	xorl	%eax, %eax
.L4202:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.L4225:
	xorl	%esi, %esi
	.p2align 4,,10
.L4204:
	movq	%rcx, %rbx
	movq	34040(%rcx), %rcx
	movl	$1, %r8d
	call	hrdbf_record_range.isra.30
	movl	%eax, %edx
	movl	$7, %eax
	testl	%edx, %edx
	je	.L4202
	movl	32992(%rbx), %r8d
	leal	1(%rsi), %eax
	cmpl	%eax, %r8d
	jbe	.L4207
	.p2align 4,,10
.L4208:
	movl	32996(%rbx,%rax,4), %ecx
	leal	-1(%rax), %edx
	addq	$1, %rax
	cmpl	%eax, %r8d
	movl	%ecx, 32996(%rbx,%rdx,4)
	ja	.L4208
.L4207:
	subl	$1, %r8d
	xorl	%eax, %eax
	movl	%r8d, 32992(%rbx)
	jmp	.L4202
	.p2align 4,,15
	.globl	hrdbf_file_unlock
	.def	hrdbf_file_unlock;	.scl	2;	.type	32;	.endef
hrdbf_file_unlock:
	cmpl	$3, 34020(%rcx)
	je	.L4247
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L4247:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	movl	34024(%rcx), %eax
	testl	%eax, %eax
	jne	.L4228
.L4233:
	movl	32992(%rbx), %eax
	testl	%eax, %eax
	jne	.L4229
	jmp	.L4227
	.p2align 4,,10
.L4248:
	movl	32992(%rbx), %eax
	subl	$1, %eax
	cmpl	$3, 34020(%rbx)
	movl	%eax, 32992(%rbx)
	jne	.L4227
	testl	%eax, %eax
	je	.L4227
.L4229:
	subl	$1, %eax
	movq	34040(%rbx), %rcx
	movl	$1, %r8d
	movl	32996(%rbx,%rax,4), %edx
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	jne	.L4248
.L4232:
	addq	$32, %rsp
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L4228:
	movq	34040(%rcx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	je	.L4232
	movq	34040(%rbx), %rcx
	xorl	%edx, %edx
	movl	$1, %r8d
	call	hrdbf_record_range.isra.30
	testl	%eax, %eax
	je	.L4232
	cmpl	$3, 34020(%rbx)
	movl	$0, 34024(%rbx)
	je	.L4233
.L4227:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,15
	.globl	hrdbf_file_write_record
	.def	hrdbf_file_write_record;	.scl	2;	.type	32;	.endef
hrdbf_file_write_record:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	34028(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.L4250
	cmpl	$4, 34020(%rcx)
	movl	$6, %esi
	jne	.L4249
.L4250:
	movq	34040(%rcx), %r10
	movl	$6, %esi
	testq	%r10, %r10
	je	.L4249
	cmpb	$0, 40(%rcx)
	je	.L4249
	movl	34020(%rcx), %r9d
	cmpl	$3, %r9d
	je	.L4269
.L4252:
	testq	%rdx, %rdx
	movl	$1, %esi
	je	.L4249
	movl	16(%rcx), %eax
	cmpq	%rdx, %rax
	jb	.L4249
	cmpl	$3, %r9d
	movq	%rdx, %rsi
	movq	%rcx, %rbx
	jne	.L4255
	movl	34024(%rcx), %edx
	testl	%edx, %edx
	je	.L4270
.L4255:
	movzwl	34(%rbx), %r9d
	leaq	-1(%rsi), %rdx
	movq	%r10, %rcx
	movzwl	32(%rbx), %eax
	movq	32960(%rbx), %r8
	imulq	%r9, %rdx
	addq	%rax, %rdx
	addq	%rdx, %r8
	call	write_handle
	cmpl	$3, 34020(%rbx)
	movl	%eax, %esi
	je	.L4271
.L4249:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L4269:
	movl	34024(%rcx), %r8d
	testl	%r8d, %r8d
	jne	.L4252
	movl	32992(%rcx), %r8d
	testl	%r8d, %r8d
	je	.L4249
	movl	32996(%rcx), %eax
	cmpq	%rax, %rdx
	je	.L4252
	leaq	33000(%rcx), %rax
	subl	$1, %r8d
	leaq	(%rax,%r8,4), %r11
	jmp	.L4253
	.p2align 4,,10
.L4254:
	movl	(%rax), %r8d
	addq	$4, %rax
	cmpq	%r8, %rdx
	je	.L4252
.L4253:
	cmpq	%rax, %r11
	jne	.L4254
	movl	$6, %esi
	jmp	.L4249
	.p2align 4,,10
.L4271:
	movl	34024(%rbx), %eax
	testl	%eax, %eax
	jne	.L4249
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.L4249
.L4257:
	movl	$7, %esi
	jmp	.L4249
	.p2align 4,,10
.L4270:
	movl	$1, %r8d
	movl	$1, %edx
	movq	%r10, %rcx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.L4257
	movq	34040(%rbx), %r10
	jmp	.L4255
	.p2align 4,,15
	.globl	hrdbf_file_append_ex
	.def	hrdbf_file_append_ex;	.scl	2;	.type	32;	.endef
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
	je	.L4272
	cmpq	$0, 34040(%rcx)
	je	.L4272
	cmpb	$0, 40(%rcx)
	je	.L4272
	cmpl	$3, 34020(%rcx)
	je	.L4309
.L4274:
	movzwl	34(%rcx), %edi
	movl	$4, %r12d
	movl	16(%rcx), %esi
	movzwl	32(%rcx), %eax
	imulq	%rdi, %rsi
	addq	$1, %rdi
	addq	%rax, %rsi
	leaq	(%rsi,%rdi), %r13
	cmpq	$1073741824, %r13
	ja	.L4272
	movq	%rdx, 40(%rsp)
	movl	%r8d, %ebp
	movq	%rcx, %rbx
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %r14
	je	.L4293
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.L4278
	.p2align 4,,10
.L4275:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r14,%rax)
	leal	1(%rdx), %eax
	cmpq	32968(%rbx), %rax
	movq	%rax, %rdx
	jb	.L4275
.L4278:
	leaq	(%r14,%rsi), %r15
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	je	.L4277
	.p2align 4,,10
.L4276:
	movb	$32, (%r15,%rax)
	movzwl	34(%rbx), %edx
	addq	$1, %rax
	cmpl	%eax, %edx
	ja	.L4276
.L4277:
	movq	(%rbx), %rax
	cmpb	$-11, (%rax)
	je	.L4310
.L4280:
	movzwl	34(%rbx), %eax
	movq	%r14, %rcx
	movb	$26, (%r15,%rax)
	movl	16(%rbx), %eax
	leal	1(%rax), %edx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.L4311
	testl	%ebp, %ebp
	jne	.L4287
	movb	$0, 28(%r14)
.L4287:
	movq	34040(%rbx), %rcx
	movl	$7, %r9d
	movl	$1, %edx
	leaq	1(%r14), %r8
	call	write_handle
	movq	__imp_VirtualFree(%rip), %rbp
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.L4281
	movq	34040(%rbx), %rcx
	movl	$1, %r9d
	movl	$28, %edx
	leaq	28(%r14), %r8
	call	write_handle
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.L4281
	movq	34040(%rbx), %rcx
	movq	%rdi, %r9
	movq	%r15, %r8
	movq	%rsi, %rdx
	call	write_handle
	testl	%eax, %eax
	movl	%eax, %r12d
	jne	.L4281
	xorl	%edx, %edx
	movq	32960(%rbx), %rcx
	movl	$32768, %r8d
	call	*%rbp
	testl	%eax, %eax
	je	.L4296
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
.L4272:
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
.L4309:
	movl	34024(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.L4274
	jmp	.L4272
	.p2align 4,,10
.L4311:
	movq	__imp_VirtualFree(%rip), %rbp
.L4281:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	call	*%rbp
	jmp	.L4272
	.p2align 4,,10
.L4310:
	cmpw	$0, 36(%rbx)
	je	.L4280
	leaq	75(%rbx), %rax
	xorl	%edx, %edx
	jmp	.L4284
	.p2align 4,,10
.L4285:
	movzwl	36(%rbx), %ecx
	addl	$1, %edx
	addq	$16, %rax
	cmpl	%ecx, %edx
	jnb	.L4280
.L4284:
	cmpb	$77, (%rax)
	jne	.L4285
	cmpb	$4, 1(%rax)
	jne	.L4285
	xorl	%ecx, %ecx
.L4286:
	movzwl	3(%rax), %r8d
	addl	%ecx, %r8d
	addl	$1, %ecx
	cmpl	$4, %ecx
	movb	$0, (%r15,%r8)
	jne	.L4286
	jmp	.L4285
	.p2align 4,,10
.L4293:
	movl	$8, %r12d
	jmp	.L4272
.L4296:
	movl	$7, %r12d
	jmp	.L4281
	.p2align 4,,15
	.globl	hrdbf_file_append
	.def	hrdbf_file_append;	.scl	2;	.type	32;	.endef
hrdbf_file_append:
	xorl	%r8d, %r8d
	jmp	hrdbf_file_append_ex
	.p2align 4,,15
	.globl	hrdbf_file_write_memo
	.def	hrdbf_file_write_memo;	.scl	2;	.type	32;	.endef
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
	je	.L4313
	cmpq	$0, 34032(%rcx)
	je	.L4313
	cmpb	$0, 40(%rcx)
	je	.L4313
	cmpl	$3, 34020(%rcx)
	movq	%r9, %r12
	movq	%r8, %rbp
	movq	%rdx, %rdi
	movq	%rcx, %rbx
	jne	.L4315
	movl	34024(%rcx), %edx
	testl	%edx, %edx
	jne	.L4315
	movl	32992(%rcx), %edx
	movq	24(%rcx), %r10
	testl	%edx, %edx
	je	.L4313
	movl	32996(%rcx), %eax
	cmpq	%rax, %r10
	je	.L4317
	leaq	33000(%rcx), %rax
	subl	$1, %edx
	leaq	(%rax,%rdx,4), %r11
	jmp	.L4318
	.p2align 4,,10
.L4319:
	movl	(%rax), %ecx
	addq	$4, %rax
	cmpq	%rcx, %r10
	je	.L4317
.L4318:
	cmpq	%rax, %r11
	jne	.L4319
	movl	$6, %esi
.L4313:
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
.L4315:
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
.L4317:
	movl	$1, %r8d
	movl	$1, %edx
	movl	$7, %esi
	movq	34040(%rbx), %rcx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.L4313
	movq	34032(%rbx), %rcx
	leaq	40(%rsp), %r8
	movl	$512, %edx
	movq	$0, 40(%rsp)
	movq	32976(%rbx), %r13
	call	hrdbf_refresh_bytes
	testq	%rax, %rax
	je	.L4320
	movq	40(%rsp), %rdx
	cmpq	%rdx, 32984(%rbx)
	ja	.L4343
	movq	%rax, 32976(%rbx)
	movl	$6, %esi
	movq	%rax, 48(%rbx)
	movl	34028(%rbx), %eax
	movq	%rdx, 32984(%rbx)
	movq	%rdx, 56(%rbx)
	testl	%eax, %eax
	je	.L4323
	cmpq	$0, 34032(%rbx)
	je	.L4323
	cmpb	$0, 40(%rbx)
	je	.L4323
	movq	%r12, %r9
	movq	%rbp, %r8
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	hrdbf_file_write_memo_locked.part.33
	movl	%eax, %esi
.L4323:
	testq	%r13, %r13
	je	.L4322
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%r13, %rcx
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	jne	.L4322
.L4320:
	movl	$7, %esi
.L4322:
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	movl	$7, %eax
	cmove	%eax, %esi
	jmp	.L4313
	.p2align 4,,10
.L4343:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call	*__imp_VirtualFree(%rip)
	jmp	.L4322
	.p2align 4,,15
	.globl	hrdbfw_create_memo_pair
	.def	hrdbfw_create_memo_pair;	.scl	2;	.type	32;	.endef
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
	je	.L4371
	movl	%ebx, %eax
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	xorl	%r12d, %r12d
	movl	$1, %r14d
	jmp	.L4346
	.p2align 4,,10
.L4373:
	leaq	1(%r12), %rsi
	cmpw	$46, %ax
	cmove	%r12, %r9
	movzwl	(%rcx,%rsi,2), %eax
	cmove	%r14d, %r8d
	testw	%ax, %ax
	je	.L4372
.L4350:
	cmpq	$259, %rsi
	je	.L4370
	movq	%rsi, %r12
.L4346:
	cmpw	$92, %ax
	jne	.L4373
	leaq	1(%r12), %rsi
	xorl	%r8d, %r8d
	movzwl	(%rcx,%rsi,2), %eax
	testw	%ax, %ax
	jne	.L4350
.L4372:
	testl	%r8d, %r8d
	je	.L4351
	leaq	4(%r9), %r14
	cmpq	$259, %r14
	ja	.L4370
	leaq	1(%r9), %r15
	subq	%r9, %rsi
	leaq	2(%r9), %r8
	cmpq	$4, %rsi
	leaq	3(%r9), %rax
	jne	.L4353
	movzwl	(%rcx,%r15,2), %esi
	leaq	(%r15,%r15), %r12
	orl	$32, %esi
	cmpw	%r10w, %si
	jne	.L4353
	movzwl	2(%rcx,%r12), %esi
	orl	$32, %esi
	cmpw	%r11w, %si
	je	.L4374
	.p2align 4,,10
.L4353:
	testq	%r9, %r9
	jne	.L4355
	movl	$3, %eax
	movl	$2, %r8d
	movl	$1, %r15d
	leaq	32(%rsp), %r12
	movl	$4, %r14d
	.p2align 4,,10
.L4347:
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
	je	.L4375
.L4370:
	xorl	%eax, %eax
.L4344:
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
.L4351:
	leaq	5(%r12), %r14
	cmpq	$259, %r14
	ja	.L4370
	leaq	2(%r12), %r15
	movq	%rsi, %r9
	leaq	3(%r12), %r8
	leaq	4(%r12), %rax
.L4355:
	leaq	32(%rsp), %r12
	xorl	%esi, %esi
	jmp	.L4356
	.p2align 4,,10
.L4376:
	movzwl	(%rcx,%rsi,2), %ebx
.L4356:
	movw	%bx, (%r12,%rsi,2)
	addq	$1, %rsi
	cmpq	%r9, %rsi
	jb	.L4376
	jmp	.L4347
	.p2align 4,,10
.L4375:
	movl	%edi, %r8d
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_create_new
	cmpl	$1, %eax
	je	.L4344
	movq	%r12, %rcx
	call	*__imp_DeleteFileW(%rip)
	jmp	.L4370
.L4371:
	movl	$3, %eax
	movl	$2, %r8d
	movl	$1, %r15d
	leaq	32(%rsp), %r12
	xorl	%r9d, %r9d
	movl	$4, %r14d
	jmp	.L4347
.L4374:
	movzwl	4(%rcx,%r12), %esi
	orl	$32, %esi
	cmpw	$116, %si
	jne	.L4353
	jmp	.L4370
	.p2align 4,,15
	.globl	hrntx_find_field
	.def	hrntx_find_field;	.scl	2;	.type	32;	.endef
hrntx_find_field:
	leaq	-1(%r8), %rax
	cmpq	$10, %rax
	ja	.L4381
	jmp	hrntx_find_field.part.54
	.p2align 4,,10
.L4381:
	movzwl	36(%rcx), %eax
	ret
	.p2align 4,,15
	.globl	hrntx_filter_uses
	.def	hrntx_filter_uses;	.scl	2;	.type	32;	.endef
hrntx_filter_uses:
	movl	60(%rcx), %r10d
	xorl	%eax, %eax
	.p2align 4,,10
.L4383:
	cmpl	%eax, %r10d
	jbe	.L4395
.L4389:
	leal	1(%rax), %r8d
	movl	%eax, %r9d
	movzbl	64(%rcx,%r9), %r9d
	cmpl	$134, %r9d
	je	.L4396
	cmpl	$135, %r9d
	je	.L4397
	cmpl	$136, %r9d
	je	.L4398
	cmpl	%edx, %r9d
	je	.L4394
	movl	%r8d, %eax
	cmpl	%eax, %r10d
	ja	.L4389
.L4395:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L4396:
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.L4394
	addl	$11, %eax
	jmp	.L4383
	.p2align 4,,10
.L4397:
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.L4394
	leal	3(%rax), %r8d
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.L4394
	addl	$4, %eax
	jmp	.L4383
	.p2align 4,,10
.L4398:
	movzbl	64(%rcx,%r8), %r8d
	cmpl	%edx, %r8d
	je	.L4394
	leal	2(%rax), %r8d
	movzbl	64(%rcx,%r8), %r8d
	leal	3(%rax,%r8), %eax
	jmp	.L4383
	.p2align 4,,10
.L4394:
	movl	$1, %eax
	ret
	.p2align 4,,15
	.def	hrdbf_app_deleted_filter;	.scl	3;	.type	32;	.endef
hrdbf_app_deleted_filter:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %rax, %rax
	movl	119268(%rdx,%rax), %ecx
	testl	%ecx, %ecx
	je	.L4405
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
.L4404:
	movl	1664(%rsi), %eax
	cmpl	$1, %eax
	jbe	.L4401
	leaq	0(%rbp,%rsi), %rbx
	subl	$1, %eax
	movq	%rsi, %r11
	imulq	$208, %rax, %rax
	addq	%r12, %rbx
	addq	%rax, %rbx
	.p2align 4,,10
.L4402:
	movl	$133, %edx
	movq	%r11, %rcx
	call	hrntx_filter_uses
	testl	%eax, %eax
	jne	.L4407
	addq	$208, %r11
	cmpq	%r11, %rbx
	jne	.L4402
.L4403:
	addq	$1928, %rsi
	cmpq	%rdi, %rsi
	jne	.L4404
	xorl	%eax, %eax
	jmp	.L4399
	.p2align 4,,10
.L4401:
	leaq	-208(%rsi), %rcx
	movl	$133, %edx
	call	hrntx_filter_uses
	testl	%eax, %eax
	je	.L4403
	.p2align 4,,10
.L4407:
	movl	$1, %eax
.L4399:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.L4405:
	xorl	%eax, %eax
	ret
	.p2align 4,,15
	.globl	hrntx_filter_match
	.def	hrntx_filter_match;	.scl	2;	.type	32;	.endef
hrntx_filter_match:
	movl	44(%rcx), %eax
	testl	%eax, %eax
	je	.L4457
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
.L4417:
	cmpl	%ecx, %ebx
	jnb	.L4458
.L4442:
	leal	1(%rbx), %edx
	movl	%ebx, %eax
	movzbl	64(%r14,%rax), %esi
	cmpl	$127, %esi
	ja	.L4418
	leal	-1(%rsi), %eax
	movl	$1, %r8d
	addq	$4, %rax
	salq	$4, %rax
	movzwl	14(%r13,%rax), %eax
	movzbl	(%r15,%rax), %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.L4419
	cmpb	$89, %al
	sete	%r8b
.L4419:
	movl	%edx, %ebx
	movl	%edi, %eax
	addl	$1, %edi
	cmpl	%ecx, %ebx
	movb	%r8b, 80(%rsp,%rax)
	jb	.L4442
.L4458:
	xorl	%eax, %eax
	cmpl	$1, %edi
	je	.L4459
.L4414:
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
.L4418:
	leal	-131(%rsi), %eax
	cmpl	$1, %eax
	jbe	.L4460
	cmpl	$133, %esi
	je	.L4461
	cmpl	$128, %esi
	je	.L4462
	leal	-134(%rsi), %eax
	cmpl	$1, %eax
	jbe	.L4463
	cmpl	$136, %esi
	je	.L4464
	leal	-1(%rdi), %r8d
	movzbl	80(%rsp,%r8), %ebx
	movq	%r8, %rax
	leal	-2(%rdi), %r8d
	movzbl	80(%rsp,%r8), %r11d
	movl	%ebx, %edi
	orb	%r11b, %dil
	setne	%r10b
	cmpl	$129, %esi
	jne	.L4441
	testb	%bl, %bl
	setne	%r10b
	testb	%r11b, %r11b
	setne	%r11b
	andl	%r11d, %r10d
.L4441:
	movb	%r10b, 80(%rsp,%r8)
	movl	%eax, %edi
	movl	%edx, %ebx
	jmp	.L4417
	.p2align 4,,10
.L4460:
	movl	%edi, %eax
	cmpl	$131, %esi
	movl	%edx, %ebx
	sete	80(%rsp,%rax)
	addl	$1, %edi
	jmp	.L4417
	.p2align 4,,10
.L4461:
	cmpb	$42, (%r15)
	movl	%edi, %eax
	movl	%edx, %ebx
	sete	80(%rsp,%rax)
	addl	$1, %edi
	jmp	.L4417
	.p2align 4,,10
.L4462:
	leal	-1(%rdi), %eax
	movl	%edx, %ebx
	cmpb	$0, 80(%rsp,%rax)
	sete	80(%rsp,%rax)
	jmp	.L4417
	.p2align 4,,10
.L4463:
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
	jne	.L4425
	movl	52(%rsp), %eax
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	cmpl	$135, %esi
	movq	%rax, %r10
	movzbl	64(%r14,%rax), %eax
	jne	.L4426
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
	jne	.L4425
	movq	72(%rsp), %rdx
	jmp	.L4427
	.p2align 4,,10
.L4465:
	movl	%r10d, %eax
	movzbl	64(%r14,%rax), %eax
.L4426:
	salq	%cl, %rax
	addl	$8, %ecx
	addl	$1, %r10d
	orq	%rax, %rdx
	cmpl	$64, %ecx
	jne	.L4465
	addl	$11, %ebx
.L4427:
	cmpl	$6, %r12d
	movq	64(%rsp), %rax
	je	.L4451
	testl	%r12d, %r12d
	je	.L4451
	cmpl	$1, %r12d
	je	.L4466
	cmpl	$2, %r12d
	je	.L4467
	cmpl	$3, %r12d
	je	.L4468
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setge	%cl
	cmpl	$4, %r12d
	je	.L4469
.L4431:
	movl	%edi, %eax
	addl	$1, %edi
	movb	%cl, 80(%rsp,%rax)
	movl	60(%r14), %ecx
	jmp	.L4417
	.p2align 4,,10
.L4464:
	leal	2(%rbx), %eax
	leal	3(%rbx), %r8d
	movzbl	64(%r14,%rax), %ebx
	movzbl	64(%r14,%rdx), %eax
	xorl	%edx, %edx
	movq	%rbx, %r10
	salq	$4, %rax
	addq	%r13, %rax
	cmpb	60(%rax), %bl
	je	.L4470
.L4437:
	movl	%edi, %eax
	addl	%r8d, %ebx
	addl	$1, %edi
	movb	%dl, 80(%rsp,%rax)
	jmp	.L4417
	.p2align 4,,10
.L4459:
	cmpb	$0, 80(%rsp)
	je	.L4414
	movl	$1, %eax
	jmp	.L4414
.L4470:
	testq	%rbx, %rbx
	movl	%r8d, %edx
	movzwl	62(%rax), %r11d
	je	.L4447
	addq	%r15, %r11
	movzbl	(%r11), %eax
	cmpb	%al, 64(%r14,%rdx)
	jne	.L4449
	xorl	%eax, %eax
	addq	%r14, %rdx
	jmp	.L4438
	.p2align 4,,10
.L4439:
	movzbl	64(%rax,%rdx), %esi
	cmpb	%sil, (%r11,%rax)
	jne	.L4449
.L4438:
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.L4439
.L4447:
	movl	$1, %edx
	jmp	.L4437
	.p2align 4,,10
.L4451:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	sete	%cl
	jmp	.L4431
	.p2align 4,,10
.L4457:
	movl	$1, %eax
	ret
.L4466:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setne	%cl
	jmp	.L4431
.L4467:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setl	%cl
	jmp	.L4431
.L4468:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setle	%cl
	jmp	.L4431
.L4449:
	xorl	%edx, %edx
	jmp	.L4437
.L4469:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setg	%cl
	jmp	.L4431
.L4425:
	movl	$-1, %eax
	jmp	.L4414
	.section .rdata,"dr"
	.align 8
.LC181:
	.ascii "hbc: invalid numeric data in DBF filter\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_visible;	.scl	3;	.type	32;	.endef
hrdbf_app_visible:
	testq	%rcx, %rcx
	je	.L4477
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %rdx, %rax
	addq	%r9, %rax
	movl	16(%rax), %r8d
	cmpq	%rcx, %r8
	jb	.L4477
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	je	.L4473
	movzwl	34(%rax), %r10d
	leaq	-1(%rcx), %r8
	imulq	%r10, %r8
	movzwl	32(%rax), %r10d
	addq	(%rax), %r8
	cmpb	$42, (%r8,%r10)
	je	.L4477
.L4473:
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
	jne	.L4481
	leaq	121952(%r9,%rdx), %rcx
	movq	%rbx, %rdx
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.L4482
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L4477:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L4481:
	leaq	32+hrdbf_wa_tab(%rip), %rsi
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
.L4482:
	leaq	.LC181(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.def	hrdbf_app_view_visible;	.scl	3;	.type	32;	.endef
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
	jne	.L4493
.L4484:
	leaq	1(%rdi), %rcx
.L4489:
	call	hrdbf_app_visible
	testl	%eax, %eax
	setne	%al
	movzbl	%al, %eax
.L4483:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L4493:
	movl	119264(%rax), %ebp
	imulq	$1928, %rbp, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	cmpq	$0, 34208(%rax)
	je	.L4484
	movl	36132(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L4494
	xorl	%r9d, %r9d
	xorl	%eax, %eax
.L4485:
	imulq	$126432, %rsi, %rdx
	imulq	$1088, %rax, %rax
	imulq	$8704, %rbp, %rcx
	addq	%rdx, %rax
	addq	%rcx, %rax
	addq	%rbx, %rax
	movl	49648(%rax), %edx
	testl	%edx, %edx
	jne	.L4486
	movl	50192(%rax), %eax
	testl	%eax, %eax
	je	.L4487
.L4486:
	imulq	$1928, %rbp, %r8
	imulq	$126432, %rsi, %rcx
	leaq	(%r8,%rcx), %rax
	movl	34232(%rbx,%rax), %edx
	xorl	%eax, %eax
	cmpq	%rdx, %rdi
	jnb	.L4483
	imulq	$8704, %rbp, %rax
	leaq	49632(%rcx,%rax), %rdx
	leaq	34208(%r8,%rcx), %rcx
	addq	%r9, %rdx
	movq	%rdi, %r8
	addq	%rbx, %rdx
	addq	%rbx, %rcx
	call	hrdbf_app_scope_match.part.22
	testl	%eax, %eax
	je	.L4483
.L4487:
	imulq	$1928, %rbp, %rbp
	imulq	$126432, %rsi, %rsi
	addq	%rbp, %rsi
	movq	34224(%rbx,%rsi), %rax
	movl	(%rax,%rdi,8), %ecx
	jmp	.L4489
	.p2align 4,,10
.L4494:
	movl	36084(%rax), %eax
	imulq	$1088, %rax, %r9
	jmp	.L4485
	.p2align 4,,15
	.def	hrdbf_app_view_edge;	.scl	3;	.type	32;	.endef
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
	je	.L4496
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%r9, %rax
	addq	%r8, %rax
	cmpq	$0, 34208(%rax)
	je	.L4496
	movl	34232(%rax), %ebp
	jmp	.L4497
	.p2align 4,,10
.L4496:
	imulq	$126432, %rdx, %rdx
	movl	16(%r8,%rdx), %ebp
.L4497:
	testq	%rbp, %rbp
	je	.L4498
	leaq	-1(%rbp), %r12
	movl	%ecx, %edi
	xorl	%ebx, %ebx
	jmp	.L4501
	.p2align 4,,10
.L4500:
	addq	$1, %rbx
	cmpq	%rbp, %rbx
	je	.L4498
.L4501:
	movq	%r12, %rax
	movq	%rbx, %rsi
	subq	%rbx, %rax
	testl	%edi, %edi
	cmovne	%rax, %rsi
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4500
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
.L4498:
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
	.def	hrdbf_app_raw_top;	.scl	3;	.type	32;	.endef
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
	je	.L4524
	movl	$0, 119280(%rsi)
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.L4525
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L4526
	movl	119264(%rsi), %eax
	imulq	$1928, %rax, %rax
	addq	%rbp, %rax
	cmpq	$0, 34208(%rdi,%rax)
	je	.L4517
	movl	119284(%rsi), %ecx
	testl	%ecx, %ecx
	je	.L4517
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
.L4517:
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
.L4526:
	movl	16(%rsi), %r8d
	testq	%r8, %r8
	je	.L4519
	movq	(%rsi), %rax
	movzwl	32(%rsi), %edx
	movzwl	34(%rsi), %r9d
	cmpb	$42, (%rax,%rdx)
	jne	.L4520
	leaq	1(%r8), %r11
	addq	%r9, %rdx
	movq	%r9, %r10
	addq	%rdx, %rax
	negq	%r10
	movl	$1, %edx
	jmp	.L4515
	.p2align 4,,10
.L4528:
	addq	%r9, %rax
	movq	%rcx, %rdx
	cmpb	$42, (%rax,%r10)
	jne	.L4527
.L4515:
	leaq	1(%rdx), %rcx
	cmpq	%rdx, %r8
	jne	.L4528
	movl	$1, %eax
.L4514:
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
.L4525:
	addq	$40, %rsp
	xorl	%ecx, %ecx
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	jmp	hrdbf_app_view_edge
	.p2align 4,,10
.L4527:
	cmpq	%rcx, %r8
	movq	%rcx, %r11
	setb	%al
	jmp	.L4514
.L4519:
	movl	$1, %eax
	movl	$1, %r11d
	jmp	.L4514
.L4520:
	xorl	%eax, %eax
	movl	$1, %r11d
	jmp	.L4514
.L4524:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC182:
	.ascii "hbc: DBF maintenance index publication failed; restore backup\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_maintenance_publish;	.scl	3;	.type	32;	.endef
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
	je	.L4532
	.p2align 4,,10
.L4530:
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
	jne	.L4538
	movl	hrdbf_wa_cur(%rip), %edx
	addl	$1, %ebx
	imulq	$126432, %rdx, %rax
	cmpl	%ebx, 119268(%rsi,%rax)
	ja	.L4530
.L4532:
	xorl	%ecx, %ecx
	call	hrdbf_app_commit_current
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	$0, 119288(%rsi,%rax)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_raw_top
.L4538:
	leaq	.LC182(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC183:
	.ascii ",\0"
	.align 8
.LC184:
	.ascii "hbc: text export failed and the incomplete new path could not be removed\12\0"
.LC185:
	.ascii "\15\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_export_text_impl;	.scl	3;	.type	32;	.endef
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
	jne	.L4747
	imulq	$126432, %rbx, %r10
	leaq	hrdbf_wa_tab(%rip), %rdi
	leaq	(%rdi,%r10), %r15
	movl	121876(%r15), %esi
	testl	%esi, %esi
	jne	.L4747
	movq	%rdx, %r13
	movq	%rcx, %r12
	movl	$1, %edx
	movq	%r15, %rcx
	movl	%r9d, %esi
	movl	%r8d, %r14d
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.L4747
	cmpl	$1, 121864(%r15)
	ja	.L4747
	leaq	1133616(%rdi), %rcx
	movq	%r15, %rdx
	leaq	122160(%rdi,%rbx,4), %rax
	leaq	(%rcx,%rbx,4), %rcx
	.p2align 4,,10
.L4543:
	movl	122160(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.L4747
	movl	(%rax), %r10d
	testl	%r10d, %r10d
	jne	.L4747
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.L4543
	movq	48(%rbp), %rcx
	call	hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.L4747
	movq	48(%rbp), %rcx
	leaq	816(%rsp), %r8
	movq	%r15, %rdx
	call	hrdbf_transfer_project
	testl	%eax, %eax
	jne	.L4748
	.p2align 4,,10
.L4747:
	xorl	%eax, %eax
.L4539:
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
.L4748:
	movl	%esi, 32(%rsp)
	movl	%r14d, %r8d
	movq	%r13, %rdx
	movq	%r12, %rcx
	leaq	544(%rsp), %r10
	movq	%r10, %r9
	movq	%r10, 136(%rsp)
	call	hrdbf_text_path
	testl	%eax, %eax
	je	.L4747
	movq	136(%rsp), %r10
	leaq	1344(%rsp), %rax
	movq	%rax, %rdx
	movq	%rax, 56(%rsp)
	movq	%r10, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L4747
	leaq	176(%rsp), %rax
	movl	$1, %edx
	movq	%rax, %rcx
	movq	%rax, 104(%rsp)
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.L4747
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %r9
	leaq	(%rdi,%r9), %rcx
	movl	119284(%rcx), %edx
	testl	%edx, %edx
	je	.L4544
	movl	119264(%rcx), %ecx
	imulq	$1928, %rcx, %r8
	addq	%r9, %r8
	cmpq	$0, 34208(%rdi,%r8)
	je	.L4544
	imulq	$1928, %rcx, %rcx
	addq	%r9, %rcx
	movl	34232(%rdi,%rcx), %ecx
	movq	%rcx, 120(%rsp)
.L4545:
	cmpq	$0, 48(%rbp)
	je	.L4621
	movq	48(%rbp), %rcx
	movq	32(%rcx), %rcx
	movq	%rcx, %r8
	andq	$-3, %r8
	cmpq	$1, %r8
	je	.L4547
	movq	48(%rbp), %r11
	cmpq	$0, 24(%r11)
	je	.L4621
	testq	%rcx, %rcx
	je	.L4547
.L4621:
	xorl	%r12d, %r12d
.L4546:
	cmpq	%r12, 120(%rsp)
	jbe	.L4555
.L4557:
	imulq	$7902, %rbx, %rcx
	movq	%rbx, 136(%rsp)
	movq	$0, 96(%rsp)
	imulq	$126432, %rbx, %r11
	movl	%esi, %ebx
	movq	%rcx, 88(%rsp)
	leaq	288(%rsp), %rcx
	movq	%rcx, 64(%rsp)
	leaq	32+hrdbf_wa_tab(%rip), %rcx
	addq	%r11, %rcx
	movq	%r11, 128(%rsp)
	movq	%rcx, 80(%rsp)
	jmp	.L4612
	.p2align 4,,10
.L4751:
	imulq	$126432, %rax, %rdx
	movl	119264(%rdi,%rdx), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.L4558
	movq	34224(%rax), %rax
	movl	(%rax,%r12,8), %esi
.L4559:
	cmpq	$0, 48(%rbp)
	je	.L4560
	movq	48(%rbp), %rax
	movq	32(%rax), %rax
	cmpq	$1, %rax
	je	.L4749
	cmpq	$2, %rax
	je	.L4750
.L4562:
	movq	%r12, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4563
	movq	48(%rbp), %rax
	movq	24(%rax), %rcx
	movq	128(%rsp), %rax
	testq	%rcx, %rcx
	leaq	(%rdi,%rax), %r8
	movq	24(%r8), %rax
	movzbl	38(%r8), %r13d
	movzbl	39(%r8), %r14d
	movq	%rax, 112(%rsp)
	je	.L4564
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
	je	.L4555
.L4564:
	movq	48(%rbp), %rax
	addq	$1, 96(%rsp)
	movq	16(%rax), %rcx
	testq	%rcx, %rcx
	je	.L4616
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
	jne	.L4616
.L4565:
	movq	48(%rbp), %rax
	cmpq	$2, 32(%rax)
	je	.L4555
.L4563:
	addq	$1, %r12
	cmpq	120(%rsp), %r12
	jnb	.L4555
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	movl	119284(%rdi,%rdx), %edx
.L4612:
	testl	%edx, %edx
	jne	.L4751
.L4558:
	leaq	1(%r12), %rsi
	jmp	.L4559
	.p2align 4,,10
.L4560:
	movq	%r12, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4563
	movq	128(%rsp), %rax
	addq	$1, 96(%rsp)
	movq	24(%rdi,%rax), %rax
	movq	%rax, 112(%rsp)
.L4616:
	testq	%rsi, %rsi
	je	.L4614
	movq	128(%rsp), %rax
	addq	%rdi, %rax
	movl	16(%rax), %edx
	cmpq	%rdx, %rsi
	ja	.L4614
	movq	64(%rsp), %r14
	movl	$1, %r13d
	movq	%rsi, 24(%rax)
	movq	%r12, 72(%rsp)
	movl	%r13d, %esi
	movq	%rax, %r13
	.p2align 4,,10
.L4567:
	movl	1328(%rsp), %eax
	testl	%eax, %eax
	jne	.L4609
	movzwl	36(%r15), %eax
	cmpl	%eax, %esi
	ja	.L4746
	movl	%esi, %r12d
.L4610:
	testl	%ebx, %ebx
	jne	.L4752
	cmpl	$1, %esi
	jbe	.L4587
	movq	104(%rsp), %rcx
	movl	$1, %r8d
	leaq	.LC183(%rip), %rdx
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.L4743
.L4587:
	movq	%r14, %r8
	movl	%r12d, %edx
	movq	%r15, %rcx
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L4743
	movzbl	288(%rsp), %eax
	cmpb	$67, %al
	je	.L4753
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L4754
	cmpb	$68, %al
	je	.L4755
	cmpb	$76, %al
	je	.L4756
	.p2align 4,,10
.L4743:
	movq	136(%rsp), %rbx
	movq	112(%rsp), %rax
	imulq	$126432, %rbx, %rbx
	movq	%rax, 24(%rdi,%rbx)
.L4614:
	movq	176(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	xorl	%eax, %eax
	jmp	.L4539
	.p2align 4,,10
.L4609:
	cmpl	%esi, %eax
	jb	.L4746
	leal	-1(%rsi), %eax
	movzwl	816(%rsp,%rax,2), %r12d
	jmp	.L4610
	.p2align 4,,10
.L4752:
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
	jne	.L4743
	movzbl	208(%rsp), %eax
	cmpb	$67, %al
	je	.L4757
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L4758
	cmpb	$68, %al
	je	.L4759
	cmpb	$76, %al
	jne	.L4743
	cmpb	$76, 171(%rsp)
	jne	.L4743
	cmpb	$1, 264(%rsp)
	movzwl	174(%rsp), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 288(%rsp,%rdx)
.L4579:
	movzbl	172(%rsp), %r8d
	movq	%r14, %rdx
	movq	104(%rsp), %rcx
	call	hrdbf_csv_add
	testl	%eax, %eax
	sete	%al
.L4583:
	testb	%al, %al
	jne	.L4743
.L4599:
	addl	$1, %esi
	jmp	.L4567
	.p2align 4,,10
.L4750:
	movq	48(%rbp), %rax
	cmpq	%rsi, 40(%rax)
	je	.L4562
	jmp	.L4563
	.p2align 4,,10
.L4749:
	movq	48(%rbp), %rax
	movq	96(%rsp), %rcx
	cmpq	%rcx, 40(%rax)
	ja	.L4562
.L4555:
	movl	184(%rsp), %r8d
	movq	176(%rsp), %rdx
	movq	56(%rsp), %rcx
	call	hrdbfw_create_new
	movq	176(%rsp), %rcx
	movl	%eax, %ebx
	call	hrdbf_transfer_release.isra.61
	testl	%ebx, %ebx
	jns	.L4760
	leaq	.LC184(%rip), %rcx
	call	hrdbf_app_write
	jmp	.L4747
	.p2align 4,,10
.L4753:
	movzbl	289(%rsp), %edx
	testq	%rdx, %rdx
	movq	%rdx, 160(%rsp)
	je	.L4592
	movq	296(%rsp), %rcx
	leaq	-1(%rdx), %rax
	cmpb	$32, -1(%rcx,%rdx)
	je	.L4593
	jmp	.L4761
	.p2align 4,,10
.L4762:
	cmpb	$32, -1(%rcx,%rax)
	leaq	-1(%rax), %rdx
	jne	.L4591
	movq	%rdx, %rax
.L4593:
	testq	%rax, %rax
	movq	%rax, 160(%rsp)
	jne	.L4762
.L4592:
	movl	$2, %edx
.L4590:
	movq	104(%rsp), %rcx
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.L4743
	movq	184(%rsp), %rax
	leaq	1(%rax), %rdx
	movq	%rdx, 184(%rsp)
	movq	176(%rsp), %rdx
	movb	$34, (%rdx,%rax)
	xorl	%eax, %eax
	cmpq	$0, 160(%rsp)
	je	.L4601
.L4598:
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
	jne	.L4600
	movq	184(%rsp), %rdx
	leaq	1(%rdx), %rcx
	movq	%rcx, 184(%rsp)
	movq	176(%rsp), %rcx
	movb	$34, (%rcx,%rdx)
.L4600:
	addq	$1, %rax
	cmpq	160(%rsp), %rax
	jb	.L4598
.L4601:
	movq	184(%rsp), %rax
	leaq	1(%rax), %rdx
	movq	%rdx, 184(%rsp)
	movq	176(%rsp), %rdx
	movb	$34, (%rdx,%rax)
	jmp	.L4599
	.p2align 4,,10
.L4757:
	movzbl	209(%rsp), %eax
	movq	216(%rsp), %rdx
	testl	%eax, %eax
	movq	%rax, %r8
	je	.L4622
	subl	$1, %eax
	movq	%rdx, %rcx
	leaq	1(%rdx,%rax), %r11
.L4576:
	movzbl	(%rcx), %eax
	cmpl	$31, %eax
	movl	%eax, %r9d
	ja	.L4573
	cmpl	$9, %eax
	je	.L4573
	cmpl	$13, %eax
	je	.L4574
	cmpl	$10, %eax
	jne	.L4743
.L4574:
	cmpb	$10, %r9b
	je	.L4743
	cmpb	$13, %r9b
	je	.L4743
	addq	$1, %rcx
	cmpq	%r11, %rcx
	jne	.L4576
.L4745:
	movq	104(%rsp), %rcx
	call	hrdbf_csv_add
.L4605:
	testl	%eax, %eax
	sete	%al
	jmp	.L4583
.L4573:
	cmpl	$127, %eax
	je	.L4743
	jmp	.L4574
.L4754:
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
	jne	.L4743
	movq	160(%rsp), %r8
	testq	%r8, %r8
	je	.L4743
	movzbl	208(%rsp), %edx
	xorl	%eax, %eax
	cmpb	$32, %dl
	jne	.L4603
	.p2align 4,,10
.L4604:
	addq	$1, %rax
	cmpq	%r8, %rax
	je	.L4743
	movzbl	(%r12,%rax), %edx
	cmpb	$32, %dl
	je	.L4604
.L4603:
	cmpb	$42, %dl
	je	.L4743
	movq	104(%rsp), %rcx
	leaq	(%r12,%rax), %rdx
	subq	%rax, %r8
	call	hrdbf_csv_add
	jmp	.L4605
.L4746:
	movq	128(%rsp), %rax
	movl	$2, %r8d
	movq	112(%rsp), %rsi
	leaq	.LC185(%rip), %rdx
	movq	104(%rsp), %rcx
	movq	72(%rsp), %r12
	movq	%rsi, 24(%rdi,%rax)
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.L4614
	cmpq	$0, 48(%rbp)
	jne	.L4565
	jmp	.L4563
.L4761:
	movq	%rdx, %rax
.L4591:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
.L4597:
	movzbl	(%rcx,%r8), %edx
	cmpl	$31, %edx
	ja	.L4594
	cmpl	$9, %edx
	je	.L4594
	cmpl	$13, %edx
	je	.L4595
	cmpl	$10, %edx
	jne	.L4743
.L4595:
	addq	$1, %r8
	cmpq	%rax, %r8
	jb	.L4597
	leaq	2(%r9,%rax), %rdx
	jmp	.L4590
	.p2align 4,,10
.L4594:
	cmpl	$127, %edx
	je	.L4743
	cmpl	$34, %edx
	sete	%dl
	movzbl	%dl, %edx
	addq	%rdx, %r9
	jmp	.L4595
.L4758:
	movzbl	210(%rsp), %r9d
	leaq	160(%rsp), %rdx
	movq	%r14, %rcx
	movq	224(%rsp), %r8
	call	hrdbf_write_number_scaled
	testl	%eax, %eax
	jne	.L4743
	cmpb	$42, 288(%rsp)
	jne	.L4579
	jmp	.L4743
.L4755:
	movl	328(%rsp), %eax
	testl	%eax, %eax
	je	.L4599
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
	jmp	.L4605
.L4544:
	imulq	$126432, %rax, %rcx
	movl	16(%rdi,%rcx), %ecx
	movq	%rcx, 120(%rsp)
	jmp	.L4545
.L4759:
	movl	248(%rsp), %r8d
	leaq	160(%rsp), %rdx
	movq	%r14, %rcx
	call	hrdbf_write_date
	testl	%eax, %eax
	je	.L4579
	jmp	.L4743
.L4756:
	cmpb	$1, 344(%rsp)
	leaq	208(%rsp), %rdx
	movl	$1, %r8d
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 208(%rsp)
	jmp	.L4745
.L4547:
	imulq	$126432, %rbx, %r8
	addq	%rdi, %r8
	cmpb	$0, 39(%r8)
	jne	.L4555
	testl	%edx, %edx
	je	.L4551
	imulq	$126432, %rax, %r11
	leaq	(%rdi,%r11), %r9
	movl	119264(%r9), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%r11, %rcx
	addq	%rdi, %rcx
	cmpq	$0, 34208(%rcx)
	je	.L4551
	cmpl	$0, 119288(%r9)
	jne	.L4614
	movq	119272(%r9), %r12
	cmpq	120(%rsp), %r12
	jnb	.L4614
	movq	34224(%rcx), %rcx
	movl	(%rcx,%r12,8), %ecx
	cmpq	%rcx, 24(%r8)
	jne	.L4614
	jmp	.L4557
.L4551:
	imulq	$126432, %rbx, %rcx
	movq	24(%rdi,%rcx), %r12
	testq	%r12, %r12
	je	.L4555
	subq	$1, %r12
	jmp	.L4546
.L4622:
	xorl	%r8d, %r8d
	jmp	.L4745
.L4760:
	xorl	%eax, %eax
	subl	$1, %ebx
	sete	%al
	jmp	.L4539
	.section .rdata,"dr"
	.align 8
.LC186:
	.ascii "hbc: SORT/TOTAL failed; incomplete new path could not be removed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_sort_total_impl;	.scl	3;	.type	32;	.endef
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
	jne	.L4993
	leaq	hrdbf_wa_tab(%rip), %r14
	movl	%eax, %r15d
	imulq	$126432, %r15, %rbx
	addq	%r14, %rbx
	movl	121876(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.L4993
	movq	%rdx, %r11
	movq	%rcx, %r13
	movl	$1, %edx
	movq	%rbx, %rcx
	movq	%r9, %rsi
	movq	%r8, %rdi
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.L4993
	cmpl	$1, 121864(%rbx)
	ja	.L4993
	leaq	1133616(%r14), %rcx
	movq	%rbx, %rdx
	leaq	122160(%r14,%r15,4), %rax
	leaq	(%rcx,%r15,4), %rcx
	.p2align 4,,10
.L4767:
	movl	122160(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L4993
	movl	(%rax), %r12d
	testl	%r12d, %r12d
	jne	.L4993
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.L4767
	leaq	-1(%r11), %rax
	cmpq	$258, %rax
	ja	.L4993
	movq	%r11, %r8
	xorl	%eax, %eax
	jmp	.L4769
	.p2align 4,,10
.L4997:
	cmpl	$46, %edx
	cmove	%rax, %r8
.L4768:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %r11
	je	.L4996
	movq	%rdx, %rax
.L4769:
	movzbl	0(%r13,%rax), %edx
	testl	%edx, %edx
	je	.L4993
	cmpl	$47, %edx
	movb	%dl, 672(%rsp,%rax)
	leaq	672(%rsp), %r9
	je	.L4882
	cmpl	$92, %edx
	jne	.L4997
.L4882:
	movq	%r11, %r8
	jmp	.L4768
.L5001:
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
	jnb	.L4816
.L4992:
	movq	136(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	.p2align 4,,10
.L4993:
	xorl	%eax, %eax
.L4763:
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
.L4996:
	movzbl	-1(%r13,%r11), %edx
	movq	%r9, 176(%rsp)
	cmpb	$47, %dl
	je	.L4993
	cmpb	$92, %dl
	je	.L4993
	cmpq	%r8, %r11
	je	.L4998
	movq	%r11, %rax
	subq	%r8, %rax
	cmpq	$4, %rax
	jne	.L4993
	movzbl	1(%r13,%r8), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.L4993
	movzbl	2(%r13,%r8), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.L4993
	movzbl	3(%r13,%r8), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.L4993
	movq	%r11, %rdx
.L4771:
	leaq	-1(%rsi), %rax
	movb	$0, 672(%rsp,%rdx)
	cmpq	$4095, %rax
	ja	.L4993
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
.L4799:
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
	jne	.L4993
	testl	%r15d, %r15d
	je	.L4777
	movzwl	416(%rsp), %edx
	cmpl	%edx, %eax
	je	.L4993
	leaq	4(%r13), %rdx
	leal	-1(%r15), %r8d
	leaq	(%rdx,%r8,4), %r9
	jmp	.L4779
	.p2align 4,,10
.L4780:
	movzwl	(%rdx), %r8d
	addq	$4, %rdx
	cmpl	%r8d, %eax
	je	.L4993
.L4779:
	cmpq	%rdx, %r9
	jne	.L4780
.L4777:
	movq	1456(%rsp), %rdx
	movl	%eax, %r10d
	cmpq	%rdx, %rsi
	jbe	.L4781
	movzbl	(%rdi,%rdx), %r8d
	cmpb	$9, %r8b
	je	.L4897
	cmpb	$32, %r8b
	jne	.L4782
.L4897:
	addq	$1, %rdx
	jmp	.L4785
	.p2align 4,,10
.L5000:
	movzbl	(%rdi,%rdx), %r8d
	leaq	1(%rdx), %r9
	cmpb	$32, %r8b
	je	.L4884
	cmpb	$9, %r8b
	jne	.L4999
.L4884:
	movq	%r9, %rdx
.L4785:
	cmpq	%rsi, %rdx
	jne	.L5000
	movl	48(%rbp), %r8d
	movq	%r15, %rcx
	movl	%r12d, 152(%rsp)
	movq	184(%rsp), %r15
	movq	%rdx, 1456(%rsp)
	movl	168(%rsp), %r12d
	testl	%r8d, %r8d
	jne	.L4993
	movl	152(%rsp), %eax
	leaq	416(%rsp), %rdi
	movw	%r10w, (%rdi,%rcx,4)
	movq	%rdi, 96(%rsp)
	movb	$0, 418(%rsp,%rcx,4)
	addl	$1, %eax
	movb	$0, 419(%rsp,%rcx,4)
	movl	%eax, 108(%rsp)
.L4873:
	movq	160(%rsp), %rdx
	movq	176(%rsp), %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L4993
	imulq	$126432, %r15, %rdx
	leaq	(%r14,%rdx), %rax
	movl	119284(%rax), %r11d
	testl	%r11d, %r11d
	je	.L4808
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%r14, %rax
	cmpq	$0, 34208(%rax)
	je	.L4808
	movl	34232(%rax), %esi
.L4809:
	cmpq	$268435456, %rsi
	ja	.L4993
	testq	%rsi, %rsi
	je	.L4810
	leaq	0(,%rsi,4), %rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	__imp_VirtualAlloc(%rip), %rdi
	movq	%rax, 168(%rsp)
	movl	$12288, %r8d
	movq	%rax, %rdx
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 136(%rsp)
	je	.L4993
	xorl	%r13d, %r13d
	xorl	%ecx, %ecx
	movq	%rbx, 184(%rsp)
	movq	%rax, %rbx
	movq	%rdi, 176(%rsp)
	movq	%r13, %rdi
	movq	%rsi, %r13
	movq	%rcx, %rsi
	jmp	.L4811
	.p2align 4,,10
.L5002:
	movl	119264(%rcx), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rax
	addq	%r14, %rax
	cmpq	$0, 34208(%rax)
	je	.L4814
	movq	34224(%rax), %rax
	movl	-8(%rax,%rdi,8), %eax
.L4815:
	movl	%eax, (%rbx,%rsi,4)
	addq	$1, %rsi
.L4813:
	cmpq	%rdi, %r13
	je	.L5001
.L4811:
	movq	%rdi, %rcx
	addq	$1, %rdi
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L4813
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	(%r14,%rax), %rcx
	movl	119284(%rcx), %r10d
	testl	%r10d, %r10d
	jne	.L5002
.L4814:
	movl	%edi, %eax
	jmp	.L4815
	.p2align 4,,10
.L4999:
	movq	%rdx, 1456(%rsp)
.L4782:
	movl	48(%rbp), %r8d
	testl	%r8d, %r8d
	je	.L5003
.L4980:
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
	je	.L4993
	cmpb	$124, (%rdi,%rdx)
	leaq	1(%rdx), %rax
	movq	%rax, 1456(%rsp)
	jne	.L4993
	imulq	$7902, %r15, %r13
	xorl	%r11d, %r11d
	leaq	288(%rsp), %r10
	movq	%r13, %r12
	movq	%r10, %r13
	movq	%r15, %r10
	movq	%rbx, %r15
	movq	%r11, %rbx
.L4798:
	movq	160(%rsp), %r9
	movq	%rsi, %r8
	movq	%rdi, %rdx
	movq	%r15, %rcx
	movq	%r10, 184(%rsp)
	call	hrdbf_sort_field
	movl	%ebx, %r8d
	testl	%eax, %eax
	je	.L4993
	cmpl	$64, %ebx
	je	.L4993
	movzwl	416(%rsp), %edx
	cmpl	%edx, %eax
	je	.L4993
	leal	-1(%rax), %edx
	leaq	4(%rdx,%r12), %rdx
	salq	$4, %rdx
	movzbl	11(%r14,%rdx), %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.L4993
	testl	%ebx, %ebx
	movq	184(%rsp), %r10
	je	.L4800
	movzwl	288(%rsp), %edx
	cmpl	%edx, %eax
	je	.L4993
	leal	-1(%rbx), %ecx
	leaq	2(%r13), %rdx
	addq	%rcx, %rcx
	addq	%rdx, %rcx
	jmp	.L4801
.L4802:
	movzwl	(%rdx), %r9d
	addq	$2, %rdx
	cmpl	%r9d, %eax
	je	.L4993
.L4801:
	cmpq	%rdx, %rcx
	jne	.L4802
.L4800:
	movw	%ax, 0(%r13,%rbx,2)
	movq	1456(%rsp), %rax
	addl	$1, %r8d
	cmpq	%rax, %rsi
	jbe	.L4803
	movzbl	(%rdi,%rax), %edx
	cmpb	$32, %dl
	je	.L4900
	cmpb	$9, %dl
	jne	.L4991
.L4900:
	addq	$1, %rax
	jmp	.L4807
.L5004:
	movzbl	(%rdi,%rax), %ecx
	leaq	1(%rax), %rdx
	cmpb	$32, %cl
	je	.L4889
	cmpb	$9, %cl
	jne	.L4876
.L4889:
	movq	%rdx, %rax
.L4807:
	cmpq	%rax, %rsi
	jne	.L5004
.L4983:
	movl	152(%rsp), %eax
	movq	%r15, %rbx
	movl	%r8d, %r12d
	movq	%r10, %r15
	addl	$1, %eax
	movl	%eax, 108(%rsp)
	jmp	.L4873
	.p2align 4,,10
.L4998:
	leaq	5(%rax), %rdx
	cmpq	$259, %rdx
	ja	.L4993
	movb	$46, 672(%rsp,%r11)
	movb	$100, 674(%rsp,%rax)
	movb	$98, 675(%rsp,%rax)
	movb	$102, 676(%rsp,%rax)
	jmp	.L4771
.L4808:
	imulq	$126432, %r15, %rax
	movl	16(%r14,%rax), %esi
	jmp	.L4809
.L5003:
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
.L4786:
	cmpq	%rdx, %rsi
	jbe	.L4795
	movzbl	(%rdi,%rdx), %r8d
	leaq	1(%rdx), %rcx
	cmpb	$47, %r8b
	jne	.L5005
	cmpq	%rcx, %rsi
	je	.L4993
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
	je	.L4898
	testb	%cl, %cl
	jne	.L4898
	cmpl	$67, %eax
	jne	.L4993
	testb	%r11b, %r11b
	jne	.L4993
	cmpb	$67, 11(%r15)
	jne	.L4993
	movl	$1, %r11d
.L4791:
	cmpq	%r8, %rsi
	jbe	.L4887
	movzbl	(%rdi,%r8), %eax
	cmpb	$9, %al
	je	.L4899
	cmpb	$32, %al
	jne	.L4887
.L4899:
	addq	$3, %rdx
	jmp	.L4794
	.p2align 4,,10
.L5006:
	movzbl	(%rdi,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmpb	$32, %al
	je	.L4888
	cmpb	$9, %al
	jne	.L4792
.L4888:
	movq	%rcx, %rdx
.L4794:
	cmpq	%rsi, %rdx
	jne	.L5006
.L4792:
	movl	$1, %ecx
	jmp	.L4786
	.p2align 4,,10
.L4898:
	testl	%r10d, %r10d
	jne	.L4993
	movl	%ecx, %r12d
	movl	$1, %r10d
	jmp	.L4791
.L4887:
	movq	%r8, %rdx
	jmp	.L4792
.L4810:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	__imp_VirtualAlloc(%rip), %rdi
	movl	$4, %edx
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 136(%rsp)
	je	.L4993
	movq	$0, 120(%rsp)
	imulq	$126432, %r15, %rax
	movq	$4, 168(%rsp)
	addq	%r14, %rax
	movzwl	32(%rax), %r8d
	movzwl	34(%rax), %ecx
.L4816:
	imulq	120(%rsp), %rcx
	movl	$4, %r9d
	leaq	1(%rcx,%r8), %rdx
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 144(%rsp)
	je	.L4992
	imulq	$126432, %r15, %rcx
	xorl	%eax, %eax
	movq	144(%rsp), %r8
	addq	%r14, %rcx
	cmpw	$0, 32(%rcx)
	movq	%rcx, %rdx
	je	.L4822
	.p2align 4,,10
.L4819:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r8,%rax)
	movzwl	32(%rdx), %ecx
	addq	$1, %rax
	cmpq	%rax, %rcx
	ja	.L4819
.L4822:
	movq	144(%rsp), %rax
	movl	48(%rbp), %r9d
	movb	$0, 28(%rax)
	imulq	$126432, %r15, %rax
	testl	%r9d, %r9d
	leaq	(%r14,%rax), %rdx
	movzwl	32(%rdx), %eax
	movq	%rax, 112(%rsp)
	je	.L5007
	cmpq	$0, 120(%rsp)
	je	.L4891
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
.L4841:
	movl	128(%rsp), %r8d
	movq	136(%rsp), %rax
	movq	152(%rsp), %rsi
	testl	%r8d, %r8d
	movl	(%rax,%rsi,4), %ebx
	jne	.L5008
	movl	204(%rsp), %r11d
	testl	%r11d, %r11d
	je	.L4879
	movzwl	34(%r13), %eax
.L4868:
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
	jbe	.L4831
	.p2align 4,,10
.L4828:
	movzbl	1(%r9,%rax), %edx
	movb	%dl, 1(%r8,%rax)
	movzwl	34(%r13), %ecx
	addq	$1, %rax
	leal	1(%rax), %edx
	cmpl	%edx, %ecx
	ja	.L4828
.L4831:
	movl	176(%rsp), %ecx
	movq	%rdi, %rax
	movl	204(%rsp), %edx
	testl	%ecx, %ecx
	je	.L5009
	movq	88(%rsp), %rcx
	.p2align 4,,10
.L4829:
	movq	$0, (%rax)
	addq	$8, %rax
	cmpq	%rax, %rcx
	jne	.L4829
	testl	%edx, %edx
	je	.L4879
	movl	%ebx, 128(%rsp)
.L4840:
	leaq	208(%rsp), %rax
	movq	24(%r13), %r12
	xorl	%esi, %esi
	leaq	288(%rsp), %r15
	movq	%rax, 184(%rsp)
	jmp	.L4837
	.p2align 4,,10
.L5010:
	movabsq	$9223372036854775807, %rcx
	subq	%rax, %rcx
	cmpq	%rdx, %rcx
	jl	.L4879
.L4836:
	addq	%rdx, %rax
	movq	%rax, (%rdi,%rsi,8)
	addq	$1, %rsi
	cmpl	%esi, 176(%rsp)
	jbe	.L4838
.L4837:
	movzwl	(%r15,%rsi,2), %edx
	movq	%rbx, 24(%r13)
	movq	184(%rsp), %r8
	movq	168(%rsp), %rcx
	call	hrdbf_get
	movq	%r12, 24(%r13)
	testl	%eax, %eax
	jne	.L4879
	movq	224(%rsp), %rax
	movq	(%rdi,%rsi,8), %rdx
	testq	%rax, %rax
	jg	.L5010
	je	.L4836
	movabsq	$-9223372036854775808, %rcx
	subq	%rax, %rcx
	cmpq	%rdx, %rcx
	jle	.L4836
	.p2align 4,,10
.L4879:
	movq	144(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	jmp	.L4992
.L5009:
	testl	%edx, %edx
	je	.L4879
	movl	%ebx, 128(%rsp)
.L4838:
	addq	$1, 152(%rsp)
	movq	152(%rsp), %rax
	cmpq	120(%rsp), %rax
	jne	.L4841
	cmpl	$0, 128(%rsp)
	movl	176(%rsp), %r12d
	movq	168(%rsp), %rbx
	movq	72(%rsp), %r15
	jne	.L5011
.L4823:
	movq	112(%rsp), %rax
	movq	144(%rsp), %rdi
	movl	80(%rsp), %edx
	leaq	1(%rax), %rbx
	movb	$26, (%rdi,%rax)
	movq	%rdi, %rcx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.L4879
	movq	144(%rsp), %rdx
	leaq	hrdbf_maintenance_view(%rip), %rcx
	xorl	%r9d, %r9d
	movq	%rbx, %r8
	movq	$0, 32(%rsp)
	call	hrdbf_open_memo
	testl	%eax, %eax
	jne	.L4879
	movq	144(%rsp), %rdi
	movl	%ebx, %r8d
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	160(%rsp), %rcx
	movq	$0, 8+hrdbf_maintenance_view(%rip)
	movl	$0, 16+hrdbf_maintenance_view(%rip)
	movq	$0, 24+hrdbf_maintenance_view(%rip)
	movq	%rdi, %rdx
	movq	$0, 48+hrdbf_maintenance_view(%rip)
	movq	$0, 56+hrdbf_maintenance_view(%rip)
	movl	$16842752, 36+hrdbf_maintenance_view(%rip)
	movb	$0, 40+hrdbf_maintenance_view(%rip)
	call	hrdbfw_create_new
	movq	%rdi, %rcx
	movl	%eax, %ebx
	call	hrdbf_transfer_release.isra.61
.L4881:
	xorl	%eax, %eax
	cmpl	$1, %ebx
	sete	%al
.L4865:
	movq	136(%rsp), %rcx
	movq	%rax, 184(%rsp)
	call	hrdbf_transfer_release.isra.61
	testl	%ebx, %ebx
	movq	184(%rsp), %rax
	jns	.L4763
	leaq	.LC186(%rip), %rcx
	call	hrdbf_app_write
	movq	184(%rsp), %rax
	jmp	.L4763
.L5008:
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
	je	.L5012
	movl	204(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L4879
	movq	144(%rsp), %rcx
	movq	%rdi, 32(%rsp)
	leaq	288(%rsp), %r8
	movq	112(%rsp), %rsi
	movl	176(%rsp), %r9d
	movq	168(%rsp), %rdx
	addq	%rsi, %rcx
	call	hrdbf_total_store
	testl	%eax, %eax
	je	.L4879
	movzwl	34(%r13), %eax
	addl	$1, 80(%rsp)
	addq	%rax, %rsi
	movq	%rsi, 112(%rsp)
	jmp	.L4868
.L5012:
	movl	204(%rsp), %eax
	testl	%eax, %eax
	je	.L4879
	movl	176(%rsp), %r15d
	testl	%r15d, %r15d
	jne	.L4840
	jmp	.L4838
	.p2align 4,,10
.L5005:
	movq	144(%rsp), %r15
	movb	%r12b, 144(%rsp)
	movl	136(%rsp), %eax
	movb	%r12b, 2(%r13,%r15,4)
	movw	%ax, 0(%r13,%r15,4)
	movb	%r11b, 3(%r13,%r15,4)
	.p2align 4,,10
.L4875:
	addq	$1, %r15
	cmpb	$44, %r8b
	movq	%rcx, 1456(%rsp)
	je	.L4799
	jmp	.L4993
.L4781:
	movl	48(%rbp), %ecx
	testl	%ecx, %ecx
	jne	.L4980
	movb	$0, 144(%rsp)
	xorl	%r11d, %r11d
.L4878:
	movw	%ax, 0(%r13,%r15,4)
	movzbl	144(%rsp), %eax
	cmpq	%rdx, %rsi
	leal	1(%r12), %ecx
	movb	%r11b, 3(%r13,%r15,4)
	movb	%al, 2(%r13,%r15,4)
	je	.L5013
	movzbl	(%rdi,%rdx), %r8d
	leaq	1(%rdx), %rcx
	jmp	.L4875
.L5007:
	movq	136(%rsp), %rsi
	movq	$0, 152(%rsp)
	cmpq	$1, 120(%rsp)
	movq	%rsi, 128(%rsp)
	ja	.L5014
.L4845:
	imulq	$126432, %r15, %r8
	movq	112(%rsp), %rsi
	xorl	%edx, %edx
	addq	%r14, %r8
.L4858:
	movq	144(%rsp), %rax
	cmpq	120(%rsp), %rdx
	leaq	(%rax,%rsi), %r11
	je	.L5015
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
	jbe	.L4859
	leaq	(%r10,%r9), %rbx
	xorl	%eax, %eax
.L4860:
	movzbl	1(%rbx,%rax), %ecx
	movb	%cl, 1(%r11,%rax)
	movzwl	34(%r8), %r10d
	addq	$1, %rax
	leal	1(%rax), %r9d
	cmpl	%r9d, %r10d
	movq	%r10, %rcx
	ja	.L4860
.L4859:
	addq	%rcx, %rsi
	addq	$1, %rdx
	jmp	.L4858
.L5014:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	168(%rsp), %rdx
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 152(%rsp)
	je	.L4879
	movq	%rax, 128(%rsp)
	leaq	204(%rsp), %rax
	movq	%r15, 48(%rsp)
	movq	%rsi, %r15
	movq	$1, 88(%rsp)
	movq	%rax, 80(%rsp)
	movq	%rbx, 72(%rsp)
.L4847:
	movq	88(%rsp), %rax
	xorl	%edi, %edi
	movq	%r15, %r10
	addq	%rax, %rax
	movq	%rax, 56(%rsp)
.L4849:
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
	jnb	.L4857
	movq	%r15, 184(%rsp)
	movq	128(%rsp), %r11
	movq	%r10, %r15
	jmp	.L4856
	.p2align 4,,10
.L5018:
	cmpq	%rdi, 184(%rsp)
	leaq	(%r15,%rsi,4), %r13
	movl	0(%r13), %r8d
	ja	.L5016
.L4853:
	addq	$1, %rsi
	movl	%r8d, -4(%r11,%rbx,4)
.L4854:
	movl	204(%rsp), %r13d
	testl	%r13d, %r13d
	je	.L4855
	leaq	1(%rbx), %rax
	cmpq	%r12, %rbx
	jnb	.L5017
	movq	%rax, %rbx
.L4856:
	leaq	(%r15,%rdi,4), %r10
	cmpq	%r12, %rsi
	jne	.L5018
.L4852:
	movl	(%r10), %eax
	addq	$1, %rdi
	movl	%eax, -4(%r11,%rbx,4)
	jmp	.L4854
.L5016:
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
	jle	.L4852
	movl	0(%r13), %r8d
	jmp	.L4853
.L5017:
	movq	%r15, %r10
.L4857:
	movq	64(%rsp), %rdi
	cmpq	120(%rsp), %rdi
	jb	.L4849
	movq	56(%rsp), %rax
	movq	120(%rsp), %rdi
	movq	%rax, 88(%rsp)
	cmpq	%rdi, %rax
	jnb	.L4988
	movq	128(%rsp), %r15
	movq	%r10, 128(%rsp)
	jmp	.L4847
.L4855:
	movq	144(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	movq	152(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	jmp	.L4992
.L4803:
	je	.L4983
.L4991:
	leaq	1(%rax), %rdx
.L4876:
	addq	$1, %rbx
	cmpb	$44, (%rdi,%rax)
	movq	%rdx, 1456(%rsp)
	je	.L4798
	jmp	.L4993
.L5015:
	movb	$26, (%r11)
	movq	%rax, %rcx
	movq	%rsi, 112(%rsp)
	call	hrdbf_file_stamp
	testl	%eax, %eax
	je	.L5019
.L4863:
	movq	144(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	movq	152(%rsp), %rax
	testq	%rax, %rax
	je	.L4992
	movq	%rax, %rcx
	call	hrdbf_transfer_release.isra.61
	movq	136(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	xorl	%eax, %eax
	jmp	.L4763
.L5011:
	movq	112(%rsp), %rsi
	movq	%rdi, 32(%rsp)
	movl	%r12d, %r9d
	movq	%rbx, %rdx
	movq	144(%rsp), %rcx
	leaq	288(%rsp), %r8
	addq	%rsi, %rcx
	call	hrdbf_total_store
	testl	%eax, %eax
	je	.L4879
	addl	$1, 80(%rsp)
	imulq	$126432, %r15, %rax
	movzwl	34(%r14,%rax), %eax
	addq	%rax, %rsi
	movq	%rsi, 112(%rsp)
	jmp	.L4823
.L4891:
	movl	$0, 80(%rsp)
	jmp	.L4823
.L4988:
	movq	48(%rsp), %r15
	jmp	.L4845
.L4795:
	testb	%cl, %cl
	movq	144(%rsp), %r15
	movb	%r12b, 144(%rsp)
	movl	136(%rsp), %eax
	movl	128(%rsp), %r12d
	je	.L4878
	movq	%rdx, 1456(%rsp)
	jmp	.L4878
.L5013:
	movl	168(%rsp), %r12d
	movl	%ecx, 108(%rsp)
	movq	184(%rsp), %r15
	movq	%r13, 96(%rsp)
	jmp	.L4873
.L5019:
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
	jne	.L4863
	movq	160(%rsp), %rcx
	movl	%ebx, %r8d
	movq	%rdi, %rdx
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, 8+hrdbf_maintenance_view(%rip)
	movl	$0, 16+hrdbf_maintenance_view(%rip)
	movq	$0, 24+hrdbf_maintenance_view(%rip)
	movq	$0, 48+hrdbf_maintenance_view(%rip)
	movq	$0, 56+hrdbf_maintenance_view(%rip)
	movl	$16842752, 36+hrdbf_maintenance_view(%rip)
	movb	$0, 40+hrdbf_maintenance_view(%rip)
	call	hrdbfw_create_new
	movq	%rdi, %rcx
	movl	%eax, %ebx
	call	hrdbf_transfer_release.isra.61
	cmpq	$0, 152(%rsp)
	je	.L4881
	movq	152(%rsp), %rcx
	xorl	%eax, %eax
	cmpl	$1, %ebx
	sete	%al
	movq	%rax, 184(%rsp)
	call	hrdbf_transfer_release.isra.61
	movq	184(%rsp), %rax
	jmp	.L4865
	.p2align 4,,15
	.globl	hrntx_filter_compile
	.def	hrntx_filter_compile;	.scl	2;	.type	32;	.endef
hrntx_filter_compile:
	testq	%r9, %r9
	movl	$0, 44(%rcx)
	movl	$1, %eax
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	je	.L5040
	cmpq	$200, %r9
	ja	.L5029
	testq	%r8, %r8
	je	.L5029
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
	call	cxand
	testl	%eax, %eax
	je	.L5024
	movq	%r12, %rcx
	call	cxor.part.56
	testl	%eax, %eax
	je	.L5024
	movq	48(%rsp), %rax
	movq	40(%rsp), %r8
	cmpq	%r8, %rax
	jnb	.L5025
	movq	32(%rsp), %r9
	movzbl	(%r9,%rax), %edx
	cmpb	$9, %dl
	je	.L5031
	cmpb	$32, %dl
	jne	.L5025
.L5031:
	addq	$1, %rax
	jmp	.L5027
	.p2align 4,,10
.L5043:
	movzbl	(%r9,%rax), %edx
	leaq	1(%rax), %rcx
	cmpb	$32, %dl
	je	.L5030
	cmpb	$9, %dl
	jne	.L5025
.L5030:
	movq	%rcx, %rax
.L5027:
	cmpq	%rax, %r8
	movq	%rax, 48(%rsp)
	jne	.L5043
.L5025:
	cmpq	%rax, %rsi
	jne	.L5024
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
.L5029:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L5024:
	leaq	-32(%rbp), %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.L5040:
	ret
	.p2align 4,,15
	.globl	hrntx_key_compile
	.def	hrntx_key_compile;	.scl	2;	.type	32;	.endef
hrntx_key_compile:
	movq	$0, 136(%rcx)
	xorl	%eax, %eax
	movw	%ax, 28(%rcx)
	leaq	-1(%r9), %rax
	cmpq	$199, %rax
	movq	$0, 144(%rcx)
	ja	.L5053
	testq	%r8, %r8
	jne	.L5068
.L5053:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L5068:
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
	jmp	.L5067
	.p2align 4,,10
.L5046:
	movl	$43, %edx
	movq	%rbx, %rcx
	call	nxkchar
	testl	%eax, %eax
	je	.L5069
	cmpb	$2, 156(%rsi)
	ja	.L5048
.L5067:
	movq	%rbx, %rcx
	call	nxkcomponent
	testl	%eax, %eax
	jne	.L5046
.L5048:
	xorl	%eax, %eax
.L5044:
	leaq	-32(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.L5069:
	movq	48(%rsp), %rax
	movq	40(%rsp), %r8
	cmpq	%rax, %r8
	jbe	.L5050
	movq	32(%rsp), %r9
	movzbl	(%r9,%rax), %edx
	cmpb	$32, %dl
	je	.L5055
	cmpb	$9, %dl
	jne	.L5050
.L5055:
	addq	$1, %rax
	jmp	.L5052
	.p2align 4,,10
.L5070:
	movzbl	(%r9,%rax), %edx
	leaq	1(%rax), %rcx
	cmpb	$32, %dl
	je	.L5054
	cmpb	$9, %dl
	jne	.L5050
.L5054:
	movq	%rcx, %rax
.L5052:
	cmpq	%rax, %r8
	movq	%rax, 48(%rsp)
	jne	.L5070
.L5050:
	cmpq	%rax, %rdi
	jne	.L5048
	cmpw	$0, 28(%rsi)
	je	.L5048
	movq	%r12, 136(%rsi)
	movl	$1, %eax
	movl	%edi, 144(%rsi)
	movl	$8, 128(%rsi)
	jmp	.L5044
	.p2align 4,,15
	.def	nxshape;	.scl	3;	.type	32;	.endef
nxshape:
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
	ja	.L5089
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
	jbe	.L5073
	movl	%ecx, %edx
	salq	$4, %rdx
	addq	%rdx, %rbx
	movzbl	75(%rbx), %edx
	movzbl	76(%rbx), %r9d
	cmpl	$78, %edx
	movl	%r9d, %r8d
	je	.L5090
	cmpl	$64, %edx
	je	.L5082
	cmpl	$84, %edx
	je	.L5082
	xorl	%eax, %eax
	cmpl	$68, %edx
	je	.L5091
	cmpl	$67, %edx
	jne	.L5071
	xorl	%eax, %eax
	testl	%r9d, %r9d
	setne	%al
	jmp	.L5078
	.p2align 4,,10
.L5082:
	movl	$1, %eax
	movl	$17, %r8d
.L5078:
	movw	%cx, 30(%rsi)
	movw	%r8w, 28(%rsi)
.L5071:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L5089:
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	movl	$0, 128(%rcx)
.L5073:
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
.L5090:
	xorl	%eax, %eax
	cmpl	$16, %r9d
	ja	.L5071
	movzbl	77(%rbx), %edx
	testb	%dl, %dl
	je	.L5077
	addl	$2, %edx
	cmpl	%r9d, %edx
	ja	.L5071
.L5077:
	movl	$7, 128(%rsi)
	xorl	%eax, %eax
	testl	%r9d, %r9d
	setne	%al
	jmp	.L5078
	.p2align 4,,10
.L5091:
	cmpl	$8, %r9d
	jne	.L5071
	movl	$1, %eax
	movl	$8, %r8d
	jmp	.L5078
	.p2align 4,,15
	.def	cxshape;	.scl	3;	.type	32;	.endef
cxshape:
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
	ja	.L5102
	movq	%rbp, %rdx
	movq	%r9, %r8
	movq	%rsi, %rcx
	call	hrntx_find_field.part.54
	movzwl	36(%rsi), %edx
	movq	$0, 136(%rbx)
	movq	$0, 144(%rbx)
	movl	$0, 128(%rbx)
	cmpl	%eax, %edx
	jbe	.L5094
	movw	%ax, 30(%rbx)
	movl	%eax, %eax
	salq	$4, %rax
	addq	%rax, %rsi
	movzbl	75(%rsi), %edx
	cmpb	$67, %dl
	je	.L5103
	xorl	%eax, %eax
	cmpb	$78, %dl
	je	.L5104
	cmpb	$68, %dl
	je	.L5105
.L5092:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L5104:
	cmpb	$16, 76(%rsi)
	ja	.L5092
	movl	$8, %edx
	movl	$1, %eax
	movl	$2, 128(%rbx)
	movw	%dx, 28(%rbx)
	jmp	.L5092
	.p2align 4,,10
.L5102:
	movq	$0, 136(%rcx)
	movq	$0, 144(%rcx)
	movl	$0, 128(%rcx)
.L5094:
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
.L5103:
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
.L5105:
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
	.def	hrntx_key_encode;	.scl	2;	.type	32;	.endef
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
	je	.L5106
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
	ja	.L5120
	leaq	155(%rcx), %r11
	xorl	%r8d, %r8d
	xorl	%ebp, %ebp
	.p2align 4,,10
.L5109:
	xorl	%r10d, %r10d
	cmpb	$0, (%r11)
	jne	.L5110
	jmp	.L5111
	.p2align 4,,10
.L5116:
	cmpb	$2, %bl
	jne	.L5118
	leal	32(%rax), %ebx
	subl	$65, %esi
	cmpl	$26, %esi
	cmovb	%ebx, %eax
.L5118:
	movb	%al, (%r9,%r8)
	movzbl	(%r11), %eax
	addq	$1, %r10
	leal	1(%r8), %ebx
	movl	%ebx, %r8d
	cmpl	%r10d, %eax
	jbe	.L5111
.L5110:
	movzbl	1(%r11), %ebx
	movzbl	(%rdi,%r10), %esi
	cmpb	$1, %bl
	movl	%esi, %eax
	jne	.L5116
	leal	-97(%rsi), %esi
	leal	-32(%rax), %ebx
	cmpb	$26, %sil
	cmovb	%ebx, %eax
	jmp	.L5118
	.p2align 4,,10
.L5111:
	addl	$1, %ebp
	cmpl	%ebp, 148(%rcx)
	jbe	.L5106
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
	jbe	.L5109
.L5108:
	subl	$3, %eax
	cmpl	$2, %eax
	ja	.L5106
	leaq	0(%rbp,%rbp,2), %rdx
	movzbl	155(%rcx,%rdx,2), %r8d
	testq	%r8, %r8
	je	.L5106
	movzbl	(%rdi), %ecx
	leaq	hrdbf_es1_ranks(%rip), %rdx
	salq	$8, %rax
	addq	%rdx, %rax
	movzbl	(%rax,%rcx), %ecx
	cmpb	$-1, %cl
	je	.L5106
	xorl	%edx, %edx
	jmp	.L5113
	.p2align 4,,10
.L5115:
	movzbl	(%rdi,%rdx), %ecx
	movzbl	(%rax,%rcx), %ecx
	cmpb	$-1, %cl
	je	.L5106
.L5113:
	testq	%r9, %r9
	je	.L5114
	movb	%cl, (%r9,%rdx)
.L5114:
	addq	$1, %rdx
	cmpq	%rdx, %r8
	jne	.L5115
.L5106:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.L5120:
	xorl	%ebp, %ebp
	jmp	.L5108
	.p2align 4,,15
	.def	nxrecord_key;	.scl	3;	.type	32;	.endef
nxrecord_key:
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
	je	.L5148
	movzbl	75(%rax), %eax
	cmpb	$78, %al
	je	.L5149
	cmpb	$64, %al
	je	.L5141
	cmpb	$84, %al
	je	.L5141
	xorl	%eax, %eax
	cmpw	$0, 28(%rcx)
	je	.L5137
	.p2align 4,,10
.L5142:
	movzbl	(%r10,%rax), %edx
	movb	%dl, (%r9,%rax)
	movzwl	28(%rcx), %edx
	addq	$1, %rax
	cmpl	%eax, %edx
	ja	.L5142
.L5137:
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L5141:
	movl	4(%r10), %edx
	movq	%r9, %r8
	movl	(%r10), %ecx
	call	hrntx_ts_key
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L5148:
	call	hrntx_key_encode
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
.L5149:
	leaq	4(%r11), %rcx
	addq	$32, %rsp
	movq	%r9, %r8
	popq	%rbx
	salq	$4, %rcx
	leaq	(%rdx,%rcx), %rcx
	movq	%r10, %rdx
	jmp	nxnum_record
	.p2align 4,,15
	.def	nxvisit;	.scl	3;	.type	32;	.endef
nxvisit:
	cmpl	$63, %r8d
	ja	.L5226
	testl	%edx, %edx
	je	.L5226
	testl	$1023, %edx
	jne	.L5226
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
	ja	.L5154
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
	jne	.L5154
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
	jb	.L5154
	testw	%r12w, %r12w
	jne	.L5190
	testl	%r8d, %r8d
	je	.L5190
	.p2align 4,,10
.L5154:
	movl	$1, %eax
.L5150:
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
.L5226:
	movl	$1, %eax
	ret
	.p2align 4,,10
.L5190:
	leal	4(%rax,%rax), %eax
	xorl	%edi, %edi
	movl	%eax, 104(%rsp)
	leaq	4(%r13), %rax
	movq	%rax, 96(%rsp)
.L5159:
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
	jl	.L5154
	movzwl	34(%rbx), %ecx
	movzwl	%ax, %eax
	addq	%rcx, %rax
	movq	%rcx, %r9
	cmpq	$1024, %rax
	ja	.L5154
	testw	%di, %di
	je	.L5156
	movq	96(%rsp), %rsi
	leal	-1(%rdi), %eax
	leaq	2(%r13), %rcx
	movzwl	%ax, %eax
	leaq	(%rsi,%rax,2), %r11
	leal	(%r10,%r9), %esi
	.p2align 4,,10
.L5158:
	movzbl	1(%rcx), %eax
	sall	$8, %eax
	movl	%eax, %r15d
	movzbl	(%rcx), %eax
	orl	%r15d, %eax
	movzwl	%ax, %eax
	leal	(%rax,%r9), %r15d
	cmpl	%r15d, %r10d
	jge	.L5157
	cmpl	%esi, %eax
	jl	.L5154
.L5157:
	addq	$2, %rcx
	cmpq	%r11, %rcx
	jne	.L5158
.L5156:
	addl	$1, %edi
	cmpw	%r12w, %di
	jbe	.L5159
	movzbl	3(%r13), %eax
	sall	$8, %eax
	movl	%eax, %ecx
	movzbl	2(%r13), %eax
	orl	%ecx, %eax
	movzwl	%ax, %eax
	movl	0(%r13,%rax), %eax
	testl	%eax, %eax
	movl	%eax, 96(%rsp)
	jne	.L5160
	movl	40(%rbx), %eax
	testl	%eax, %eax
	js	.L5231
	cmpl	%r8d, %eax
	jne	.L5154
.L5160:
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
.L5172:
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
	jne	.L5154
	movl	96(%rsp), %eax
	testl	%eax, %eax
	jne	.L5162
.L5164:
	movq	88(%rsp), %rdi
	cmpq	%rdi, 104(%rsp)
	je	.L5188
	movl	4(%r13,%rsi), %esi
	testl	%esi, %esi
	je	.L5167
	movq	8(%r15), %rax
	movl	16(%rax), %eax
	cmpl	%esi, %eax
	jb	.L5167
	cmpl	36(%r15), %eax
	jbe	.L5167
	leal	-1(%rsi), %eax
	movl	$1, %edx
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	24(%r15), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.L5167
	orl	%ecx, %edx
	movl	%esi, %r8d
	movb	%dl, (%rax)
	movq	8(%r15), %rdx
	movq	(%r15), %rcx
	call	hrntx_filter_match
	cmpl	$1, %eax
	movl	%eax, %edi
	jne	.L5167
	movq	8(%r15), %rdx
	movq	%rbx, %r9
	movl	%esi, %r8d
	movq	(%r15), %rcx
	call	nxrecord_key
	testl	%eax, %eax
	je	.L5167
	movl	56(%rsp), %eax
	movzwl	%r12w, %r12d
	movq	(%r15), %r8
	leal	8(%rax,%r12), %eax
	movl	%eax, %edx
	movzwl	28(%r8), %eax
	movl	%edx, 52(%rsp)
	movq	%rdx, 72(%rsp)
	testq	%rax, %rax
	je	.L5168
	leaq	(%r14,%rdx), %rcx
	movzbl	(%rcx), %edx
	cmpb	%dl, 112(%rsp)
	jne	.L5167
	xorl	%edx, %edx
	jmp	.L5169
	.p2align 4,,10
.L5170:
	movzbl	(%rbx,%rdx), %r11d
	cmpb	%r11b, (%rcx,%rdx)
	jne	.L5167
.L5169:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L5170
.L5168:
	movl	36(%r15), %edx
	testl	%edx, %edx
	jne	.L5171
	movq	16(%r8), %r12
.L5182:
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
	jne	.L5172
.L5188:
	xorl	%eax, %eax
	jmp	.L5150
	.p2align 4,,10
.L5167:
	movl	$4, %eax
	jmp	.L5150
.L5162:
	movl	60(%rsp), %r8d
	movq	%r15, %rcx
	call	nxvisit
	testl	%eax, %eax
	je	.L5164
	jmp	.L5150
	.p2align 4,,10
.L5231:
	movl	%r8d, 40(%rbx)
	jmp	.L5160
.L5171:
	movq	16(%r8), %r12
	leal	-1(%rdx), %ecx
	testq	%rax, %rax
	leaq	(%r12,%rcx,8), %rcx
	movl	(%rcx), %r11d
	movl	4(%rcx), %r9d
	movl	%r11d, 80(%rsp)
	je	.L5173
	movq	72(%rsp), %rcx
	movzbl	(%r14,%r9), %r11d
	movzbl	(%r14,%rcx), %r10d
	cmpb	%r11b, %r10b
	jne	.L5174
	leaq	1(%r14,%r9), %rcx
	addq	%r14, %rax
	addq	%r9, %rax
	movq	%rax, 40(%rsp)
	jmp	.L5176
.L5178:
	movq	72(%rsp), %rax
	addq	$1, %rcx
	movzbl	-1(%rcx), %r11d
	movq	%rcx, %r10
	subq	%r9, %r10
	movzbl	-1(%r10,%rax), %r10d
	cmpb	%r10b, %r11b
	jne	.L5174
.L5176:
	cmpq	40(%rsp), %rcx
	jne	.L5178
.L5173:
	cmpl	$0, 36(%r8)
	jne	.L5167
	xorl	%edi, %edi
	cmpl	$0, 44(%r15)
	jle	.L5187
.L5186:
	andb	$1, %dil
	jne	.L5182
.L5230:
	cmpl	80(%rsp), %esi
	ja	.L5182
	jmp	.L5154
.L5174:
	cmpb	%r10b, %r11b
	movl	$-1, %eax
	cmovb	%eax, %edi
	cmpl	$0, 44(%r15)
	jns	.L5185
	xorl	%eax, %eax
	testl	%edi, %edi
	setg	%al
	movl	%eax, 44(%r15)
.L5185:
	cmpl	$0, 44(%r15)
	jle	.L5180
	cmpl	$-1, %edi
	jne	.L5186
	jmp	.L5154
.L5180:
	cmpl	$1, %edi
	je	.L5154
.L5187:
	testl	%edi, %edi
	je	.L5230
	jmp	.L5182
	.p2align 4,,15
	.def	cxencode;	.scl	3;	.type	32;	.endef
cxencode:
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
	je	.L5279
	cmpl	$2, %r11d
	je	.L5280
	cmpl	$3, %r11d
	je	.L5244
	xorl	%edx, %edx
	cmpw	$0, 28(%rcx)
	je	.L5281
	.p2align 4,,10
.L5245:
	movzbl	(%rax,%rdx), %r8d
	movb	%r8b, (%r9,%rdx)
	movzwl	28(%rcx), %r8d
	addq	$1, %rdx
	cmpl	%edx, %r8d
	ja	.L5245
	ret
	.p2align 4,,10
.L5281:
	ret
	.p2align 4,,10
.L5280:
	movzbl	76(%r10), %edx
	testl	%edx, %edx
	je	.L5275
	subl	$1, %edx
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	movsd	.LC187(%rip), %xmm3
	leaq	1(%rax,%rdx), %rcx
	pxor	%xmm4, %xmm4
	pxor	%xmm0, %xmm0
	movsd	.LC1(%rip), %xmm2
	jmp	.L5237
	.p2align 4,,10
.L5283:
	cmpl	$46, %edx
	je	.L5257
	subl	$48, %edx
	cmpl	$9, %edx
	ja	.L5236
	movapd	%xmm0, %xmm1
	pxor	%xmm0, %xmm0
	testl	%r10d, %r10d
	mulsd	%xmm2, %xmm1
	cvtsi2sd	%edx, %xmm0
	addsd	%xmm1, %xmm0
	je	.L5236
	mulsd	%xmm2, %xmm3
	.p2align 4,,10
.L5236:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L5282
.L5237:
	movzbl	(%rax), %edx
	cmpl	$45, %edx
	jne	.L5283
	addq	$1, %rax
	movl	$1, %r8d
	cmpq	%rax, %rcx
	jne	.L5237
.L5282:
	testl	%r8d, %r8d
	je	.L5238
	xorpd	.LC188(%rip), %xmm0
.L5238:
	divsd	%xmm3, %xmm0
	ucomisd	%xmm4, %xmm0
	jp	.L5261
	je	.L5275
.L5261:
	movq	%xmm0, %rax
	movq	%xmm0, %rdx
	testq	%rax, %rax
	notq	%rdx
	jns	.L5284
.L5241:
	movl	$56, %ecx
	.p2align 4,,10
.L5242:
	movq	%rdx, %rax
	addq	$1, %r9
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r9)
	cmpl	$-8, %ecx
	jne	.L5242
	ret
	.p2align 4,,10
.L5257:
	movl	$1, %r10d
	jmp	.L5236
	.p2align 4,,10
.L5244:
	pushq	%rbp
	leaq	8(%rax), %r10
	xorl	%ecx, %ecx
	movq	%rsp, %rbp
	pushq	%rbx
	andq	$-16, %rsp
	subq	$32, %rsp
	.p2align 4,,10
.L5248:
	movzbl	(%rax), %edx
	leal	-48(%rdx), %r8d
	cmpb	$9, %r8b
	ja	.L5247
	leal	(%rcx,%rcx,4), %ecx
	leal	-48(%rdx,%rcx,2), %ecx
.L5247:
	addq	$1, %rax
	cmpq	%r10, %rax
	jne	.L5248
	movq	%r9, %rbx
	call	cxjulian
	movabsq	$-9223372036854775808, %rdx
	testl	%eax, %eax
	je	.L5253
	movl	%eax, %eax
	pxor	%xmm5, %xmm5
	cvtsi2sdq	%rax, %xmm5
	movq	%xmm5, %rax
	movq	%xmm5, %rdx
	testq	%rax, %rax
	notq	%rdx
	jns	.L5285
.L5253:
	movq	%rbx, %r9
	movl	$56, %ecx
	.p2align 4,,10
.L5254:
	movq	%rdx, %rax
	addq	$1, %r9
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r9)
	cmpl	$-8, %ecx
	jne	.L5254
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L5279:
	jmp	hrntx_key_encode
	.p2align 4,,10
.L5275:
	movabsq	$-9223372036854775808, %rdx
	jmp	.L5241
.L5284:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.L5241
.L5285:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.L5253
	.p2align 4,,15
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
	subq	$672, %rsp
	cmpl	$64, %r8d
	movq	$512, 120(%rsp)
	je	.L5289
	cmpl	$1023, %edx
	ja	.L5352
.L5289:
	movl	$1, %eax
.L5286:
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
.L5352:
	testl	$511, %edx
	jne	.L5289
	movq	8(%rcx), %rax
	movl	%edx, %esi
	movq	%rcx, %rbx
	subq	$512, %rax
	cmpq	%rsi, %rax
	jb	.L5289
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
	jne	.L5289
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
	je	.L5290
	addl	$2, %r9d
	cmpl	%ecx, %r9d
	jne	.L5289
.L5290:
	movl	%r8d, %ecx
	movl	4(%rsi), %r10d
	leaq	(%rbx,%rcx,4), %rcx
	movl	64(%rcx), %r9d
	testl	%r9d, %r9d
	je	.L5353
	cmpl	%r10d, %r9d
	jne	.L5289
	cmpl	%edx, 320(%rcx)
	jne	.L5289
.L5319:
	movl	8(%rsi), %r9d
	cmpl	$-1, %r9d
	je	.L5294
	cmpl	$1023, %r9d
	jbe	.L5289
	testl	$511, %r9d
	jne	.L5289
	movq	8(%rbx), %rdi
	movl	%r9d, %r11d
	leaq	-512(%rdi), %r10
	cmpq	%r10, %r11
	ja	.L5289
.L5294:
	movzbl	3(%rsi), %edi
	sall	$8, %edi
	movl	%edi, %r10d
	movzbl	2(%rsi), %edi
	movl	%edx, 64(%rcx)
	movl	%r9d, 320(%rcx)
	orl	%r10d, %edi
	testb	$2, %al
	movzwl	%di, %r15d
	je	.L5295
	movl	60(%rbx), %eax
	testl	%eax, %eax
	js	.L5354
	cmpl	%r8d, %eax
	jne	.L5289
.L5297:
	movq	24(%rbx), %rax
	leaq	128(%rsp), %r8
	movq	%rsi, %rcx
	movq	%r8, 96(%rsp)
	movzwl	28(%rax), %edx
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L5286
	testw	%di, %di
	je	.L5313
	leaq	116(%rsp), %rax
	movq	24(%rbx), %r9
	movl	$0, 108(%rsp)
	movq	%rax, 80(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 72(%rsp)
	leaq	416(%rsp), %rax
	leaq	160(%rsp), %r14
	movq	%rax, 88(%rsp)
.L5298:
	movq	80(%rsp), %rax
	movq	%rsi, %rcx
	movzwl	28(%r9), %r9d
	movq	%r14, 32(%rsp)
	movl	108(%rsp), %r8d
	movq	96(%rsp), %rdx
	movq	%rax, 48(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L5286
	movl	116(%rsp), %eax
	testl	%eax, %eax
	je	.L5300
	movq	16(%rbx), %rdx
	movl	16(%rdx), %edx
	cmpl	%edx, %eax
	ja	.L5300
	cmpl	56(%rbx), %edx
	jbe	.L5300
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
	jne	.L5300
	orl	%ecx, %edx
	movb	%dl, (%rax)
	movq	16(%rbx), %rdx
	movq	24(%rbx), %rcx
	movl	116(%rsp), %r8d
	call	hrntx_filter_match
	cmpl	$1, %eax
	jne	.L5300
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
	call	cxencode
	movq	24(%rbx), %r9
	movzwl	28(%r9), %r10d
	testq	%r10, %r10
	movq	%r10, %r11
	je	.L5301
	movzbl	416(%rsp), %eax
	cmpb	%al, 160(%rsp)
	jne	.L5300
	movq	88(%rsp), %rcx
	leaq	1(%r14), %rax
	addq	%r14, %r10
	leaq	1(%rcx), %rdx
	jmp	.L5302
.L5303:
	movzbl	(%rax), %r8d
	addq	$1, %rdx
	addq	$1, %rax
	movzbl	-1(%rdx), %ecx
	cmpb	%cl, %r8b
	jne	.L5300
.L5302:
	cmpq	%rax, %r10
	jne	.L5303
	cmpq	$0, 48(%rbx)
	jne	.L5355
.L5304:
	movzwl	104(%rsp), %edx
	leal	-1(%r13), %eax
	imull	%edx, %eax
	movzwl	106(%rsp), %edx
	addl	%edx, %eax
	addl	%r12d, %eax
.L5307:
	movl	56(%rbx), %edx
	testl	%edx, %edx
	jne	.L5356
.L5308:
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
	jne	.L5298
.L5313:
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
	jmp	.L5286
	.p2align 4,,10
.L5353:
	cmpl	$-1, %r10d
	jne	.L5289
	jmp	.L5319
.L5295:
	testw	%di, %di
	je	.L5289
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %r10d
	movl	$500, %eax
	leal	8(%r10), %r9d
	movq	%r10, %rcx
	divl	%r9d
	cmpl	%r15d, %eax
	jb	.L5289
	movl	56(%rbx), %r9d
	leal	1(%r8), %edi
	xorl	%r14d, %r14d
.L5317:
	leal	8(%r10), %eax
	movl	%edi, %r8d
	movl	%r9d, %r13d
	imull	%r14d, %eax
	leal	12(%rax), %r12d
	addq	%rsi, %r12
	movl	4(%r12,%rcx), %edx
	movq	%rbx, %rcx
	bswap	%edx
	call	cxvisit
	testl	%eax, %eax
	jne	.L5286
	movl	56(%rbx), %r9d
	cmpl	%r13d, %r9d
	je	.L5289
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
	jne	.L5289
	testq	%rcx, %rcx
	movq	(%r8), %r8
	je	.L5314
	addq	%rdx, %r8
	movzbl	(%r12), %edx
	cmpb	%dl, (%r8)
	jne	.L5289
	xorl	%edx, %edx
	jmp	.L5315
	.p2align 4,,10
.L5316:
	movzbl	(%r8,%rdx), %r11d
	cmpb	%r11b, (%r12,%rdx)
	jne	.L5289
.L5315:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L5316
.L5314:
	addl	$1, %r14d
	cmpl	%r14d, %r15d
	jne	.L5317
	jmp	.L5286
	.p2align 4,,10
.L5354:
	movl	%r8d, 60(%rbx)
	jmp	.L5297
.L5300:
	movl	$4, %eax
	jmp	.L5286
.L5355:
	movl	56(%rbx), %edx
	movl	%r11d, %eax
	imull	%edx, %eax
	testl	%r11d, %r11d
	je	.L5305
	xorl	%edx, %edx
.L5306:
	movzbl	(%r14,%rdx), %r9d
	leal	(%rax,%rdx), %ecx
	addq	$1, %rdx
	movq	48(%rbx), %r8
	movb	%r9b, (%r8,%rcx)
	movq	24(%rbx), %r9
	movzwl	28(%r9), %ecx
	cmpl	%edx, %ecx
	ja	.L5306
	jmp	.L5307
.L5301:
	cmpq	$0, 48(%rbx)
	je	.L5304
	movl	56(%rbx), %edx
.L5305:
	testl	%edx, %edx
	jne	.L5320
	xorl	%eax, %eax
	jmp	.L5308
.L5356:
	movq	16(%r9), %r8
	leal	-1(%rdx), %ecx
	movzwl	28(%r9), %r13d
	movq	(%r9), %r11
	leaq	(%r8,%rcx,8), %rcx
	testq	%r13, %r13
	movl	(%rcx), %r12d
	movl	4(%rcx), %ecx
	je	.L5309
	movzbl	160(%rsp), %r8d
	addq	%rcx, %r11
	movzbl	(%r11), %r10d
	cmpb	%r8b, %r10b
	jne	.L5310
	xorl	%ecx, %ecx
	jmp	.L5311
.L5312:
	movzbl	(%r11,%rcx), %r10d
	movzbl	(%r14,%rcx), %r8d
	cmpb	%r8b, %r10b
	jne	.L5310
.L5311:
	addq	$1, %rcx
	cmpq	%rcx, %r13
	jne	.L5312
.L5309:
	cmpl	$0, 36(%r9)
	jne	.L5289
	cmpl	%r12d, 116(%rsp)
	ja	.L5308
	jmp	.L5289
.L5310:
	cmpb	%r8b, %r10b
	jb	.L5308
	jmp	.L5289
.L5320:
	movq	16(%r9), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %r12d
	xorl	%eax, %eax
	jmp	.L5309
	.p2align 4,,15
	.def	hrcdx_build_tree;	.scl	3;	.type	32;	.endef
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
	je	.L5360
	movq	48(%rbp), %rax
	cmpb	$0, 40(%rax)
	je	.L5360
	movzwl	28(%r9), %esi
	movq	%r9, %r12
	testw	%si, %si
	movw	%si, 176(%rsp)
	je	.L5360
	cmpq	$0, 56(%rbp)
	je	.L5360
	movl	16(%rax), %r10d
	movl	128(%r9), %ecx
	movq	%r10, %r8
	movl	%r10d, 184(%rsp)
	salq	$4, %r8
	testl	%ecx, %ecx
	movq	%r8, %rax
	jne	.L5491
.L5361:
	cmpq	%rax, 64(%rbp)
	jb	.L5360
	movl	$1, %eax
	testq	%r10, %r10
	movl	$1, %edx
	cmovne	184(%rsp), %edx
	movl	$1, %r9d
	movl	%eax, %ecx
	jmp	.L5363
	.p2align 4,,10
.L5365:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L5484
.L5363:
	movl	%r9d, %r11d
	sall	%cl, %r11d
	subl	$1, %r11d
	cmpl	%r11d, %edx
	ja	.L5365
	movl	%ecx, %eax
	cmpl	$16, %ecx
	movl	$16, %edx
	cmovb	%edx, %eax
.L5364:
	movzwl	176(%rsp), %r13d
	movl	$3, %edi
	movl	$1, %edx
	movl	$1, %ebx
.L5421:
	movl	$1, %esi
	movl	%esi, %ecx
	jmp	.L5366
	.p2align 4,,10
.L5368:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L5367
.L5366:
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	%r13d, %r9d
	jb	.L5368
	movl	%ecx, %esi
	leal	0(,%rdi,4), %ecx
	subl	%esi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	setbe	%r9b
	cmpl	%ecx, %eax
	setbe	%r11b
	andb	%r11b, %r9b
	je	.L5367
	movq	%rbx, %r11
	salq	%cl, %r11
	subq	$1, %r11
	cmpq	%r10, %r11
	jnb	.L5492
.L5367:
	cmpl	$6, %edi
	je	.L5360
	addl	$1, %edi
	jmp	.L5421
	.p2align 4,,10
.L5360:
	movq	$0, 176(%rsp)
.L5357:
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
.L5491:
	movzwl	%si, %eax
	imulq	%r10, %rax
	addq	%r8, %rax
	jmp	.L5361
.L5484:
	movl	%ecx, %eax
	jmp	.L5364
.L5492:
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
	jne	.L5360
	cmpq	$488, %rcx
	ja	.L5360
	movl	40(%r12), %eax
	movzwl	30(%r12), %edx
	testl	%eax, %eax
	je	.L5370
	movl	24(%r12), %ecx
	cmpl	%ecx, 184(%rsp)
	jb	.L5360
	testl	%ecx, %ecx
	je	.L5370
	cmpq	$0, 16(%r12)
	je	.L5360
.L5370:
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
	jmp	.L5372
.L5494:
	movl	24(%r12), %eax
	cmpq	%rax, %rsi
	jnb	.L5490
	movq	16(%r12), %rax
	movl	(%rax,%rsi,8), %r13d
	testl	%r13d, %r13d
	je	.L5360
.L5373:
	cmpl	%r13d, 184(%rsp)
	jb	.L5360
	movl	%r13d, %r8d
	movq	%rdi, %rdx
	movq	%r12, %rcx
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.L5360
	je	.L5374
	movq	%r15, %rax
	movl	128(%r12), %edx
	salq	$4, %rax
	addq	56(%rbp), %rax
	testl	%edx, %edx
	movl	%r13d, (%rax)
	jne	.L5493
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
.L5376:
	addq	$1, %r15
.L5374:
	movl	40(%r12), %eax
	addq	$1, %rsi
	addq	160(%rsp), %r14
.L5372:
	testl	%eax, %eax
	jne	.L5494
	cmpq	%rbx, %rsi
	jnb	.L5490
	leal	1(%rsi), %r13d
	jmp	.L5373
.L5493:
	movq	%r14, %r9
	movl	%r13d, %r8d
	movq	%rdi, %rdx
	movq	%rax, 80(%rsp)
	movq	%r12, %rcx
	call	cxencode
	movq	80(%rsp), %rax
	movq	%r14, 8(%rax)
	jmp	.L5376
.L5490:
	movq	%r15, %rax
	movq	144(%rsp), %r14
	shrq	%rax
	movl	128(%rsp), %r11d
	movl	120(%rsp), %esi
	movl	116(%rsp), %edi
	movl	104(%rsp), %r13d
	movq	96(%rsp), %rbx
	je	.L5379
	movq	%r12, 40(%rbp)
	movl	%edi, %r12d
	movl	%esi, %edi
	movl	%r11d, %esi
	movq	%rbx, 184(%rsp)
	movq	%rax, %rbx
.L5380:
	movq	56(%rbp), %rcx
	subq	$1, %rbx
	movl	%r13d, %r9d
	movq	%r15, %r8
	movq	%rbx, %rdx
	call	cxsort_sift
	testq	%rbx, %rbx
	jne	.L5380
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
.L5381:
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
	call	cxsort_sift
	cmpq	$1, %rsi
	jne	.L5381
	movl	%edi, %r11d
	movl	%r12d, %esi
	movq	40(%rbp), %r12
	movl	184(%rsp), %edi
	movq	152(%rsp), %rbx
.L5379:
	xorl	%edx, %edx
	movl	$488, %eax
	divq	88(%rsp)
	movq	%rax, 144(%rsp)
	movq	%rax, 88(%rsp)
	movl	36(%r12), %eax
	testl	%eax, %eax
	je	.L5383
	testq	%r15, %r15
	je	.L5390
	movq	56(%rbp), %r9
	salq	$4, %r15
	movq	%r15, %r10
	xorl	%r15d, %r15d
	addq	%r9, %r10
	jmp	.L5389
.L5386:
	addq	56(%rbp), %rax
	addq	$1, %r15
	movl	(%r9), %edx
	movq	%rcx, 8(%rax)
	movl	%edx, (%rax)
.L5388:
	addq	$16, %r9
	cmpq	%r9, %r10
	je	.L5383
.L5389:
	movq	%r15, %rax
	movq	8(%r9), %rcx
	salq	$4, %rax
	testq	%r15, %r15
	je	.L5386
	movq	56(%rbp), %rdx
	movq	-8(%rdx,%rax), %r8
	xorl	%edx, %edx
.L5387:
	movzbl	(%rcx,%rdx), %r12d
	cmpb	%r12b, (%r8,%rdx)
	jne	.L5386
	addq	$1, %rdx
	cmpq	%rdx, 160(%rsp)
	ja	.L5387
	jmp	.L5388
.L5390:
	movq	$512, 120(%rsp)
	movl	$1, %r12d
	xorl	%r15d, %r15d
	movq	$0, 152(%rsp)
.L5385:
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
.L5399:
	cmpq	152(%rsp), %r15
	leaq	-512(%rdx), %r10
	movq	144(%rsp), %rax
	movq	%r10, %rcx
	cmove	176(%rsp), %rax
	.p2align 4,,10
.L5393:
	movb	$0, (%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rdx
	jne	.L5393
	movl	%eax, %ecx
	movl	%eax, %r11d
	movl	%eax, %r8d
	shrw	$8, %cx
	testq	%r15, %r15
	jne	.L5433
	cmpb	$0, 136(%rsp)
	je	.L5433
	movb	%cl, -509(%rdx)
	movl	$-1, %ecx
	movb	$3, -512(%rdx)
	movl	%ecx, %r8d
	movl	%ecx, %esi
	movl	%ecx, %r9d
	movb	$0, -511(%rdx)
	movb	%al, -510(%rdx)
.L5396:
	movb	%r9b, -508(%rdx)
	movb	%sil, -507(%rdx)
	movb	%r8b, -506(%rdx)
	movb	%cl, -505(%rdx)
	cmpq	152(%rsp), %r15
	je	.L5428
	movl	184(%rsp), %esi
	leal	512(%rsi), %ecx
	movl	%ecx, %r8d
	movl	%ecx, %r9d
	movzbl	%ch, %esi
	shrl	$16, %r8d
	shrl	$24, %ecx
.L5397:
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
	je	.L5404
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
.L5403:
	movl	(%r8), %r11d
	xorl	%eax, %eax
	.p2align 4,,10
.L5401:
	leal	0(,%rax,8), %ecx
	movq	%r11, %rdi
	shrq	%cl, %rdi
	movb	%dil, 24(%r10,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L5401
	xorl	%eax, %eax
	.p2align 4,,10
.L5402:
	movq	8(%r8), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r9,%rax)
	addq	$1, %rax
	cmpl	%eax, %r13d
	ja	.L5402
	addq	$16, %r8
	subq	%r14, %r9
	addq	%rbx, %r10
	cmpq	%r8, %rsi
	jne	.L5403
.L5404:
	addq	$1, %r15
	movq	144(%rsp), %rsi
	addq	$512, %rdx
	addq	%rsi, 128(%rsp)
	subq	%rsi, 176(%rsp)
	addq	$512, 184(%rsp)
	cmpq	%r12, %r15
	jb	.L5399
	movq	120(%rsp), %rsi
	addq	32(%rbp), %rsi
	cmpq	$1, %r12
	movq	48(%rsp), %r14
	movq	40(%rsp), %r15
	movq	%rsi, 176(%rsp)
	jbe	.L5391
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
.L5416:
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
	jb	.L5405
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
.L5410:
	movq	168(%rsp), %rdi
	leaq	-512(%rcx), %r8
	movq	160(%rsp), %rax
	movq	%r8, %rdx
	cmpq	%rax, %rdi
	cmovbe	%rdi, %rax
	.p2align 4,,10
.L5406:
	movb	$0, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L5406
	movzbl	120(%rsp), %ebx
	movb	$0, -511(%rcx)
	movb	%al, -510(%rcx)
	movb	$0, -509(%rcx)
	movb	%bl, -512(%rcx)
	cmpq	$0, 184(%rsp)
	je	.L5429
	movl	88(%rsp), %ebx
	leal	(%rbx,%rcx), %edx
	movl	%edx, %r9d
	movl	%edx, %r10d
	movzbl	%dh, %ebx
	shrl	$16, %r9d
	shrl	$24, %edx
.L5407:
	movb	%r10b, -508(%rcx)
	movb	%bl, -507(%rcx)
	movb	%r9b, -506(%rcx)
	movb	%dl, -505(%rcx)
	addq	$1, 184(%rsp)
	movq	184(%rsp), %rdi
	cmpq	152(%rsp), %rdi
	jnb	.L5430
	movl	%edi, %edx
	sall	$9, %edx
	addl	32(%rbp), %edx
	movl	%edx, %r9d
	movl	%edx, %r10d
	movzbl	%dh, %ebx
	shrl	$16, %r9d
	shrl	$24, %edx
.L5408:
	testq	%rax, %rax
	movb	%r10b, -504(%rcx)
	movb	%bl, -503(%rcx)
	movb	%r9b, -502(%rcx)
	movb	%dl, -501(%rcx)
	je	.L5414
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
.L5413:
	cmpq	%rdi, %r15
	movq	%rdi, %rax
	cmovbe	%r15, %rax
	salq	$4, %rax
	leaq	-16(%rsi,%rax), %r9
	xorl	%eax, %eax
	.p2align 4,,10
.L5412:
	movq	8(%r9), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 12(%r8,%rax)
	addq	$1, %rax
	cmpl	%eax, %r13d
	ja	.L5412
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
	jne	.L5413
.L5414:
	movq	168(%rsp), %rdi
	addq	$512, %rcx
	subq	%rdi, 160(%rsp)
	movq	128(%rsp), %rbx
	movl	116(%rsp), %edi
	addq	%rbx, 136(%rsp)
	addl	%edi, 144(%rsp)
	movq	152(%rsp), %rbx
	cmpq	%rbx, 184(%rsp)
	jb	.L5410
	cmpq	80(%rsp), %r11
	jbe	.L5420
	movq	%r15, %r11
.L5415:
	movq	152(%rsp), %rax
	movq	32(%rbp), %rbx
	cmpq	$1, %rax
	movq	%rax, 160(%rsp)
	movq	%rbx, 104(%rsp)
	jbe	.L5391
	movq	176(%rsp), %rax
	movq	%rax, 32(%rbp)
	jmp	.L5416
.L5430:
	movl	$-1, %edx
	movl	%edx, %r9d
	movl	%edx, %ebx
	movl	%edx, %r10d
	jmp	.L5408
.L5429:
	movl	$-1, %edx
	movl	%edx, %r9d
	movl	%edx, %ebx
	movl	%edx, %r10d
	jmp	.L5407
.L5433:
	testq	%r15, %r15
	movb	$2, -512(%rdx)
	movb	$0, -511(%rdx)
	movb	%r8b, -510(%rdx)
	movb	%cl, -509(%rdx)
	je	.L5427
	movl	184(%rsp), %esi
	leal	-512(%rsi), %ecx
	movl	%ecx, %r8d
	movl	%ecx, %r9d
	movzbl	%ch, %esi
	shrl	$16, %r8d
	shrl	$24, %ecx
	jmp	.L5396
.L5405:
	cmpq	80(%rsp), %r11
	ja	.L5391
.L5420:
	imulq	168(%rsp), %r11
	jmp	.L5415
.L5428:
	movl	$-1, %ecx
	movl	%ecx, %r8d
	movl	%ecx, %esi
	movl	%ecx, %r9d
	jmp	.L5397
.L5425:
	movq	32(%rbp), %rax
	movq	%rax, 176(%rsp)
.L5391:
	movq	16(%rbp), %rax
	movq	24(%rbp), %rsi
	movl	32(%rbp), %ebx
	movl	%ebx, (%rax,%rsi)
	jmp	.L5357
.L5383:
	testq	%r15, %r15
	je	.L5390
	movq	144(%rsp), %r10
	xorl	%edx, %edx
	leaq	-1(%r15,%r10), %rcx
	movq	%rcx, %rax
	divq	%r10
	cmpq	%r10, %rcx
	movq	%rax, %r12
	jb	.L5425
	leaq	-1(%rax), %rax
	cmpq	$1, %r12
	sete	136(%rsp)
	movq	%rax, 152(%rsp)
	movq	%r12, %rax
	salq	$9, %rax
	movq	%rax, 120(%rsp)
	jmp	.L5385
.L5427:
	movl	$-1, %ecx
	movl	%ecx, %r8d
	movl	%ecx, %esi
	movl	%ecx, %r9d
	jmp	.L5396
	.p2align 4,,15
	.def	hrdbf_app_cursor_replant;	.scl	3;	.type	32;	.endef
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
	je	.L5521
	movq	34224(%rax), %r10
	movl	(%r10), %eax
	cmpq	%rax, %rcx
	je	.L5542
	leal	-1(%rdi), %r9d
	movl	$1, %eax
	addq	$1, %r9
	jmp	.L5499
	.p2align 4,,10
.L5501:
	movl	(%r10,%rax,8), %edx
	leaq	1(%rax), %r8
	cmpq	%rcx, %rdx
	je	.L5497
	movq	%r8, %rax
.L5499:
	cmpq	%rax, %r9
	jne	.L5501
	movl	%edi, %eax
.L5496:
	imulq	$126432, %r12, %rdx
	movq	%rax, 119272(%rbx,%rdx)
	imulq	$1928, %r13, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	movl	34252(%rax), %r11d
	testl	%r11d, %r11d
	jne	.L5502
	movl	34244(%rax), %r10d
	testl	%r10d, %r10d
	je	.L5543
.L5502:
	testq	%rcx, %rcx
	je	.L5495
	imulq	$126432, %r12, %rax
	leaq	(%rbx,%rax), %rdx
	movl	16(%rdx), %r8d
	cmpq	%rcx, %r8
	jb	.L5495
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
	je	.L5503
	movl	%r14d, %r8d
	call	cxencode
.L5506:
	xorl	%r11d, %r11d
	testl	%edi, %edi
	je	.L5505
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
.L5520:
	movl	%edi, %r10d
	subl	%r11d, %r10d
	shrl	%r10d
	testq	%r9, %r9
	leal	(%r10,%r11), %eax
	leaq	(%r15,%rax,8), %r12
	movq	%rax, %r10
	movl	4(%r12), %r8d
	je	.L5507
	addq	64(%rsp), %r8
	movzbl	(%r8), %edx
	cmpb	%r14b, %dl
	jne	.L5524
	xorl	%eax, %eax
	jmp	.L5509
	.p2align 4,,10
.L5515:
	movzbl	(%r8,%rax), %edx
	movzbl	(%rsi,%rax), %ecx
	cmpb	%cl, %dl
	jne	.L5508
.L5509:
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.L5515
.L5507:
	movl	119264(%r13), %eax
	movl	(%r12), %edx
	imulq	$1928, %rax, %rax
	addq	72(%rsp), %rax
	movl	36132(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L5516
	movq	56(%rsp), %rax
	cmpq	%rdx, 48(%rsp)
	movl	34412(%rax), %eax
	jbe	.L5517
	testl	%eax, %eax
	je	.L5519
	.p2align 4,,10
.L5528:
	movl	%r10d, %edi
.L5518:
	cmpl	%edi, %r11d
	jb	.L5520
	movq	40(%rsp), %r12
.L5505:
	imulq	$126432, %r12, %r12
	addq	%r12, %rbx
	movq	%r11, 119272(%rbx)
	movl	$1, 119288(%rbx)
.L5495:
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
.L5542:
	xorl	%eax, %eax
	.p2align 4,,10
.L5497:
	imulq	$126432, %r12, %r12
	movq	%rax, 119272(%rbx,%r12)
	jmp	.L5495
	.p2align 4,,10
.L5543:
	movl	34248(%rax), %r9d
	testl	%r9d, %r9d
	je	.L5495
	jmp	.L5502
.L5524:
	movl	%r14d, %ecx
	.p2align 4,,10
.L5508:
	movq	56(%rsp), %r8
	cmpb	%dl, %cl
	movl	34412(%r8), %r8d
	jbe	.L5539
	testl	%r8d, %r8d
	jne	.L5528
.L5519:
	leal	1(%r10), %r11d
	jmp	.L5518
	.p2align 4,,10
.L5539:
	testl	%r8d, %r8d
	je	.L5528
	jmp	.L5519
	.p2align 4,,10
.L5516:
	cmpq	%rdx, 48(%rsp)
	ja	.L5519
	jmp	.L5528
	.p2align 4,,10
.L5517:
	testl	%eax, %eax
	je	.L5528
	jmp	.L5519
.L5503:
	movl	48(%rsp), %r8d
	call	nxrecord_key
	testl	%eax, %eax
	jne	.L5506
	jmp	.L5495
.L5521:
	xorl	%eax, %eax
	jmp	.L5496
	.p2align 4,,15
	.globl	hrntx_key_uses
	.def	hrntx_key_uses;	.scl	2;	.type	32;	.endef
hrntx_key_uses:
	cmpl	$8, 128(%rcx)
	jne	.L5545
	movl	148(%rcx), %eax
	testl	%eax, %eax
	je	.L5549
	movzwl	152(%rcx), %r8d
	cmpl	%edx, %r8d
	je	.L5551
	subl	$1, %eax
	addq	$158, %rcx
	leaq	(%rax,%rax,2), %rax
	leaq	(%rcx,%rax,2), %r8
	jmp	.L5547
	.p2align 4,,10
.L5548:
	movzwl	(%rcx), %eax
	addq	$6, %rcx
	cmpl	%eax, %edx
	je	.L5551
.L5547:
	cmpq	%r8, %rcx
	jne	.L5548
.L5549:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L5545:
	movzwl	30(%rcx), %eax
	cmpl	%edx, %eax
	sete	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,10
.L5551:
	movl	$1, %eax
	ret
	.p2align 4,,15
	.globl	hrntx_close
	.def	hrntx_close;	.scl	2;	.type	32;	.endef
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
	.def	hrntx_open;	.scl	2;	.type	32;	.endef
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
	ja	.L5553
	testq	%rdx, %rdx
	je	.L5553
	testl	$1023, %r8d
	jne	.L5553
	testq	%r9, %r9
	je	.L5553
	cmpb	$0, 40(%r9)
	je	.L5553
	movzbl	1(%rdx), %eax
	sall	$8, %eax
	movl	%eax, %r10d
	movzbl	(%rdx), %eax
	orl	%r10d, %eax
	subl	$6, %eax
	cmpw	$1, %ax
	ja	.L5556
	movzbl	279(%rdx), %eax
	sall	$8, %eax
	movl	%eax, %r10d
	movzbl	278(%rdx), %eax
	orl	%r10d, %eax
	cmpw	$1, %ax
	ja	.L5556
	movzbl	281(%rdx), %r10d
	movl	%r10d, %r11d
	movzbl	280(%rdx), %r10d
	sall	$8, %r11d
	orl	%r11d, %r10d
	cmpw	$1, %r10w
	ja	.L5556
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
	je	.L5648
	leaq	282(%rbx), %rax
	leaq	538(%rbx), %rdx
	jmp	.L5565
	.p2align 4,,10
.L5649:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L5564
.L5565:
	cmpb	$0, (%rax)
	je	.L5649
.L5556:
	movl	$2, %edi
.L5553:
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
.L5648:
	xorl	%edi, %edi
	jmp	.L5557
	.p2align 4,,10
.L5559:
	addq	$1, %rdi
	cmpq	$256, %rdi
	je	.L5556
.L5557:
	cmpb	$0, 282(%rbx,%rdi)
	jne	.L5559
	testq	%rdi, %rdi
	je	.L5556
	movq	%rdi, %r9
	movq	%r12, %rdx
	movq	%r13, %rcx
	leaq	282(%rbx), %r8
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L5556
	cmpq	$255, %rdi
	je	.L5564
	cmpb	$0, 283(%rbx,%rdi)
	jne	.L5556
	leaq	284(%rbx,%rdi), %rax
	leaq	538(%rbx), %rdx
	jmp	.L5562
	.p2align 4,,10
.L5563:
	addq	$1, %rax
	cmpb	$0, -1(%rax)
	jne	.L5556
.L5562:
	cmpq	%rdx, %rax
	jne	.L5563
.L5564:
	leaq	550(%rbx), %rax
	leaq	1024(%rbx), %rdx
	jmp	.L5561
	.p2align 4,,10
.L5651:
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.L5650
.L5561:
	cmpb	$0, (%rax)
	je	.L5651
	jmp	.L5556
.L5650:
	movzbl	15(%rbx), %eax
	movl	$1, %edi
	movzbl	14(%rbx), %r14d
	sall	$8, %eax
	orl	%eax, %r14d
	leal	-1(%r14), %eax
	cmpw	$254, %ax
	ja	.L5553
	movzbl	13(%rbx), %edx
	movzwl	%r14w, %eax
	addl	$8, %eax
	sall	$8, %edx
	movl	%edx, %ecx
	movzbl	12(%rbx), %edx
	orl	%ecx, %edx
	movzwl	%dx, %edx
	cmpl	%eax, %edx
	jne	.L5553
	movzbl	19(%rbx), %eax
	movzbl	18(%rbx), %r15d
	sall	$8, %eax
	orl	%eax, %r15d
	leal	-1(%r15), %eax
	cmpw	$509, %ax
	ja	.L5553
	movzbl	21(%rbx), %eax
	movl	%r15d, %r8d
	shrw	%r8w
	sall	$8, %eax
	movl	%eax, %ecx
	movzbl	20(%rbx), %eax
	orl	%ecx, %eax
	cmpw	%ax, %r8w
	jne	.L5553
	movzwl	%r15w, %eax
	addl	$1, %eax
	leal	(%rax,%rax), %ecx
	cltq
	imulq	%rdx, %rax
	movslq	%ecx, %rcx
	leaq	2(%rcx,%rax), %rax
	cmpq	$1024, %rax
	ja	.L5553
	xorl	%r9d, %r9d
	jmp	.L5566
	.p2align 4,,10
.L5567:
	addq	$1, %r9
	cmpq	$256, %r9
	je	.L5556
.L5566:
	cmpb	$0, 22(%rbx,%r9)
	jne	.L5567
	testq	%r9, %r9
	je	.L5556
	leaq	22(%rbx), %r8
	movq	%r12, %rdx
	movq	%r13, %rcx
	call	nxshape
	testl	%eax, %eax
	je	.L5556
	cmpw	%r14w, 28(%r13)
	jne	.L5556
	movzbl	17(%rbx), %eax
	movzwl	30(%r13), %ecx
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	16(%rbx), %eax
	orl	%edx, %eax
	xorl	%edx, %edx
	cmpl	$7, 128(%r13)
	movzwl	%ax, %eax
	jne	.L5568
	movzwl	%cx, %edx
	addq	$4, %rdx
	salq	$4, %rdx
	movzbl	13(%r12,%rdx), %edx
.L5568:
	cmpl	%edx, %eax
	jne	.L5556
	movl	16(%r12), %eax
	cmpq	56(%rbp), %rax
	ja	.L5610
	testl	%eax, %eax
	je	.L5619
	cmpq	$0, 48(%rbp)
	je	.L5610
.L5619:
	movq	%rsi, %rdx
	addq	$7, %rax
	shrq	$10, %rdx
	shrq	$3, %rax
	addq	$7, %rdx
	shrq	$3, %rdx
	cmpq	$0, 64(%rbp)
	je	.L5610
	addq	%rdx, %rax
	cmpq	72(%rbp), %rax
	ja	.L5610
	xorl	%r8d, %r8d
.L5570:
	movq	64(%rbp), %rdi
	movb	$0, (%rdi,%r8)
	addq	$1, %r8
	cmpq	%r8, %rax
	jne	.L5570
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
	call	nxvisit
	movl	68(%rsp), %edx
	cmpl	$0, 76(%rsp)
	movl	%eax, %edi
	movl	%edx, 24(%r13)
	js	.L5652
	setg	%al
	movzbl	%al, %eax
.L5572:
	testl	%edi, %edi
	movl	%eax, 204(%r13)
	je	.L5653
.L5573:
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
	jmp	.L5553
.L5610:
	movl	$3, %edi
	jmp	.L5553
.L5652:
	movzbl	281(%rbx), %eax
	movzbl	280(%rbx), %ecx
	sall	$8, %eax
	orw	%ax, %cx
	setne	%al
	movzbl	%al, %eax
	jmp	.L5572
.L5653:
	cmpl	$0, 44(%r13)
	jne	.L5613
	cmpl	$0, 36(%r13)
	jne	.L5613
	cmpl	16(%r12), %edx
	je	.L5613
.L5614:
	movl	$4, %edi
	jmp	.L5573
.L5613:
	leaq	80(%rsp), %rsi
	movl	$1, %ebx
.L5594:
	cmpl	$0, 44(%r13)
	jne	.L5595
	cmpl	$0, 36(%r13)
	je	.L5553
.L5595:
	movl	16(%r12), %eax
	cmpq	%rbx, %rax
	jb	.L5553
	movl	%ebx, %r8d
	movq	%r12, %rdx
	movq	%r13, %rcx
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.L5614
	je	.L5646
	movq	56(%rsp), %rdx
	leaq	-1(%rbx), %rax
	shrq	$3, %rax
	movzbl	(%rdx,%rax), %edx
	leal	-1(%rbx), %eax
	andl	$7, %eax
	btl	%eax, %edx
	jc	.L5646
	cmpl	$0, 36(%r13)
	je	.L5614
	movq	%rsi, %r9
	movl	%ebx, %r8d
	movq	%r12, %rdx
	movl	24(%r13), %r14d
	movq	%r13, %rcx
	call	nxrecord_key
	testl	%eax, %eax
	je	.L5614
	movzbl	80(%rsp), %r10d
	xorl	%ecx, %ecx
.L5587:
	cmpl	%r14d, %ecx
	jnb	.L5654
	movzwl	28(%r13), %r11d
	movl	%r14d, %r8d
	movq	48(%rbp), %rdx
	subl	%ecx, %r8d
	shrl	%r8d
	movq	0(%r13), %r9
	leal	(%r8,%rcx), %eax
	testq	%r11, %r11
	movq	%rax, %r8
	movl	4(%rdx,%rax,8), %eax
	je	.L5615
	addq	%rax, %r9
	movzbl	(%r9), %eax
	cmpb	%al, %r10b
	jne	.L5616
	xorl	%edx, %edx
	jmp	.L5583
.L5584:
	movzbl	(%r9,%rdx), %eax
	movzbl	(%rsi,%rdx), %r15d
	cmpb	%r15b, %al
	jne	.L5582
.L5583:
	addq	$1, %rdx
	cmpq	%rdx, %r11
	ja	.L5584
.L5615:
	xorl	%eax, %eax
.L5581:
	cmpl	$0, 204(%r13)
	je	.L5585
	testl	%eax, %eax
	setg	%al
.L5586:
	testb	%al, %al
	jne	.L5655
	movl	%r8d, %r14d
	jmp	.L5587
.L5654:
	cmpl	24(%r13), %ecx
	je	.L5614
	movq	48(%rbp), %rdx
	movl	%ecx, %eax
	movzwl	28(%r13), %r8d
	movl	4(%rdx,%rax,8), %edx
	xorl	%eax, %eax
	addq	0(%r13), %rdx
	jmp	.L5590
.L5592:
	movzbl	(%rsi,%rax), %ecx
	cmpb	%cl, (%rdx,%rax)
	jne	.L5614
	addq	$1, %rax
.L5590:
	cmpq	%rax, %r8
	ja	.L5592
.L5646:
	addq	$1, %rbx
	jmp	.L5594
.L5616:
	movl	%r10d, %r15d
.L5582:
	cmpb	%r15b, %al
	sbbl	%eax, %eax
	orl	$1, %eax
	jmp	.L5581
.L5585:
	shrl	$31, %eax
	jmp	.L5586
.L5655:
	leal	1(%r8), %ecx
	jmp	.L5587
	.p2align 4,,15
	.globl	hrntx_seek
	.def	hrntx_seek;	.scl	2;	.type	32;	.endef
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
	jle	.L5744
	testl	%edi, %edi
	je	.L5696
	movq	(%rcx), %r14
	xorl	%eax, %eax
	movq	16(%rcx), %r13
	.p2align 4,,10
.L5666:
	movl	%edi, %r12d
	subl	%eax, %r12d
	shrl	%r12d
	testq	%r10, %r10
	leal	(%r12,%rax), %r8d
	movq	%r8, %r12
	movl	4(%r13,%r8,8), %esi
	je	.L5698
	addq	%r14, %rsi
	movzbl	(%rdx), %ebx
	movzbl	(%rsi), %r11d
	cmpb	%bl, %r11b
	jne	.L5662
	xorl	%r8d, %r8d
	jmp	.L5663
	.p2align 4,,10
.L5665:
	movzbl	(%rsi,%r8), %r11d
	movzbl	(%rdx,%r8), %ebx
	cmpb	%r11b, %bl
	jne	.L5662
.L5663:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.L5665
.L5698:
	movl	%r12d, %edi
.L5661:
	cmpl	%edi, %eax
	jb	.L5666
.L5660:
	movl	24(%rcx), %ebx
	cmpl	%eax, %ebx
	jbe	.L5685
	movq	16(%rcx), %rdi
	movl	%eax, %r8d
	testq	%r10, %r10
	movq	(%rcx), %rsi
	movl	4(%rdi,%r8,8), %r11d
	je	.L5668
	addq	%rsi, %r11
	movzbl	(%r11), %r14d
	cmpb	%r14b, (%rdx)
	jne	.L5685
	xorl	%r8d, %r8d
	jmp	.L5669
	.p2align 4,,10
.L5670:
	movzbl	(%rdx,%r8), %r14d
	cmpb	%r14b, (%r11,%r8)
	jne	.L5685
.L5669:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.L5670
.L5668:
	movl	96(%rsp), %r9d
	movl	$1, 0(%rbp)
	testl	%r9d, %r9d
	je	.L5656
	movl	24(%rcx), %ebp
	.p2align 4,,10
.L5739:
	cmpl	%eax, %ebp
	jbe	.L5689
	movl	%ebp, %ebx
	subl	%eax, %ebx
	shrl	%ebx
	testq	%r10, %r10
	leal	(%rbx,%rax), %ecx
	movq	%rcx, %rbx
	movl	4(%rdi,%rcx,8), %r11d
	je	.L5673
	addq	%rsi, %r11
	movzbl	(%rdx), %r8d
	movzbl	(%r11), %r9d
	cmpb	%r8b, %r9b
	jne	.L5674
	xorl	%ecx, %ecx
	jmp	.L5675
	.p2align 4,,10
.L5677:
	movzbl	(%r11,%rcx), %r9d
	movzbl	(%rdx,%rcx), %r8d
	cmpb	%r8b, %r9b
	jne	.L5674
.L5675:
	addq	$1, %rcx
	cmpq	%rcx, %r10
	jne	.L5677
.L5673:
	leal	1(%rbx), %eax
	jmp	.L5739
	.p2align 4,,10
.L5685:
	testl	%r9d, %r9d
	je	.L5703
	movl	96(%rsp), %edx
	testl	%edx, %edx
	je	.L5656
	leal	-1(%rax), %edx
	testl	%eax, %eax
	movl	%ebx, %eax
	cmovne	%edx, %eax
.L5656:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
.L5662:
	cmpb	%r11b, %bl
	ja	.L5698
	leal	1(%r12), %eax
	jmp	.L5661
.L5703:
	movl	%ebx, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L5744:
	xorl	%eax, %eax
	testl	%edi, %edi
	je	.L5659
	movq	(%rcx), %r14
	xorl	%eax, %eax
	movq	16(%rcx), %r13
	.p2align 4,,10
.L5684:
	movl	%edi, %r12d
	subl	%eax, %r12d
	shrl	%r12d
	testq	%r10, %r10
	leal	(%r12,%rax), %r8d
	movq	%r8, %r12
	movl	4(%r13,%r8,8), %esi
	je	.L5702
	addq	%r14, %rsi
	movzbl	(%rdx), %r11d
	movzbl	(%rsi), %ebx
	cmpb	%bl, %r11b
	jne	.L5680
	xorl	%r8d, %r8d
	jmp	.L5681
	.p2align 4,,10
.L5683:
	movzbl	(%rsi,%r8), %ebx
	movzbl	(%rdx,%r8), %r11d
	cmpb	%r11b, %bl
	jne	.L5680
.L5681:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.L5683
.L5702:
	movl	%r12d, %edi
.L5679:
	cmpl	%edi, %eax
	jb	.L5684
.L5659:
	movl	24(%rcx), %ebx
	cmpl	%eax, %ebx
	jbe	.L5685
	movq	16(%rcx), %rdi
	movl	%eax, %r8d
	testq	%r10, %r10
	movq	(%rcx), %rsi
	movl	4(%rdi,%r8,8), %r11d
	je	.L5686
	addq	%rsi, %r11
	movzbl	(%r11), %r14d
	cmpb	%r14b, (%rdx)
	jne	.L5685
	xorl	%r8d, %r8d
	jmp	.L5687
	.p2align 4,,10
.L5688:
	movzbl	(%rdx,%r8), %r14d
	cmpb	%r14b, (%r11,%r8)
	jne	.L5685
.L5687:
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.L5688
.L5686:
	movl	96(%rsp), %r8d
	movl	$1, 0(%rbp)
	testl	%r8d, %r8d
	je	.L5656
	movl	24(%rcx), %ebp
	.p2align 4,,10
.L5740:
	cmpl	%eax, %ebp
	jbe	.L5689
	movl	%ebp, %ebx
	subl	%eax, %ebx
	shrl	%ebx
	testq	%r10, %r10
	leal	(%rbx,%rax), %ecx
	movq	%rcx, %rbx
	movl	4(%rdi,%rcx,8), %r11d
	je	.L5690
	addq	%rsi, %r11
	movzbl	(%rdx), %r8d
	movzbl	(%r11), %r9d
	cmpb	%r9b, %r8b
	jne	.L5691
	xorl	%ecx, %ecx
	jmp	.L5692
	.p2align 4,,10
.L5694:
	movzbl	(%r11,%rcx), %r9d
	movzbl	(%rdx,%rcx), %r8d
	cmpb	%r8b, %r9b
	jne	.L5691
.L5692:
	addq	$1, %rcx
	cmpq	%rcx, %r10
	jne	.L5694
.L5690:
	leal	1(%rbx), %eax
	jmp	.L5740
	.p2align 4,,10
.L5680:
	cmpb	%r11b, %bl
	jnb	.L5702
	leal	1(%r12), %eax
	jmp	.L5679
.L5674:
	cmpb	%r8b, %r9b
	jnb	.L5673
	movl	%ebx, %ebp
	jmp	.L5739
.L5691:
	cmpb	%r8b, %r9b
	jb	.L5690
	movl	%ebx, %ebp
	jmp	.L5740
.L5689:
	popq	%rbx
	subl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L5696:
	xorl	%eax, %eax
	jmp	.L5660
	.p2align 4,,15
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
	subq	$160, %rsp
	testq	%rcx, %rcx
	movzwl	28(%r8), %r12d
	movq	$1, 152(%rsp)
	movl	16(%r9), %eax
	movzwl	30(%r8), %edi
	je	.L5749
	testq	%rdx, %rdx
	je	.L5749
	cmpb	$0, 40(%r9)
	je	.L5749
	testw	%r12w, %r12w
	je	.L5749
	cmpq	$0, 48(%rbp)
	je	.L5749
	movq	%rax, 136(%rsp)
	salq	$4, %rax
	cmpq	56(%rbp), %rax
	ja	.L5749
	movl	128(%r8), %eax
	cmpl	$8, %eax
	movl	%eax, 120(%rsp)
	sete	%r10b
	movzbl	%r10b, %esi
	movl	%esi, 124(%rsp)
	je	.L5777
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
	je	.L5778
	orl	%eax, %r10d
	movl	%ebx, %eax
	movl	%r10d, %esi
	andl	$1, %esi
	movl	%esi, 124(%rsp)
.L5750:
	movl	124(%rsp), %r10d
	movl	$0, 84(%rsp)
	testl	%r10d, %r10d
	jne	.L5821
.L5752:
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
	ja	.L5749
	movq	136(%rsp), %r14
	movq	%rcx, 64(%rsp)
	movq	%rdx, %rsi
	movl	%r15d, %edx
	movq	%r9, %rbx
	movq	%r8, 104(%rsp)
	movq	%r14, %rcx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	je	.L5749
	testq	%r14, %r14
	je	.L5780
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
	jmp	.L5760
	.p2align 4,,10
.L5758:
	movl	84(%rsp), %ecx
	testl	%ecx, %ecx
	jne	.L5822
	movq	%r15, 8(%r10)
.L5757:
	addq	$1, 112(%rsp)
.L5755:
	addq	$1, %r12
	addq	88(%rsp), %r14
	cmpq	%r12, 136(%rsp)
	je	.L5823
.L5760:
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
	js	.L5749
	je	.L5755
	movq	112(%rsp), %r10
	salq	$4, %r10
	addq	48(%rbp), %r10
	cmpl	$8, 120(%rsp)
	movl	%esi, (%r10)
	je	.L5824
	imulq	%r12, %rdi
	movzwl	128(%rsp), %esi
	movl	124(%rsp), %r8d
	addq	%r13, %rsi
	addq	%rsi, %rdi
	addq	%rdi, %r15
	testl	%r8d, %r8d
	je	.L5758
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
	jmp	.L5757
	.p2align 4,,10
.L5821:
	movl	%eax, 124(%rsp)
.L5751:
	cmpq	$0, 136(%rsp)
	je	.L5752
	cmpq	$0, 64(%rbp)
	jne	.L5752
	.p2align 4,,10
.L5749:
	xorl	%ebx, %ebx
.L5745:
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
.L5777:
	xorl	%eax, %eax
	jmp	.L5750
.L5780:
	xorl	%r14d, %r14d
	.p2align 4,,10
.L5754:
	movl	76(%rsp), %edx
	movq	%r14, %rcx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	movq	%rax, %rbx
	je	.L5749
	movq	64(%rsp), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.L5771:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L5771
	movq	64(%rsp), %rdi
	cmpq	$1024, %rbx
	movl	$0, 8(%rdi)
	leaq	1024(%rdi), %rax
	leaq	(%rdi,%rbx), %rdx
	jbe	.L5775
	.p2align 4,,10
.L5774:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L5774
.L5775:
	leaq	152(%rsp), %rax
	movl	76(%rsp), %r9d
	movq	%r14, %r8
	movq	%rax, 40(%rsp)
	movl	80(%rsp), %eax
	movq	48(%rbp), %rdx
	movq	64(%rsp), %rcx
	movl	%eax, 32(%rsp)
	call	nxlayout
	testl	%eax, %eax
	je	.L5749
	movq	152(%rsp), %rdx
	salq	$10, %rdx
	cmpq	%rbx, %rdx
	jne	.L5749
	movq	64(%rsp), %rdi
	movl	%eax, 4(%rdi)
	jmp	.L5745
	.p2align 4,,10
.L5824:
	movq	104(%rsp), %rcx
	movq	%r14, %r9
	movl	%esi, %r8d
	movq	%rbx, %rdx
	movq	%r10, 128(%rsp)
	call	hrntx_key_encode
	movq	128(%rsp), %r10
	movq	%r14, 8(%r10)
	jmp	.L5757
	.p2align 4,,10
.L5822:
	movq	56(%rsp), %rcx
	movq	%r14, %r8
	movq	%r15, %rdx
	movq	%r10, 128(%rsp)
	call	nxnum_record
	testl	%eax, %eax
	je	.L5749
	movq	128(%rsp), %r10
	movq	%r14, 8(%r10)
	jmp	.L5757
	.p2align 4,,10
.L5778:
	movl	$1, 84(%rsp)
	jmp	.L5751
	.p2align 4,,10
.L5823:
	movq	112(%rsp), %r14
	movq	48(%rsp), %rsi
	movq	%r14, %rbx
	shrq	%rbx
	je	.L5825
	movq	48(%rbp), %rdi
	movl	80(%rsp), %r12d
	movq	104(%rsp), %r13
	.p2align 4,,10
.L5763:
	movl	204(%r13), %eax
	movl	%r12d, %r9d
	movq	%r14, %r8
	movq	%rdi, %rcx
	subq	$1, %rbx
	movq	%rbx, %rdx
	movl	%eax, 32(%rsp)
	call	nxsort_sift
	testq	%rbx, %rbx
	jne	.L5763
	movq	%r14, %rbx
	movq	48(%rbp), %r12
	movq	%r14, %rdi
	salq	$4, %rbx
	movl	80(%rsp), %r13d
	addq	48(%rbp), %rbx
	movq	104(%rsp), %r15
	.p2align 4,,10
.L5765:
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
	call	nxsort_sift
	cmpq	$1, %rdi
	jne	.L5765
	movq	104(%rsp), %rax
	movl	36(%rax), %eax
	testl	%eax, %eax
	je	.L5754
.L5776:
	movq	48(%rbp), %rdx
	salq	$4, %r14
	movq	%r14, %r10
	movq	88(%rsp), %r11
	xorl	%r14d, %r14d
	addq	%rdx, %r10
	movq	%rdx, %rbx
	jmp	.L5770
	.p2align 4,,10
.L5767:
	leaq	(%rbx,%rcx), %rax
	movl	(%rdx), %ecx
	addq	$1, %r14
	movq	%r8, 8(%rax)
	movl	%ecx, (%rax)
.L5769:
	addq	$16, %rdx
	cmpq	%rdx, %r10
	je	.L5754
.L5770:
	movq	%r14, %rcx
	movq	8(%rdx), %r8
	salq	$4, %rcx
	testq	%r14, %r14
	je	.L5767
	movq	-8(%rbx,%rcx), %r9
	xorl	%eax, %eax
	.p2align 4,,10
.L5768:
	movzbl	(%r8,%rax), %edi
	cmpb	%dil, (%r9,%rax)
	jne	.L5767
	addq	$1, %rax
	cmpq	%r11, %rax
	jb	.L5768
	jmp	.L5769
.L5825:
	movq	104(%rsp), %rax
	movl	36(%rax), %edx
	testl	%edx, %edx
	je	.L5754
	testq	%r14, %r14
	je	.L5754
	jmp	.L5776
	.p2align 4,,15
	.def	hrntx_file_create;	.scl	3;	.type	32;	.endef
hrntx_file_create:
	cmpb	$0, 40(%r8)
	movl	$1, %eax
	je	.L5910
	movzwl	30(%r9), %r10d
	cmpw	36(%r8), %r10w
	jnb	.L5910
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
	ja	.L5866
	cmpq	$200, 88(%rbp)
	jbe	.L5917
.L5866:
	movl	$1, %eax
.L5826:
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
.L5910:
	ret
	.p2align 4,,10
.L5917:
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
	je	.L5826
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
	je	.L5913
	cmpl	$64, %r15d
	je	.L5873
	cmpl	$84, %r15d
	je	.L5873
	movq	$0, 136(%rsp)
	cmpl	$78, %r15d
	je	.L5913
.L5829:
	movq	__imp_VirtualAlloc(%rip), %r10
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%rdi, %rdx
	movl	$12288, %r8d
	movq	%r10, 152(%rsp)
	call	*%r10
	testq	%rax, %rax
	movq	%rax, %r15
	je	.L5869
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
	je	.L5918
	.p2align 4,,10
.L5833:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%r11, %rax
	jne	.L5833
	movl	72(%rbp), %r11d
	testl	%r11d, %r11d
	setne	%r8b
	cmpq	$0, 88(%rbp)
	jne	.L5834
	movb	$6, (%r15)
	movb	$1, 2(%r15)
	movb	%r8b, 278(%r15)
	.p2align 4,,10
.L5863:
	movzwl	144(%rsp), %eax
	movb	%r14b, 14(%r15)
	movw	%ax, 12(%r15)
	xorl	%eax, %eax
	cmpl	$7, 128(%rbx)
	jne	.L5837
	movzwl	30(%rbx), %eax
	addq	$4, %rax
	salq	$4, %rax
	movzbl	13(%r12,%rax), %eax
.L5837:
	movb	%al, 16(%r15)
	movl	%esi, %eax
	movq	48(%rbp), %rcx
	shrw	%ax
	movw	%si, 18(%r15)
	movb	%al, 20(%r15)
	movl	%esi, %eax
	shrw	$9, %ax
	movb	%al, 21(%r15)
	xorl	%eax, %eax
	.p2align 4,,10
.L5838:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, 22(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, 56(%rbp)
	ja	.L5838
	movl	64(%rbp), %r10d
	testl	%r10d, %r10d
	je	.L5839
	movb	$1, 280(%r15)
.L5839:
	movl	108(%rsp), %eax
	movzwl	%si, %esi
	movzwl	144(%rsp), %edi
	leaq	1026(%r15), %rdx
	leaq	1028(%r15,%rsi,2), %r9
	addl	$1, %eax
	cltq
	leaq	2(%rax,%rax), %rcx
	.p2align 4,,10
.L5840:
	movq	%rcx, %rax
	movb	%cl, (%rdx)
	addq	$2, %rdx
	addq	%rdi, %rcx
	shrq	$8, %rax
	movb	%al, -1(%rdx)
	cmpq	%r9, %rdx
	jne	.L5840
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
	je	.L5914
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
	je	.L5914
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
	jne	.L5914
	movq	88(%rsp), %rcx
	leaq	384(%rsp), %rax
	movq	%rax, %rdx
	movq	%rax, 144(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L5853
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
	call	*__imp_CreateFileW(%rip)
	cmpq	$-1, %rax
	movq	%rax, %rdi
	je	.L5853
	xorl	%r14d, %r14d
	movq	%rbx, 136(%rsp)
	movq	__imp_WriteFile(%rip), %r12
	leaq	172(%rsp), %r13
	movq	%r14, %rbx
	movq	%r13, %r14
	movl	%esi, %r13d
	jmp	.L5851
	.p2align 4,,10
.L5920:
	movl	172(%rsp), %eax
	testl	%eax, %eax
	je	.L5848
	addq	%rax, %rbx
	cmpq	%rbx, %rsi
	jbe	.L5919
.L5851:
	movl	%r13d, %r8d
	movq	%r14, %r9
	movq	%rdi, %rcx
	movl	$0, 172(%rsp)
	movq	$0, 32(%rsp)
	leaq	(%r15,%rbx), %rdx
	subl	%ebx, %r8d
	call	*%r12
	testl	%eax, %eax
	jne	.L5920
.L5848:
	movq	%rdi, %rcx
	call	*__imp_CloseHandle(%rip)
	movl	96(%rbp), %edx
	testl	%edx, %edx
	jne	.L5916
.L5853:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r15, %rcx
	movq	__imp_VirtualFree(%rip), %rbx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	152(%rsp), %rcx
	call	*%rbx
	movl	$7, %eax
	jmp	.L5826
	.p2align 4,,10
.L5873:
	movq	%r13, %rax
	salq	$4, %rax
	addq	%r13, %rax
	movq	%rax, 136(%rsp)
	jmp	.L5829
	.p2align 4,,10
.L5914:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r15, %rcx
	movq	__imp_VirtualFree(%rip), %rbx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	152(%rsp), %rcx
	call	*%rbx
	movl	$1, %eax
	jmp	.L5826
	.p2align 4,,10
.L5913:
	movzwl	%r14w, %eax
	imulq	%r13, %rax
	movq	%rax, 136(%rsp)
	jmp	.L5829
	.p2align 4,,10
.L5834:
	movq	80(%rbp), %rcx
	movb	$7, (%r15)
	xorl	%eax, %eax
	movb	$1, 2(%r15)
	movb	%r8b, 278(%r15)
	.p2align 4,,10
.L5836:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, 282(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, 88(%rbp)
	jne	.L5836
	jmp	.L5863
	.p2align 4,,10
.L5869:
	movl	$8, %eax
	jmp	.L5826
.L5919:
	movq	%rdi, %rcx
	movq	136(%rsp), %rbx
	movq	__imp_CloseHandle(%rip), %rdi
	call	*%rdi
	testl	%eax, %eax
	je	.L5921
	movq	96(%rsp), %rax
	movq	1912(%rax), %rcx
	testq	%rcx, %rcx
	je	.L5854
	movq	$0, 1912(%rax)
	call	*%rdi
.L5854:
	movq	96(%rsp), %rax
	movq	1880(%rax), %rcx
	testq	%rcx, %rcx
	je	.L5855
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L5855:
	movq	96(%rsp), %rax
	movq	1888(%rax), %rcx
	testq	%rcx, %rcx
	je	.L5856
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L5856:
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
	je	.L5861
	movq	96(%rsp), %r8
	leal	-1(%rax), %ecx
	movl	$64, %eax
	addq	$65, %rcx
	.p2align 4,,10
.L5860:
	movzbl	(%rax,%rbx), %edx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L5860
.L5861:
	movq	312(%rsp), %rax
	movq	96(%rsp), %rdi
	movl	324(%rsp), %edx
	movq	%rax, 136(%rdi)
	movq	320(%rsp), %rax
	testl	%edx, %edx
	movq	%rax, 144(%rdi)
	je	.L5859
	movq	96(%rsp), %rdi
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %rdx
	leaq	152(%rdi), %rax
	leaq	158(%rdi,%rdx,2), %rcx
	.p2align 4,,10
.L5862:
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
	jne	.L5862
.L5859:
	xorl	%eax, %eax
	jmp	.L5826
.L5918:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r15, %rcx
	call	*__imp_VirtualFree(%rip)
	movl	$8, %eax
	jmp	.L5826
.L5921:
	movl	96(%rbp), %eax
	testl	%eax, %eax
	je	.L5853
.L5916:
	movq	144(%rsp), %rcx
	call	*__imp_DeleteFileW(%rip)
	jmp	.L5853
	.p2align 4,,15
	.globl	hrcdx_directory
	.def	hrcdx_directory;	.scl	2;	.type	32;	.endef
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
	ja	.L5926
	testq	%rcx, %rcx
	je	.L5926
	testl	$511, %edx
	jne	.L5926
	movzbl	17(%rcx), %eax
	xorl	%r9d, %r9d
	movzbl	16(%rcx), %r10d
	sall	$8, %eax
	orw	%ax, %r10w
	jne	.L5927
	movzbl	19(%rcx), %eax
	movzbl	18(%rcx), %r9d
	sall	$8, %eax
	orw	%ax, %r9w
	sete	%r9b
	movzbl	%r9b, %r9d
.L5927:
	movq	%r8, %rdi
	movq	%rdx, %rbx
	movl	$1, %r8d
	movl	$224, %edx
	movq	%rcx, %r15
	call	cxheader
	testl	%eax, %eax
	jne	.L5926
	movzbl	13(%rcx), %eax
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	12(%rcx), %eax
	orl	%edx, %eax
	cmpw	$10, %ax
	jne	.L5926
	movzbl	511(%rcx), %eax
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	510(%rcx), %eax
	orl	%edx, %eax
	cmpw	$1, %ax
	jne	.L5926
	cmpb	$0, 512(%rcx)
	jne	.L5926
	movl	(%rcx), %r12d
	cmpl	$1023, %r12d
	jbe	.L5926
	testl	$511, %r12d
	jne	.L5926
	leaq	-512(%rbx), %r13
	movl	%r12d, %eax
	cmpq	%r13, %rax
	ja	.L5926
	leaq	(%rcx,%rax), %r14
	movzbl	1(%r14), %edx
	movl	%edx, %ecx
	movzbl	(%r14), %edx
	sall	$8, %ecx
	orl	%ecx, %edx
	cmpw	$3, %dx
	jne	.L5926
	leaq	2(%r15,%rax), %rcx
	movzbl	1(%rcx), %esi
	sall	$8, %esi
	movl	%esi, %edx
	movzbl	(%rcx), %esi
	orl	%edx, %esi
	movzwl	%si, %esi
	leal	-1(%rsi), %edx
	cmpl	$7, %edx
	ja	.L5926
	cmpl	$-1, 4(%r15,%rax)
	jne	.L5926
	cmpl	$-1, 8(%r15,%rax)
	jne	.L5926
	leaq	128(%rsp), %rax
	movl	$10, %edx
	movq	%r14, %rcx
	movq	%rax, %r8
	movq	%rax, 80(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L5926
	leaq	116(%rsp), %rax
	xorl	%r15d, %r15d
	movq	%rax, 96(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 88(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	-1024(%rbx), %rax
	movq	%rax, 72(%rsp)
.L5934:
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
	call	cxkey
	testl	%eax, %eax
	jne	.L5926
	movl	116(%rsp), %eax
	cmpl	$1023, %eax
	jbe	.L5926
	testl	$511, %eax
	jne	.L5926
	movl	%eax, %edx
	cmpq	%rdx, %r13
	jb	.L5926
	cmpq	%rdx, 72(%rsp)
	jb	.L5926
	cmpl	%r12d, %eax
	je	.L5926
	leal	512(%rax), %r8d
	cmpl	%r12d, %r8d
	je	.L5926
	cmpb	$32, 160(%rsp)
	je	.L5926
	testq	%r15, %r15
	jne	.L5943
.L5928:
	movq	%r15, %rcx
	xorl	%edx, %edx
	movl	%eax, 68(%rsp)
	salq	$4, %rcx
	leaq	(%rdi,%rcx), %r11
	jmp	.L5931
.L5945:
	movabsq	$-8646911293074243583, %rax
	btq	%r10, %rax
	jnc	.L5926
	movb	%r9b, (%r11,%rdx)
	addq	$1, %rdx
	cmpq	$10, %rdx
	je	.L5944
.L5931:
	movq	104(%rsp), %r10
	movzbl	(%r10,%rdx), %r9d
	leal	-32(%r9), %r10d
	cmpb	$63, %r10b
	jbe	.L5945
	.p2align 4,,10
.L5926:
	xorl	%esi, %esi
.L5922:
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
.L5943:
	leal	-1(%r15), %ecx
	xorl	%edx, %edx
	salq	$4, %rcx
	addq	%rdi, %rcx
.L5930:
	movq	104(%rsp), %r11
	movzbl	(%r11,%rdx), %r11d
	cmpb	%r11b, (%rcx,%rdx)
	jne	.L5946
	addq	$1, %rdx
	cmpq	$10, %rdx
	jne	.L5930
	jmp	.L5926
.L5944:
	movl	68(%rsp), %eax
	xorl	%edx, %edx
	jmp	.L5932
.L5933:
	movq	%rdx, %r9
	salq	$4, %r9
	movl	12(%rdi,%r9), %r9d
	cmpl	%r9d, %eax
	je	.L5926
	leal	512(%r9), %r10d
	addq	$1, %rdx
	cmpl	%eax, %r10d
	je	.L5926
	cmpl	%r9d, %r8d
	je	.L5926
.L5932:
	cmpl	%edx, %ebx
	ja	.L5933
	addq	$1, %r15
	movl	%eax, 12(%rdi,%rcx)
	cmpl	%r15d, %esi
	ja	.L5934
	movl	144(%rsp), %eax
	movq	120(%rsp), %rdi
	movzwl	130(%rsp), %edx
	imull	%esi, %eax
	addl	$24, %eax
	subq	%rax, %rdi
	cmpq	%rdx, %rdi
	jne	.L5926
	jmp	.L5922
.L5946:
	jb	.L5928
	jmp	.L5926
	.p2align 4,,15
	.def	hrcdx_key_space;	.scl	3;	.type	32;	.endef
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
	jne	.L5947
	testl	%eax, %eax
	je	.L5947
	subl	$1, %eax
	movq	%rsi, %r8
	movl	%r12d, %r9d
	salq	$4, %rax
	leaq	16(%rsi,%rax), %rsi
	.p2align 4,,10
.L5949:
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
	jne	.L5949
.L5947:
	leaq	-32(%rbp), %rsp
	movq	%r11, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,15
	.def	hrdbf_app_order_name;	.scl	3;	.type	32;	.endef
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
	jne	.L5955
	imulq	$260, %rcx, %rcx
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	leaq	119784(%r9,%rcx), %r10
	xorl	%r9d, %r9d
	addq	%r11, %r10
	movzbl	(%r10), %edx
	testb	%dl, %dl
	jne	.L5956
	jmp	.L5954
	.p2align 4,,10
.L5978:
	cmpb	$46, %dl
	movzbl	(%r10,%rcx), %edx
	cmove	%r9, %rax
	movq	%rcx, %r9
	testb	%dl, %dl
	je	.L5977
.L5956:
	leaq	1(%r9), %rcx
	cmpb	$47, %dl
	je	.L5967
	cmpb	$92, %dl
	jne	.L5978
.L5967:
	movzbl	(%r10,%rcx), %edx
	xorl	%eax, %eax
	movq	%rcx, %rbx
	movq	%rcx, %r9
	testb	%dl, %dl
	jne	.L5956
.L5977:
	testq	%rax, %rax
	cmove	%rcx, %rax
	cmpq	%rax, %rbx
	jnb	.L5968
	movq	%rbx, %rcx
	subq	%rbx, %r8
	.p2align 4,,10
.L5964:
	movzbl	(%r10,%rcx), %edx
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r11b
	cmovb	%r9d, %edx
	movb	%dl, (%r8,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.L5964
	subq	%rbx, %rax
.L5954:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L5955:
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
	jbe	.L5954
	movl	%ebx, %edx
	salq	$4, %rdx
	leaq	(%rsi,%rdx), %rbx
	.p2align 4,,10
.L5959:
	movzbl	(%rbx,%rax), %edx
	cmpb	$32, %dl
	je	.L5954
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.L5959
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
.L5968:
	xorl	%eax, %eax
	jmp	.L5954
	.p2align 4,,15
	.def	hrdbfw_app_ordnumber.part.69;	.scl	3;	.type	32;	.endef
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
	je	.L5980
	movq	%rdx, %r15
	xorl	%esi, %esi
	movl	$0, 60(%rsp)
	movq	%rcx, %r13
	leaq	34208(%rax), %rdi
	movq	%rax, 48(%rsp)
	movq	%r10, %r12
	movq	%rdi, 40(%rsp)
	.p2align 4,,10
.L5981:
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
	jmp	.L5993
	.p2align 4,,10
.L6008:
	movl	119284(%r12), %r10d
	testl	%r10d, %r10d
	je	.L5983
	movl	119264(%r12), %eax
	leaq	hrdbf_wa_tab(%rip), %r10
	movq	%rax, %r8
	imulq	$1928, %rax, %rax
	addq	48(%rsp), %rax
	addq	%r10, %rax
	cmpq	$0, 34208(%rax)
	je	.L5983
	cmpl	60(%rsp), %r8d
	je	.L6006
	.p2align 4,,10
.L5983:
	addl	$1, %ebx
.L5993:
	testl	%edx, %edx
	movl	$1, %eax
	cmovne	%ecx, %eax
	cmpl	%eax, %ebx
	jnb	.L6007
	addq	$1, %rsi
	testq	%r15, %r15
	je	.L6008
	movl	60(%rsp), %ecx
	movq	%r13, %r8
	movl	%ebx, %edx
	call	hrdbf_app_order_name
	cmpq	%rax, %r15
	je	.L5995
.L6005:
	movl	1872(%rdi), %ecx
	movl	1924(%rdi), %edx
	jmp	.L5983
	.p2align 4,,10
.L5995:
	xorl	%ecx, %ecx
	jmp	.L5986
	.p2align 4,,10
.L5989:
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jbe	.L5987
.L5986:
	movzbl	(%r14,%rcx), %edx
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %edx
	cmpb	%dl, 0(%r13,%rcx)
	je	.L5989
.L5987:
	cmpq	%rcx, %rax
	jne	.L6005
.L5979:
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
.L6006:
	movl	36132(%rax), %r9d
	xorl	%r8d, %r8d
	testl	%r9d, %r9d
	je	.L5984
	movl	36084(%rax), %r8d
.L5984:
	cmpl	%r8d, %ebx
	jne	.L5983
	jmp	.L5979
	.p2align 4,,10
.L6007:
	addl	$1, 60(%rsp)
	movq	%r14, %r13
	movl	60(%rsp), %eax
	cmpl	119268(%r12), %eax
	jb	.L5981
.L5980:
	xorl	%esi, %esi
	jmp	.L5979
	.section .rdata,"dr"
	.align 8
.LC189:
	.ascii "hbc: order selector must be integer or string\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_meta_order;	.scl	3;	.type	32;	.endef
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
	je	.L6010
	ja	.L6011
	testl	%edx, %edx
	je	.L6012
	cmpl	$1, %edx
	jne	.L6014
.L6013:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %rax, %rax
	leaq	(%rdx,%rax), %rcx
	movl	119284(%rcx), %r9d
	testl	%r9d, %r9d
	je	.L6018
	movl	119264(%rcx), %ecx
	movq	%rcx, %r9
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rax
	addq	%rax, %rdx
	cmpq	$0, 34208(%rdx)
	je	.L6018
	movl	%r9d, (%rbx)
	movl	36132(%rdx), %r11d
	xorl	%eax, %eax
	testl	%r11d, %r11d
	je	.L6048
	movl	36084(%rdx), %eax
.L6048:
	movl	%eax, (%r8)
	movq	-8(%rbp), %rbx
	movl	$1, %eax
	leave
	ret
	.p2align 4,,10
.L6010:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %rdx, %rdx
	cmpb	$0, 40(%rcx,%rdx)
	je	.L6018
	movq	-8(%rax), %rdx
	movq	%rax, %rcx
	movq	%r8, 32(%rbp)
	call	hrdbfw_app_ordnumber.part.69
	movq	32(%rbp), %r8
	testq	%rax, %rax
	je	.L6018
.L6015:
	testq	%rax, %rax
	js	.L6018
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rdx
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rdx, %rcx
	movl	119268(%rcx), %r11d
	testl	%r11d, %r11d
	jne	.L6049
.L6018:
	xorl	%eax, %eax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L6011:
	cmpl	$4, %edx
	je	.L6010
	cmpl	$9, %edx
	jne	.L6014
.L6012:
	testq	%rax, %rax
	je	.L6013
	jmp	.L6015
	.p2align 4,,10
.L6049:
	xorl	%r9d, %r9d
	jmp	.L6022
	.p2align 4,,10
.L6051:
	movl	%edx, %r10d
.L6020:
	cmpq	%r10, %rax
	jbe	.L6050
	addl	$1, %r9d
	subq	%rdx, %rax
	addq	$1928, %rcx
	cmpl	%r9d, %r11d
	je	.L6018
.L6022:
	movl	36132(%rcx), %r10d
	movl	36080(%rcx), %edx
	testl	%r10d, %r10d
	jne	.L6051
	movl	$1, %r10d
	movl	$1, %edx
	jmp	.L6020
	.p2align 4,,10
.L6050:
	movl	%r9d, (%rbx)
	subl	$1, %eax
	jmp	.L6048
.L6014:
	leaq	.LC189(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.def	hrcdx_open_tag.part.65;	.scl	3;	.type	32;	.endef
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
	je	.L6057
	cmpl	80(%rbp), %edi
	jbe	.L6057
	movzbl	17(%rbx), %eax
	xorl	%r9d, %r9d
	movzbl	16(%rbx), %edx
	sall	$8, %eax
	orw	%ax, %dx
	je	.L6182
.L6056:
	movl	80(%rbp), %eax
	xorl	%r8d, %r8d
	movl	$96, %edx
	salq	$4, %rax
	movl	76(%rsp,%rax), %r15d
	leaq	(%rbx,%r15), %rax
	movq	%rax, %rcx
	movq	%rax, 56(%rsp)
	call	cxheader
	testl	%eax, %eax
	jne	.L6052
	leaq	510(%rbx,%r15), %rdx
	movzbl	1(%rdx), %esi
	movl	%esi, %eax
	movzbl	(%rdx), %esi
	sall	$8, %eax
	orl	%eax, %esi
	movzwl	%si, %esi
	leaq	-2(%rsi), %rax
	cmpq	$254, %rax
	ja	.L6057
	leal	512(%r15), %r11d
	leaq	(%rsi,%r11), %r8
	cmpb	$0, -1(%rbx,%r8)
	jne	.L6057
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
	je	.L6058
	testb	%cl, %cl
	jne	.L6057
	testb	$8, (%rax)
	jne	.L6057
.L6058:
	testw	%r10w, %r10w
	je	.L6057
	movzwl	%r10w, %r9d
	leaq	(%rsi,%r9), %rdx
	cmpq	$512, %rdx
	ja	.L6057
	subq	$1, %r9
	addq	%rbx, %r8
	cmpb	$0, (%r8,%r9)
	jne	.L6057
	testb	$8, (%rax)
	je	.L6059
	cmpw	$1, %r10w
	movq	%r11, 40(%rsp)
	je	.L6057
	movq	40(%rbp), %rdx
	leaq	512(%r15,%rsi), %rax
	movq	%r14, %rcx
	leaq	(%rbx,%rax), %r8
	call	hrntx_filter_compile
	movq	40(%rsp), %r11
	testl	%eax, %eax
	je	.L6057
.L6061:
	leaq	(%rbx,%r11), %rax
	subq	$1, %rsi
	cmpb	$0, (%rax)
	je	.L6057
	xorl	%r9d, %r9d
	jmp	.L6060
	.p2align 4,,10
.L6062:
	cmpb	$0, (%rax,%r9)
	je	.L6057
.L6060:
	addq	$1, %r9
	cmpq	%rsi, %r9
	jne	.L6062
	movq	40(%rbp), %rdx
	leaq	512(%rbx,%r15), %r8
	movq	%r14, %rcx
	call	cxshape
	testl	%eax, %eax
	je	.L6057
	leaq	12(%rbx,%r15), %r8
	movzwl	28(%r14), %ecx
	movzbl	1(%r8), %eax
	sall	$8, %eax
	movl	%eax, %edx
	movzbl	(%r8), %eax
	orl	%edx, %eax
	cmpw	%ax, %cx
	jne	.L6057
	movq	40(%rbp), %rax
	movl	16(%rax), %r8d
	movl	$3, %eax
	cmpq	56(%rbp), %r8
	ja	.L6052
	testl	%r8d, %r8d
	je	.L6125
	cmpq	$0, 48(%rbp)
	je	.L6052
.L6125:
	movq	32(%rbp), %rax
	leaq	7(%r8), %rdx
	shrq	$3, %rdx
	shrq	$9, %rax
	addq	$7, %rax
	shrq	$3, %rax
	cmpq	$0, 64(%rbp)
	movq	%rax, %r10
	je	.L6116
	leaq	(%rax,%rdx), %rsi
	cmpq	72(%rbp), %rsi
	movl	$3, %eax
	ja	.L6052
	movl	128(%r14), %r13d
	testl	%r13d, %r13d
	je	.L6064
	movq	72(%rbp), %r11
	imulq	%r8, %rcx
	subq	%rdx, %r11
	movq	%r11, %rdx
	subq	%r10, %rdx
	cmpq	%rcx, %rdx
	jb	.L6052
.L6064:
	movq	64(%rbp), %rax
	movq	%rsi, %rdx
	addq	%rax, %rdx
	testq	%rsi, %rsi
	je	.L6069
	.p2align 4,,10
.L6065:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L6065
.L6069:
	movq	64(%rbp), %rax
	movzbl	(%rax), %eax
	testb	$1, %al
	jne	.L6066
	movq	64(%rbp), %rcx
	orl	$1, %eax
	movb	%al, (%rcx)
.L6066:
	testb	$2, %al
	jne	.L6070
	movq	64(%rbp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.L6070:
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
	jne	.L6071
	orl	%ecx, %edx
	movb	%dl, (%rax)
.L6071:
	xorl	%r8d, %r8d
	movl	$1, %r9d
	.p2align 4,,10
.L6074:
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
	jne	.L6072
	orl	%r11d, %ecx
	movb	%cl, (%rdx)
.L6072:
	addl	$1, %eax
	movl	%r9d, %edx
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	64(%rbp), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.L6073
	orl	%ecx, %edx
	movb	%dl, (%rax)
.L6073:
	addq	$1, %r8
	addq	$16, %r12
	cmpq	%rdi, %r8
	jb	.L6074
	movq	64(%rbp), %rax
	movl	128(%r14), %r11d
	addq	%r10, %rax
	testl	%r11d, %r11d
	je	.L6076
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
.L6077:
	leaq	448(%rsp), %rcx
	movq	%rsi, 496(%rsp)
	movabsq	$-4294967296, %rax
	leaq	64(%rcx), %rdi
	movq	%rax, 504(%rsp)
	leaq	320(%rcx), %rdx
	movq	%rdi, %rax
	.p2align 4,,10
.L6078:
	movl	$0, 256(%rax)
	addq	$4, %rax
	movl	$0, -4(%rax)
	cmpq	%rax, %rdx
	jne	.L6078
	movq	56(%rsp), %rax
	xorl	%r8d, %r8d
	movl	(%rax), %edx
	call	cxvisit
	movl	40(%r14), %r10d
	testl	%r10d, %r10d
	jne	.L6079
	leaq	192(%rsp), %r13
	testl	%eax, %eax
	movl	$1, %esi
	jne	.L6096
	.p2align 4,,10
.L6103:
	movq	40(%rbp), %rax
	movl	16(%rax), %eax
	cmpq	%rsi, %rax
	jb	.L6105
	movq	40(%rbp), %rdx
	movl	%esi, %r8d
	movq	%r14, %rcx
	movl	%esi, %r12d
	call	hrntx_filter_match
	testl	%eax, %eax
	js	.L6181
	je	.L6179
	movq	488(%rsp), %rdx
	leaq	-1(%rsi), %rax
	subl	$1, %r12d
	shrq	$3, %rax
	andl	$7, %r12d
	movzbl	(%rdx,%rax), %eax
	btl	%r12d, %eax
	jc	.L6179
	movl	36(%r14), %r8d
	testl	%r8d, %r8d
	jne	.L6183
.L6181:
	movl	$4, %eax
.L6096:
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
	jmp	.L6052
	.p2align 4,,10
.L6059:
	cmpw	$1, %r10w
	je	.L6061
	.p2align 4,,10
.L6057:
	movl	$2, %eax
.L6052:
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
.L6182:
	movzbl	19(%rbx), %eax
	xorl	%r9d, %r9d
	movzbl	18(%rbx), %edx
	sall	$8, %eax
	orw	%ax, %dx
	sete	%r9b
	jmp	.L6056
	.p2align 4,,10
.L6179:
	movl	40(%r14), %r9d
	testl	%r9d, %r9d
	jne	.L6105
	addq	$1, %rsi
	jmp	.L6103
.L6076:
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
	jmp	.L6077
.L6183:
	movq	40(%rbp), %rdx
	movq	%r13, %r9
	movl	%esi, %r8d
	movq	%r14, %rcx
	movl	504(%rsp), %r12d
	call	cxencode
	testl	%r12d, %r12d
	je	.L6120
	movq	(%r14), %rax
	movq	%r15, 56(%rsp)
	xorl	%r11d, %r11d
	movzbl	192(%rsp), %ecx
	movq	%rbx, 24(%rbp)
	movzwl	28(%r14), %r9d
	movq	%rax, %rbx
	movl	%ecx, %r15d
	.p2align 4,,10
.L6094:
	movl	%r12d, %r10d
	movq	48(%rbp), %rcx
	subl	%r11d, %r10d
	shrl	%r10d
	testq	%r9, %r9
	leal	(%r10,%r11), %eax
	movq	%rax, %r10
	movl	4(%rcx,%rax,8), %r8d
	je	.L6121
	addq	%rbx, %r8
	movzbl	(%r8), %edx
	cmpb	%dl, %r15b
	jne	.L6122
	xorl	%eax, %eax
	jmp	.L6091
	.p2align 4,,10
.L6093:
	movzbl	(%r8,%rax), %edx
	movzbl	0(%r13,%rax), %ecx
	cmpb	%cl, %dl
	jne	.L6090
.L6091:
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.L6093
.L6121:
	movl	%r10d, %r12d
.L6089:
	cmpl	%r12d, %r11d
	jb	.L6094
	movq	56(%rsp), %r15
	movq	24(%rbp), %rbx
.L6088:
	cmpl	%r11d, 504(%rsp)
	je	.L6181
	movzwl	28(%r14), %ecx
	movq	48(%rbp), %rax
	movq	(%r14), %rdx
	movl	40(%r14), %r8d
	testq	%rcx, %rcx
	movl	4(%rax,%r11,8), %eax
	je	.L6174
	addq	%rax, %rdx
	movzbl	(%rdx), %eax
	cmpb	%al, 192(%rsp)
	jne	.L6181
	xorl	%eax, %eax
	jmp	.L6099
.L6101:
	movzbl	0(%r13,%rax), %r10d
	cmpb	%r10b, (%rdx,%rax)
	jne	.L6181
.L6099:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L6101
.L6174:
	addq	$1, %rsi
	testl	%r8d, %r8d
	je	.L6103
.L6105:
	xorl	%edx, %edx
	jmp	.L6107
	.p2align 4,,10
.L6184:
	movl	256(%rdi), %ecx
	xorl	%eax, %eax
	cmpl	$-1, %ecx
	setne	%al
	sete	%cl
.L6106:
	addq	$1, %rdx
	addq	$4, %rdi
	cmpq	$63, %rdx
	ja	.L6126
	testb	%cl, %cl
	je	.L6126
.L6107:
	movl	(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.L6184
	xorl	%eax, %eax
	movl	$1, %ecx
	jmp	.L6106
.L6122:
	movl	%r15d, %ecx
	.p2align 4,,10
.L6090:
	cmpb	%dl, %cl
	jbe	.L6121
	leal	1(%r10), %r11d
	jmp	.L6089
.L6116:
	movl	$3, %eax
	jmp	.L6052
.L6120:
	xorl	%r11d, %r11d
	jmp	.L6088
	.p2align 4,,10
.L6126:
	testl	%eax, %eax
	jne	.L6096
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
	je	.L6111
	movl	%r8d, %eax
	shrl	%eax
	movl	%eax, %ecx
	je	.L6111
	movq	16(%r14), %rax
	leal	-1(%r8), %edx
	leaq	(%rax,%rdx,8), %rdx
	leaq	(%rax,%rcx,8), %r10
	.p2align 4,,10
.L6112:
	movq	(%rdx), %r9
	addq	$8, %rax
	subq	$8, %rdx
	movl	-8(%rax), %r8d
	movl	-4(%rax), %ecx
	movq	%r9, -8(%rax)
	movl	%r8d, 8(%rdx)
	movl	%ecx, 12(%rdx)
	cmpq	%r10, %rax
	jne	.L6112
.L6111:
	xorl	%eax, %eax
	jmp	.L6052
.L6079:
	testl	%eax, %eax
	je	.L6105
	jmp	.L6096
	.p2align 4,,15
	.globl	hrcdx_open_tag
	.def	hrcdx_open_tag;	.scl	2;	.type	32;	.endef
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
	je	.L6185
	cmpb	$0, 40(%r9)
	jne	.L6190
.L6185:
	movl	$1, %eax
	ret
	.p2align 4,,10
.L6190:
	jmp	hrcdx_open_tag.part.65
	.p2align 4,,15
	.def	hrntx_file_read_cdx;	.scl	3;	.type	32;	.endef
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
	jne	.L6191
	testl	%edx, %edx
	movq	104(%rsp), %r9
	je	.L6197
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
	jmp	.L6196
	.p2align 4,,10
.L6207:
	addq	$1, %rdi
	addq	88(%rsp), %r15
	addq	$208, %r14
	cmpl	%edi, 1872(%rsi)
	jbe	.L6197
.L6196:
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
	je	.L6207
.L6191:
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
.L6197:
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
	je	.L6195
	leaq	64(%rsi), %rax
	subl	$1, %edx
	leaq	65(%rsi,%rdx), %r8
	.p2align 4,,10
.L6200:
	movzbl	208(%rax,%rcx), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rax, %r8
	jne	.L6200
.L6195:
	imulq	$208, %r9, %rax
	addq	%rsi, %rax
	movq	344(%rax), %rdx
	movq	%rdx, 136(%rsi)
	movl	356(%rax), %r8d
	movq	352(%rax), %rax
	testl	%r8d, %r8d
	movq	%rax, 144(%rsi)
	je	.L6199
	leaq	360(%rsi,%rcx), %rdx
	leal	-1(%r8), %ecx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	152(%rsi), %rax
	leaq	158(%rsi,%rcx,2), %r8
	.p2align 4,,10
.L6201:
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
	jne	.L6201
.L6199:
	xorl	%eax, %eax
	jmp	.L6191
	.p2align 4,,15
	.def	hrntx_file_open;	.scl	3;	.type	32;	.endef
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
	jne	.L6208
	testl	%r12d, %r12d
	movl	%r12d, 1924(%rbx)
	leaq	1912(%rbx), %r9
	leaq	1896(%rbx), %r8
	leaq	1880(%rbx), %rdx
	jne	.L6210
	movl	$0, 56(%rsp)
	movq	%rdi, %rcx
	movl	$0, 48(%rsp)
	movl	$1024, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot_ex
	testl	%eax, %eax
	jne	.L6225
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
	ja	.L6216
.L6215:
	addq	%r14, %rdx
	cmpq	$67108864, %rdx
	movq	%rdx, 1904(%rbx)
	jbe	.L6236
.L6216:
	movq	%rbx, %rcx
	movl	$4, %esi
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %esi
.L6208:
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
.L6210:
	movl	$0, 56(%rsp)
	movq	%rdi, %rcx
	movl	$0, 48(%rsp)
	movl	$512, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot_ex
	testl	%eax, %eax
	je	.L6237
.L6225:
	movl	%eax, %esi
.L6213:
	movq	%rbx, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %esi
	jmp	.L6208
	.p2align 4,,10
.L6237:
	movq	1896(%rbx), %rdx
	leaq	64(%rsp), %r8
	movq	1880(%rbx), %rcx
	call	hrcdx_directory
	testl	%eax, %eax
	movl	%eax, 1872(%rbx)
	je	.L6238
	movl	16(%r13), %ecx
	movl	%eax, %r15d
	movq	%r15, %r14
	imulq	%rcx, %r14
	movq	%rcx, %r9
	salq	$3, %r14
	cmpq	$67108864, %r14
	ja	.L6216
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
	jmp	.L6215
	.p2align 4,,10
.L6236:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, 1888(%rbx)
	je	.L6222
	testl	%r12d, %r12d
	je	.L6217
	movq	%r13, %rdx
	movq	%rbx, %rcx
	call	hrntx_file_read_cdx
.L6218:
	testl	%eax, %eax
	je	.L6208
	xorl	%esi, %esi
	cmpl	$5, %eax
	sete	%sil
	leal	1(%rsi,%rsi), %esi
	jmp	.L6213
	.p2align 4,,10
.L6217:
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
	jmp	.L6218
	.p2align 4,,10
.L6238:
	movl	$1, %esi
	jmp	.L6213
	.p2align 4,,10
.L6222:
	movl	$8, %esi
	jmp	.L6213
	.section .rdata,"dr"
.LC190:
	.ascii "out of memory\0"
	.align 8
.LC191:
	.ascii "unsupported table version or header flags\0"
.LC192:
	.ascii "unsupported field type\0"
.LC193:
	.ascii "record content invalid\0"
.LC194:
	.ascii "I/O error\0"
	.align 8
.LC195:
	.ascii "size or field-count limit exceeded\0"
.LC196:
	.ascii "table format not supported\0"
	.align 8
.LC197:
	.ascii "hbc: DBF filename length outside supported range\12\0"
	.align 8
.LC198:
	.ascii "hbc: DBF filename contains NUL\12\0"
	.align 8
.LC199:
	.ascii "hbc: DBF open mode outside supported range\12\0"
	.align 8
.LC200:
	.ascii "hbc: DBF alias longer than 63 characters\12\0"
	.align 8
.LC201:
	.ascii "hbc: DBF alias already in use by another open workarea\12\0"
.LC202:
	.ascii "hbc: DBF open rejected: \0"
.LC203:
	.ascii "hbc: HRVFP path too long\12\0"
.LC204:
	.ascii "cdxntxidx\0"
	.align 8
.LC205:
	.ascii "hbc: HRVFP sibling index found\12\0"
	.align 8
.LC206:
	.ascii "hbc: shared production CDX requires DBFCDX and a sibling path\12\0"
	.align 8
.LC207:
	.ascii "hbc: shared production CDX snapshot lock conflict\12\0"
	.align 8
.LC208:
	.ascii "hbc: shared production CDX DBF refresh failed\12\0"
	.align 8
.LC209:
	.ascii "hbc: shared write with sibling NTX is not supported\12\0"
	.align 8
.LC210:
	.ascii "hbc: shared production CDX invalid or missing\12\0"
	.align 8
.LC211:
	.ascii "hbc: shared production CDX snapshot unlock failed\12\0"
	.align 8
.LC212:
	.ascii "hbc: shared CDX snapshot close failed\12\0"
	.align 8
.LC213:
	.ascii "hbc: shared write with unmarked sibling CDX is not supported\12\0"
	.align 8
.LC214:
	.ascii "hbc: DBF only 8 workareas are supported (USE NEW with all of them open)\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_open_impl;	.scl	3;	.type	32;	.endef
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
	je	.L6240
	leaq	hrdbf_wa_tab(%rip), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.L6242:
	cmpb	$0, 40(%rcx)
	je	.L6241
	addl	$1, %eax
	addq	$126432, %rcx
	cmpl	$8, %eax
	jne	.L6242
	leaq	.LC214(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L6241:
	movl	%eax, hrdbf_wa_cur(%rip)
.L6240:
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	ja	.L6390
	xorl	%eax, %eax
	jmp	.L6244
	.p2align 4,,10
.L6319:
	movq	%rbx, %rax
.L6244:
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.L6391
	leaq	1(%rax), %rbx
	movb	%cl, 112(%rsp,%rax)
	leaq	112(%rsp), %r12
	cmpq	%rbx, %rdx
	jne	.L6319
	movq	%rax, 40(%rsp)
	movb	$0, 112(%rsp,%rdx)
	call	hrdbf_app_clear_view
	xorl	%ecx, %ecx
	call	hrdbf_app_close_orders
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	119280+hrdbf_wa_tab(%rip), %rdx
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
	ja	.L6392
	xorl	%r8d, %r8d
	cmpq	$1, 48(%rbp)
	seta	%r8b
	xorl	%r15d, %r15d
	movl	%r8d, 121876(%rdx)
	xorl	%edx, %edx
	jmp	.L6249
	.p2align 4,,10
.L6247:
	cmpq	%rdx, %rax
	je	.L6393
.L6320:
	movq	%r9, %rdx
.L6249:
	movzbl	(%rsi,%rdx), %r8d
	leaq	1(%rdx), %r9
	cmpb	$47, %r8b
	je	.L6334
	cmpb	$92, %r8b
	jne	.L6247
.L6334:
	cmpq	%rdx, %rax
	movq	%r9, %r15
	jne	.L6320
.L6393:
	cmpq	%rbx, %r15
	jnb	.L6250
	movq	%r15, %rdx
	jmp	.L6252
	.p2align 4,,10
.L6321:
	movq	%r8, %rdx
.L6252:
	cmpb	$46, (%rsi,%rdx)
	leaq	1(%rdx), %r8
	cmove	%rdx, %rbx
	cmpq	%rax, %rdx
	jne	.L6321
	imulq	$126432, %rcx, %rax
	addq	%r14, %rax
	testq	%rbx, %rbx
	movq	%rbx, 119776(%rax)
	movl	$0, 121868(%rax)
	je	.L6253
.L6317:
	imulq	$126432, %rcx, %r9
	imulq	$260, %rcx, %r8
	leaq	hrdbf_app_data_stem(%rip), %rax
	addq	%r14, %r9
	addq	%rax, %r8
	xorl	%eax, %eax
	jmp	.L6255
	.p2align 4,,10
.L6395:
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %edx
.L6254:
	movb	%dl, 119516(%r9,%rax)
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jbe	.L6394
.L6255:
	movzbl	(%rsi,%rax), %edx
	cmpb	$92, %dl
	jne	.L6395
	movl	$47, %edx
	jmp	.L6254
	.p2align 4,,10
.L6394:
	imulq	$260, %rcx, %rax
	leaq	hrdbf_app_data_stem(%rip), %rdx
	addq	%rdx, %rax
	testq	%r13, %r13
	movb	$0, (%rax,%rbx)
	je	.L6396
.L6256:
	leaq	47(%rsp), %r8
	xorl	%eax, %eax
	testq	%rdi, %rdi
	jne	.L6259
	jmp	.L6257
	.p2align 4,,10
.L6261:
	cmpq	$63, %rax
	je	.L6262
.L6259:
	movzbl	0(%r13,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpq	%rax, %rdi
	movb	%dl, (%r8,%rax)
	jne	.L6261
.L6257:
	movzbl	48(%rsp), %r9d
	leaq	hrdbf_wa_tab(%rip), %rdx
	xorl	%r8d, %r8d
	leaq	48(%rsp), %r10
	jmp	.L6269
	.p2align 4,,10
.L6265:
	addq	$1, %r8
	addq	$126432, %rdx
	cmpq	$8, %r8
	je	.L6397
.L6269:
	cmpq	%r8, %rcx
	je	.L6265
	cmpb	$0, 40(%rdx)
	je	.L6265
	cmpq	%rdi, 121944(%rdx)
	jne	.L6265
	testq	%rdi, %rdi
	je	.L6266
	cmpb	%r9b, 121880(%rdx)
	jne	.L6265
	xorl	%eax, %eax
	jmp	.L6267
	.p2align 4,,10
.L6268:
	movzbl	(%r10,%rax), %esi
	cmpb	%sil, 121880(%rdx,%rax)
	jne	.L6265
.L6267:
	addq	$1, %rax
	cmpq	%rax, %rdi
	jne	.L6268
.L6266:
	leaq	.LC201(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L6397:
	testq	%rdi, %rdi
	je	.L6270
	imulq	$126432, %rcx, %rax
	leaq	48(%rsp), %r8
	addq	%rdi, %r8
	leaq	121880(%r14,%rax), %rdx
	leaq	49(%rsp), %rax
	jmp	.L6271
	.p2align 4,,10
.L6398:
	movzbl	(%rax), %r9d
	addq	$1, %rax
.L6271:
	movb	%r9b, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %r8
	jne	.L6398
.L6270:
	imulq	$126432, %rcx, %rcx
	addq	%r14, %rcx
	cmpq	$3, 40(%rbp)
	movq	%rdi, 121944(%rcx)
	je	.L6272
	movl	48(%rbp), %r8d
	movq	%r12, %rdx
	call	hrdbf_file_open
	testl	%eax, %eax
	jne	.L6310
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_app_struct_path(%rip), %rsi
	imulq	$260, %rax, %rdx
	cmpq	$1, 48(%rbp)
	movb	$0, (%rsi,%rdx)
	jbe	.L6288
	imulq	$126432, %rax, %rdx
	addq	%r14, %rdx
	movq	32960(%rdx), %rcx
	testb	$1, 28(%rcx)
	je	.L6288
	movl	119512(%rdx), %r11d
	testl	%r11d, %r11d
	je	.L6289
	leaq	4(%rbx), %rdi
	cmpq	$259, %rdi
	ja	.L6289
	movq	34040(%rdx), %rcx
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	je	.L6399
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rcx
	addq	%r14, %rcx
	call	hrdbf_file_refresh_locked
	testl	%eax, %eax
	jne	.L6400
	cmpq	$3, 48(%rbp)
	leaq	1(%rbx), %r15
	movb	$46, 112(%rsp,%rbx)
	movb	$110, 112(%rsp,%r15)
	leaq	2(%rbx), %r13
	movb	$116, 112(%rsp,%r13)
	movb	$120, 115(%rsp,%rbx)
	movb	$0, 112(%rsp,%rdi)
	je	.L6401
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
	je	.L6314
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	addq	%rax, %r14
	movq	34040(%r14), %rcx
	movl	$4, 121864(%r14)
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.L6388
.L6300:
	leaq	.LC211(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L6272:
	movl	$4, %r8d
	movq	%r12, %rdx
	call	hrdbf_file_open
	testl	%eax, %eax
	je	.L6402
.L6310:
	cmpq	$0, 32(%rbp)
	movl	hrdbf_wa_cur(%rip), %edx
	je	.L6274
	testb	$1, 72(%rbp)
	je	.L6274
	movl	hrdbf_open_conflict(%rip), %ebx
	testl	%ebx, %ebx
	je	.L6274
	imulq	$126432, %rdx, %rdx
	movl	36(%rsp), %eax
	movl	$1, hrdbf_neterr(%rip)
	movl	%eax, hrdbf_wa_cur(%rip)
	xorl	%eax, %eax
	addq	%rdx, %r14
	movl	$0, 121876(%r14)
	movq	$0, 121944(%r14)
.L6239:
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
.L6396:
	cmpq	%rbx, %r15
	jnb	.L6323
	leaq	47(%rsp), %r8
	movq	%rbx, %rdi
	xorl	%eax, %eax
	leaq	(%rsi,%r15), %r11
	subq	%r15, %rdi
	jmp	.L6258
	.p2align 4,,10
.L6264:
	cmpq	$63, %rax
	je	.L6262
.L6258:
	movzbl	(%r11,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %edx
	cmpq	%rdi, %rax
	movb	%dl, (%r8,%rax)
	jne	.L6264
	jmp	.L6257
	.p2align 4,,10
.L6262:
	leaq	.LC200(%rip), %rcx
	call	hrdbf_app_fail
.L6402:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_app_struct_path(%rip), %rdx
	imulq	$260, %rax, %rax
	movb	$0, (%rdx,%rax)
	leaq	4(%rbx), %rax
	cmpq	$259, %rax
	ja	.L6403
	movb	$46, 112(%rsp,%rbx)
	xorl	%r13d, %r13d
	movl	$99, %edi
	addq	%r12, %rbx
	movb	$0, 112(%rsp,%rax)
	leaq	.LC204(%rip), %rsi
.L6279:
	movl	%r13d, %r14d
	xorl	%r15d, %r15d
	.p2align 4,,10
.L6287:
	xorl	%eax, %eax
	movl	%edi, %edx
	btl	%eax, %r15d
	jnc	.L6280
.L6405:
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
.L6280:
	movb	%dl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	je	.L6404
.L6282:
	leal	(%r14,%rax), %edx
	btl	%eax, %r15d
	movzbl	(%rsi,%rdx), %edx
	jc	.L6405
	movb	%dl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	jne	.L6282
.L6404:
	movq	%r12, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.L6406
	addl	$1, %r15d
	cmpl	$8, %r15d
	jne	.L6287
	addq	$3, %r13
	cmpq	$9, %r13
	je	.L6388
	movzbl	(%rsi,%r13), %edi
	jmp	.L6279
	.p2align 4,,10
.L6288:
	cmpq	$3, 48(%rbp)
	je	.L6407
	imulq	$126432, %rax, %rdx
	movl	119512(%r14,%rdx), %r10d
	testl	%r10d, %r10d
	je	.L6388
	leaq	4(%rbx), %rdi
	cmpq	$259, %rdi
	ja	.L6388
	leaq	2(%rbx), %r13
	leaq	3(%rbx), %rdx
	leaq	1(%rbx), %r15
.L6316:
	imulq	$260, %rax, %rax
	movb	$46, 112(%rsp,%rbx)
	movb	$99, 112(%rsp,%r15)
	movb	$100, 112(%rsp,%r13)
	movb	$120, 112(%rsp,%rdx)
	movb	$0, 112(%rsp,%rdi)
	addq	%rax, %rsi
	xorl	%eax, %eax
	jmp	.L6304
	.p2align 4,,10
.L6332:
	movq	%rdx, %rax
.L6304:
	movzbl	(%r12,%rax), %edx
	cmpq	%rax, %rdi
	movb	%dl, (%rsi,%rax)
	leaq	1(%rax), %rdx
	jne	.L6332
	movq	%r12, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	jne	.L6388
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	leaq	(%r14,%rax), %r8
	movl	121876(%r8), %r9d
	testl	%r9d, %r9d
	je	.L6305
	movl	$4, 121864(%r8)
	.p2align 4,,10
.L6388:
	movl	$1, %eax
	jmp	.L6239
.L6289:
	cmpq	$2, 48(%rbp)
	jne	.L6291
	imulq	$126432, %rax, %rax
	movl	$4, 121864(%r14,%rax)
	movl	$1, %eax
	jmp	.L6239
.L6250:
	imulq	$126432, %rcx, %rax
	addq	%r14, %rax
	movq	%rbx, 119776(%rax)
	movl	$0, 121868(%rax)
	jmp	.L6317
.L6253:
	imulq	$260, %rcx, %rax
	testq	%r13, %r13
	leaq	hrdbf_app_data_stem(%rip), %rdx
	movb	$0, (%rdx,%rax)
	jne	.L6256
.L6323:
	xorl	%edi, %edi
	jmp	.L6257
.L6407:
	leaq	4(%rbx), %rdi
	movl	$1, %eax
	cmpq	$259, %rdi
	ja	.L6239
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
	je	.L6302
	movq	%r12, %rcx
	movb	$99, 112(%rsp,%r15)
	movb	$100, 112(%rsp,%r13)
	call	hrntx_file_missing
	movq	40(%rsp), %rdx
	testl	%eax, %eax
	je	.L6408
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rcx
	movl	119512(%r14,%rcx), %ecx
	testl	%ecx, %ecx
	jne	.L6316
	jmp	.L6388
.L6305:
	movl	119264(%r8), %edx
	movl	$1, %r9d
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	movq	%r12, %rdx
	addq	%r14, %rcx
	call	hrntx_file_open
	testl	%eax, %eax
	movl	hrdbf_wa_cur(%rip), %eax
	je	.L6306
	imulq	$126432, %rax, %rax
	movl	$3, 121864(%r14,%rax)
	movl	$1, %eax
	jmp	.L6239
.L6391:
	leaq	.LC198(%rip), %rcx
	call	hrdbf_app_fail
.L6314:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %r8
	movl	119264(%r14,%r8), %eax
	imulq	$1928, %rax, %rcx
	addq	%r8, %rcx
	movq	36120(%r14,%rcx), %rcx
	testq	%rcx, %rcx
	je	.L6297
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L6409
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %r8
	movl	119264(%r14,%r8), %eax
	imulq	$1928, %rax, %rcx
	addq	%r8, %rcx
	movq	$0, 36120(%r14,%rcx)
.L6297:
	imulq	$260, %rdx, %rcx
	addq	$5, %rbx
	imulq	$126432, %rdx, %r9
	addq	%rcx, %rsi
	imulq	$260, %rax, %rcx
	xorl	%eax, %eax
	addq	%r9, %rcx
	addq	%r14, %rcx
.L6299:
	movzbl	(%r12,%rax), %r8d
	movb	%r8b, (%rsi,%rax)
	movb	%r8b, 119784(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rbx, %rax
	jne	.L6299
	imulq	$126432, %rdx, %rax
	movq	34040(%r14,%r9), %rcx
	addq	%r14, %rax
	movl	$1, 121864(%rax)
	movl	$1, 119268(%rax)
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	jne	.L6388
	jmp	.L6300
	.p2align 4,,10
.L6401:
	movq	%r12, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.L6302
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
	je	.L6314
	leaq	.LC210(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L6306:
	imulq	$126432, %rax, %rdx
	leaq	(%r14,%rdx), %rax
	movl	$1, 121864(%rax)
	movl	$1, 119268(%rax)
	movl	119264(%rax), %eax
	imulq	$260, %rax, %rax
	addq	%rdx, %rax
	addq	%rax, %r14
	xorl	%eax, %eax
	jmp	.L6307
.L6333:
	movq	%rdx, %rax
.L6307:
	movzbl	(%r12,%rax), %edx
	cmpq	%rax, %rdi
	movb	%dl, 119784(%r14,%rax)
	leaq	1(%rax), %rdx
	jne	.L6333
	jmp	.L6388
.L6406:
	leaq	.LC205(%rip), %rcx
	call	hrdbf_app_fail
.L6274:
	imulq	$126432, %rdx, %rdx
	cmpb	$0, 34048(%r14,%rdx)
	je	.L6276
	leaq	34048(%r14,%rdx), %rbx
.L6277:
	cmpb	$0, (%rbx)
	jne	.L6278
	leaq	.LC194(%rip), %rbx
	cmpl	$7, %eax
	je	.L6278
	leaq	.LC190(%rip), %rbx
	cmpl	$8, %eax
	je	.L6278
	leaq	.LC195(%rip), %rbx
	cmpl	$4, %eax
	je	.L6278
	leaq	.LC191(%rip), %rbx
	cmpl	$2, %eax
	je	.L6278
	leaq	.LC192(%rip), %rbx
	cmpl	$3, %eax
	je	.L6278
	leaq	.LC193(%rip), %rbx
	cmpl	$5, %eax
	leaq	.LC196(%rip), %rax
	cmovne	%rax, %rbx
.L6278:
	leaq	.LC202(%rip), %rcx
	call	hrdbf_app_write
	movq	%rbx, %rcx
	call	hrdbf_app_write
	leaq	.LC180(%rip), %rcx
	call	hrdbf_app_write
	call	hrdbf_app_exit
.L6276:
	leaq	32800(%r14,%rdx), %rbx
	jmp	.L6277
.L6392:
	leaq	.LC199(%rip), %rcx
	call	hrdbf_app_fail
.L6390:
	leaq	.LC197(%rip), %rcx
	call	hrdbf_app_fail
.L6291:
	leaq	.LC206(%rip), %rcx
	call	hrdbf_app_fail
.L6408:
	leaq	.LC213(%rip), %rcx
	call	hrdbf_app_fail
.L6302:
	leaq	.LC209(%rip), %rcx
	call	hrdbf_app_fail
.L6409:
	leaq	.LC212(%rip), %rcx
	call	hrdbf_app_fail
.L6403:
	leaq	.LC203(%rip), %rcx
	call	hrdbf_app_fail
.L6400:
	leaq	.LC208(%rip), %rcx
	call	hrdbf_app_fail
.L6399:
	leaq	.LC207(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC215:
	.ascii "hbc: DBF driver mode outside supported range\12\0"
	.align 8
.LC216:
	.ascii "hbc: HrDbTryUseArea requires NEW\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_open_staged;	.scl	3;	.type	32;	.endef
hrdbf_app_open_staged:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$64, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	movq	128(%rsp), %rsi
	movl	136(%rsp), %r10d
	testl	%r11d, %r11d
	jne	.L6430
	movl	hrdbf_app_stage_set(%rip), %eax
	xorl	%ebx, %ebx
	movl	$0, hrdbf_app_stage_set(%rip)
	movq	hrdbf_app_stage_len(%rip), %r11
	movq	$0, hrdbf_app_stage_len(%rip)
	testl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %rax
	cmove	%rbx, %rax
	cmpq	$3, %r9
	ja	.L6413
	movl	%r10d, %edi
	andl	$1, %edi
	cmpq	$3, %r9
	je	.L6431
	testq	%r8, %r8
	jne	.L6417
	testb	%dil, %dil
	jne	.L6432
.L6417:
	testq	%r11, %r11
	movl	$0, %ebx
	cmove	%rbx, %rax
	movl	hrdbf_default_cdx(%rip), %ebx
	cmpq	$2, %r9
	cmove	%rbx, %r9
.L6419:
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
.L6431:
	cmpq	$1, %rsi
	jne	.L6413
	testb	%dil, %dil
	jne	.L6413
	testq	%r11, %r11
	cmove	%rbx, %rax
	jmp	.L6419
.L6432:
	leaq	.LC216(%rip), %rcx
	call	hrdbf_app_fail
.L6413:
	leaq	.LC215(%rip), %rcx
	call	hrdbf_app_fail
.L6430:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC217:
	.ascii "hbc: shared CDX reload with unpublished changes\12\0"
	.align 8
.LC218:
	.ascii "hbc: shared production CDX reload failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_reload_production;	.scl	3;	.type	32;	.endef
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
	jne	.L6433
	movl	119264(%r8), %ecx
	imulq	$1928, %rcx, %r9
	leaq	(%r9,%rax), %rdx
	addq	%rbx, %rdx
	movl	36128(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.L6456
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
	jne	.L6437
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$126432, %r8, %rdx
	movl	119264(%rbx,%rdx), %r9d
	imulq	$1928, %r9, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	cmpl	%edi, 36080(%rax)
	jne	.L6437
	cmpl	%edi, %esi
	jnb	.L6437
	movq	36120(%rax), %rcx
	testq	%rcx, %rcx
	je	.L6440
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L6457
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$126432, %r8, %rdx
	movl	119264(%rbx,%rdx), %r9d
	imulq	$1928, %r9, %rax
	addq	%rdx, %rax
	movq	$0, 36120(%rbx,%rax)
.L6440:
	imulq	$1928, %r9, %rbp
	imulq	$126432, %r8, %r11
	leaq	0(%rbp,%r11), %rcx
	leaq	(%rbx,%rcx), %rdx
	movl	36132(%rdx), %r10d
	testl	%r10d, %r10d
	je	.L6442
	cmpl	$1, 36080(%rdx)
	ja	.L6458
.L6442:
	imulq	$126432, %r8, %r8
	addq	%r8, %rbx
	movl	119284(%rbx), %eax
	testl	%eax, %eax
	jne	.L6459
.L6433:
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
.L6459:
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
.L6458:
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
	leaq	34432+hrdbf_wa_tab(%rip), %r12
	movq	8(%r12,%r13), %r14
	movq	%r14, -200(%r12,%rcx)
	movzwl	34448(%r10), %r12d
	movw	%r12w, 34240(%rdx)
	leaq	34608+hrdbf_wa_tab(%rip), %r12
	movq	8(%r12,%r13), %r14
	movq	%r14, -200(%r12,%rcx)
	movl	34544(%r10), %r12d
	movl	%r12d, 34336(%rdx)
	movl	34452(%r10), %r12d
	movl	%r12d, 34244(%rdx)
	leaq	34448+hrdbf_wa_tab(%rip), %r12
	movq	8(%r12,%r13), %r14
	movq	%r14, -200(%r12,%rcx)
	movl	34476(%r10), %r12d
	movq	34464(%r10), %r10
	testl	%r12d, %r12d
	movq	%r10, 34256(%rdx)
	leaq	34464+hrdbf_wa_tab(%rip), %r10
	movq	8(%r10,%r13), %r13
	movq	%r13, -200(%r10,%rcx)
	je	.L6447
	leaq	1+hrdbf_wa_tab(%rip), %r10
	leal	-1(%r12), %ecx
	addq	%rbp, %r10
	addq	%r11, %r10
	addq	%rcx, %r10
	.p2align 4,,10
.L6446:
	movzbl	34480(%rdx,%rdi), %ecx
	addq	$1, %rdx
	movb	%cl, 34271(%rdx)
	cmpq	%r10, %rdx
	jne	.L6446
.L6447:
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
	leaq	34560+hrdbf_wa_tab(%rip), %r10
	movq	(%r10,%rcx), %r10
	leaq	34352+hrdbf_wa_tab(%rip), %rcx
	movq	%r10, (%rcx,%rdi)
	xorl	%ecx, %ecx
	testl	%r11d, %r11d
	je	.L6445
	.p2align 4,,10
.L6448:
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
	jne	.L6448
.L6445:
	imulq	$1928, %r9, %r9
	imulq	$126432, %r8, %rax
	addq	%rax, %r9
	movl	%esi, 36084(%rbx,%r9)
	jmp	.L6442
.L6456:
	leaq	.LC217(%rip), %rcx
	call	hrdbf_app_fail
.L6437:
	leaq	.LC218(%rip), %rcx
	call	hrdbf_app_fail
.L6457:
	leaq	.LC212(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.def	hrntx_file_cdx_replace;	.scl	3;	.type	32;	.endef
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
	call	memset
	movl	48(%rbp), %ebx
	testq	%rbx, %rbx
	je	.L6522
	movzwl	28(%rsi), %edx
	movl	$4, %eax
	leal	-1(%rdx), %ecx
	cmpl	$239, %ecx
	ja	.L6460
	leaq	236(%rsi), %r11
	xorl	%r14d, %r14d
.L6463:
	movq	%rdi, %rcx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.L6527
	movl	$67108864, %edx
	subq	%rax, %rdx
	cmpq	%r13, %rdx
	jb	.L6527
	addq	$1, %r14
	addq	%rax, %r13
	cmpq	%rbx, %r14
	je	.L6461
	movzwl	(%r11), %edx
	addq	$208, %r11
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	jbe	.L6463
.L6527:
	movl	$4, %eax
.L6460:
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
.L6522:
	movq	152(%rsp), %r13
.L6461:
	addq	$1, %rdi
	salq	$8, %rdi
	cmpq	$67108864, %r13
	movq	%rdi, 128(%rsp)
	ja	.L6527
	cmpq	$67108864, %rdi
	ja	.L6527
	movq	__imp_VirtualAlloc(%rip), %rax
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%r13, %rdx
	movl	$12288, %r8d
	movq	%rax, 144(%rsp)
	call	*%rax
	testq	%rax, %rax
	movq	%rax, %r14
	je	.L6528
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%rdi, %rdx
	movq	144(%rsp), %rax
	movl	$12288, %r8d
	call	*%rax
	testq	%rax, %rax
	movq	%rax, 136(%rsp)
	je	.L6580
	movl	48(%rbp), %eax
	subl	$1, %eax
	cmpl	$7, %eax
	ja	.L6578
	cmpq	152(%rsp), %r13
	jb	.L6578
	movq	16(%rbp), %rax
	movq	1880(%rax), %rdx
	movq	152(%rsp), %rax
	movzbl	16(%rdx), %ecx
	movzbl	17(%rdx), %r8d
	leaq	(%rax,%r14), %rdx
	movq	%r14, %rax
	.p2align 4,,10
.L6469:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L6469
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
	je	.L6470
	movabsq	$4776141424326345728, %rax
	movq	%rax, 16(%r14)
.L6470:
	movl	$1, %eax
	movq	32(%rbp), %r9
	movl	$65537, 504(%r14)
	movw	%ax, 510(%r14)
	movabsq	$-4294901757, %rax
	movq	%rax, 1024(%r14)
	movabsq	$-279430572277761, %rax
	movq	%rax, 1032(%r14)
	movabsq	$217303149039255552, %rax
	movq	%rax, 1040(%r14)
	movl	$1536, %eax
	movw	%ax, 1048(%r14)
	xorl	%eax, %eax
	movb	$0, 1050(%r14)
	.p2align 4,,10
.L6471:
	movzbl	(%r9,%rax), %edx
	movb	%dl, 1526(%r14,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.L6471
	cmpw	$0, 126(%rsp)
	movl	$352, %eax
	movl	$2560, 1536(%r14)
	movw	%r8w, 1548(%r14)
	movw	%ax, 1550(%r14)
	je	.L6472
	movl	$33555456, 1552(%r14)
.L6472:
	movl	$65538, 2040(%r14)
	movl	$2, %edi
	movw	%di, 2046(%r14)
	movzbl	(%rcx), %eax
	leaq	1536(%r14), %rdx
	movb	%al, 2048(%r14)
	leaq	1024(%r14), %rax
	.p2align 4,,10
.L6473:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L6473
	movzbl	48(%rbp), %eax
	movl	$3, %r10d
	testq	%rbx, %rbx
	movl	$1284, %r11d
	movw	%r10w, 1024(%r14)
	movq	$-256, 1027(%r14)
	movb	$-1, 1035(%r14)
	movb	%al, 1026(%r14)
	movabsq	$297254136800346111, %rax
	movq	%rax, 1038(%r14)
	movw	%r11w, 1046(%r14)
	je	.L6474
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
.L6486:
	movzwl	30(%r14), %r8d
	leaq	-1024(%rdi), %rax
	movq	%rax, %rcx
	.p2align 4,,10
.L6475:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rax
	jne	.L6475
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
.L6476:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 1014(%rbx,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.L6476
	movzwl	%r8w, %edx
	xorl	%eax, %eax
	salq	$4, %rdx
	addq	%r15, %rdx
	.p2align 4,,10
.L6477:
	cmpb	$0, 64(%rdx,%rax)
	je	.L6478
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L6477
.L6478:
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
	je	.L6480
	movb	$0, -1008(%rdi)
	movb	$4, -1007(%rdi)
	movb	$0, -1006(%rdi)
	movb	$2, -1005(%rdi)
.L6480:
	cmpl	$8, 128(%r14)
	je	.L6481
	xorl	%r8d, %r8d
	testq	%rax, %rax
	je	.L6577
	.p2align 4,,10
.L6482:
	movzbl	64(%rdx,%r8), %r9d
	movb	%r9b, 512(%rcx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rax
	jne	.L6482
	leal	1(%r8), %edx
	xorl	%eax, %eax
.L6483:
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
	ja	.L6485
	movl	16(%r15), %ecx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.L6485
	movq	112(%rsp), %rdx
	movq	152(%rsp), %r8
	subq	%r8, %rdx
	cmpq	%rdx, %rax
	ja	.L6485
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
	je	.L6485
	cmpq	%rax, 112(%rsp)
	jb	.L6485
	addq	$208, %r14
	addq	$1024, %r13
	addq	$16, %r12
	subq	$10, %rbx
	addq	$5, %rsi
	addq	$1024, %rdi
	cmpq	80(%rsp), %r13
	jne	.L6486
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
.L6579:
	movq	__imp_VirtualFree(%rip), %rax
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
	je	.L6581
	.p2align 4,,10
.L6489:
	movzbl	(%r14,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jb	.L6489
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
	ja	.L6582
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%r13, %rdx
	movq	144(%rsp), %rax
	movl	$12288, %r8d
	call	*%rax
	testq	%rax, %rax
	movq	%rax, 144(%rsp)
	je	.L6583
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
	jne	.L6492
	testq	%rbx, %rbx
	je	.L6498
	leaq	208(%r12), %rax
	xorl	%r15d, %r15d
	imulq	$208, %rbx, %r14
	movq	%rax, 128(%rsp)
	jmp	.L6497
	.p2align 4,,10
.L6496:
	addq	$208, %r15
	cmpq	%r14, %r15
	je	.L6498
.L6497:
	movl	200(%rsi,%r15), %eax
	testl	%eax, %eax
	je	.L6496
	movq	128(%rsp), %rax
	movl	$1, %edx
	leaq	(%rax,%r15), %rcx
	call	hrntx_reverse_view
	jmp	.L6496
.L6485:
	movq	104(%rsp), %r14
.L6578:
	movq	__imp_VirtualFree(%rip), %rax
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
	jmp	.L6460
.L6498:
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
	je	.L6495
	leaq	64(%r12), %rax
	subl	$1, %ecx
	leaq	65(%r12,%rcx), %r8
	.p2align 4,,10
.L6501:
	movzbl	208(%rax,%rdx), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%r8, %rax
	jne	.L6501
.L6495:
	imulq	$208, %r9, %rax
	movq	504(%rsp,%rax), %rdx
	movl	516(%rsp,%rax), %ecx
	movq	%rdx, 296(%rsp)
	movq	512(%rsp,%rax), %rdx
	testl	%ecx, %ecx
	movq	%rdx, 304(%rsp)
	je	.L6500
	subl	$1, %ecx
	addq	%r12, %rax
	movq	%r12, %rdx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	6(%r12,%rcx,2), %r8
	.p2align 4,,10
.L6504:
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
	jne	.L6504
.L6500:
	movq	16(%rbp), %rax
	movq	1912(%rax), %rcx
	testq	%rcx, %rcx
	je	.L6503
	call	*__imp_CloseHandle(%rip)
	movq	16(%rbp), %rax
	movq	$0, 1912(%rax)
.L6503:
	movq	16(%rbp), %rax
	movq	1880(%rax), %rcx
	testq	%rcx, %rcx
	je	.L6505
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	136(%rsp), %rax
	call	*%rax
.L6505:
	movq	16(%rbp), %rax
	movq	1888(%rax), %rcx
	testq	%rcx, %rcx
	je	.L6506
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	136(%rsp), %rax
	call	*%rax
.L6506:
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
	je	.L6516
	movq	16(%rbp), %rcx
	imulq	$208, %rbx, %rbx
	movq	%r12, %r8
	xorl	%r10d, %r10d
	leaq	366(%rcx), %r11
	.p2align 4,,10
.L6515:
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
	jne	.L6513
	jmp	.L6514
	.p2align 4,,10
.L6532:
	movq	%rdx, %rax
.L6513:
	movzbl	272(%r8,%rax), %edx
	cmpq	%rax, %r9
	movb	%dl, 272(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.L6532
.L6514:
	movq	344(%r8), %rax
	movl	356(%r8), %edx
	movq	%rax, 344(%rcx)
	movl	352(%r8), %eax
	testl	%edx, %edx
	movl	%edx, 356(%rcx)
	movl	%eax, 352(%rcx)
	je	.L6512
	leaq	(%r11,%r10), %r9
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%r9,%rdx,2), %rsi
	movq	%r8, %rdx
	leaq	360(%rcx), %rax
	.p2align 4,,10
.L6517:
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
	jne	.L6517
.L6512:
	addq	$208, %r10
	addq	$208, %r8
	addq	$208, %rcx
	cmpq	%rbx, %r10
	jne	.L6515
.L6516:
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
	je	.L6509
	movq	16(%rbp), %r8
	leal	-1(%rax), %ecx
	movl	$64, %eax
	addq	$65, %rcx
	.p2align 4,,10
.L6520:
	movzbl	(%rax,%r12), %edx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L6520
.L6509:
	movq	296(%rsp), %rax
	movq	16(%rbp), %rsi
	movl	308(%rsp), %ecx
	movq	%rax, 136(%rsi)
	movq	304(%rsp), %rax
	testl	%ecx, %ecx
	movq	%rax, 144(%rsi)
	je	.L6519
	movq	16(%rbp), %rax
	subl	$1, %ecx
	movq	%r12, %rdx
	movq	16(%rbp), %rsi
	leaq	(%rcx,%rcx,2), %rcx
	addq	$152, %rax
	leaq	158(%rsi,%rcx,2), %r8
	.p2align 4,,10
.L6521:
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
	jne	.L6521
.L6519:
	xorl	%eax, %eax
	jmp	.L6460
.L6474:
	movzwl	48(%rbp), %eax
	movb	$1, 1037(%r14)
	leal	(%rax,%rax,4), %edx
	movl	$488, %eax
	subl	%edx, %eax
	movb	%al, 1036(%r14)
	jmp	.L6579
.L6481:
	movl	144(%r14), %edx
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	je	.L6530
	.p2align 4,,10
.L6484:
	movq	136(%r14), %rax
	movzbl	(%rax,%r8), %eax
	movb	%al, 512(%rcx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rdx
	jne	.L6484
	leal	1(%r8), %eax
	movl	%eax, %edx
	movzbl	%ah, %eax
	jmp	.L6483
.L6528:
	movl	$8, %eax
	jmp	.L6460
.L6582:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	$4, %eax
	jmp	.L6460
.L6530:
	xorl	%eax, %eax
.L6577:
	movl	$1, %edx
	jmp	.L6483
.L6580:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	call	*__imp_VirtualFree(%rip)
	movl	$8, %eax
	jmp	.L6460
.L6492:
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
	jmp	.L6460
.L6583:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	$8, %eax
	jmp	.L6460
.L6581:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	movq	136(%rsp), %rax
	call	*%rax
	movl	$8, %eax
	jmp	.L6460
	.section .rdata,"dr"
.LC219:
	.ascii ".hr-last\0"
	.align 8
.LC220:
	.ascii "hbc: CDX retirement rollback failed; backup retained\12\0"
	.align 8
.LC221:
	.ascii "hbc: CDX retirement header rollback failed; index restored\12\0"
	.align 8
.LC222:
	.ascii "hbc: retired CDX snapshot close failed\12\0"
	.align 8
.LC223:
	.ascii "hbc: retired index snapshot close failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_orddestroy_internal;	.scl	3;	.type	32;	.endef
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
	jne	.L6739
	leaq	hrdbf_wa_tab(%rip), %rdi
	movl	%eax, %r15d
	imulq	$126432, %r15, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	je	.L6647
	movl	34028(%rax), %r11d
	testl	%r11d, %r11d
	je	.L6647
	movl	121876(%rax), %r10d
	testl	%r10d, %r10d
	jne	.L6647
	movq	%rcx, %rsi
	movl	119512(%rax), %ecx
	movq	%rdx, %rbx
	testl	%ecx, %ecx
	je	.L6740
	leaq	-1(%rdx), %rax
	cmpq	$9, %rax
	ja	.L6647
.L6666:
	cmpq	$255, %r9
	ja	.L6647
	xorl	%eax, %eax
	.p2align 4,,10
.L6591:
	cmpb	$0, (%rsi,%rax)
	je	.L6647
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.L6591
	testq	%r9, %r9
	je	.L6667
	movzbl	(%r8), %edx
	testb	%dl, %dl
	je	.L6647
	leaq	400(%rsp), %r10
	xorl	%eax, %eax
	jmp	.L6593
	.p2align 4,,10
.L6594:
	movzbl	1(%r8,%rax), %edx
	movq	%r11, %rax
	testb	%dl, %dl
	je	.L6647
.L6593:
	leaq	1(%rax), %r11
	movb	%dl, (%r10,%rax)
	cmpq	%r11, %r9
	jne	.L6594
	movq	%r11, %r13
	xorl	%r14d, %r14d
	xorl	%edx, %edx
	jmp	.L6596
	.p2align 4,,10
.L6742:
	cmpb	$92, %r8b
	je	.L6668
	cmpb	$46, %r8b
	cmove	%rdx, %r13
.L6595:
	cmpq	%rax, %rdx
	je	.L6741
	movq	%r9, %rdx
.L6596:
	movzbl	(%r10,%rdx), %r8d
	leaq	1(%rdx), %r9
	cmpb	$47, %r8b
	jne	.L6742
.L6668:
	movq	%r11, %r13
	movq	%r9, %r14
	jmp	.L6595
.L6744:
	cmpl	$1, 72(%rsp)
	movl	60(%rsp), %r12d
	movq	48(%rsp), %r15
	jne	.L6647
	movl	68(%rsp), %r14d
	movq	80(%rsp), %rsi
	movl	48(%rbp), %r9d
	imulq	$1928, %r14, %rbx
	leaq	34208(%rbx,%rsi), %r13
	addq	%rdi, %r13
	testl	%r9d, %r9d
	je	.L6609
	movl	1924(%r13), %r8d
	testl	%r8d, %r8d
	je	.L6678
	cmpl	$1, 1872(%r13)
	jne	.L6647
.L6678:
	movl	68(%rsp), %ecx
	testl	%ecx, %ecx
	jne	.L6647
	imulq	$126432, %r15, %rdx
	movq	80(%rsp), %rsi
	leaq	119784(%rdi,%rsi), %rsi
	addq	%rdi, %rdx
	movl	121864(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L6611
	subl	$1, %ecx
	jne	.L6647
	subl	$1, %eax
	jne	.L6647
	movq	32960(%rdx), %rax
	movzbl	28(%rax), %ebx
	testb	$1, %bl
	je	.L6647
	cmpl	$0, 36128(%rdx)
	jne	.L6647
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	je	.L6672
	leaq	672(%rsp), %r8
	xorl	%edx, %edx
	jmp	.L6618
	.p2align 4,,10
.L6743:
	cmpq	$259, %rax
	movq	%rax, %rdx
	je	.L6647
.L6618:
	movb	%cl, (%r8,%rdx)
	movzbl	1(%rsi,%rdx), %ecx
	leaq	1(%rdx), %rax
	testb	%cl, %cl
	jne	.L6743
	addq	$10, %rdx
	cmpq	$260, %rdx
	jbe	.L6616
	.p2align 4,,10
.L6647:
	xorl	%eax, %eax
.L6584:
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
.L6740:
	movl	48(%rbp), %r14d
	testl	%r14d, %r14d
	je	.L6647
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	jbe	.L6666
	jmp	.L6647
.L6741:
	cmpq	%r11, %r14
	je	.L6647
	cmpq	%r13, %r14
	je	.L6647
	cmpq	%r11, %r13
	jne	.L6592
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
.L6592:
	movb	$0, 400(%rsp,%r11)
	imulq	$126432, %r15, %rcx
	leaq	(%rdi,%rcx), %rax
	movq	%rcx, 80(%rsp)
	movl	119268(%rax), %r13d
	testl	%r13d, %r13d
	je	.L6647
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
	jmp	.L6608
	.p2align 4,,10
.L6599:
	movq	104(%rsp), %rax
	addl	$1, %r13d
	movl	119268(%rax), %eax
	cmpl	%r13d, %eax
	jbe	.L6744
.L6608:
	cmpq	$0, 96(%rsp)
	jne	.L6745
.L6598:
	movl	%r13d, %eax
	movq	88(%rsp), %rcx
	imulq	$1928, %rax, %rax
	leaq	(%rax,%rcx), %rdx
	movl	48(%rbp), %ecx
	orl	36132(%rdi,%rdx), %ecx
	je	.L6599
	movq	80(%rsp), %rcx
	xorl	%r15d, %r15d
	leaq	34208(%rcx,%rax), %r12
	addq	%rdi, %r12
	jmp	.L6600
	.p2align 4,,10
.L6601:
	addl	$1, %r15d
.L6600:
	movl	1924(%r12), %r10d
	movl	$1, %eax
	testl	%r10d, %r10d
	cmovne	1872(%r12), %eax
	cmpl	%eax, %r15d
	jnb	.L6599
	movl	%r15d, %edx
	movq	%r14, %r8
	movl	%r13d, %ecx
	call	hrdbf_app_order_name
	xorl	%edx, %edx
	cmpq	%rax, %rbx
	jne	.L6601
	.p2align 4,,10
.L6602:
	movzbl	(%rsi,%rdx), %eax
	leal	-97(%rax), %r8d
	leal	-32(%rax), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %eax
	cmpb	%al, (%r14,%rdx)
	jne	.L6603
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	ja	.L6602
.L6603:
	cmpq	%rdx, %rbx
	jne	.L6601
	addl	$1, 72(%rsp)
	movl	%r15d, 64(%rsp)
	movl	%r13d, 68(%rsp)
	jmp	.L6601
	.p2align 4,,10
.L6745:
	leaq	400(%rsp), %rcx
	call	hrdbf_app_find_bag
	cmpl	%r13d, %eax
	je	.L6598
	jmp	.L6599
.L6609:
	movq	88(%rsp), %rax
	addq	%rbx, %rax
	addq	%rdi, %rax
	cmpl	$1, 36080(%rax)
	jbe	.L6647
	movq	104(%rsp), %rsi
	movl	68(%rsp), %ecx
	cmpl	%ecx, 119264(%rsi)
	je	.L6746
.L6645:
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
	jne	.L6647
	movl	96(%rsp), %eax
	cmpl	$1, %eax
	jbe	.L6647
	movl	64(%rsp), %ecx
	cmpl	%eax, %ecx
	jnb	.L6647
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
.L6660:
	cmpl	%esi, 64(%rsp)
	je	.L6650
	cmpl	%esi, %r12d
	jne	.L6651
	movl	%r12d, %r9d
.L6655:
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
	je	.L6653
	leal	-1(%rax), %r10d
	addq	104(%rsp), %rcx
	xorl	%eax, %eax
	jmp	.L6658
	.p2align 4,,10
.L6675:
	movq	%r8, %rax
.L6658:
	movzbl	34480(%rdx,%rax), %r8d
	cmpq	%r10, %rax
	movb	%r8b, 64(%rcx,%rax)
	leaq	1(%rax), %r8
	jne	.L6675
.L6653:
	imulq	$208, %r9, %r9
	movq	34552(%rdx), %rax
	movl	34564(%rdx), %ecx
	movq	%rax, 1608(%rsp,%r9)
	movl	34560(%rdx), %eax
	testl	%ecx, %ecx
	movl	%ecx, 1620(%rsp,%r9)
	movl	%eax, 1616(%rsp,%r9)
	je	.L6657
	movq	104(%rsp), %rax
	subl	$1, %ecx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%r9, %rax
	addq	72(%rsp), %r9
	leaq	(%r9,%rcx,2), %r9
	movq	%rdx, %rcx
	.p2align 4,,10
.L6659:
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
	jne	.L6659
.L6657:
	addl	$1, %r12d
.L6650:
	addl	$1, %esi
	addq	$208, %rdx
	subq	$16, %rbx
	addq	$16, %r11
	cmpl	%esi, 96(%rsp)
	jne	.L6660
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
	jne	.L6647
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
.L6662:
	movl	36080(%r11), %eax
	cmpl	%esi, %eax
	jbe	.L6747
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
.L6663:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	cmpq	%rbx, %rax
	jne	.L6663
	jmp	.L6662
.L6651:
	leaq	-10(%r11), %rax
	movl	%r12d, %r9d
	movq	%r9, %r8
	salq	$4, %r8
	.p2align 4,,10
.L6654:
	movzbl	(%rax), %r10d
	leaq	(%rax,%rbx), %rcx
	addq	$1, %rax
	cmpq	%r11, %rax
	movb	%r10b, (%rcx,%r8)
	jne	.L6654
	jmp	.L6655
.L6667:
	xorl	%r11d, %r11d
	jmp	.L6592
.L6747:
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
	je	.L6665
	leaq	119280+hrdbf_wa_tab(%rip), %rax
	movq	$0, 4(%rax,%r9)
	movl	$1, %eax
	jmp	.L6584
.L6746:
	movl	119284(%rsi), %edx
	testl	%edx, %edx
	je	.L6645
	movl	64(%rsp), %esi
	cmpl	%esi, 36084(%rax)
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 48(%rbp)
	jmp	.L6645
.L6665:
	addq	%rdi, %r9
	movl	68(%rsp), %esi
	movl	$1, %eax
	cmpl	%esi, 119264(%r9)
	jne	.L6584
	cmpl	$0, 119284(%r9)
	je	.L6584
	movq	24(%rdi,%r10), %rcx
	movq	%rax, 104(%rsp)
	call	hrdbf_app_cursor_replant
	movq	104(%rsp), %rax
	jmp	.L6584
.L6611:
	subl	$1, %eax
	jne	.L6647
	cmpl	$0, 36128(%rdx)
	jne	.L6647
	cmpq	$0, 36088(%rdx)
	je	.L6647
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	je	.L6673
	leaq	672(%rsp), %r8
	xorl	%edx, %edx
	jmp	.L6638
	.p2align 4,,10
.L6748:
	cmpq	$259, %rax
	movq	%rax, %rdx
	je	.L6647
.L6638:
	movb	%cl, (%r8,%rdx)
	movzbl	1(%rsi,%rdx), %ecx
	leaq	1(%rdx), %rax
	testb	%cl, %cl
	jne	.L6748
	addq	$10, %rdx
	cmpq	$260, %rdx
	ja	.L6647
.L6636:
	leaq	.LC219(%rip), %rdx
	subq	%rax, %rdx
	jmp	.L6639
.L6640:
	movb	%cl, 672(%rsp,%rax)
	addq	$1, %rax
.L6639:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.L6640
	leaq	1912(%r13), %rcx
	movq	%rsi, %rdx
	movb	$0, 672(%rsp,%rax)
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.L6647
	leaq	944(%rsp), %rbx
	movq	%rsi, %rcx
	movq	%rbx, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L6647
	leaq	1472(%rsp), %rsi
	leaq	672(%rsp), %rcx
	movq	%rsi, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L6647
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	*__imp_MoveFileW(%rip)
	testl	%eax, %eax
	je	.L6647
	movq	%r13, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L6749
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$8, %ecx
	imulq	$126432, %rax, %rdx
	addq	%rdi, %rdx
.L6644:
	movl	$0, 49648(%rdx)
	addq	$1088, %rdx
	movl	$0, 49104(%rdx)
	subl	$1, %ecx
	jne	.L6644
	imulq	$126432, %rax, %rax
	addq	%rax, %rdi
	movb	$0, 119784(%rdi)
.L6738:
	leaq	119264+hrdbf_wa_tab(%rip), %rdx
	movq	$0, (%rdx,%rax)
	movq	$0, 119272(%rdi)
	movq	$0, 20(%rdx,%rax)
	movl	$1, %eax
	jmp	.L6584
.L6739:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L6673:
	xorl	%eax, %eax
	jmp	.L6636
.L6672:
	xorl	%eax, %eax
.L6616:
	leaq	.LC219(%rip), %rdx
	subq	%rax, %rdx
	jmp	.L6619
.L6620:
	movb	%cl, 672(%rsp,%rax)
	addq	$1, %rax
.L6619:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.L6620
	movb	$0, 672(%rsp,%rax)
	leaq	944(%rsp), %rax
	movq	%rsi, %rcx
	movq	%rax, %rdx
	movq	%rax, 88(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L6647
	leaq	1472(%rsp), %rax
	leaq	672(%rsp), %rcx
	movq	%rax, %rdx
	movq	%rax, 104(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L6647
	cmpq	$0, 1880(%r13)
	je	.L6623
	leaq	1912(%r13), %rcx
	movq	%rsi, %rdx
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.L6647
.L6623:
	movq	104(%rsp), %rdx
	movq	88(%rsp), %rcx
	movq	__imp_MoveFileW(%rip), %r14
	call	*%r14
	testl	%eax, %eax
	je	.L6647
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
	call	write_handle
	testl	%eax, %eax
	jne	.L6627
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movq	34040(%rdi,%rax), %rcx
	call	*__imp_FlushFileBuffers(%rip)
	testl	%eax, %eax
	jne	.L6750
.L6627:
	movq	88(%rsp), %rdx
	movq	104(%rsp), %rcx
	call	*%r14
	testl	%eax, %eax
	je	.L6751
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$1, %r9d
	movq	%r12, %r8
	movb	%bl, 127(%rsp)
	movl	$28, %edx
	imulq	$126432, %rax, %rax
	movq	34040(%rdi,%rax), %rcx
	call	write_handle
	testl	%eax, %eax
	jne	.L6630
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movq	34040(%rdi,%rax), %rcx
	call	*__imp_FlushFileBuffers(%rip)
	testl	%eax, %eax
	jne	.L6647
.L6630:
	leaq	.LC221(%rip), %rcx
	call	hrdbf_app_fail
.L6751:
	leaq	.LC220(%rip), %rcx
	call	hrdbf_app_fail
.L6750:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%r13, %rcx
	imulq	$126432, %rax, %rax
	movq	32960(%rdi,%rax), %rax
	movb	%sil, 28(%rax)
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L6752
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$8, %ecx
	imulq	$126432, %rax, %rdx
	addq	%rdi, %rdx
.L6632:
	movl	$0, 49648(%rdx)
	addq	$1088, %rdx
	movl	$0, 49104(%rdx)
	subl	$1, %ecx
	jne	.L6632
	imulq	$126432, %rax, %rax
	addq	%rax, %rdi
	movb	$0, 119784(%rdi)
	movl	$0, 121864(%rdi)
	jmp	.L6738
.L6749:
	leaq	.LC223(%rip), %rcx
	call	hrdbf_app_fail
.L6752:
	leaq	.LC222(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.def	hrntx_file_cdx_membership;	.scl	3;	.type	32;	.endef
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
	je	.L6756
	cmpl	%eax, 1872(%rbx)
	movl	%eax, %r13d
	jne	.L6756
	cmpl	%edi, %eax
	jbe	.L6756
	testl	%r14d, %r14d
	je	.L6756
	cmpl	%r14d, 16(%r12)
	jb	.L6756
	leal	-1(%r13), %r15d
	imulq	$208, %r15, %r15
	leaq	192(%rsp), %rdx
	leaq	400(%rsp), %r8
	movq	%rdx, 56(%rsp)
	movq	%rdx, %rax
	leaq	208(%rbx), %r10
	addq	%r8, %r15
	.p2align 4,,10
.L6764:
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
	jne	.L6762
	jmp	.L6763
	.p2align 4,,10
.L6775:
	movq	%r9, %rcx
.L6762:
	movzbl	64(%rdx,%rcx), %r9d
	cmpq	%r11, %rcx
	movb	%r9b, 64(%rax,%rcx)
	leaq	1(%rcx), %r9
	jne	.L6775
.L6763:
	movq	136(%rdx), %rcx
	movl	148(%rdx), %r9d
	movq	%rcx, 136(%rax)
	movl	144(%rdx), %ecx
	testl	%r9d, %r9d
	movl	%r9d, 148(%rax)
	movl	%ecx, 144(%rax)
	je	.L6761
	leaq	152(%rdx), %rcx
	subl	$1, %r9d
	leaq	(%r9,%r9,2), %r9
	leaq	158(%rdx,%r9,2), %rdx
	.p2align 4,,10
.L6766:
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
	jne	.L6766
.L6761:
	addq	$208, %r10
	cmpq	%r15, %r8
	movq	%r8, %rax
	je	.L6792
	addq	$208, %r8
	jmp	.L6764
	.p2align 4,,10
.L6792:
	imulq	$208, %rdi, %rax
	leaq	1856(%rsp), %rdx
	movl	232(%rsp,%rax), %r8d
	addq	%rax, %rdx
	testl	%r8d, %r8d
	je	.L6756
	movl	216(%rsp,%rax), %r8d
	movzbl	48(%rbp), %r9d
	andl	$1, %r9d
	testl	%r8d, %r8d
	je	.L6767
	movq	-1648(%rdx), %rcx
	leal	-1(%r8), %edx
	movl	$1, %r10d
	leaq	8(%rcx), %rax
	leaq	(%rax,%rdx,8), %r11
	xorl	%edx, %edx
	jmp	.L6769
	.p2align 4,,10
.L6795:
	addq	$8, %rax
.L6769:
	cmpl	%r14d, (%rcx)
	movq	%rax, %rcx
	cmove	%r10d, %edx
	cmpq	%rax, %r11
	jne	.L6795
	xorl	$1, %edx
	andl	$1, %edx
	cmpb	%r9b, %dl
	je	.L6796
	.p2align 4,,10
.L6756:
	xorl	%eax, %eax
.L6753:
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
.L6796:
	leaq	8(,%r8,8), %rdx
	cmpq	$67108864, %rdx
	ja	.L6756
.L6774:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %r15
	je	.L6756
	imulq	$208, %rdi, %rax
	movl	216(%rsp,%rax), %edx
	testl	%edx, %edx
	je	.L6770
	movq	208(%rsp,%rax), %rcx
	subl	$1, %edx
	leaq	8(%rcx), %rax
	leaq	(%rax,%rdx,8), %r9
	xorl	%edx, %edx
	jmp	.L6772
	.p2align 4,,10
.L6797:
	addq	$8, %rax
.L6772:
	movl	(%rcx), %ecx
	cmpl	%r14d, %ecx
	je	.L6771
	movl	%edx, %r8d
	addl	$1, %edx
	leaq	(%r15,%r8,8), %r8
	movl	%ecx, (%r8)
	movl	$0, 4(%r8)
.L6771:
	cmpq	%r9, %rax
	movq	%rax, %rcx
	jne	.L6797
.L6770:
	movl	48(%rbp), %ecx
	testl	%ecx, %ecx
	je	.L6773
	movl	%edx, %eax
	addl	$1, %edx
	leaq	(%r15,%rax,8), %rax
	movl	%r14d, (%rax)
	movl	$0, 4(%rax)
.L6773:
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
	call	*__imp_VirtualFree(%rip)
	xorl	%eax, %eax
	testl	%ebx, %ebx
	sete	%al
	jmp	.L6753
.L6767:
	movl	48(%rbp), %eax
	testl	%eax, %eax
	je	.L6756
	movl	$8, %edx
	jmp	.L6774
	.p2align 4,,15
	.globl	hrcdx_open
	.def	hrcdx_open;	.scl	2;	.type	32;	.endef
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
	.def	hrcdx_build;	.scl	2;	.type	32;	.endef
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
	jne	.L6800
	movl	76(%rsp), %edx
	xorl	%r8d, %r8d
	leaq	1024(%rdx), %rcx
	.p2align 4,,10
.L6802:
	movzbl	(%rbx,%r8), %eax
	movb	%al, (%rsi,%r8)
	addq	$1, %r8
	cmpq	%rcx, %r8
	jne	.L6802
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
.L6800:
	leaq	-24(%rbp), %rsp
	movq	%rdx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,15
	.def	hrntx_file_rebuild;	.scl	3;	.type	32;	.endef
hrntx_file_rebuild:
	movq	(%rcx), %rax
	testq	%rax, %rax
	je	.L6857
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
	jne	.L6905
	movzbl	19(%rax), %edx
	sall	$8, %edx
	movl	%edx, %r8d
	movzbl	18(%rax), %edx
	orl	%r8d, %edx
	movzwl	%dx, %edx
	call	hrntx_tree_capacity
	testq	%rax, %rax
	je	.L6817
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
	je	.L6900
	movzwl	30(%rbx), %edx
	addq	$4, %rdx
	salq	$4, %rdx
	movzbl	11(%rsi,%rdx), %edx
	cmpb	$64, %dl
	je	.L6860
	cmpb	$84, %dl
	je	.L6860
	movq	$0, 112(%rsp)
	cmpb	$78, %dl
	jne	.L6833
.L6900:
	movzwl	28(%rbx), %edi
	imulq	%rcx, %rdi
	movq	%rdi, 112(%rsp)
.L6833:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	__imp_VirtualAlloc(%rip), %r12
	movq	%rax, %rdx
	call	*%r12
	testq	%rax, %rax
	movq	%rax, 120(%rsp)
	je	.L6903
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
	je	.L6904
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
	je	.L6906
	leal	-1(%rax), %ecx
	movl	$64, %eax
	leaq	352(%rsp), %rdi
	addq	$65, %rcx
	.p2align 4,,10
.L6841:
	movzbl	(%rbx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L6841
.L6842:
	movq	136(%rbx), %rax
	movl	148(%rbx), %r8d
	movq	%rax, 488(%rsp)
	movq	144(%rbx), %rax
	testl	%r8d, %r8d
	movq	%rax, 496(%rsp)
	je	.L6840
	leaq	152(%rbx), %rax
	subl	$1, %r8d
	movq	%rdi, %rcx
	leaq	(%r8,%r8,2), %r8
	leaq	158(%rbx,%r8,2), %r8
	.p2align 4,,10
.L6845:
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
	jne	.L6845
.L6840:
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
	je	.L6901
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
	jne	.L6901
	movq	1912(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L6848
	movq	$0, 1912(%rbx)
	call	*__imp_CloseHandle(%rip)
.L6848:
	movq	1880(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L6849
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L6849:
	movq	1888(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L6850
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L6850:
	movl	200(%rbx), %eax
	testl	%eax, %eax
	jne	.L6907
.L6851:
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
	je	.L6855
	leal	-1(%rax), %ecx
	movl	$64, %eax
	addq	$65, %rcx
	.p2align 4,,10
.L6854:
	movzbl	(%rax,%r12), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L6854
.L6855:
	movq	280(%rsp), %rax
	movl	292(%rsp), %edx
	movq	%rax, 136(%rbx)
	movq	288(%rsp), %rax
	testl	%edx, %edx
	movq	%rax, 144(%rbx)
	je	.L6828
	leaq	152(%rbx), %rax
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %rdx
	leaq	158(%rbx,%rdx,2), %rcx
	.p2align 4,,10
.L6856:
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
	jne	.L6856
.L6828:
	movl	$1, 1920(%rbx)
	xorl	%eax, %eax
.L6807:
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
.L6905:
	cmpl	$1, 1872(%rbx)
	movq	1896(%rbx), %rdx
	movq	1880(%rbx), %rcx
	ja	.L6810
	movl	128(%rbx), %r11d
	testl	%r11d, %r11d
	jne	.L6810
	movl	36(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.L6810
	movl	44(%rbx), %r9d
	testl	%r9d, %r9d
	jne	.L6810
	movl	200(%rbx), %r8d
	testl	%r8d, %r8d
	jne	.L6810
	cmpq	$2047, %rdx
	movq	$512, 136(%rsp)
	jbe	.L6902
	testl	$511, %edx
	jne	.L6902
	movl	(%rcx), %edi
	cmpl	$1023, %edi
	jbe	.L6902
	testl	$511, %edi
	jne	.L6902
	subq	$512, %rdx
	cmpq	%rdx, %rdi
	jbe	.L6908
	.p2align 4,,10
.L6902:
	movl	$1, %eax
	jmp	.L6807
	.p2align 4,,10
.L6810:
	leaq	352(%rsp), %rdi
	movq	%rdi, %r8
	call	hrcdx_directory
	movl	%eax, %edx
	cmpl	1872(%rbx), %edx
	movl	$1, %eax
	jne	.L6807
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
	jmp	.L6807
	.p2align 4,,10
.L6857:
	movl	$6, %eax
	ret
	.p2align 4,,10
.L6908:
	leaq	144(%rsp), %r12
	addq	%rcx, %rdi
	movl	$10, %edx
	movq	%r12, %r8
	movq	%rdi, %rcx
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L6902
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
	call	cxkey
	testl	%eax, %eax
	jne	.L6902
	movl	132(%rsp), %r11d
	cmpq	$1023, %r11
	movq	%r11, %rax
	jbe	.L6902
	testl	$511, %eax
	jne	.L6902
	movq	1896(%rbx), %rax
	subq	$1024, %rax
	cmpq	%r11, %rax
	jb	.L6902
	movzwl	28(%rbx), %edx
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	ja	.L6817
	movl	16(%rsi), %edi
	movq	%rdi, %rcx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.L6817
	movl	$67107840, %edx
	subq	%r11, %rdx
	cmpq	%rax, %rdx
	jb	.L6817
	leaq	1024(%r11,%rax), %rdx
	addq	$7, %rdi
	xorl	%ecx, %ecx
	movq	%rdx, %rax
	shrq	$3, %rdi
	movl	$4, %r9d
	shrq	$9, %rax
	movq	%rdi, 104(%rsp)
	movl	$12288, %r8d
	movq	__imp_VirtualAlloc(%rip), %rdi
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, 112(%rsp)
	call	*%rdi
	testq	%rax, %rax
	movq	%rax, 120(%rsp)
	je	.L6903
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
	je	.L6904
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
	je	.L6901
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
	jne	.L6901
	movq	1912(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L6823
	movq	$0, 1912(%rbx)
	call	*__imp_CloseHandle(%rip)
.L6823:
	movq	1880(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L6824
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L6824:
	movq	1888(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L6825
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L6825:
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
	je	.L6830
	leal	-1(%rax), %edx
	movl	$64, %eax
	addq	$65, %rdx
.L6829:
	movzbl	(%rax,%r12), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L6829
.L6830:
	movq	280(%rsp), %rax
	movl	292(%rsp), %edx
	movq	%rax, 136(%rbx)
	movq	288(%rsp), %rax
	testl	%edx, %edx
	movq	%rax, 144(%rbx)
	je	.L6828
	leaq	152(%rbx), %rax
	subl	$1, %edx
	imulq	$6, %rdx, %rdx
	leaq	158(%rbx,%rdx), %rcx
.L6831:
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
	jne	.L6831
	jmp	.L6828
	.p2align 4,,10
.L6860:
	movq	%rcx, %rdi
	salq	$4, %rdi
	addq	%rcx, %rdi
	movq	%rdi, 112(%rsp)
	jmp	.L6833
	.p2align 4,,10
.L6901:
	xorl	%edx, %edx
	movq	120(%rsp), %rcx
	movl	$32768, %r8d
	movq	__imp_VirtualFree(%rip), %rbx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	*%rbx
	jmp	.L6902
	.p2align 4,,10
.L6817:
	movl	$4, %eax
	jmp	.L6807
	.p2align 4,,10
.L6904:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	120(%rsp), %rcx
	call	*__imp_VirtualFree(%rip)
.L6903:
	movl	$8, %eax
	jmp	.L6807
	.p2align 4,,10
.L6907:
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	hrntx_reverse_view
	jmp	.L6851
	.p2align 4,,10
.L6906:
	leaq	352(%rsp), %rdi
	jmp	.L6842
	.section .rdata,"dr"
	.align 8
.LC224:
	.ascii "hbc: DBF index rebuild failed\12\0"
	.align 8
.LC225:
	.ascii "hbc: shared DBF index flush failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_rebuild_index;	.scl	3;	.type	32;	.endef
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
	je	.L6910
	xorl	%esi, %esi
	jmp	.L6914
	.p2align 4,,10
.L6912:
	imulq	$126432, %rax, %rdx
	addl	$1, %esi
	cmpl	%esi, 119268(%rbx,%rdx)
	jbe	.L6910
.L6914:
	imulq	$126432, %rax, %rax
	movl	%esi, %edi
	imulq	$1928, %rdi, %rbp
	leaq	(%rbx,%rax), %rdx
	leaq	34208(%rbp,%rax), %rcx
	addq	%rbx, %rcx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L6918
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rcx
	cmpl	$3, 34020(%rbx,%rcx)
	jne	.L6912
	imulq	$260, %rdi, %rdi
	leaq	119784(%rcx,%rdi), %rdx
	leaq	34208(%rbp,%rcx), %rcx
	addq	%rbx, %rdx
	addq	%rbx, %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L6913
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.L6912
	.p2align 4,,10
.L6910:
	imulq	$126432, %rax, %rax
	addq	%rbx, %rax
	movl	119284(%rax), %edx
	testl	%edx, %edx
	jne	.L6919
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L6919:
	movq	24(%rax), %rcx
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	jmp	hrdbf_app_cursor_replant
.L6918:
	leaq	.LC224(%rip), %rcx
	call	hrdbf_app_fail
.L6913:
	leaq	.LC225(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC226:
	.ascii "hbc: DBF maintenance index rebuild failed before DBF write\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_maintenance_rebuild;	.scl	3;	.type	32;	.endef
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
	je	.L6921
	movq	%rcx, %rdi
	xorl	%ebx, %ebx
	.p2align 4,,10
.L6923:
	imulq	$126432, %rax, %rax
	movl	%ebx, %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	movq	%rdi, %rdx
	addq	%rsi, %rcx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L6926
	movl	hrdbf_wa_cur(%rip), %eax
	addl	$1, %ebx
	imulq	$126432, %rax, %rdx
	cmpl	%ebx, 119268(%rsi,%rdx)
	ja	.L6923
.L6921:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	jmp	hrdbf_app_maintenance_rebuild.part.67
.L6926:
	leaq	.LC226(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC227:
	.ascii "hbc: DBF import memo publication failed; restore backup\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_append_from_impl;	.scl	3;	.type	32;	.endef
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
	jne	.L6931
	imulq	$126432, %rbx, %r14
	movq	%rdx, %r13
	movq	%rcx, %r15
	leaq	hrdbf_wa_tab(%rip), %rsi
	movl	$1, %edx
	leaq	(%rsi,%r14), %rdi
	movq	%rdi, %rcx
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.L7098
.L6930:
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	movl	34028(%rax), %edx
	testl	%edx, %edx
	je	.L6931
	cmpl	$1, 34020(%rax)
	jne	.L6931
	movl	121864(%rax), %edx
	cmpl	$1, %edx
	ja	.L6931
	movq	32960(%rax), %rax
	testb	$1, 28(%rax)
	je	.L7023
	andl	$1, %edx
	je	.L6931
.L7023:
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	movl	121868(%rax), %r12d
	testl	%r12d, %r12d
	jne	.L6931
	cmpq	$0, 122320(%rax)
	jne	.L6931
	movl	121996(%rax), %r11d
	testl	%r11d, %r11d
	jne	.L6931
	call	hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	movl	%eax, 120(%rsp)
	jne	.L6931
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	1133616+hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %r8, %r9
	leaq	122160(%rsi,%r8,4), %rax
	leaq	(%rcx,%r8,4), %rcx
	leaq	(%rsi,%r9), %rdx
	.p2align 4,,10
.L6933:
	movl	122160(%rdx), %r10d
	testl	%r10d, %r10d
	jne	.L6931
	movl	(%rax), %r12d
	testl	%r12d, %r12d
	jne	.L6931
	addq	$126432, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.L6933
	imulq	$126432, %r8, %r8
	movl	119268(%rsi,%r8), %eax
	testq	%rax, %rax
	je	.L6934
	xorl	%r10d, %r10d
	movq	%rbx, 136(%rsp)
	leaq	34208(%rsi,%r9), %r11
	movq	%r10, %rbx
	movq	%rax, %r10
	.p2align 4,,10
.L6936:
	movl	1924(%r11), %eax
	testl	%eax, %eax
	je	.L6935
	movq	%r11, %rcx
	call	hrntx_file_has_custom.part.20
	testl	%eax, %eax
	jne	.L6931
.L6935:
	addq	$1, %rbx
	addq	$1928, %r11
	cmpq	%rbx, %r10
	jne	.L6936
	movq	136(%rsp), %rbx
.L6934:
	leaq	-1(%r13), %rax
	cmpq	$258, %rax
	ja	.L6931
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	jmp	.L6938
	.p2align 4,,10
.L7100:
	cmpb	$46, %al
	leaq	1(%r8), %rax
	cmove	%r8, %rcx
	cmpq	%rax, %r13
	je	.L7099
.L7007:
	movq	%rax, %r8
.L6938:
	movzbl	(%r15,%r8), %eax
	testb	%al, %al
	je	.L6931
	cmpb	$47, %al
	movb	%al, 288(%rsp,%r8)
	leaq	288(%rsp), %rdx
	je	.L7006
	cmpb	$92, %al
	jne	.L7100
.L7006:
	leaq	1(%r8), %rax
	movq	%r13, %rcx
	cmpq	%rax, %r13
	jne	.L7007
.L7099:
	movzbl	-1(%r15,%r13), %eax
	cmpb	$47, %al
	je	.L6931
	cmpb	$92, %al
	je	.L6931
	cmpq	%r13, %rcx
	je	.L7101
	movq	%r13, %rax
	subq	%rcx, %rax
	cmpq	$4, %rax
	jne	.L6931
	movzbl	1(%r15,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	$68, %al
	jne	.L6931
	movzbl	2(%r15,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	$66, %al
	jne	.L6931
	movzbl	3(%r15,%rcx), %eax
	leal	-97(%rax), %r8d
	leal	-32(%rax), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %eax
	cmpb	$70, %al
	jne	.L6931
.L6940:
	leaq	hrdbf_import_source(%rip), %rcx
	xorl	%r8d, %r8d
	movb	$0, 288(%rsp,%r13)
	call	hrdbf_file_open
	testl	%eax, %eax
	jne	.L6947
	leaq	hrdbf_import_source(%rip), %rcx
	movl	$1, %edx
	call	hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.L7102
.L6946:
	imulq	$126432, %rbx, %rax
	movq	32960+hrdbf_import_source(%rip), %rdx
	movq	32960(%rsi,%rax), %rcx
	movzbl	(%rdx), %eax
	cmpb	%al, (%rcx)
	jne	.L6947
	movabsq	$281474976645120, %rax
	movq	32(%rdi), %r8
	andq	%rax, %r8
	andq	32+hrdbf_import_source(%rip), %rax
	cmpq	%rax, %r8
	jne	.L6947
	movzbl	29(%rdx), %eax
	cmpb	%al, 29(%rcx)
	jne	.L6947
	movzwl	36(%rdi), %r8d
	testl	%r8d, %r8d
	je	.L6948
	movzbl	75(%rdi), %eax
	cmpb	%al, 75+hrdbf_import_source(%rip)
	jne	.L6947
	movzwl	76(%rdi), %eax
	cmpw	%ax, 76+hrdbf_import_source(%rip)
	jne	.L6947
	movzwl	78+hrdbf_import_source(%rip), %eax
	cmpw	%ax, 78(%rdi)
	jne	.L6947
	leaq	hrdbf_import_source(%rip), %rcx
	movl	$75, %edx
	leaq	16(%rcx), %r10
	leaq	3(%rcx), %r9
.L6949:
	leaq	-11(%rdx), %rax
.L6950:
	movzbl	(%rcx,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	jne	.L6947
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L6950
	addl	$1, %r12d
	cmpl	%r8d, %r12d
	je	.L6948
	movzbl	(%r10,%rdx), %eax
	cmpb	%al, 16(%rdi,%rdx)
	jne	.L6947
	movl	%r12d, %eax
	addq	$4, %rax
	salq	$4, %rax
	movzwl	12(%rcx,%rax), %r11d
	cmpw	%r11w, 12(%rdi,%rax)
	jne	.L6947
	movzwl	19(%rdi,%rdx), %eax
	addq	$16, %rdx
	cmpw	(%rdx,%r9), %ax
	je	.L6949
	.p2align 4,,10
.L6947:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movl	$0, 128(%rsp)
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	movq	$0, 136(%rsp)
.L6945:
	leaq	hrdbf_import_source(%rip), %rcx
	movl	%r8d, 124(%rsp)
	call	hrdbf_file_close
	movq	176(%rsp), %rcx
	testl	%eax, %eax
	jne	.L6990
	movl	124(%rsp), %r8d
	movl	128(%rsp), %r11d
	movl	%r8d, %eax
	xorl	$1, %eax
	testl	%r11d, %r11d
	sete	%dl
	orl	%edx, %eax
	testq	%rcx, %rcx
	je	.L6991
	movb	%al, 124(%rsp)
	movl	%r8d, 128(%rsp)
	call	hrdbf_transfer_release.isra.61
	movzbl	124(%rsp), %eax
	movl	128(%rsp), %r8d
.L6991:
	testb	%al, %al
	jne	.L7103
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119268(%rsi,%rax), %r10d
	testl	%r10d, %r10d
	jne	.L7104
.L6995:
	testq	%r14, %r14
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, 8+hrdbf_maintenance_view(%rip)
	movl	$0, 16+hrdbf_maintenance_view(%rip)
	movq	$0, 24+hrdbf_maintenance_view(%rip)
	movq	$0, 48+hrdbf_maintenance_view(%rip)
	movq	$0, 56+hrdbf_maintenance_view(%rip)
	movl	$16842752, 36+hrdbf_maintenance_view(%rip)
	movb	$0, 40+hrdbf_maintenance_view(%rip)
	je	.L6996
	imulq	$126432, %rbx, %r10
	addq	%rsi, %r10
	movq	34032(%r10), %rcx
	movq	32984(%r10), %rdx
	testq	%rcx, %rcx
	je	.L6998
	leaq	(%r14,%rdx), %r8
	movq	%r15, %r9
	movq	%r10, 128(%rsp)
	subq	%rdx, %r9
	call	write_handle
	testl	%eax, %eax
	jne	.L6998
	movq	128(%rsp), %r10
	xorl	%edx, %edx
	movl	$4, %r9d
	movq	%r14, %r8
	movq	34032(%r10), %rcx
	call	write_handle
	testl	%eax, %eax
	jne	.L6998
	movq	128(%rsp), %r10
	movq	32976(%r10), %rcx
	call	hrdbf_transfer_release.isra.61
	movq	128(%rsp), %r10
	movq	%r14, 32976(%r10)
	movq	%r15, 32984(%r10)
	movq	%r14, 48(%r10)
	movq	%r15, 56(%r10)
.L6996:
	movq	136(%rsp), %r8
	movq	%r13, %rdx
	movq	%rdi, %rcx
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.L7105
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
	jne	.L7000
.L7097:
	movl	$1, %eax
	jmp	.L6927
	.p2align 4,,10
.L7098:
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	jne	.L6930
	.p2align 4,,10
.L6931:
	xorl	%eax, %eax
.L6927:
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
.L7101:
	leaq	5(%r8), %r13
	cmpq	$259, %r13
	ja	.L6931
	movb	$46, 288(%rsp,%rcx)
	movb	$100, 290(%rsp,%r8)
	movb	$98, 291(%rsp,%r8)
	movb	$102, 292(%rsp,%r8)
	jmp	.L6940
.L6990:
	xorl	%eax, %eax
	testq	%rcx, %rcx
	je	.L7002
	call	hrdbf_transfer_release.isra.61
.L7003:
	movslq	120(%rsp), %rax
.L7002:
	testq	%r13, %r13
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, 8+hrdbf_maintenance_view(%rip)
	movl	$0, 16+hrdbf_maintenance_view(%rip)
	movq	$0, 24+hrdbf_maintenance_view(%rip)
	movq	$0, 48+hrdbf_maintenance_view(%rip)
	movq	$0, 56+hrdbf_maintenance_view(%rip)
	movl	$16842752, 36+hrdbf_maintenance_view(%rip)
	movb	$0, 40+hrdbf_maintenance_view(%rip)
	je	.L6993
	movq	%r13, %rcx
	movq	%rax, 136(%rsp)
	call	hrdbf_transfer_release.isra.61
	movq	136(%rsp), %rax
.L6993:
	testq	%r14, %r14
	je	.L6927
	movq	%r14, %rcx
	movq	%rax, 136(%rsp)
	call	hrdbf_transfer_release.isra.61
	movq	136(%rsp), %rax
	jmp	.L6927
.L6948:
	cmpq	$0, 48+hrdbf_import_source(%rip)
	je	.L7005
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	cmpq	$0, 34032(%rax)
	je	.L6947
	movq	32984(%rax), %r8
	leaq	176(%rsp), %rcx
	movq	32976(%rax), %rdx
	call	hrdbf_csv_add
	testl	%eax, %eax
	je	.L6947
.L7005:
	movl	16+hrdbf_import_source(%rip), %r12d
	testl	%r12d, %r12d
	je	.L7008
	movzwl	32+hrdbf_import_source(%rip), %edx
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	movl	hrdbf_app_set_del(%rip), %r8d
	movzwl	34+hrdbf_import_source(%rip), %ecx
	addq	32960+hrdbf_import_source(%rip), %rdx
	jmp	.L6954
.L7107:
	cmpb	$32, (%rdx)
	je	.L6952
.L6953:
	addl	$1, %eax
	addq	%rcx, %rdx
	cmpl	%r12d, %eax
	je	.L7106
.L6954:
	testl	%r8d, %r8d
	jne	.L7107
.L6952:
	addl	$1, %r9d
	jmp	.L6953
.L7104:
	leaq	hrdbf_maintenance_view(%rip), %rcx
	call	hrdbf_app_maintenance_rebuild
	jmp	.L6995
.L7000:
	call	hrdbf_app_maintenance_publish
	leaq	32+hrdbf_wa_tab(%rip), %rax
	xorl	%edx, %edx
	movq	%r12, 24(%r14)
	movw	%dx, 6(%rax,%rbx)
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	addq	%rax, %rsi
	movl	$0, 119280(%rsi)
	movl	119284(%rsi), %ecx
	testl	%ecx, %ecx
	je	.L7097
	movq	%r12, %rcx
	call	hrdbf_app_cursor_replant
	jmp	.L7097
.L7106:
	testl	%r9d, %r9d
	movl	%r9d, 128(%rsp)
	je	.L7009
	imulq	$126432, %rbx, %r15
	addq	%rsi, %r15
	movl	16(%r15), %eax
	movl	%eax, %edx
	notl	%edx
	cmpl	%r9d, %edx
	jb	.L7010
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
	ja	.L7011
	imulq	%r8, %rax
	addq	%rcx, %rax
	cmpq	%rax, 32968(%r15)
	movq	%rax, 104(%rsp)
	jb	.L7012
	movq	__imp_VirtualAlloc(%rip), %r11
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	%r11, 64(%rsp)
	call	*%r11
	testq	%rax, %rax
	movq	%rax, %r13
	je	.L7013
	xorl	%eax, %eax
	cmpq	$0, 104(%rsp)
	je	.L6958
.L6955:
	movq	32960(%r15), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rax, 104(%rsp)
	jne	.L6955
.L6958:
	cmpl	$0, 16+hrdbf_import_source(%rip)
	je	.L6957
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
.L6985:
	movl	100(%rsp), %ecx
	movzwl	34+hrdbf_import_source(%rip), %edx
	movzwl	32+hrdbf_import_source(%rip), %eax
	movl	hrdbf_app_set_del(%rip), %ebx
	imulq	%rcx, %rdx
	addq	%rax, %rdx
	addq	32960+hrdbf_import_source(%rip), %rdx
	testl	%ebx, %ebx
	je	.L6959
	cmpb	$42, (%rdx)
	je	.L6960
.L6959:
	xorl	%eax, %eax
	movq	104(%rsp), %rbx
	cmpw	$0, 34(%r12)
	leaq	0(%r13,%rbx), %r9
	je	.L6964
.L6961:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%r9,%rax)
	movzwl	34(%r12), %r8d
	addq	$1, %rax
	cmpq	%rax, %r8
	ja	.L6961
.L6964:
	cmpq	$0, 48+hrdbf_import_source(%rip)
	jne	.L7108
.L6963:
	movzwl	34(%r12), %eax
	addq	%rax, 104(%rsp)
.L6960:
	addl	$1, 100(%rsp)
	movl	100(%rsp), %eax
	cmpl	%eax, 16+hrdbf_import_source(%rip)
	ja	.L6985
	movl	124(%rsp), %r12d
	movq	112(%rsp), %rbx
.L6957:
	movq	104(%rsp), %rax
	movb	$26, 0(%r13,%rax)
	imulq	$126432, %rbx, %rax
	movq	184(%rsp), %r15
	cmpq	32984(%rsi,%rax), %r15
	ja	.L7109
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
.L6986:
	xorl	%r8d, %r8d
	movq	104(%rsp), %rdx
	cmpq	%rdx, 80(%rsp)
	jne	.L6945
	movl	%r12d, %edx
	movq	%r13, %rcx
	movl	%r8d, 124(%rsp)
	call	hrdbf_file_stamp
	movl	124(%rsp), %r8d
	testl	%eax, %eax
	jne	.L6945
	testq	%r14, %r14
	je	.L7110
	movq	%r15, %rdx
	movq	%r14, %r9
.L6989:
	movq	136(%rsp), %r8
	movq	%rdx, 32(%rsp)
	leaq	hrdbf_maintenance_view(%rip), %rcx
	movq	%r13, %rdx
	call	hrdbf_open_memo
	xorl	%r8d, %r8d
	testl	%eax, %eax
	sete	%r8b
	jmp	.L6945
	.p2align 4,,10
.L7102:
	leaq	hrdbf_import_source(%rip), %rcx
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	jne	.L6946
	jmp	.L6947
.L7108:
	addq	$1, %rcx
	cmpw	$0, 36(%r12)
	movq	%rcx, 24+hrdbf_import_source(%rip)
	je	.L6963
	movq	72(%rsp), %r14
	leaq	208(%rsp), %rbx
	xorl	%r15d, %r15d
	jmp	.L6984
	.p2align 4,,10
.L6965:
	movzwl	36(%r12), %eax
	addq	$1, %r15
	addq	$16, %r14
	cmpq	%r15, %rax
	jbe	.L6963
.L6984:
	cmpb	$77, (%r14)
	jne	.L6965
	leal	1(%r15), %edx
	movq	%rbx, %r8
	leaq	hrdbf_import_source(%rip), %rcx
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L7092
	movq	272(%rsp), %r8
	testq	%r8, %r8
	je	.L6968
	movq	32960(%rdi), %rax
	movq	176(%rsp), %rcx
	cmpb	$-11, (%rax)
	je	.L7111
	movl	(%rcx), %edx
	leal	-1(%rdx), %eax
	movl	%edx, 152(%rsp)
	cmpl	$2097151, %eax
	ja	.L7092
	movl	%edx, %eax
	salq	$9, %rax
	cmpq	184(%rsp), %rax
	movq	%rax, 160(%rsp)
	jb	.L7092
	cmpq	$1073741822, %rax
	ja	.L7092
	movl	$1073741822, %ecx
	subq	%rax, %rcx
	cmpq	%rcx, %r8
	ja	.L7092
	leaq	2(%r8,%rax), %rax
	movq	%rax, 168(%rsp)
	leaq	513(%r8), %rax
	shrq	$9, %rax
	addl	%edx, %eax
	movl	%eax, 156(%rsp)
.L6972:
	movq	168(%rsp), %rdx
	leaq	176(%rsp), %rcx
	subq	184(%rsp), %rdx
	call	hrdbf_csv_reserve
	testl	%eax, %eax
	je	.L7092
	movq	184(%rsp), %rax
	cmpq	%rax, 168(%rsp)
	jbe	.L6976
.L6973:
	movq	176(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	addq	$1, %rax
	cmpq	168(%rsp), %rax
	jb	.L6973
.L6976:
	movq	32960(%rdi), %rax
	movq	272(%rsp), %r8
	cmpb	$-11, (%rax)
	je	.L7112
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.L6980
.L6977:
	movq	216(%rsp), %rdx
	movzbl	(%rdx,%rax), %ecx
	movq	176(%rsp), %rdx
	addq	%rax, %rdx
	addq	160(%rsp), %rdx
	addq	$1, %rax
	movb	%cl, (%rdx)
	cmpq	272(%rsp), %rax
	jb	.L6977
.L6980:
	movq	176(%rsp), %rdx
	movq	168(%rsp), %rax
	movb	$26, -2(%rdx,%rax)
	movq	168(%rsp), %rax
	movq	176(%rsp), %rdx
	movb	$26, -1(%rdx,%rax)
	xorl	%eax, %eax
.L6978:
	movl	156(%rsp), %edx
	leal	0(,%rax,8), %ecx
	shrl	%cl, %edx
	movq	176(%rsp), %rcx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	$4, %rax
	jne	.L6978
.L6979:
	movq	168(%rsp), %rax
	movl	152(%rsp), %r8d
	movq	%rax, 184(%rsp)
.L6981:
	movq	88(%rsp), %rdx
	movq	%r15, %rax
	salq	$4, %rax
	leaq	64(%rdx,%rax), %rdx
	movq	104(%rsp), %rax
	leaq	0(%r13,%rax), %rcx
	call	hrdbf_write_memo_ptr
	testl	%eax, %eax
	je	.L6965
.L7092:
	movl	124(%rsp), %r12d
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	112(%rsp), %rbx
	jmp	.L6945
.L6968:
	xorl	%r8d, %r8d
	jmp	.L6981
.L7111:
	movq	184(%rsp), %rdx
	cmpq	$511, %rdx
	jbe	.L7092
	leaq	168(%rsp), %rax
	movq	%rax, 48(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 40(%rsp)
	leaq	156(%rsp), %rax
	movq	%rax, 32(%rsp)
	leaq	152(%rsp), %r9
	call	fpt_plan.part.7
	testl	%eax, %eax
	je	.L6972
	jmp	.L7092
.L7010:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 136(%rsp)
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	jmp	.L6945
.L7009:
	xorl	%r12d, %r12d
.L7096:
	movl	$1, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 136(%rsp)
	xorl	%r13d, %r13d
	jmp	.L6945
.L7011:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 136(%rsp)
	xorl	%r13d, %r13d
	jmp	.L6945
.L7012:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L6945
.L7008:
	movl	$0, 128(%rsp)
	jmp	.L7096
.L7103:
	movl	%r8d, 120(%rsp)
	jmp	.L7003
.L7112:
	movl	156(%rsp), %eax
	movq	176(%rsp), %rcx
	movq	216(%rsp), %r9
	movq	160(%rsp), %rdx
	bswap	%eax
	movl	%eax, (%rcx)
	call	fpt_fill.part.8
	jmp	.L6979
.L6998:
	leaq	.LC227(%rip), %rcx
	call	hrdbf_app_fail
.L7013:
	xorl	%r8d, %r8d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	jmp	.L6945
.L7105:
	movq	%r13, %rcx
	call	hrdbf_transfer_release.isra.61
	leaq	.LC179(%rip), %rcx
	call	hrdbf_app_fail
.L7110:
	imulq	$126432, %rbx, %rax
	addq	%rsi, %rax
	movq	32984(%rax), %rdx
	movq	32976(%rax), %r9
	jmp	.L6989
.L7109:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movq	%r15, %rdx
	movq	64(%rsp), %rax
	movl	$12288, %r8d
	call	*%rax
	testq	%rax, %rax
	movq	%rax, %r14
	je	.L7018
	xorl	%eax, %eax
	jmp	.L6987
.L6988:
	movq	176(%rsp), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
.L6987:
	cmpq	%rax, %r15
	jne	.L6988
	jmp	.L6986
.L7018:
	xorl	%r8d, %r8d
	jmp	.L6945
	.section .rdata,"dr"
	.align 8
.LC228:
	.ascii "hbc: DBF maintenance image too large\12\0"
	.align 8
.LC229:
	.ascii "hbc: DBF maintenance allocation failed\12\0"
	.align 8
.LC230:
	.ascii "hbc: DBF maintenance prospective image invalid\12\0"
	.align 8
.LC231:
	.ascii "hbc: DBF maintenance write failed; restore backup\12\0"
	.align 8
.LC232:
	.ascii "hbc: DBF maintenance snapshot release failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_compact;	.scl	3;	.type	32;	.endef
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
	jne	.L7114
	movl	16(%rbp), %r8d
	movzwl	32(%rbp), %r14d
	testl	%r8d, %r8d
	je	.L7115
	movq	32960(%rbp), %rdx
	xorl	%r13d, %r13d
	xorl	%eax, %eax
	movzwl	34(%rbp), %r9d
	addq	%r14, %rdx
	.p2align 4,,10
.L7117:
	xorl	%ecx, %ecx
	cmpb	$32, (%rdx)
	sete	%cl
	addl	$1, %eax
	addq	%r9, %rdx
	addl	%ecx, %r13d
	cmpl	%r8d, %eax
	jne	.L7117
	movl	%r13d, %eax
	imulq	%rax, %r9
	addq	%r9, %r14
	leaq	1(%r14), %rdi
	cmpq	$1073741824, %rdi
	jbe	.L7118
	leaq	.LC228(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7114:
	movzwl	32(%rbp), %r14d
.L7115:
	leaq	1(%r14), %rdi
	xorl	%r13d, %r13d
.L7118:
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	%rdi, %rdx
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %rsi
	je	.L7119
	imulq	$126432, %rbx, %rcx
	xorl	%eax, %eax
	xorl	%r10d, %r10d
	addq	%r12, %rcx
	cmpw	$0, 32(%rcx)
	movq	%rcx, %rdx
	je	.L7121
	.p2align 4,,10
.L7120:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rsi,%rax)
	movzwl	32(%rdx), %r10d
	addq	$1, %rax
	cmpq	%rax, %r10
	ja	.L7120
.L7121:
	testl	%r15d, %r15d
	jne	.L7122
	imulq	$126432, %rbx, %rdx
	addq	%r12, %rdx
	movl	16(%rdx), %eax
	testl	%eax, %eax
	je	.L7122
	.p2align 4,,10
.L7126:
	movzwl	34(%rdx), %ecx
	movl	%r15d, %r9d
	movzwl	32(%rdx), %eax
	imulq	%rcx, %r9
	addq	%rax, %r9
	movq	32960(%rdx), %rax
	movzbl	(%rax,%r9), %r8d
	cmpb	$42, %r8b
	je	.L7123
	testq	%rcx, %rcx
	je	.L7124
	leaq	(%rsi,%r10), %r11
	xorl	%eax, %eax
	jmp	.L7125
	.p2align 4,,10
.L7146:
	movq	32960(%rdx), %rcx
	addq	%r9, %rcx
	movzbl	(%rcx,%rax), %r8d
.L7125:
	movb	%r8b, (%r11,%rax)
	movzwl	34(%rdx), %ecx
	addq	$1, %rax
	cmpq	%rax, %rcx
	ja	.L7146
.L7124:
	addq	%rcx, %r10
.L7123:
	addl	$1, %r15d
	cmpl	%r15d, 16(%rdx)
	ja	.L7126
.L7122:
	cmpq	%r14, %r10
	movb	$26, (%rsi,%r10)
	jne	.L7128
	movl	%r13d, %edx
	movq	%rsi, %rcx
	call	hrdbf_file_stamp
	testl	%eax, %eax
	jne	.L7128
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
	jne	.L7128
	leaq	hrdbf_maintenance_view(%rip), %rcx
	call	hrdbf_app_maintenance_rebuild
	movq	%rdi, %r8
	movq	%rsi, %rdx
	movq	%rbp, %rcx
	call	hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.L7147
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	32960(%r12), %rcx
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L7148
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
	movq	$0, 8+hrdbf_maintenance_view(%rip)
	movl	$0, 16+hrdbf_maintenance_view(%rip)
	movq	$0, 24+hrdbf_maintenance_view(%rip)
	movq	$0, 48+hrdbf_maintenance_view(%rip)
	movq	$0, 56+hrdbf_maintenance_view(%rip)
	movl	$16842752, 36+hrdbf_maintenance_view(%rip)
	movb	$0, 40+hrdbf_maintenance_view(%rip)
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
.L7128:
	leaq	.LC230(%rip), %rcx
	call	hrdbf_app_fail
.L7147:
	leaq	.LC231(%rip), %rcx
	call	hrdbf_app_fail
.L7119:
	leaq	.LC229(%rip), %rcx
	call	hrdbf_app_fail
.L7148:
	leaq	.LC232(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC233:
	.ascii "hbc: DBF/NTX close failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_close
	.def	hrdbfw_app_close;	.scl	2;	.type	32;	.endef
hrdbfw_app_close:
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7153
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
	jne	.L7154
	addq	$32, %rsp
	popq	%rbx
	ret
.L7153:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7154:
	leaq	.LC233(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_close_all
	.def	hrdbfw_app_close_all;	.scl	2;	.type	32;	.endef
hrdbfw_app_close_all:
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.L7162
	.p2align 4,,10
.L7156:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbfw_app_close
	cmpl	$8, %ebx
	jne	.L7156
	movl	$0, hrdbf_wa_cur(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
.L7162:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_neterr
	.def	hrdbfw_app_neterr;	.scl	2;	.type	32;	.endef
hrdbfw_app_neterr:
	testq	%rcx, %rcx
	movl	hrdbf_neterr(%rip), %eax
	js	.L7164
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7169
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, hrdbf_neterr(%rip)
.L7164:
	ret
.L7169:
	leaq	.LC169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_alias_stage
	.def	hrdbfw_app_alias_stage;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias_stage:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7179
	cmpq	$63, %rdx
	ja	.L7172
	leaq	hrdbf_app_stage(%rip), %r9
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.L7174
	.p2align 4,,10
.L7173:
	movzbl	(%rcx,%rax), %r8d
	movb	%r8b, (%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L7173
.L7174:
	movq	%rdx, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	addq	$40, %rsp
	ret
.L7179:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7172:
	leaq	.LC200(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC234:
	.ascii "hbc: DBF driver must be DBFNTX or DBFCDX\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_driver_mode
	.def	hrdbfw_app_driver_mode;	.scl	2;	.type	32;	.endef
hrdbfw_app_driver_mode:
	testq	%rdx, %rdx
	je	.L7183
	subq	$40, %rsp
	testq	%rcx, %rcx
	je	.L7182
	cmpq	$6, %rdx
	jne	.L7182
	call	hrdbf_driver_mode.part.21
	testl	%eax, %eax
	js	.L7182
	cltq
	addq	$40, %rsp
	ret
	.p2align 4,,10
.L7183:
	movl	$2, %eax
	ret
.L7182:
	leaq	.LC234(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC235:
	.ascii "hbc: RddSetDefault allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rdddefault
	.def	hrdbfw_app_rdddefault;	.scl	2;	.type	32;	.endef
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
	je	.L7194
	cmpq	$6, %rdx
	jne	.L7195
	testq	%rcx, %rcx
	je	.L7195
	call	hrdbf_driver_mode.part.21
	cmpl	$1, %eax
	movl	%eax, %ebx
	ja	.L7190
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7198
.L7190:
	movl	hrdbf_default_cdx(%rip), %eax
	leaq	.LC16(%rip), %rdi
	movl	$6, %esi
	testl	%eax, %eax
	leaq	.LC15(%rip), %rax
	cmove	%rax, %rdi
	call	*%rbp
	testq	%rax, %rax
	je	.L7199
	cmpl	$1, %ebx
	ja	.L7188
	movl	%ebx, hrdbf_default_cdx(%rip)
.L7188:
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
.L7194:
	movl	$2, %ebx
	jmp	.L7190
.L7198:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7195:
	movl	$-1, %ebx
	jmp	.L7190
.L7199:
	leaq	.LC235(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_open
	.def	hrdbfw_app_open;	.scl	2;	.type	32;	.endef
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
	.def	hrdbfw_app_try_open;	.scl	2;	.type	32;	.endef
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
.LC236:
	.ascii "hbc: DBF SELECT outside the 8 supported workareas\12\0"
	.align 8
.LC237:
	.ascii "hbc: DBF SELECT 0 with all 8 supported workareas open\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_select
	.def	hrdbfw_app_select;	.scl	2;	.type	32;	.endef
hrdbfw_app_select:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7215
	testq	%rcx, %rcx
	jne	.L7206
	leaq	hrdbf_wa_tab(%rip), %rdx
	.p2align 4,,10
.L7208:
	cmpb	$0, 40(%rdx)
	je	.L7207
	addl	$1, %eax
	addq	$126432, %rdx
	cmpl	$8, %eax
	jne	.L7208
	leaq	.LC237(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7206:
	leaq	-1(%rcx), %rax
	cmpq	$7, %rax
	ja	.L7216
	subl	$1, %ecx
	movl	%ecx, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
	.p2align 4,,10
.L7207:
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.L7215:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7216:
	leaq	.LC236(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_alias_area
	.def	hrdbfw_app_alias_area;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias_area:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %r9
	xorl	%r10d, %r10d
	jmp	.L7224
	.p2align 4,,10
.L7218:
	addl	$1, %r10d
	addq	$126432, %r9
	cmpl	$8, %r10d
	je	.L7229
.L7224:
	cmpb	$0, 40(%r9)
	je	.L7218
	cmpq	%rdx, 121944(%r9)
	jne	.L7218
	testq	%rdx, %rdx
	je	.L7223
	xorl	%r8d, %r8d
	jmp	.L7219
	.p2align 4,,10
.L7230:
	addq	$1, %r8
	cmpq	%r8, %rdx
	je	.L7223
.L7219:
	movzbl	(%rcx,%r8), %eax
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpb	$26, %bl
	cmovb	%r11d, %eax
	cmpb	%al, 121880(%r8,%r9)
	je	.L7230
	cmpq	%rdx, %r8
	jne	.L7218
.L7223:
	movl	%r10d, %eax
	popq	%rbx
	addq	$1, %rax
	ret
	.p2align 4,,10
.L7229:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.section .rdata,"dr"
	.align 8
.LC238:
	.ascii "hbc: DBF SELECT: alias is not open\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_select_alias
	.def	hrdbfw_app_select_alias;	.scl	2;	.type	32;	.endef
hrdbfw_app_select_alias:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7235
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.L7236
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.L7235:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7236:
	leaq	.LC238(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_alias_enter
	.def	hrdbfw_app_alias_enter;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias_enter:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7244
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.L7237
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L7237:
	addq	$40, %rsp
	ret
.L7244:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_selected
	.def	hrdbfw_app_selected;	.scl	2;	.type	32;	.endef
hrdbfw_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_used
	.def	hrdbfw_app_used;	.scl	2;	.type	32;	.endef
hrdbfw_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$126432, %rax, %rax
	cmpb	$0, 40(%rdx,%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.section .rdata,"dr"
.LC239:
	.ascii "\0"
	.align 8
.LC240:
	.ascii "hbc: DBF alias string allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_alias
	.def	hrdbfw_app_alias;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	testq	%rdx, %rdx
	movl	hrdbf_wa_cur(%rip), %eax
	jne	.L7248
	imulq	$126432, %rax, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	addq	%rdx, %rax
.L7249:
	leaq	.LC239(%rip), %rcx
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	jne	.L7255
.L7250:
	call	*%r8
	testq	%rax, %rax
	je	.L7256
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.L7255:
	movq	121944(%rax), %rdx
	leaq	121880(%rax), %rcx
	jmp	.L7250
	.p2align 4,,10
.L7248:
	leaq	-1(%rdx), %rax
	xorl	%edx, %edx
	leaq	.LC239(%rip), %rcx
	cmpq	$7, %rax
	ja	.L7250
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	jmp	.L7249
.L7256:
	leaq	.LC240(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_setdel
	.def	hrdbf_app_setdel;	.scl	2;	.type	32;	.endef
hrdbf_app_setdel:
	testq	%rcx, %rcx
	movslq	hrdbf_app_set_del(%rip), %rax
	js	.L7257
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7263
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, hrdbf_app_set_del(%rip)
.L7257:
	ret
.L7263:
	leaq	.LC169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC241:
	.ascii "hbc: unsupported DBF filter expression\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_filter
	.def	hrdbfw_app_filter;	.scl	2;	.type	32;	.endef
hrdbfw_app_filter:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7275
	movl	hrdbf_wa_cur(%rip), %ebp
	leaq	hrdbf_wa_tab(%rip), %r12
	imulq	$126432, %rbp, %rax
	leaq	(%r12,%rax), %rsi
	cmpb	$0, 40(%rsi)
	je	.L7276
	movq	%rcx, %rdi
	movq	%rdx, %r9
	movq	%rdx, %rbx
	leaq	121952(%r12,%rax), %rcx
	movq	%rdi, %r8
	movq	%rsi, %rdx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7267
	xorl	%eax, %eax
	testq	%rbx, %rbx
	je	.L7269
	.p2align 4,,10
.L7268:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, 122328(%rsi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L7268
.L7269:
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
.L7275:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7267:
	leaq	.LC241(%rip), %rcx
	call	hrdbf_app_fail
.L7276:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC242:
	.ascii "hbc: DBF filter requires a non-null code pointer\12\0"
	.align 8
.LC243:
	.ascii "hbc: DBF filter text exceeds storage limit\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_filter_block_text
	.def	hrdbfw_app_filter_block_text;	.scl	2;	.type	32;	.endef
hrdbfw_app_filter_block_text:
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7292
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %r11
	imulq	$126432, %rbx, %rax
	cmpb	$0, 40(%r11,%rax)
	je	.L7293
	testq	%rcx, %rcx
	je	.L7294
	cmpq	$4096, %r8
	ja	.L7281
	testq	%rdx, %rdx
	jne	.L7286
	testq	%r8, %r8
	jne	.L7281
.L7286:
	testq	%r8, %r8
	je	.L7284
	imulq	$126432, %rbx, %r10
	xorl	%eax, %eax
	addq	%r11, %r10
	.p2align 4,,10
.L7285:
	movzbl	(%rdx,%rax), %r9d
	movb	%r9b, 122328(%r10,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.L7285
.L7284:
	imulq	$126432, %rbx, %rax
	addq	%r11, %rax
	movq	%r8, 126424(%rax)
	movl	$0, 121996(%rax)
	movq	%rcx, 122320(%rax)
	addq	$32, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.L7281:
	leaq	.LC243(%rip), %rcx
	call	hrdbf_app_fail
.L7294:
	leaq	.LC242(%rip), %rcx
	call	hrdbf_app_fail
.L7293:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7292:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_filter_block
	.def	hrdbfw_app_filter_block;	.scl	2;	.type	32;	.endef
hrdbfw_app_filter_block:
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	jmp	hrdbfw_app_filter_block_text
	.p2align 4,,15
	.globl	hrdbfw_app_ordcondset
	.def	hrdbfw_app_ordcondset;	.scl	2;	.type	32;	.endef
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
	jne	.L7321
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	je	.L7302
	cmpq	$200, %rdx
	movq	%rdx, %rsi
	ja	.L7302
	testq	%r9, %r9
	movq	%r8, %r14
	movq	%r9, %r13
	je	.L7301
	movl	119512(%rax), %r8d
	testl	%r8d, %r8d
	je	.L7302
	testq	%rdx, %rdx
	jne	.L7302
.L7301:
	imulq	$126432, %rbx, %rdx
	addq	%rdi, %rdx
	movl	34028(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L7302
	movl	121876(%rdx), %eax
	testl	%eax, %eax
	jne	.L7302
	testq	%rsi, %rsi
	je	.L7303
	cmpb	$0, (%r12)
	je	.L7302
	leaq	1(%r12), %rax
	leaq	(%r12,%rsi), %rdx
	jmp	.L7304
	.p2align 4,,10
.L7305:
	addq	$1, %rax
	cmpb	$0, -1(%rax)
	je	.L7302
.L7304:
	cmpq	%rdx, %rax
	jne	.L7305
	imulq	$126432, %rbx, %r15
	movq	%rsi, %r9
	movq	%r12, %r8
	movq	%r10, %rcx
	addq	%rdi, %r15
	movq	%r15, %rdx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7302
	xorl	%eax, %eax
	.p2align 4,,10
.L7307:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 119312(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L7307
.L7308:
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
	jmp	.L7296
.L7303:
	xorl	%r9d, %r9d
	movq	%r12, %r8
	movq	%r10, %rcx
	call	hrntx_filter_compile
	testl	%eax, %eax
	jne	.L7308
	.p2align 4,,10
.L7302:
	xorl	%eax, %eax
.L7296:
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
.L7321:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_order_clear
	.def	hrdbfw_app_order_clear;	.scl	2;	.type	32;	.endef
hrdbfw_app_order_clear:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7326
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L7327
	xorl	%ecx, %ecx
	cmpl	$1, 121864(%rax)
	sete	%cl
	addq	$40, %rsp
	jmp	hrdbf_app_close_orders
.L7326:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7327:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_set_found
	.def	hrdbf_app_set_found;	.scl	2;	.type	32;	.endef
hrdbf_app_set_found:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7332
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L7333
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, 119280(%rax)
	addq	$40, %rsp
	ret
.L7332:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7333:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_found
	.def	hrdbfw_app_found;	.scl	2;	.type	32;	.endef
hrdbfw_app_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L7339
	movl	119280(%rax), %eax
	ret
.L7339:
	leaq	.LC152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_recno
	.def	hrdbfw_app_recno;	.scl	2;	.type	32;	.endef
hrdbfw_app_recno:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L7345
	movq	24(%rax), %rax
	ret
.L7345:
	leaq	.LC152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_valtype_pos
	.def	hrdbf_app_valtype_pos;	.scl	2;	.type	32;	.endef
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
	je	.L7348
	cmpb	$73, %cl
	jne	.L7350
.L7348:
	leaq	hrdbf_app_vt_n(%rip), %rdx
.L7347:
	movq	%rdx, (%rax)
	movq	$1, 8(%rax)
	ret
	.p2align 4,,10
.L7350:
	cmpb	$64, %cl
	je	.L7349
	cmpb	$61, %cl
	jne	.L7351
.L7349:
	leaq	hrdbf_app_vt_t(%rip), %rdx
	movq	$1, 8(%rax)
	movq	%rdx, (%rax)
	ret
.L7351:
	leaq	4(%rdx,%r8), %rdx
	salq	$4, %rdx
	leaq	11(%r9,%rdx), %rdx
	jmp	.L7347
	.p2align 4,,15
	.globl	hrdbfw_app_lastrec
	.def	hrdbfw_app_lastrec;	.scl	2;	.type	32;	.endef
hrdbfw_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L7357
	movl	16(%rax), %eax
	ret
.L7357:
	leaq	.LC152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbf_app_reccount
	.def	hrdbf_app_reccount;	.scl	2;	.type	32;	.endef
hrdbf_app_reccount:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	je	.L7358
	movl	16(%rdx), %eax
.L7358:
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_fcount
	.def	hrdbfw_app_fcount;	.scl	2;	.type	32;	.endef
hrdbfw_app_fcount:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L7366
	movzwl	36(%rax), %eax
	ret
.L7366:
	leaq	.LC152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_goto
	.def	hrdbfw_app_goto;	.scl	2;	.type	32;	.endef
hrdbfw_app_goto:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	testl	%r11d, %r11d
	jne	.L7375
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$126432, %rdx, %r10
	leaq	(%r8,%r10), %r9
	cmpb	$0, 40(%r9)
	movl	119264(%r9), %eax
	je	.L7376
	movl	$0, 119280(%r9)
	testq	%rcx, %rcx
	jle	.L7370
	movl	16(%r9), %r11d
	cmpq	%rcx, %r11
	jnb	.L7371
.L7370:
	imulq	$126432, %rdx, %r9
	leaq	(%r8,%r9), %r10
	movl	16(%r10), %ecx
	addq	$1, %rcx
	movq	%rcx, 24(%r10)
	leaq	32+hrdbf_wa_tab(%rip), %rcx
	movl	$257, %r10d
	movw	%r10w, 6(%rcx,%r9)
.L7372:
	imulq	$1928, %rax, %rax
	imulq	$126432, %rdx, %rdx
	addq	%rdx, %rax
	cmpq	$0, 34208(%r8,%rax)
	je	.L7373
	addq	%r8, %rdx
	movl	119284(%rdx), %eax
	testl	%eax, %eax
	jne	.L7377
.L7373:
	addq	$40, %rsp
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.L7371:
	movq	%rcx, 24(%r9)
	leaq	32+hrdbf_wa_tab(%rip), %rcx
	xorl	%r9d, %r9d
	movw	%r9w, 6(%rcx,%r10)
	jmp	.L7372
	.p2align 4,,10
.L7377:
	movq	24(%rdx), %rcx
	call	hrdbf_app_cursor_replant
	addq	$40, %rsp
	jmp	hrdbf_app_sync_relation
.L7376:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7375:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC244:
	.ascii "hbc: DBF relation child order changed or unsupported\12\0"
	.align 8
.LC245:
	.ascii "hbc: invalid numeric relation key\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_sync_relation;	.scl	3;	.type	32;	.endef
hrdbf_app_sync_relation:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L7400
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
.L7396:
	movl	122160(%rdi,%rbx,4), %r15d
	movl	%ebx, %ebp
	movq	$0, 88(%rsp)
	testl	%r15d, %r15d
	je	.L7381
	cmpb	$0, 40(%rsi)
	je	.L7382
	movq	%rsi, %r8
	movl	%r15d, %edx
	movq	%rdi, %rcx
	call	hrdbf_app_relation_shape
	testl	%eax, %eax
	je	.L7382
	movq	24(%r12), %rax
	testq	%rax, %rax
	je	.L7386
	movl	16(%r12), %edx
	cmpq	%rdx, %rax
	ja	.L7386
	cmpb	$0, 39(%r12)
	jne	.L7386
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
	je	.L7386
	cmpb	$78, 11(%r9)
	je	.L7403
	movl	%ebx, hrdbf_wa_cur(%rip)
	.p2align 4,,10
.L7391:
	movq	40(%rsp), %rax
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movq	%r10, %rcx
	leaq	4(%r11,%rax), %rax
	salq	$4, %rax
	movzbl	12(%r13,%rax), %edx
	call	hrdbf_app_seek_encoded
	jmp	.L7393
	.p2align 4,,10
.L7386:
	xorl	%ecx, %ecx
	movl	%ebx, hrdbf_wa_cur(%rip)
	call	hrdbfw_app_goto
.L7393:
	movl	%r14d, hrdbf_wa_cur(%rip)
.L7381:
	addq	$1, %rbx
	addq	$126432, %rsi
	cmpq	$8, %rbx
	jne	.L7396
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
.L7400:
	ret
	.p2align 4,,10
.L7403:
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
	jne	.L7389
	movq	56(%rsp), %r9
	movl	%ebx, hrdbf_wa_cur(%rip)
	movq	64(%rsp), %r10
	movq	48(%rsp), %r11
	cmpb	$78, 11(%r9)
	jne	.L7391
	movl	119284(%rsi), %eax
	movq	88(%rsp), %rdx
	testl	%eax, %eax
	je	.L7394
	movl	119264(%rsi), %eax
	imulq	$126432, %rbp, %rbp
	imulq	$1928, %rax, %rax
	addq	%rax, %rbp
	cmpq	$0, 34208(%r13,%rbp)
	je	.L7394
	movq	40(%rsp), %rax
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	leaq	4(%r11,%rax), %rax
	salq	$4, %rax
	movzbl	13(%r13,%rax), %ecx
	salq	$8, %rcx
	orq	$12, %rcx
	call	hrdbfw_app_seek_dyn
	jmp	.L7393
	.p2align 4,,10
.L7394:
	movq	%rdx, %rcx
	call	hrdbfw_app_goto
	jmp	.L7393
.L7382:
	leaq	.LC244(%rip), %rcx
	call	hrdbf_app_fail
.L7389:
	leaq	.LC245(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_top
	.def	hrdbfw_app_top;	.scl	2;	.type	32;	.endef
hrdbfw_app_top:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7407
	call	hrdbf_app_raw_top
	addq	$40, %rsp
	jmp	hrdbf_app_sync_relation
.L7407:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC246:
	.ascii "hbc: DBF NTX exceeds capacity\12\0"
	.align 8
.LC247:
	.ascii "hbc: DBF INDEX ON over this field type is outside this increment (character, date and timestamp keys)\12\0"
	.align 8
.LC248:
	.ascii "hbc: DBF index creation failed (format or I/O)\12\0"
	.align 8
.LC249:
	.ascii "hbc: DBF index filename length outside supported range\12\0"
	.align 8
.LC250:
	.ascii "hbc: DBF index filename contains NUL\12\0"
.LC251:
	.ascii "hbc: HRVFP disallows indexes\12\0"
	.align 8
.LC252:
	.ascii "hbc: DBF index key field not found or unsupported fixed-width expression\12\0"
	.align 8
.LC253:
	.ascii "hbc: DBF index creation on a shared=.T. open is outside this increment (index lock protocol)\12\0"
.LC254:
	.ascii "hbc: DBF index already open\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_indexon_internal;	.scl	3;	.type	32;	.endef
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
	je	.L7438
	leaq	-1(%r9), %rax
	cmpq	$254, %rax
	ja	.L7439
	movq	%rdx, %r14
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	jmp	.L7410
	.p2align 4,,10
.L7412:
	cmpq	%rbx, %r9
	je	.L7440
.L7427:
	movq	%rbx, %rdx
.L7410:
	movzbl	(%r8,%rdx), %eax
	testb	%al, %al
	je	.L7441
	movb	%al, 304(%rsp,%rdx)
	leaq	304(%rsp), %r13
	cmpb	$47, %al
	leaq	1(%rdx), %rbx
	je	.L7431
	cmpb	$92, %al
	jne	.L7412
.L7431:
	cmpq	%rbx, %r9
	movq	%rbx, %rcx
	jne	.L7427
.L7440:
	cmpq	%rbx, %rcx
	jnb	.L7414
	leaq	(%r8,%rcx), %rax
	movl	$1, %r9d
	addq	%rbx, %r8
	xorl	%ecx, %ecx
	.p2align 4,,10
.L7416:
	cmpb	$46, (%rax)
	cmove	%r9, %rcx
	addq	$1, %rax
	cmpq	%r8, %rax
	jne	.L7416
	testq	%rcx, %rcx
	je	.L7414
.L7417:
	imulq	$126432, %r15, %r15
	movb	$0, 304(%rsp,%rbx)
	leaq	(%rdi,%r15), %rsi
	cmpl	$4, 34020(%rsi)
	je	.L7442
	movq	16(%rbp), %r8
	movq	%r14, %r9
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	nxshape
	testl	%eax, %eax
	je	.L7443
	movl	121876(%rsi), %eax
	testl	%eax, %eax
	jne	.L7444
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
	je	.L7445
	movq	%r13, %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L7446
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
	jne	.L7447
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$126432, %r8, %rax
	movl	119264(%rdi,%rax), %ecx
	imulq	$260, %rcx, %rcx
	addq	%rax, %rcx
	xorl	%eax, %eax
	addq	%rdi, %rcx
	jmp	.L7425
	.p2align 4,,10
.L7430:
	movq	%rdx, %rax
.L7425:
	movzbl	0(%r13,%rax), %edx
	cmpq	%rax, %rbx
	movb	%dl, 119784(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.L7430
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
.L7414:
	movb	$46, 304(%rsp,%rbx)
	leaq	5(%rdx), %rbx
	movb	$110, 306(%rsp,%rdx)
	movb	$116, 307(%rsp,%rdx)
	movb	$120, 308(%rsp,%rdx)
	jmp	.L7417
.L7441:
	leaq	.LC250(%rip), %rcx
	call	hrdbf_app_fail
.L7439:
	leaq	.LC249(%rip), %rcx
	call	hrdbf_app_fail
.L7438:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7447:
	leaq	.LC246(%rip), %rcx
	cmpl	$4, %eax
	je	.L7424
	leaq	.LC247(%rip), %rcx
	cmpl	$3, %eax
	leaq	.LC248(%rip), %rax
	cmovne	%rax, %rcx
.L7424:
	call	hrdbf_app_fail
.L7446:
	leaq	.LC254(%rip), %rcx
	call	hrdbf_app_fail
.L7445:
	leaq	.LC246(%rip), %rcx
	call	hrdbf_app_fail
.L7444:
	leaq	.LC253(%rip), %rcx
	call	hrdbf_app_fail
.L7443:
	leaq	.LC252(%rip), %rcx
	call	hrdbf_app_fail
.L7442:
	leaq	.LC251(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_indexon
	.def	hrdbfw_app_indexon;	.scl	2;	.type	32;	.endef
hrdbfw_app_indexon:
	subq	$88, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7451
	movq	128(%rsp), %rax
	movl	$0, 64(%rsp)
	movq	$0, 56(%rsp)
	movq	$0, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	%rax, 32(%rsp)
	call	hrdbf_app_indexon_internal
	addq	$88, %rsp
	ret
.L7451:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC255:
	.ascii "hbc: NTX index options require a DBFNTX work area\12\0"
	.align 8
.LC256:
	.ascii "hbc: NTX FOR requires a logical field or supported boolean expression\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_indexon_opts
	.def	hrdbfw_app_indexon_opts;	.scl	2;	.type	32;	.endef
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
	jne	.L7462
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
	je	.L7463
	movl	119512(%rdx), %eax
	testl	%eax, %eax
	jne	.L7464
	testq	%r8, %r8
	je	.L7457
	movzbl	(%r14), %eax
	subl	$48, %eax
	cmpb	$3, %al
	ja	.L7457
	leaq	-1(%r8), %rdi
	movq	%r9, %r13
	movq	%r10, %rcx
	leaq	1(%r14), %r15
	movq	%rdi, %r9
	movq	%r15, %r8
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7457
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
.L7457:
	leaq	.LC256(%rip), %rcx
	call	hrdbf_app_fail
.L7464:
	leaq	.LC255(%rip), %rcx
	call	hrdbf_app_fail
.L7463:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7462:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC257:
	.ascii "hbc: CDX direct character key field width must be <=240\12\0"
	.align 8
.LC258:
	.ascii "hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\12\0"
	.align 8
.LC259:
	.ascii "hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\12\0"
	.align 8
.LC260:
	.ascii "hbc: custom tags require structural CDX\12\0"
	.text
	.p2align 4,,15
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
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$304, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.L7533
	movl	hrdbf_wa_cur(%rip), %r12d
	leaq	hrdbf_wa_tab(%rip), %r13
	imulq	$126432, %r12, %rax
	addq	%r13, %rax
	cmpl	$4, 34020(%rax)
	je	.L7534
	cmpb	$0, 40(%rax)
	je	.L7535
	leaq	-1(%rdx), %rax
	movq	%rdx, %rbx
	cmpq	$254, %rax
	ja	.L7536
	xorl	%r8d, %r8d
	xorl	%eax, %eax
	jmp	.L7469
	.p2align 4,,10
.L7471:
	cmpq	%rbx, %rax
	je	.L7537
.L7469:
	movzbl	(%rcx,%rax), %edx
	testb	%dl, %dl
	je	.L7538
	movb	%dl, 32(%rsp,%rax)
	leaq	32(%rsp), %rsi
	addq	$1, %rax
	cmpb	$47, %dl
	je	.L7505
	cmpb	$92, %dl
	jne	.L7471
.L7505:
	cmpq	%rbx, %rax
	movq	%rax, %r8
	jne	.L7469
.L7537:
	xorl	%edi, %edi
	cmpq	%rbx, %r8
	movq	%rbx, %rax
	jnb	.L7473
	movl	$1, %edx
	.p2align 4,,10
.L7475:
	cmpb	$46, (%rcx,%r8)
	cmove	%r8, %rax
	cmove	%edx, %edi
	addq	$1, %r8
	cmpq	%r8, %rbx
	jne	.L7475
.L7473:
	imulq	$126432, %r12, %r9
	addq	%r13, %r9
	movl	119512(%r9), %r14d
	testl	%r14d, %r14d
	jne	.L7539
.L7476:
	imulq	$126432, %r12, %rax
	movl	121876(%r13,%rax), %r8d
	testl	%r8d, %r8d
	jne	.L7540
	testl	%edi, %edi
	je	.L7541
.L7491:
	movq	%rsi, %rcx
	movb	$0, 32(%rsp,%rbx)
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L7542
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
	jne	.L7543
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$126432, %r10, %rax
	movl	119264(%r13,%rax), %r11d
	imulq	$1928, %r11, %rdx
	leaq	(%rdx,%rax), %rcx
	movl	36132(%r13,%rcx), %ecx
	testl	%ecx, %ecx
	je	.L7497
	leaq	34208(%rax,%rdx), %rcx
	addq	%r13, %rcx
	call	hrntx_file_has_custom.part.20
	testl	%eax, %eax
	jne	.L7544
.L7497:
	imulq	$126432, %r10, %rcx
	xorl	%eax, %eax
	imulq	$260, %r11, %r11
	addq	%r11, %rcx
	addq	%r13, %rcx
	jmp	.L7498
	.p2align 4,,10
.L7504:
	movq	%rdx, %rax
.L7498:
	movzbl	(%rsi,%rax), %edx
	cmpq	%rax, %rbx
	movb	%dl, 119784(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.L7504
	imulq	$126432, %r10, %r10
	movl	$1, 119284(%r13,%r10)
	call	hrdbfw_app_top
.L7530:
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
.L7539:
	cmpq	%rax, 119776(%r9)
	jne	.L7476
	testq	%rax, %rax
	je	.L7477
	movl	$1, %r10d
	xorl	%r8d, %r8d
	jmp	.L7480
	.p2align 4,,10
.L7546:
	leal	-97(%rdx), %r15d
	leal	-32(%rdx), %r11d
	cmpb	$26, %r15b
	cmovb	%r11d, %edx
.L7478:
	cmpb	%dl, 119516(%r9,%r8)
	movl	$0, %edx
	cmovne	%edx, %r10d
	addq	$1, %r8
	cmpq	%r8, %rax
	je	.L7545
.L7480:
	movzbl	(%rcx,%r8), %edx
	cmpb	$92, %dl
	jne	.L7546
	movl	$47, %edx
	jmp	.L7478
	.p2align 4,,10
.L7541:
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
	jmp	.L7491
	.p2align 4,,10
.L7542:
	imulq	$126432, %r12, %r12
	addq	%r12, %r13
	movl	%eax, 119264(%r13)
	movl	$1, 119284(%r13)
	call	hrdbfw_app_top
	jmp	.L7530
.L7545:
	testl	%r10d, %r10d
	je	.L7476
.L7477:
	imulq	$126432, %r12, %rdx
	leaq	0(%r13,%rdx), %rax
	cmpl	$1, 121864(%rax)
	je	.L7547
	call	hrdbf_app_struct_check
	jmp	.L7476
.L7547:
	movl	36132(%rax), %r9d
	movl	$0, 119264(%rax)
	testl	%r9d, %r9d
	je	.L7482
	cmpl	$1, 36080(%rax)
	ja	.L7548
.L7482:
	imulq	$126432, %r12, %r12
	movl	$1, 119284(%r13,%r12)
	call	hrdbfw_app_top
	jmp	.L7530
.L7538:
	leaq	.LC250(%rip), %rcx
	call	hrdbf_app_fail
.L7548:
	movq	34416(%rax), %rcx
	movq	%rcx, 34208(%rax)
	movq	34424(%rax), %rcx
	movq	%rcx, 34216(%rax)
	movq	34432(%rax), %rcx
	movq	%rcx, 34224(%rax)
	leaq	34432+hrdbf_wa_tab(%rip), %rcx
	movq	8(%rcx,%rdx), %r8
	movq	%r8, -200(%rcx,%rdx)
	movzwl	34448(%rax), %ecx
	movw	%cx, 34240(%rax)
	leaq	34608+hrdbf_wa_tab(%rip), %rcx
	movq	8(%rcx,%rdx), %r8
	movq	%r8, -200(%rcx,%rdx)
	movl	34544(%rax), %ecx
	movl	%ecx, 34336(%rax)
	movl	34452(%rax), %ecx
	movl	%ecx, 34244(%rax)
	leaq	34448+hrdbf_wa_tab(%rip), %rcx
	movq	8(%rcx,%rdx), %r8
	movq	%r8, -200(%rcx,%rdx)
	movq	34464(%rax), %rcx
	movl	34476(%rax), %r8d
	movq	%rcx, 34256(%rax)
	leaq	34464+hrdbf_wa_tab(%rip), %rax
	movq	8(%rax,%rdx), %rcx
	testl	%r8d, %r8d
	movq	%rcx, -200(%rax,%rdx)
	je	.L7487
	leaq	34273+hrdbf_wa_tab(%rip), %rax
	leaq	34272(%r13,%rdx), %rcx
	addq	%rdx, %rax
	leal	-1(%r8), %edx
	addq	%rdx, %rax
.L7486:
	movzbl	208(%rcx), %edx
	addq	$1, %rcx
	movb	%dl, -1(%rcx)
	cmpq	%rax, %rcx
	jne	.L7486
.L7487:
	imulq	$126432, %r12, %rdx
	leaq	0(%r13,%rdx), %rax
	movq	34552(%rax), %rcx
	movl	34564(%rax), %r8d
	movq	%rcx, 34344(%rax)
	leaq	34560+hrdbf_wa_tab(%rip), %rcx
	movq	(%rcx,%rdx), %r9
	testl	%r8d, %r8d
	movq	%r9, -208(%rcx,%rdx)
	je	.L7485
	leaq	6+hrdbf_wa_tab(%rip), %rcx
	addq	%rcx, %rdx
	leal	-1(%r8), %ecx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rdx,%rcx,2), %rdx
.L7488:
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
	jne	.L7488
.L7485:
	imulq	$126432, %r12, %rax
	movl	$0, 36084(%r13,%rax)
	jmp	.L7482
.L7544:
	leaq	.LC260(%rip), %rcx
.L7532:
	call	hrdbf_app_fail
.L7543:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rdx
	cmpl	$0, 119512(%r13,%rdx)
	je	.L7506
	leaq	.LC257(%rip), %rcx
	cmpl	$3, %eax
	je	.L7532
.L7506:
	leaq	.LC258(%rip), %rcx
	jmp	.L7532
.L7536:
	leaq	.LC249(%rip), %rcx
	call	hrdbf_app_fail
.L7540:
	leaq	.LC259(%rip), %rcx
	call	hrdbf_app_fail
.L7533:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7535:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7534:
	leaq	.LC251(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC261:
	.ascii "hbc: CDX field and tag names must be 1 to 10 characters\12\0"
	.align 8
.LC262:
	.ascii "hbc: CDX tag requires an ordinary identifier\12\0"
	.align 8
.LC263:
	.ascii "hbc: native CDX creation requires a character field or supported fixed-width expression, numeric N <=16 or date field\12\0"
	.align 8
.LC264:
	.ascii "hbc: custom tag requires structural CDX without FOR or UNIQUE\12\0"
	.align 8
.LC265:
	.ascii "hbc: CDX FOR requires a logical field or supported boolean expression\12\0"
	.align 8
.LC266:
	.ascii "hbc: CDX replacement requires an existing non-custom tag\12\0"
	.align 8
.LC267:
	.ascii "hbc: CDX duplicate tag or unsupported bag capacity\12\0"
	.align 8
.LC268:
	.ascii "hbc: CDX replacement requires an open existing bag\12\0"
	.align 8
.LC269:
	.ascii "hbc: CDX creation requires no existing open order\12\0"
.LC270:
	.ascii "hbc: CDX index already open\12\0"
	.align 8
.LC271:
	.ascii "hbc: DBF already declares a structural index\12\0"
	.align 8
.LC272:
	.ascii "hbc: CDX creation exceeds capacity\12\0"
.LC273:
	.ascii "hbc: invalid CDX filename\12\0"
	.align 8
.LC274:
	.ascii "hbc: CDX creation allocation failed\12\0"
	.align 8
.LC275:
	.ascii "hbc: CDX creation image validation failed\12\0"
	.align 8
.LC276:
	.ascii "hbc: CDX creation failed and the incomplete file could not be removed\12\0"
	.align 8
.LC277:
	.ascii "hbc: CDX exclusive creation failed; existing files are not replaced\12\0"
	.align 8
.LC278:
	.ascii "hbc: CDX reopen failed and the new file could not be removed\12\0"
	.align 8
.LC279:
	.ascii "hbc: CDX creation could not reopen the new index\12\0"
	.align 8
.LC280:
	.ascii "hbc: CDX header write and rollback failed; new index retained\12\0"
	.align 8
.LC281:
	.ascii "hbc: CDX header write failed; index close failed\12\0"
	.align 8
.LC282:
	.ascii "hbc: CDX header write failed; new index could not be removed\12\0"
	.align 8
.LC283:
	.ascii "hbc: CDX creation could not mark the DBF header\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_create_cdx_file.constprop.71;	.scl	3;	.type	32;	.endef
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
	je	.L7550
	leaq	-1(%r8), %rax
	movq	%r8, %rsi
	cmpq	$9, %rax
	ja	.L7550
	movq	48(%rbp), %rax
	subq	$1, %rax
	cmpq	$199, %rax
	ja	.L7550
	leaq	(%r8,%rdx), %rcx
	movq	%rdx, %r13
	movq	%r9, %r14
	movabsq	$149533581247487, %r8
	.p2align 4,,10
.L7554:
	movzbl	(%rdx), %eax
	subl	$48, %eax
	cmpb	$47, %al
	jbe	.L7732
.L7552:
	leaq	.LC262(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7732:
	btq	%rax, %r8
	jnc	.L7552
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L7554
	movq	48(%rbp), %r9
	movq	%r14, %r8
	movq	152(%rsp), %rdx
	movq	144(%rsp), %rcx
	call	cxshape
	testl	%eax, %eax
	je	.L7733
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
	je	.L7556
	movl	56(%rbp), %eax
	xorl	$1, %eax
	andl	$1, %eax
	cmpq	$0, 88(%rbp)
	setne	%cl
	orb	%cl, %al
	jne	.L7674
	testb	%dl, %dl
	jne	.L7674
	movq	80(%rbp), %r8
	xorl	%r9d, %r9d
	movq	152(%rsp), %rdx
	movq	144(%rsp), %rcx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7663
	movzwl	332(%rsp), %eax
	movw	%ax, 94(%rsp)
	movl	%eax, 136(%rsp)
.L7662:
	imulq	$126432, 120(%rsp), %rax
	addq	%r12, %rax
	movl	121864(%rax), %edx
	cmpl	$1, %edx
	je	.L7734
	movl	104(%rbp), %ecx
	testl	%ecx, %ecx
	jne	.L7659
	orl	119268(%rax), %edx
	jne	.L7632
	movq	16(%rbp), %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L7735
	movl	56(%rbp), %eax
	testl	%eax, %eax
	je	.L7635
	testb	$1, 96(%rsp)
	jne	.L7736
.L7635:
	imulq	$126432, 120(%rsp), %r15
	movl	136(%rsp), %edx
	leal	-1(%rdx), %eax
	addq	%r12, %r15
	cmpl	$239, %eax
	movl	16(%r15), %ecx
	ja	.L7636
	call	hrcdx_tree_capacity.part.16
	leaq	-1(%rax), %rdx
	cmpq	$67106303, %rdx
	ja	.L7636
	movq	16(%rbp), %rcx
	addq	$2560, %rax
	movq	%rax, 128(%rsp)
	leaq	720(%rsp), %rax
	movq	%rax, %rdx
	movq	%rax, 112(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L7737
	movq	__imp_VirtualAlloc(%rip), %r11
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
	je	.L7675
	testq	%rax, %rax
	je	.L7675
	movq	128(%rsp), %rcx
	movq	%rbx, %rax
	leaq	(%rcx,%rbx), %rdx
	.p2align 4,,10
.L7641:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L7641
	movl	$1, %eax
	movq	%rbx, %rdx
	movl	$1024, (%rbx)
	movw	%ax, 510(%rbx)
	subq	%rsi, %rdx
	movabsq	$-4294901757, %rax
	movq	%rax, 1024(%rbx)
	movl	$485, %eax
	movl	$31457290, 12(%rbx)
	subl	%esi, %eax
	movb	%al, 1036(%rbx)
	movabsq	$1157160121948700417, %rax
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
.L7642:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.L7642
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
.L7643:
	movzbl	(%r14,%rax), %edx
	movb	%dl, 2048(%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	ja	.L7643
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
	je	.L7646
	cmpq	%r13, 128(%rsp)
	jb	.L7646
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
	jne	.L7646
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
	movq	__imp_VirtualFree(%rip), %rbx
	call	*%rbx
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%rdi, %rcx
	call	*%rbx
	testl	%r13d, %r13d
	js	.L7738
	je	.L7739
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
	jne	.L7740
	movl	56(%rbp), %r9d
	movl	hrdbf_wa_cur(%rip), %r8d
	testl	%r9d, %r9d
	jne	.L7741
.L7651:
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
	je	.L7657
	.p2align 4,,10
.L7658:
	addq	$1, %rax
	movzbl	(%r9,%rax), %edx
	testb	%dl, %dl
	movb	%dl, 119784(%rcx,%rax)
	jne	.L7658
.L7657:
	imulq	$126432, %r8, %r8
	movl	$1, 119284(%r12,%r8)
	call	hrdbfw_app_top
.L7549:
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
.L7556:
	movq	88(%rbp), %r9
	movq	80(%rbp), %r8
	movq	152(%rsp), %rdx
	movq	144(%rsp), %rcx
	call	hrntx_filter_compile
	testl	%eax, %eax
	je	.L7663
	movl	56(%rbp), %r11d
	movzwl	332(%rsp), %eax
	testl	%r11d, %r11d
	movw	%ax, 94(%rsp)
	movl	%eax, 136(%rsp)
	jne	.L7662
	movq	16(%rbp), %rcx
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	js	.L7563
	movslq	%eax, %rdi
	imulq	$1928, %rdi, %rdi
	leaq	(%rdi,%rbx), %rcx
.L7561:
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
	je	.L7564
	leaq	(%r12,%rax), %r15
	movq	%r14, %r8
	movq	36104(%r15), %rdx
	movq	36088(%r15), %rcx
	call	hrcdx_directory
	testl	%eax, %eax
	je	.L7566
	cmpl	36080(%r15), %eax
	je	.L7742
.L7566:
	leaq	.LC266(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7740:
	movq	112(%rsp), %rcx
	call	*__imp_DeleteFileW(%rip)
	testl	%eax, %eax
	jne	.L7650
	leaq	.LC278(%rip), %rcx
	call	hrdbf_app_fail
.L7663:
	leaq	.LC265(%rip), %rcx
	call	hrdbf_app_fail
.L7563:
	movl	104(%rbp), %r8d
	testl	%r8d, %r8d
	jne	.L7659
	imulq	$126432, 120(%rsp), %rax
	cmpl	$8, 119268(%r12,%rax)
	jne	.L7635
	leaq	.LC139(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7650:
	leaq	.LC279(%rip), %rcx
	call	hrdbf_app_fail
.L7734:
	movq	%rbx, %rcx
	xorl	%edi, %edi
	xorl	%eax, %eax
	jmp	.L7561
.L7564:
	addq	%r12, %rax
	movq	%r14, %r8
	movq	36104(%rax), %rdx
	movq	36088(%rax), %rcx
	call	hrcdx_directory
	movl	%eax, 140(%rsp)
	subl	$1, %eax
	cmpl	$6, %eax
	movl	%eax, 120(%rsp)
	ja	.L7591
	movzwl	334(%rsp), %eax
	cmpw	36(%r15), %ax
	movw	%ax, 136(%rsp)
	jnb	.L7591
	leaq	166(%rsp), %rdx
	xorl	%eax, %eax
.L7594:
	cmpq	%rax, %rsi
	movl	$32, %ecx
	jbe	.L7593
	movzbl	0(%r13,%rax), %ecx
	leal	-97(%rcx), %r9d
	leal	-32(%rcx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %ecx
.L7593:
	movb	%cl, (%rax,%rdx)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.L7594
	movq	%r14, %rcx
	xorl	%r15d, %r15d
.L7599:
	xorl	%eax, %eax
.L7598:
	movzbl	(%rax,%rdx), %esi
	cmpb	%sil, (%rcx,%rax)
	jne	.L7743
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.L7598
.L7591:
	leaq	.LC267(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7741:
	movzbl	96(%rsp), %edi
	imulq	$126432, %r8, %r8
	movl	$28, %edx
	movl	$1, %r9d
	leaq	176(%rsp), %rbx
	orl	$1, %edi
	movq	34040(%r12,%r8), %rcx
	movq	%rbx, %r8
	movb	%dil, 176(%rsp)
	call	write_handle
	testl	%eax, %eax
	jne	.L7744
	movq	32960(%rsi), %rax
	movl	hrdbf_wa_cur(%rip), %r8d
	movb	%dil, 28(%rax)
	imulq	$126432, %r8, %rax
	movl	$1, 121864(%r12,%rax)
	jmp	.L7651
.L7659:
	leaq	.LC268(%rip), %rcx
	call	hrdbf_app_fail
.L7743:
	jb	.L7596
.L7597:
	movl	120(%rsp), %esi
	leaq	34416(%rdi,%rbx), %r11
	leaq	720(%rsp), %rax
	addq	%r12, %r11
	movq	%rax, 112(%rsp)
	imulq	$208, %rsi, %rbx
	leaq	208(%rax,%rbx), %rdi
.L7606:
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
	jne	.L7604
	jmp	.L7605
	.p2align 4,,10
.L7672:
	movq	%r9, %r8
.L7604:
	movzbl	64(%rcx,%r8), %r9d
	cmpq	%r10, %r8
	movb	%r9b, 64(%rax,%r8)
	leaq	1(%r8), %r9
	jne	.L7672
.L7605:
	movq	136(%rcx), %r8
	movl	148(%rcx), %r9d
	movq	%r8, 136(%rax)
	movl	144(%rcx), %r8d
	testl	%r9d, %r9d
	movl	%r9d, 148(%rax)
	movl	%r8d, 144(%rax)
	je	.L7603
	leaq	152(%rcx), %r8
	subl	$1, %r9d
	leaq	(%r9,%r9,2), %r9
	leaq	158(%rcx,%r9,2), %r10
	movq	%rax, %rcx
.L7608:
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
	jne	.L7608
.L7603:
	addq	$208, %rax
	addq	$208, %r11
	cmpq	%rdi, %rax
	jne	.L7606
	cmpl	%r15d, 140(%rsp)
	jbe	.L7618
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
.L7617:
	leaq	-10(%r10), %r8
.L7611:
	movzbl	(%r8), %esi
	leaq	(%r8,%r13), %r9
	addq	$1, %r8
	cmpq	%r10, %r8
	movb	%sil, (%r9,%r11)
	jne	.L7611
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
	je	.L7616
	leaq	64(%rax), %r8
	subl	$1, %r9d
	movq	%rax, 96(%rsp)
	leaq	65(%rax,%r9), %rsi
.L7615:
	movzbl	(%r8), %eax
	leaq	(%r8,%rdi), %r9
	addq	$1, %r8
	cmpq	%rsi, %r8
	movb	%al, (%r9,%rbx)
	jne	.L7615
	movq	96(%rsp), %rax
.L7616:
	movq	136(%rax), %r8
	movq	%r8, 136(%rcx)
	movl	144(%rax), %r8d
	movl	%r8d, 144(%rcx)
	movl	148(%rax), %r8d
	movl	%r8d, 148(%rcx)
	movl	148(%rax), %r8d
	testl	%r8d, %r8d
	je	.L7614
	subl	$1, %r8d
	movq	%rax, 96(%rsp)
	leaq	(%r8,%r8,2), %r9
	movq	104(%rsp), %r8
	subq	%rdi, %r8
	leaq	(%r8,%r9,2), %rsi
	movq	%rcx, %r9
	movq	%rax, %r8
.L7619:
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
	jne	.L7619
	movq	96(%rsp), %rax
.L7614:
	subq	$208, %rax
	addq	$16, %r13
	subq	$16, %r10
	subq	$208, %rcx
	addq	$208, %rdi
	subq	$208, %rbx
	cmpq	120(%rsp), %r11
	leaq	-16(%r11), %r8
	je	.L7618
	movq	%r8, %r11
	jmp	.L7617
.L7596:
	addl	$1, %r15d
	addq	$16, %rcx
	cmpl	%r15d, 140(%rsp)
	jne	.L7599
	jmp	.L7597
.L7744:
	movzbl	96(%rsp), %eax
	movl	$1, %r9d
	movq	%rbx, %r8
	movl	$28, %edx
	movb	%al, 176(%rsp)
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movq	34040(%r12,%rax), %rcx
	call	write_handle
	testl	%eax, %eax
	jne	.L7745
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119264(%r12,%rax), %edx
	imulq	$1928, %rdx, %rdx
	leaq	34208(%rax,%rdx), %rcx
	addq	%r12, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L7746
	movq	112(%rsp), %rcx
	call	*__imp_DeleteFileW(%rip)
	testl	%eax, %eax
	jne	.L7655
	leaq	.LC282(%rip), %rcx
	call	hrdbf_app_fail
.L7742:
	movl	344(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.L7566
	leaq	166(%rsp), %rdx
	xorl	%ecx, %ecx
.L7569:
	cmpq	%rcx, %rsi
	movl	$32, %r8d
	jbe	.L7568
	movzbl	0(%r13,%rcx), %r8d
	leal	-97(%r8), %r10d
	leal	-32(%r8), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %r8d
.L7568:
	movb	%r8b, (%rcx,%rdx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.L7569
	movq	%r14, %r8
	xorl	%r11d, %r11d
.L7570:
	xorl	%ecx, %ecx
.L7572:
	movzbl	(%rcx,%rdx), %esi
	cmpb	%sil, (%r8,%rcx)
	jne	.L7571
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.L7572
	cmpl	%r11d, %eax
	je	.L7566
	leaq	34416(%rdi,%rbx), %rdi
	leal	-1(%rax), %ebx
	addq	%r12, %rdi
	imulq	$208, %rbx, %rbx
	leaq	720(%rsp), %rsi
	movq	%rsi, 112(%rsp)
	movq	%rsi, %rdx
	leaq	928(%rsp), %rsi
	addq	%rsi, %rbx
.L7579:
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
	jne	.L7577
	jmp	.L7578
	.p2align 4,,10
.L7669:
	movq	%r9, %rcx
.L7577:
	movzbl	64(%r8,%rcx), %r9d
	cmpq	%rcx, %r10
	movb	%r9b, 64(%rdx,%rcx)
	leaq	1(%rcx), %r9
	jne	.L7669
.L7578:
	movq	136(%r8), %rcx
	movl	148(%r8), %r9d
	movq	%rcx, 136(%rdx)
	movl	144(%r8), %ecx
	testl	%r9d, %r9d
	movl	%r9d, 148(%rdx)
	movl	%ecx, 144(%rdx)
	je	.L7576
	leaq	152(%r8), %rcx
	subl	$1, %r9d
	leaq	(%r9,%r9,2), %r9
	leaq	158(%r8,%r9,2), %r9
.L7581:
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
	jne	.L7581
.L7576:
	addq	$208, %rdi
	cmpq	%rsi, %rbx
	movq	%rsi, %rdx
	je	.L7718
	addq	$208, %rsi
	jmp	.L7579
.L7571:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%r11d, %eax
	jne	.L7570
	jmp	.L7566
	.p2align 4,,10
.L7655:
	leaq	.LC283(%rip), %rcx
	call	hrdbf_app_fail
.L7618:
	leaq	10(%rdx), %r8
	movl	%r15d, %eax
	movq	%rax, %rcx
	salq	$4, %rcx
	addq	%r14, %rcx
.L7610:
	movzbl	(%rdx), %r9d
	addq	$1, %rdx
	addq	$1, %rcx
	movb	%r9b, -1(%rcx)
	cmpq	%r8, %rdx
	jne	.L7610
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
	je	.L7624
	movq	144(%rsp), %rsi
	subl	$1, %r8d
	movq	112(%rsp), %rdi
	leaq	64(%rsi), %rcx
	leaq	64(%rdi,%rdx), %rdx
	leaq	65(%rsi,%r8), %r8
.L7623:
	movzbl	(%rcx), %r9d
	addq	$1, %rcx
	addq	$1, %rdx
	movb	%r9b, -1(%rdx)
	cmpq	%r8, %rcx
	jne	.L7623
.L7624:
	imulq	$208, %rax, %rax
	movq	440(%rsp), %rdx
	movq	448(%rsp), %rcx
	movq	%rdx, 856(%rsp,%rax)
	movl	452(%rsp), %edx
	movq	%rcx, 864(%rsp,%rax)
	testl	%edx, %edx
	je	.L7622
	movq	144(%rsp), %rcx
	subl	$1, %edx
	leaq	(%rdx,%rdx,2), %r8
	addq	112(%rsp), %rax
	leaq	6(%rcx), %rdx
	leaq	(%rdx,%r8,2), %r8
	jmp	.L7626
.L7747:
	addq	$6, %rdx
.L7626:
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
	jne	.L7747
.L7622:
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
	jne	.L7591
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
	jnb	.L7630
	leaq	50720+hrdbf_wa_tab(%rip), %r8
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
.L7629:
	leaq	-1088(%r8), %r9
	subl	$1, %esi
	leaq	(%r10,%r8), %rdx
	movq	%r9, %rax
	.p2align 4,,10
.L7628:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	cmpq	%r8, %rax
	jne	.L7628
	cmpl	%esi, %edi
	movq	%r9, %r8
	jne	.L7629
.L7630:
	imulq	$126432, %r11, %rax
	movl	%edi, %edx
	imulq	$1088, %rdx, %rdx
	imulq	$8704, %rbx, %rbx
	addq	%rax, %rdx
	addq	%rbx, %rdx
	addq	%r12, %rdx
	movl	$0, 49648(%rdx)
	movl	$0, 50192(%rdx)
.L7589:
	imulq	$126432, %r11, %rax
	movl	$1, 119284(%r12,%rax)
	call	hrdbfw_app_top
	jmp	.L7549
.L7718:
	movl	%r11d, %edx
	imulq	$208, %rdx, %rcx
	movl	760(%rsp,%rcx), %r8d
	testl	%r8d, %r8d
	jne	.L7566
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
	je	.L7586
	movq	144(%rsp), %rsi
	subl	$1, %r9d
	movq	112(%rsp), %rdi
	leaq	64(%rsi), %r8
	leaq	64(%rdi,%rcx), %rcx
	leaq	65(%rsi,%r9), %r9
.L7585:
	movzbl	(%r8), %r10d
	addq	$1, %r8
	addq	$1, %rcx
	movb	%r10b, -1(%rcx)
	cmpq	%r8, %r9
	jne	.L7585
.L7586:
	imulq	$208, %rdx, %rdx
	movq	440(%rsp), %rcx
	movq	448(%rsp), %r8
	movq	%rcx, 856(%rsp,%rdx)
	movl	452(%rsp), %ecx
	movq	%r8, 864(%rsp,%rdx)
	testl	%ecx, %ecx
	je	.L7584
	movq	144(%rsp), %r8
	subl	$1, %ecx
	leaq	(%rcx,%rcx,2), %r9
	addq	112(%rsp), %rdx
	leaq	6(%r8), %rcx
	leaq	(%rcx,%r9,2), %r9
	jmp	.L7588
.L7748:
	addq	$6, %rcx
.L7588:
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
	jne	.L7748
.L7584:
	movq	112(%rsp), %r9
	movl	%r11d, 40(%rsp)
	movq	%r14, %r8
	movq	152(%rsp), %rdx
	movl	%eax, 32(%rsp)
	movq	128(%rsp), %rcx
	call	hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.L7566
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
	jmp	.L7589
.L7550:
	leaq	.LC261(%rip), %rcx
	call	hrdbf_app_fail
.L7746:
	leaq	.LC281(%rip), %rcx
	call	hrdbf_app_fail
.L7745:
	leaq	.LC280(%rip), %rcx
	call	hrdbf_app_fail
.L7739:
	leaq	.LC277(%rip), %rcx
	call	hrdbf_app_fail
.L7674:
	leaq	.LC264(%rip), %rcx
	call	hrdbf_app_fail
.L7636:
	leaq	.LC272(%rip), %rcx
	call	hrdbf_app_fail
.L7733:
	leaq	.LC263(%rip), %rcx
	call	hrdbf_app_fail
.L7736:
	leaq	.LC271(%rip), %rcx
	call	hrdbf_app_fail
.L7737:
	leaq	.LC273(%rip), %rcx
	call	hrdbf_app_fail
.L7675:
	leaq	.LC274(%rip), %rcx
	call	hrdbf_app_fail
.L7646:
	leaq	.LC275(%rip), %rcx
	call	hrdbf_app_fail
.L7632:
	leaq	.LC269(%rip), %rcx
	call	hrdbf_app_fail
.L7735:
	leaq	.LC270(%rip), %rcx
	call	hrdbf_app_fail
.L7738:
	leaq	.LC276(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC284:
	.ascii "hbc: INDEX ON TAG requires a DBFCDX workarea\12\0"
	.align 8
.LC285:
	.ascii "hbc: INDEX ON TAG requires a writable exclusive DBFCDX workarea\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_indextag_internal;	.scl	3;	.type	32;	.endef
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
	je	.L7755
	movl	119512(%rax), %r10d
	testl	%r10d, %r10d
	je	.L7756
	movl	34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.L7752
	movl	121876(%rax), %eax
	testl	%eax, %eax
	jne	.L7752
	cmpb	$0, (%rcx)
	je	.L7752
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
.L7752:
	leaq	.LC285(%rip), %rcx
	call	hrdbf_app_fail
.L7756:
	leaq	.LC284(%rip), %rcx
	call	hrdbf_app_fail
.L7755:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_indextag_ex
	.def	hrdbfw_app_indextag_ex;	.scl	2;	.type	32;	.endef
hrdbfw_app_indextag_ex:
	subq	$88, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7760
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
.L7760:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_indextag
	.def	hrdbfw_app_indextag;	.scl	2;	.type	32;	.endef
hrdbfw_app_indextag:
	subq	$56, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L7764
	movq	$0, 32(%rsp)
	call	hrdbfw_app_indextag_ex
	addq	$56, %rsp
	ret
.L7764:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC286:
	.ascii "hbc: invalid CDX tag options\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_indextag_opts
	.def	hrdbfw_app_indextag_opts;	.scl	2;	.type	32;	.endef
hrdbfw_app_indextag_opts:
	pushq	%rbx
	subq	$80, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	movq	128(%rsp), %r10
	movq	136(%rsp), %r11
	testl	%eax, %eax
	jne	.L7773
	testq	%r11, %r11
	je	.L7767
	movzbl	(%r10), %eax
	leal	-48(%rax), %ebx
	cmpb	$3, %bl
	ja	.L7767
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
.L7767:
	leaq	.LC286(%rip), %rcx
	call	hrdbf_app_fail
.L7773:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC287:
	.ascii "hbc: CDX filename stem must be 1 to 10 identifier characters\12\0"
	.align 8
.LC288:
	.ascii "hbc: independent CDX must have a different stem from the DBF\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_create_cdx;	.scl	3;	.type	32;	.endef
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
	ja	.L7823
	leaq	(%rcx,%r8), %r10
	leaq	102(%rsp), %rsi
	leaq	(%rbx,%r10), %r14
	movq	%rsi, %r11
	.p2align 4,,10
.L7777:
	movzbl	(%r10), %eax
	leal	-97(%rax), %r12d
	leal	-32(%rax), %r8d
	cmpb	$26, %r12b
	cmovb	%r8d, %eax
	addq	$1, %r10
	addq	$1, %r11
	movb	%al, -1(%r11)
	cmpq	%r10, %r14
	jne	.L7777
	imulq	$126432, %r13, %r8
	movzbl	(%rdi), %eax
	leaq	hrdbf_wa_tab(%rip), %r12
	testb	%al, %al
	movq	119776(%r12,%r8), %r11
	jne	.L7824
.L7778:
	testq	%r11, %r11
	je	.L7792
.L7786:
	imulq	$126432, %r13, %r13
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	leaq	(%r12,%r13), %rdi
	.p2align 4,,10
.L7790:
	movzbl	119516(%rdi,%rax), %r8d
	addq	$1, %rax
	cmpb	$47, %r8b
	cmove	%rax, %r10
	cmpq	%r11, %rax
	jne	.L7790
	subq	%r10, %rax
	cmpq	%rbx, %rax
	je	.L7825
.L7792:
	leaq	112(%rsp), %rdi
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.L7799
	.p2align 4,,10
.L7794:
	movzbl	(%rcx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L7794
.L7799:
	cmpq	%rdx, %r9
	jne	.L7796
	leaq	3(%rdx), %rax
	movb	$46, 112(%rsp,%rdx)
	movb	$99, 113(%rsp,%rdx)
	movb	$100, 114(%rsp,%rdx)
	addq	$4, %rdx
	movb	$120, 112(%rsp,%rax)
.L7796:
	movq	%rdi, %rcx
	movb	$0, 112(%rsp,%rdx)
	call	hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.L7826
	movl	$0, 88(%rsp)
	movl	$0, 80(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 64(%rsp)
	movl	$0, 56(%rsp)
	movl	$0, 48(%rsp)
	movl	$0, 40(%rsp)
.L7822:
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
.L7824:
	cmpq	%r11, %r9
	jne	.L7778
	testq	%r9, %r9
	je	.L7779
	xorl	%r8d, %r8d
	jmp	.L7785
	.p2align 4,,10
.L7827:
	leal	-97(%r10), %r14d
	cmpb	$25, %r14b
	ja	.L7781
	subl	$32, %r10d
	cmpb	$92, %al
	je	.L7782
.L7783:
	leal	-97(%rax), %r15d
	leal	-32(%rax), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %eax
.L7784:
	cmpb	%r10b, %al
	jne	.L7782
.L7801:
	addq	$1, %r8
	cmpq	%r11, %r8
	je	.L7779
	movzbl	(%rdi,%r8), %eax
.L7785:
	movzbl	(%rcx,%r8), %r10d
	cmpb	$92, %r10b
	jne	.L7827
	cmpb	$92, %al
	movl	$47, %r10d
	jne	.L7783
	jmp	.L7801
	.p2align 4,,10
.L7825:
	addq	%r13, %r10
	xorl	%eax, %eax
	addq	%r12, %r10
	.p2align 4,,10
.L7793:
	movzbl	119516(%r10,%rax), %edi
	cmpb	%dil, (%rsi,%rax)
	jne	.L7828
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L7793
.L7797:
	leaq	.LC288(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L7828:
	cmpq	%rax, %rbx
	jne	.L7792
	jmp	.L7797
	.p2align 4,,10
.L7781:
	cmpb	$92, %al
	jne	.L7783
	movl	$47, %eax
	jmp	.L7784
.L7782:
	cmpq	%r11, %r8
	jne	.L7786
.L7779:
	imulq	$126432, %r13, %r13
	cmpl	$1, 121864(%r12,%r13)
	je	.L7829
	movl	$0, 88(%rsp)
	movl	$0, 80(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 64(%rsp)
	movl	$0, 56(%rsp)
	movl	$0, 48(%rsp)
	movl	$1, 40(%rsp)
	jmp	.L7822
.L7826:
	leaq	.LC270(%rip), %rcx
	call	hrdbf_app_fail
.L7823:
	leaq	.LC287(%rip), %rcx
	call	hrdbf_app_fail
.L7829:
	leaq	.LC269(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC289:
	.ascii "hbc: dbCreateIndex requires an NTX filename\12\0"
	.align 8
.LC290:
	.ascii "hbc: dbCreateIndex requires a CDX filename\12\0"
	.align 8
.LC291:
	.ascii "hbc: dbCreateIndex requires a writable exclusive area\12\0"
	.align 8
.LC292:
	.ascii "hbc: dbCreateIndex expects an index path and a single field name\12\0"
	.align 8
.LC293:
	.ascii "hbc: dbCreateIndex path contains NUL\12\0"
	.align 8
.LC294:
	.ascii "hbc: native dbCreateIndex requires a single field name\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_createindex
	.def	hrdbfw_app_createindex;	.scl	2;	.type	32;	.endef
hrdbfw_app_createindex:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$48, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.L7902
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%r8, %r10
	imulq	$126432, %rax, %r8
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.L7903
	movl	34028(%rax), %r11d
	testl	%r11d, %r11d
	je	.L7833
	movl	121876(%rax), %r8d
	testl	%r8d, %r8d
	jne	.L7833
	leaq	-1(%rdx), %r8
	cmpq	$254, %r8
	ja	.L7835
	testq	%r9, %r9
	movq	%r9, %r11
	je	.L7835
	movl	119512(%rax), %ebx
	cmpl	$1, %ebx
	sbbq	%rax, %rax
	andq	$-13, %rax
	addq	$23, %rax
	cmpq	%r9, %rax
	jb	.L7835
	xorl	%r8d, %r8d
	xorl	%eax, %eax
	jmp	.L7837
	.p2align 4,,10
.L7839:
	cmpq	%rdx, %rax
	jnb	.L7904
.L7837:
	movzbl	(%rcx,%rax), %r9d
	testb	%r9b, %r9b
	je	.L7905
	addq	$1, %rax
	cmpb	$47, %r9b
	je	.L7874
	cmpb	$92, %r9b
	jne	.L7839
.L7874:
	cmpq	%rdx, %rax
	movq	%rax, %r8
	jb	.L7837
.L7904:
	cmpq	%rdx, %r8
	jnb	.L7841
	movq	%rdx, %r9
	movq	%r8, %rax
	.p2align 4,,10
.L7843:
	cmpb	$46, (%rcx,%rax)
	cmove	%rax, %r9
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L7843
	cmpq	%r9, %r8
	je	.L7844
	cmpq	%rdx, %r9
	je	.L7845
	movq	%rdx, %rax
	subq	%r9, %rax
	cmpq	$4, %rax
	jne	.L7844
	movzbl	1(%rcx,%r9), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	testl	%ebx, %ebx
	movzbl	%al, %eax
	je	.L7906
	cmpl	$67, %eax
	jne	.L7872
	movzbl	2(%rcx,%r9), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	jbe	.L7907
.L7860:
	cmpl	$68, %eax
	jne	.L7872
.L7857:
	movzbl	3(%rcx,%r9), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	cmpb	$88, %al
	jne	.L7844
.L7845:
	xorl	%eax, %eax
	testl	%ebx, %ebx
	jne	.L7908
	.p2align 4,,10
.L7850:
	movzbl	(%r10,%rax), %r8d
	movl	%r8d, %r9d
	andl	$-33, %r9d
	subl	$65, %r9d
	cmpb	$25, %r9b
	jbe	.L7853
	cmpb	$95, %r8b
	je	.L7853
	subl	$48, %r8d
	cmpb	$9, %r8b
	ja	.L7875
	testq	%rax, %rax
	je	.L7875
.L7853:
	addq	$1, %rax
	cmpq	%rax, %r11
	ja	.L7850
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
.L7906:
	cmpl	$78, %eax
	jne	.L7873
	movzbl	2(%rcx,%r9), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.L7863
	subl	$32, %eax
	movzbl	%al, %eax
.L7863:
	cmpl	$84, %eax
	je	.L7857
.L7873:
	leaq	.LC289(%rip), %rcx
	jmp	.L7901
	.p2align 4,,10
.L7908:
	movq	%r11, 40(%rsp)
	movq	%r10, 32(%rsp)
	call	hrdbf_app_create_cdx
	addq	$48, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.L7907:
	subl	$32, %eax
	movzbl	%al, %eax
	jmp	.L7860
.L7841:
	je	.L7844
	movq	%rdx, %r9
	jmp	.L7845
.L7905:
	leaq	.LC293(%rip), %rcx
	call	hrdbf_app_fail
.L7875:
	leaq	.LC294(%rip), %rcx
.L7901:
	call	hrdbf_app_fail
.L7844:
	leaq	.LC289(%rip), %rcx
	testl	%ebx, %ebx
	leaq	.LC290(%rip), %rax
	cmovne	%rax, %rcx
	jmp	.L7901
.L7835:
	leaq	.LC292(%rip), %rcx
	call	hrdbf_app_fail
.L7833:
	leaq	.LC291(%rip), %rcx
	call	hrdbf_app_fail
.L7903:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7902:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L7872:
	leaq	.LC290(%rip), %rcx
	jmp	.L7901
	.section .rdata,"dr"
	.align 8
.LC295:
	.ascii "hbc: DBF index seek requires an open index\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_seek_encoded;	.scl	3;	.type	32;	.endef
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
	je	.L7941
	addq	%r10, %rdx
	leaq	(%rbx,%rdx), %rdi
	cmpq	$0, 34208(%rdi)
	je	.L7911
	movl	119284(%r13), %r10d
	testl	%r10d, %r10d
	je	.L7911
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
	je	.L7942
	movzwl	34236(%rdi), %r13d
	cmpq	%r11, %r13
	cmova	%r11, %r13
	.p2align 4,,10
.L7915:
	movl	34232(%rdi), %eax
	cmpq	%r15, %rax
	jbe	.L7921
.L7925:
	movq	34224(%rdi), %rcx
	testq	%r13, %r13
	movq	34208(%rdi), %r8
	movl	4(%rcx,%r15,8), %ecx
	je	.L7916
	addq	%rcx, %r8
	movzbl	(%r14), %edx
	cmpb	%dl, (%r8)
	jne	.L7917
	xorl	%ecx, %ecx
	jmp	.L7918
	.p2align 4,,10
.L7920:
	movzbl	(%r14,%rcx), %edx
	cmpb	%dl, (%r8,%rcx)
	jne	.L7917
.L7918:
	addq	$1, %rcx
	cmpq	%rcx, %r13
	jne	.L7920
.L7916:
	movq	%r15, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.L7921
	testq	%rsi, %rsi
	je	.L7922
	testq	%r15, %r15
	je	.L7943
	movl	34232(%rdi), %eax
	subq	$1, %r15
	cmpq	%r15, %rax
	ja	.L7925
.L7921:
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$126432, %r12, %rdx
	imulq	$126432, %r11, %rax
	movq	%r15, 119272(%rbx,%rax)
	imulq	$1928, 56(%rsp), %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	movl	34232(%rax), %edx
	cmpq	%r15, %rdx
	jbe	.L7933
	movq	34208(%rax), %rdx
	testq	%r13, %r13
	movq	34224(%rax), %rax
	movl	4(%rax,%r15,8), %eax
	je	.L7931
	addq	%rax, %rdx
	movzbl	(%r14), %eax
	cmpb	%al, (%rdx)
	jne	.L7933
	xorl	%eax, %eax
	jmp	.L7927
	.p2align 4,,10
.L7928:
	movzbl	(%r14,%rax), %esi
	cmpb	%sil, (%rdx,%rax)
	jne	.L7933
.L7927:
	addq	$1, %rax
	cmpq	%rax, %r13
	jne	.L7928
.L7931:
	movl	$1, %eax
	movl	$1, %edx
	jmp	.L7926
	.p2align 4,,10
.L7942:
	movl	76(%rsp), %eax
	movq	%r12, %r11
.L7914:
	imulq	$126432, %r11, %rsi
	addq	%rbx, %rsi
	movl	%eax, 119280(%rsi)
	call	hrdbf_app_order_sync
	movl	119512(%rsi), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L7929
	imulq	$1928, 56(%rsp), %rax
	imulq	$126432, %r12, %r12
	addq	%r12, %rax
	movl	34232(%rbx,%rax), %eax
	testl	%eax, %eax
	sete	%al
.L7929:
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
.L7917:
	testq	%rbp, %rbp
	jne	.L7916
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$126432, %r11, %rdx
	movq	%rax, 119272(%rbx,%rdx)
	xorl	%eax, %eax
	xorl	%edx, %edx
	jmp	.L7926
	.p2align 4,,10
.L7922:
	addq	$1, %r15
	jmp	.L7915
.L7933:
	xorl	%eax, %eax
	xorl	%edx, %edx
.L7926:
	movl	%edx, 76(%rsp)
	jmp	.L7914
.L7943:
	imulq	$1928, 56(%rsp), %rax
	imulq	$126432, %r12, %rdx
	addq	%rdx, %rax
	movl	34232(%rbx,%rax), %r15d
	jmp	.L7921
.L7941:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7911:
	leaq	.LC295(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_bottom
	.def	hrdbfw_app_bottom;	.scl	2;	.type	32;	.endef
hrdbfw_app_bottom:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r11d
	testl	%r11d, %r11d
	jne	.L7965
	movl	hrdbf_wa_cur(%rip), %edi
	leaq	hrdbf_wa_tab(%rip), %r12
	imulq	$126432, %rdi, %rbp
	leaq	(%r12,%rbp), %rsi
	cmpb	$0, 40(%rsi)
	movl	119264(%rsi), %ebx
	je	.L7966
	movl	$0, 119280(%rsi)
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.L7967
	movl	hrdbf_app_set_del(%rip), %r10d
	testl	%r10d, %r10d
	jne	.L7968
	movl	%ebx, %r11d
	imulq	$1928, %r11, %r11
	addq	%rbp, %r11
	addq	%r12, %r11
	cmpq	$0, 34208(%r11)
	je	.L7954
	movl	119284(%rsi), %r9d
	testl	%r9d, %r9d
	je	.L7954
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
.L7948:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.L7954:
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
.L7967:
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
.L7968:
	movl	16(%rsi), %r9d
	testq	%r9, %r9
	je	.L7950
	movzwl	34(%rsi), %r8d
	leaq	-1(%r9), %rcx
	movq	(%rsi), %rdx
	movzwl	32(%rsi), %r10d
	movq	%r8, %rax
	imulq	%rcx, %rax
	leaq	(%rdx,%r10), %r11
	cmpb	$42, (%r11,%rax)
	jne	.L7958
	leaq	-2(%r9), %rax
	imulq	%r8, %rax
	addq	%r10, %rax
	addq	%rdx, %rax
	jmp	.L7952
	.p2align 4,,10
.L7953:
	leaq	-1(%rcx), %rdx
	subq	%r8, %rax
	cmpb	$42, (%rax,%r8)
	jne	.L7951
	movq	%rdx, %rcx
.L7952:
	testq	%rcx, %rcx
	jne	.L7953
.L7950:
	imulq	$126432, %rdi, %rdi
	addq	$1, %r9
	movl	$257, %ecx
	leaq	32+hrdbf_wa_tab(%rip), %rax
	movq	%r9, 24(%r12,%rdi)
	movw	%cx, 6(%rax,%rdi)
	jmp	.L7948
.L7958:
	movq	%r9, %rcx
	.p2align 4,,10
.L7951:
	imulq	$126432, %rdi, %rdi
	xorl	%edx, %edx
	leaq	32+hrdbf_wa_tab(%rip), %rax
	movq	%rcx, 24(%r12,%rdi)
	movw	%dx, 6(%rax,%rdi)
	jmp	.L7948
.L7966:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L7965:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordskipunique
	.def	hrdbfw_app_ordskipunique;	.scl	2;	.type	32;	.endef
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
	jne	.L8022
	leaq	hrdbf_wa_tab(%rip), %r13
	movq	%rcx, %rdi
	xorl	%eax, %eax
	imulq	$126432, %r14, %rcx
	leaq	0(%r13,%rcx), %rdx
	cmpb	$0, 40(%rdx)
	je	.L7969
	movl	119284(%rdx), %ebx
	testl	%ebx, %ebx
	je	.L7969
	movl	119264(%rdx), %r15d
	imulq	$1928, %r15, %r8
	leaq	(%r8,%rcx), %rax
	addq	%r13, %rax
	movq	34208(%rax), %rbx
	testq	%rbx, %rbx
	je	.L7996
	testq	%rdi, %rdi
	je	.L7996
	movl	34232(%rax), %r12d
	movq	119272(%rdx), %rsi
	cmpq	%rsi, %r12
	cmovbe	%r12, %rsi
	cmpb	$0, 39(%rdx)
	jne	.L7972
	movl	119288(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.L8023
	cmpq	%r12, %rsi
	jnb	.L7976
	movq	34224(%rax), %rax
	movl	4(%rax,%rsi,8), %eax
	movl	$0, 119280(%rdx)
	addq	%rax, %rbx
	testq	%rdi, %rdi
	jle	.L7978
.L7977:
	addq	$1, %rsi
	cmpq	%rsi, %r12
	jbe	.L7981
.L7993:
	imulq	$1928, %r15, %rdi
	imulq	$126432, %r14, %r14
	addq	%r14, %rdi
	.p2align 4,,10
.L7986:
	testq	%rbx, %rbx
	je	.L7982
	leaq	0(%r13,%rdi), %rax
	movzwl	34236(%rax), %ecx
	movq	34208(%rax), %rdx
	movq	34224(%rax), %rax
	testq	%rcx, %rcx
	movl	4(%rax,%rsi,8), %eax
	je	.L7983
	addq	%rax, %rdx
	movzbl	(%rbx), %eax
	cmpb	%al, (%rdx)
	jne	.L7982
	xorl	%eax, %eax
	jmp	.L7984
	.p2align 4,,10
.L7985:
	movzbl	(%rdx,%rax), %r10d
	cmpb	%r10b, (%rbx,%rax)
	jne	.L7982
.L7984:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L7985
.L7983:
	addq	$1, %rsi
	cmpq	%rsi, %r12
	ja	.L7986
.L7981:
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	hrdbf_app_view_place
.L7980:
	call	hrdbf_app_sync_relation
	xorl	%eax, %eax
.L7969:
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
.L7996:
	xorl	%eax, %eax
	jmp	.L7969
.L7974:
	call	nxrecord_key
	testl	%eax, %eax
	jne	.L7975
	.p2align 4,,10
.L7972:
	xorl	%ebx, %ebx
.L7975:
	imulq	$126432, %r14, %rax
	addq	%r13, %rax
	testq	%rdi, %rdi
	movl	$0, 119280(%rax)
	jle	.L7978
	cmpq	%r12, %rsi
	jnb	.L7981
	movl	119288(%rax), %eax
	testl	%eax, %eax
	jne	.L7993
	jmp	.L7977
.L7976:
	movl	$0, 119280(%rdx)
	xorl	%ebx, %ebx
	testq	%rdi, %rdi
	jg	.L7981
	.p2align 4,,10
.L7978:
	testq	%rsi, %rsi
	je	.L7992
	imulq	$1928, %r15, %rdi
	imulq	$126432, %r14, %rax
	addq	%rax, %rdi
	.p2align 4,,10
.L7991:
	subq	$1, %rsi
	testq	%rbx, %rbx
	je	.L7987
	leaq	0(%r13,%rdi), %rax
	movzwl	34236(%rax), %ecx
	movq	34208(%rax), %rdx
	movq	34224(%rax), %rax
	testq	%rcx, %rcx
	movl	4(%rax,%rsi,8), %eax
	je	.L7988
	addq	%rax, %rdx
	movzbl	(%rdx), %eax
	cmpb	%al, (%rbx)
	jne	.L7987
	xorl	%eax, %eax
	jmp	.L7989
	.p2align 4,,10
.L7990:
	movzbl	(%rdx,%rax), %r11d
	cmpb	%r11b, (%rbx,%rax)
	jne	.L7987
.L7989:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L7990
.L7988:
	testq	%rsi, %rsi
	jne	.L7991
.L7992:
	imulq	$126432, %r14, %r14
	xorl	%ecx, %ecx
	call	hrdbf_app_view_edge
	movb	$1, 38(%r13,%r14)
	jmp	.L7980
	.p2align 4,,10
.L7987:
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L7988
.L8020:
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call	hrdbf_app_view_place
	call	hrdbf_app_sync_relation
	movl	$1, %eax
	jmp	.L7969
.L8023:
	movl	36132(%rax), %r10d
	leaq	34208(%rcx,%r8), %rcx
	leaq	32(%rsp), %rbx
	addq	%r13, %rcx
	movq	24(%rdx), %r8
	movq	%rbx, %r9
	testl	%r10d, %r10d
	je	.L7974
	call	cxencode
	jmp	.L7975
	.p2align 4,,10
.L7982:
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.L8020
	addq	$1, %rsi
	cmpq	%rsi, %r12
	ja	.L7986
	jmp	.L7981
.L8022:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.def	hrdbf_app_seek_miss_end.isra.68;	.scl	3;	.type	32;	.endef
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
	jne	.L8025
	movl	(%rdi), %eax
	testl	%eax, %eax
	sete	%al
.L8025:
	imulq	$126432, %rbx, %rbx
	movb	%al, 38(%rsi,%rbx)
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	jmp	hrdbf_app_sync_relation
	.section .rdata,"dr"
	.align 8
.LC296:
	.ascii "hbc: DBF codepage seek failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_seek
	.def	hrdbfw_app_seek;	.scl	2;	.type	32;	.endef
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
	jne	.L8106
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$126432, %rbx, %rdi
	leaq	(%rax,%rdi), %r14
	movl	119264(%r14), %r11d
	imulq	$1928, %r11, %r13
	leaq	0(%r13,%rdi), %r10
	addq	%rax, %r10
	cmpq	$0, 34208(%r10)
	je	.L8105
	movl	119284(%r14), %r12d
	testl	%r12d, %r12d
	je	.L8105
	movl	34336(%r10), %r12d
	cmpl	$7, %r12d
	je	.L8107
	movl	121872(%r14), %edi
	testl	%edi, %edi
	je	.L8108
	cmpl	$8, %r12d
	je	.L8035
	testl	%r12d, %r12d
	jne	.L8105
	movzwl	34238(%r10), %r13d
	cmpw	36(%r14), %r13w
	jb	.L8109
	.p2align 4,,10
.L8105:
	call	hrdbf_app_seek_encoded
.L8029:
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
.L8108:
	cmpl	$8, %r12d
	jne	.L8105
	cmpl	$1, 34356(%r10)
	jne	.L8105
	cmpb	$2, 34364(%r10)
	jbe	.L8105
	movzwl	34236(%r10), %r10d
	cmpq	%rdx, %r10
	cmovbe	%r10, %rdx
.L8062:
	imulq	$1928, %r11, %r11
	imulq	$126432, %rbx, %rbx
	addq	%rbx, %r11
	addq	%r11, %rax
	cmpl	$1, 34356(%rax)
	jne	.L8105
	movzbl	34364(%rax), %eax
	cmpb	$2, %al
	jbe	.L8105
	subl	$3, %eax
	cmpl	$2, %eax
	ja	.L8037
	leaq	48(%rsp), %rbx
	testq	%rdx, %rdx
	je	.L8055
	movzbl	(%rcx), %r10d
	leaq	hrdbf_es1_ranks(%rip), %r11
	salq	$8, %rax
	addq	%rax, %r11
	movzbl	(%r11,%r10), %r10d
	cmpb	$-1, %r10b
	je	.L8037
	leaq	48(%rsp), %rbx
	xorl	%eax, %eax
	jmp	.L8056
	.p2align 4,,10
.L8058:
	movzbl	(%rcx,%rax), %r10d
	movzbl	(%r11,%r10), %r10d
	cmpb	$-1, %r10b
	je	.L8037
.L8056:
	movb	%r10b, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L8058
.L8055:
	movq	%rbx, %rcx
	jmp	.L8105
	.p2align 4,,10
.L8109:
	imulq	$7902, %rbx, %r14
	leaq	4(%r13,%r14), %r13
	salq	$4, %r13
	cmpb	$67, 11(%rax,%r13)
	jne	.L8105
	.p2align 4,,10
.L8035:
	movzwl	34236(%r10), %r10d
	cmpq	%rdx, %r10
	cmovbe	%r10, %rdx
	imulq	$126432, %rbx, %r10
	addq	%rax, %r10
	cmpb	$0, 40(%r10)
	je	.L8037
	movq	(%r10), %r13
	testq	%r13, %r13
	je	.L8037
	cmpq	$31, 8(%r10)
	jbe	.L8037
	movzbl	29(%r13), %r10d
	cmpl	$1, %r10d
	je	.L8110
	cmpl	$2, %r10d
	je	.L8111
	cmpl	$3, %r10d
	jne	.L8037
	cmpl	$437, %edi
	je	.L8069
	cmpl	$850, %edi
	je	.L8070
	cmpl	$1252, %edi
	jne	.L8037
	leaq	hrdbf_cp1252(%rip), %r15
	movq	%r15, 40(%rsp)
.L8041:
	testq	%rcx, %rcx
	jne	.L8044
	testq	%rdx, %rdx
	jne	.L8037
.L8044:
	xorl	%r14d, %r14d
	testq	%rdx, %rdx
	jne	.L8051
	jmp	.L8053
	.p2align 4,,10
.L8046:
	movzwl	%di, %r13d
.L8048:
	testl	%esi, %esi
	je	.L8050
	movb	%r13b, 48(%rsp,%r14)
.L8050:
	addq	$1, %r14
	cmpq	%rdx, %r14
	je	.L8053
.L8051:
	movzbl	(%rcx,%r14), %edi
	testb	%dil, %dil
	jns	.L8046
	movq	40(%rsp), %r10
	movzwl	-256(%r10,%rdi,2), %edi
	cmpw	$-1, %di
	je	.L8037
	cmpw	$127, %di
	movl	$128, %r10d
	jbe	.L8046
	.p2align 4,,10
.L8047:
	cmpw	-256(%r15,%r10,2), %di
	movl	%r10d, %r13d
	je	.L8048
	addq	$1, %r10
	cmpq	$256, %r10
	jne	.L8047
	.p2align 4,,10
.L8037:
	leaq	.LC296(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L8107:
	leaq	34208(%rdi,%r13), %rdx
	leaq	24(%rax,%rdx), %rcx
	call	hrdbf_app_seek_miss_end.isra.68
	xorl	%eax, %eax
	jmp	.L8029
.L8053:
	cmpl	$1, %esi
	jne	.L8112
	leaq	48(%rsp), %rcx
	cmpl	$8, %r12d
	jne	.L8105
	jmp	.L8062
	.p2align 4,,10
.L8110:
	cmpl	$437, %edi
	je	.L8063
	cmpl	$850, %edi
	je	.L8064
	leaq	hrdbf_cp1252(%rip), %r15
	cmpl	$1252, %edi
	movq	%r15, 40(%rsp)
	jne	.L8037
.L8039:
	leaq	hrdbf_cp437(%rip), %r15
	jmp	.L8041
.L8111:
	cmpl	$437, %edi
	je	.L8066
	cmpl	$850, %edi
	je	.L8067
	cmpl	$1252, %edi
	jne	.L8037
	leaq	hrdbf_cp1252(%rip), %rdi
	leaq	hrdbf_cp850(%rip), %r15
	movq	%rdi, 40(%rsp)
	jmp	.L8041
.L8063:
	leaq	hrdbf_cp437(%rip), %rdi
	movq	%rdi, 40(%rsp)
	jmp	.L8039
.L8064:
	leaq	hrdbf_cp850(%rip), %rdi
	movq	%rdi, 40(%rsp)
	jmp	.L8039
.L8106:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L8066:
	leaq	hrdbf_cp437(%rip), %rdi
	leaq	hrdbf_cp850(%rip), %r15
	movq	%rdi, 40(%rsp)
	jmp	.L8041
.L8067:
	leaq	hrdbf_cp850(%rip), %r15
	movq	%r15, 40(%rsp)
	jmp	.L8041
.L8069:
	leaq	hrdbf_cp437(%rip), %rdi
	movq	%rdi, 40(%rsp)
.L8042:
	leaq	hrdbf_cp1252(%rip), %r15
	jmp	.L8041
.L8070:
	leaq	hrdbf_cp850(%rip), %rdi
	movq	%rdi, 40(%rsp)
	jmp	.L8042
.L8112:
	movl	$1, %esi
	jmp	.L8044
	.section .rdata,"dr"
	.align 8
.LC297:
	.ascii "hbc: DBF index seek expects a character key value\12\0"
	.align 8
.LC298:
	.ascii "hbc: DBF date seek on a descending timestamp index is unmeasured\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_seek_dyn
	.def	hrdbfw_app_seek_dyn;	.scl	2;	.type	32;	.endef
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
	jne	.L8210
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
	je	.L8211
	addq	%r8, %rax
	addq	%rbx, %rax
	cmpq	$0, 34208(%rax)
	je	.L8116
	movl	119284(%rdx), %r8d
	testl	%r8d, %r8d
	je	.L8116
	movl	34336(%rax), %edx
	cmpl	$7, %edx
	je	.L8212
	leal	-2(%rdx), %eax
	cmpl	$1, %eax
	jbe	.L8213
	leal	-2(%r9), %eax
	andl	$-3, %eax
	je	.L8214
	testl	%r9d, %r9d
	je	.L8154
	cmpl	$9, %r9d
	je	.L8154
	cmpl	$5, %r9d
	je	.L8215
	cmpl	$12, %r9d
	je	.L8216
	cmpl	$17, %r9d
	sete	%al
	cmpl	$11, %r9d
	sete	%dl
	orl	%edx, %eax
	testq	%rcx, %rcx
	sete	%dl
	andb	%al, %dl
	jne	.L8217
	cmpl	$17, %r9d
	je	.L8218
	testb	%al, %al
	jne	.L8219
	.p2align 4,,10
.L8167:
	leaq	24(%rsi), %rcx
	call	hrdbf_app_seek_miss_end.isra.68
	xorl	%eax, %eax
	jmp	.L8113
	.p2align 4,,10
.L8213:
	cmpl	$3, %edx
	je	.L8220
	testl	%r9d, %r9d
	je	.L8183
	cmpl	$9, %r9d
	je	.L8183
	cmpl	$12, %r9d
	je	.L8221
	cmpl	$5, %r9d
	jne	.L8167
	testq	%r10, %r10
	jns	.L8143
	movq	(%rcx), %rcx
.L8143:
	movq	%rcx, %xmm0
	jmp	.L8137
	.p2align 4,,10
.L8212:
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
	je	.L8182
	cmpl	$9, %r9d
	je	.L8182
	cmpl	$12, %r9d
	je	.L8222
	cmpl	$5, %r9d
	jne	.L8167
	testq	%r10, %r10
	jns	.L8124
	movq	(%rcx), %rcx
.L8124:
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
.L8121:
	testl	%eax, %eax
	jne	.L8167
	imulq	$1928, %rdi, %rdi
	movq	%r11, %rdx
	movq	%r15, %rcx
	imulq	$126432, %r12, %r12
	leaq	80(%rsp), %rsi
	movq	%rsi, %r8
	call	nxnum_record
	addq	%r12, %rdi
	testl	%eax, %eax
	jne	.L8127
	movzwl	34236(%rbx,%rdi), %ecx
	testl	%ecx, %ecx
	movq	%rcx, %rdx
	je	.L8176
	movl	40(%rsp), %r15d
	subl	$1, %ecx
	movq	%rsi, %rax
	leaq	1(%rsi,%rcx), %rcx
	xorl	$1, %r15d
	negl	%r15d
	.p2align 4,,10
.L8129:
	movb	%r15b, (%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L8129
.L8128:
	movq	%r14, %r9
	movq	%r13, %r8
	movq	%rsi, %rcx
	call	hrdbf_app_seek_encoded
	jmp	.L8113
	.p2align 4,,10
.L8214:
	testq	%rcx, %rcx
	je	.L8223
	movq	-8(%rcx), %rdx
	movq	%r14, %r9
	movq	%r13, %r8
	call	hrdbfw_app_seek
.L8113:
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
.L8220:
	cmpl	$11, %r9d
	jne	.L8167
	call	cxjulian
	pxor	%xmm0, %xmm0
	movl	%eax, %eax
	cvtsi2sdq	%rax, %xmm0
	jmp	.L8137
	.p2align 4,,10
.L8182:
	leaq	48(%rsp), %r15
	movq	%rcx, %rax
	xorl	%r9d, %r9d
	leaq	64(%rsp), %r11
	shrq	$63, %rax
	movq	%rax, 40(%rsp)
.L8208:
	movq	%rcx, %r8
	movq	%r15, %rdx
	movq	%r11, %rcx
	movq	%r11, 32(%rsp)
	call	hrdbf_write_number_scaled
	movq	32(%rsp), %r11
	jmp	.L8121
	.p2align 4,,10
.L8215:
	testq	%r10, %r10
	jns	.L8153
	movq	(%rcx), %rcx
.L8153:
	movq	%rcx, %xmm0
	comisd	.LC62(%rip), %xmm0
	movabsq	$9223372036854775807, %rcx
	ja	.L8154
	movsd	.LC63(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	ja	.L8154
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L8224
	addsd	.LC21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	.p2align 4,,10
.L8154:
	imulq	$1928, %rdi, %rdi
	imulq	$126432, %r12, %r12
	leaq	80(%rsp), %rsi
	addq	%r12, %rdi
	movzwl	34236(%rbx,%rdi), %edx
.L8209:
	movq	%rsi, %r8
	call	hrdbf_app_pad_ll
	movq	%r14, %r9
	movq	%r13, %r8
	movq	%rsi, %rcx
	movq	%rax, %rdx
	call	hrdbfw_app_seek
	jmp	.L8113
	.p2align 4,,10
.L8127:
	movzwl	34236(%rbx,%rdi), %edx
	jmp	.L8128
	.p2align 4,,10
.L8183:
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
.L8137:
	ucomisd	.LC61(%rip), %xmm0
	jp	.L8184
	movabsq	$-9223372036854775808, %rdx
	je	.L8147
.L8184:
	movq	%xmm0, %rax
	movq	%xmm0, %rdx
	testq	%rax, %rax
	notq	%rdx
	jns	.L8225
.L8147:
	bswap	%rdx
	leaq	80(%rsp), %rcx
	movq	%rdx, 80(%rsp)
	movq	%r14, %r9
	movq	%r13, %r8
	movl	$8, %edx
	call	hrdbfw_app_seek
	jmp	.L8113
	.p2align 4,,10
.L8222:
	leaq	48(%rsp), %r15
	movq	%rcx, %rax
	leaq	64(%rsp), %r11
	shrq	$63, %rax
	movq	%rax, 40(%rsp)
	movl	%r10d, %eax
	movzbl	%ah, %eax
	movl	%eax, %r9d
	jmp	.L8208
	.p2align 4,,10
.L8219:
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r8
	addq	%r8, %rax
	movzwl	34238(%rbx,%rax), %eax
	cmpw	$2045, %ax
	ja	.L8167
.L8165:
	imulq	$7902, %r12, %r8
	cltq
	leaq	4(%rax,%r8), %rax
	salq	$4, %rax
	movzbl	11(%rbx,%rax), %eax
	cmpb	$84, %al
	je	.L8174
	cmpb	$64, %al
	je	.L8174
	cmpb	$68, %al
	jne	.L8167
	testb	%dl, %dl
	je	.L8170
	movabsq	$2314885530818453536, %rax
	movq	%rax, 80(%rsp)
	leaq	80(%rsp), %rsi
.L8172:
	movq	%r14, %r9
	movq	%r13, %r8
	movl	$8, %edx
	movq	%rsi, %rcx
	call	hrdbfw_app_seek
	jmp	.L8113
	.p2align 4,,10
.L8216:
	movl	%r10d, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	movzbl	%ah, %eax
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.L8158
	movsd	.LC1(%rip), %xmm1
	.p2align 4,,10
.L8159:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	cmpl	$-1, %edx
	jne	.L8159
.L8158:
	comisd	.LC62(%rip), %xmm0
	movabsq	$9223372036854775807, %rcx
	ja	.L8160
	movsd	.LC63(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	ja	.L8160
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L8226
	addsd	.LC21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	.p2align 4,,10
.L8160:
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r12
	leaq	80(%rsp), %rsi
	addq	%r12, %rax
	movzwl	34236(%rbx,%rax), %edx
	jmp	.L8209
	.p2align 4,,10
.L8221:
	movl	%r10d, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	movzbl	%ah, %edx
	leal	-1(%rdx), %eax
	testl	%edx, %edx
	je	.L8137
	movsd	.LC1(%rip), %xmm1
	.p2align 4,,10
.L8141:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	cmpl	$-1, %eax
	jne	.L8141
	jmp	.L8137
	.p2align 4,,10
.L8217:
	cmpl	$11, %r9d
	jne	.L8167
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r8
	addq	%r8, %rax
	movzwl	34238(%rbx,%rax), %eax
	cmpw	$2045, %ax
	ja	.L8167
	imulq	$7902, %r12, %r8
	movslq	%eax, %r9
	leaq	4(%r9,%r8), %r8
	salq	$4, %r8
	cmpb	$68, 11(%rbx,%r8)
	je	.L8165
	jmp	.L8167
.L8225:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.L8147
.L8218:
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
	jmp	.L8113
.L8176:
	xorl	%edx, %edx
	jmp	.L8128
.L8174:
	imulq	$1928, %rdi, %rax
	imulq	$126432, %r12, %r12
	addq	%r12, %rax
	movl	34412(%rbx,%rax), %eax
	testl	%eax, %eax
	jg	.L8227
	leaq	80(%rsp), %rsi
	movl	$-858993459, %r9d
	leaq	72(%rsp), %r10
	movq	%rsi, %r8
	.p2align 4,,10
.L8169:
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
	jne	.L8169
	jmp	.L8172
.L8224:
	subsd	.LC21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.L8154
.L8226:
	subsd	.LC21(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.L8160
.L8170:
	leaq	80(%rsp), %rsi
	movl	$-858993459, %r9d
	leaq	72(%rsp), %r10
	movq	%rsi, %r8
.L8171:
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
	jne	.L8171
	jmp	.L8172
.L8116:
	leaq	.LC295(%rip), %rcx
	call	hrdbf_app_fail
.L8211:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L8210:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L8223:
	leaq	.LC297(%rip), %rcx
	call	hrdbf_app_fail
.L8227:
	leaq	.LC298(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC299:
	.ascii "hbc: DBF relation requires a direct matching C/N index or integer N record number\12\0"
	.align 8
.LC300:
	.ascii "hbc: DBF child already has another parent\12\0"
.LC301:
	.ascii "hbc: cyclic DBF relation\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_relation_set;	.scl	3;	.type	32;	.endef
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
	jne	.L8266
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rax, %r11
	movq	%rax, %r12
	movq	%rax, 32(%rsp)
	addq	%rdi, %r11
	cmpb	$0, 40(%r11)
	je	.L8267
	movl	176(%rsp), %r14d
	movq	%rdx, %rax
	movq	%rcx, %r13
	movq	%rdx, %rbp
	xorl	$1, %r14d
	andl	$1, %r14d
	orq	%r9, %rax
	jne	.L8231
	testb	%r14b, %r14b
	jne	.L8268
.L8231:
	movq	%r9, %rdx
	movq	%r8, %rcx
	call	hrdbfw_app_alias_area
	movq	%rax, %r11
	imulq	$126432, 32(%rsp), %rax
	movq	%rax, 56(%rsp)
	leaq	(%rdi,%rax), %rsi
	leaq	-1(%rbp), %rax
	cmpq	$10, %rax
	ja	.L8269
	movq	%rbp, %r8
	movq	%r13, %rdx
	movq	%rsi, %rcx
	movq	%r11, 40(%rsp)
	call	hrntx_find_field.part.54
	movq	40(%rsp), %r11
.L8235:
	testq	%r11, %r11
	je	.L8236
	leal	1(%r12), %edx
	cmpq	%r11, %rdx
	je	.L8236
	imulq	$126432, 32(%rsp), %rdx
	movzwl	36(%rdi,%rdx), %edx
	cmpl	%eax, %edx
	jbe	.L8236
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
	je	.L8236
	leaq	122156(%rdi,%r11,4), %rdx
	xorl	%eax, %eax
	.p2align 4,,10
.L8239:
	cmpl	%eax, %r12d
	je	.L8238
	movl	(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L8270
.L8238:
	addl	$1, %eax
	addq	$126432, %rdx
	cmpl	$8, %eax
	jne	.L8239
	leal	-1(%r11), %ecx
	xorl	%r8d, %r8d
	movl	%r12d, %edx
	call	hrdbf_app_relation_reaches
	testl	%eax, %eax
	jne	.L8271
	testb	%r14b, %r14b
	je	.L8244
	xorl	%eax, %eax
	.p2align 4,,10
.L8241:
	movl	$0, 122160(%rsi,%rax,4)
	movl	$0, 122192(%rsi,%rax,4)
	movb	$0, 122224(%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L8241
.L8244:
	imulq	$31608, 32(%rsp), %rax
	leaq	30548(%r15,%rax), %rax
	movl	(%rdi,%rax,4), %edx
	testl	%edx, %edx
	jne	.L8243
	xorl	%eax, %eax
	.p2align 4,,10
.L8242:
	movl	122192(%rsi,%rax,4), %r8d
	leal	1(%rdx), %ecx
	testl	%r8d, %r8d
	je	.L8245
	leal	2(%rdx), %r8d
	movl	%ecx, %edx
	movl	%r8d, %ecx
.L8245:
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L8242
	imulq	$31608, 32(%rsp), %rax
	leaq	30548(%r15,%rax), %rax
	movl	%ecx, (%rdi,%rax,4)
.L8243:
	imulq	$126432, 32(%rsp), %rax
	addq	%rdi, %rax
	testq	%rbp, %rbp
	movb	%bpl, 122224(%r15,%rax)
	je	.L8248
	movq	56(%rsp), %rsi
	leaq	(%r15,%r15,4), %rax
	leaq	(%r15,%rax,2), %rax
	leaq	122232(%rsi,%rax), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
.L8247:
	leaq	(%rax,%rcx), %rdx
	movzbl	0(%r13,%rax), %eax
	addq	%rdi, %rdx
	movb	%al, (%rdx)
	leal	1(%rbx), %eax
	cmpq	%rbp, %rax
	movq	%rax, %rbx
	jb	.L8247
.L8248:
	imulq	$31608, 32(%rsp), %r13
	movl	40(%rsp), %ebx
	leaq	30540(%r15,%r13), %rax
	movl	%ebx, (%rdi,%rax,4)
	call	hrdbf_app_sync_relation
.L8233:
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
.L8269:
	movzwl	36(%rsi), %eax
	jmp	.L8235
	.p2align 4,,10
.L8268:
	xorl	%eax, %eax
	.p2align 4,,10
.L8232:
	movl	$0, 122160(%r11,%rax,4)
	movl	$0, 122192(%r11,%rax,4)
	movb	$0, 122224(%r11,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L8232
	jmp	.L8233
.L8270:
	leaq	.LC300(%rip), %rcx
	call	hrdbf_app_fail
.L8236:
	leaq	.LC299(%rip), %rcx
	call	hrdbf_app_fail
.L8266:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L8267:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L8271:
	leaq	.LC301(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC302:
	.ascii "hbc: shared DBF append requires FLock\12\0"
	.align 8
.LC303:
	.ascii "hbc: NTX append exceeds capacity\12\0"
	.align 8
.LC304:
	.ascii "hbc: CDX append exceeds capacity\12\0"
.LC305:
	.ascii "hbc: DBF append failed\12\0"
	.align 8
.LC306:
	.ascii "hbc: DBF append blank fill failed\12\0"
	.align 8
.LC307:
	.ascii "hbc: DBF append blank commit failed\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_append_impl;	.scl	3;	.type	32;	.endef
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
	jne	.L8317
	movl	hrdbf_wa_cur(%rip), %r12d
	leaq	hrdbf_wa_tab(%rip), %r13
	movl	$0, hrdbf_neterr(%rip)
	imulq	$126432, %r12, %rax
	addq	%r13, %rax
	testl	%ecx, %ecx
	movl	34020(%rax), %ebx
	je	.L8274
	cmpb	$0, 40(%rax)
	je	.L8274
	movl	34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.L8274
	cmpl	$3, %ebx
	je	.L8318
.L8275:
	call	hrdbf_app_require_writable
	.p2align 4,,10
.L8278:
	imulq	$126432, %r12, %rbx
	addq	%r13, %rbx
	movl	16(%rbx), %esi
	movl	119268(%rbx), %edx
	addq	$1, %rsi
	testl	%edx, %edx
	je	.L8295
	xorl	%edi, %edi
	movq	%rbx, 40(%rsp)
.L8282:
	movl	36132(%rbx), %eax
	testl	%eax, %eax
	jne	.L8280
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
	je	.L8281
.L8284:
	movq	40(%rsp), %rax
	addl	$1, %edi
	addq	$1928, %rbx
	movl	119268(%rax), %eax
	cmpl	%eax, %edi
	jb	.L8282
	testl	%eax, %eax
	setne	%r8b
.L8279:
	imulq	$126432, %r12, %rcx
	xorl	%eax, %eax
	leaq	60(%rsp), %rdx
	addq	%r13, %rcx
	cmpl	$1, 121864(%rcx)
	sete	%al
	andl	%eax, %r8d
	call	hrdbf_file_append_ex
	testl	%eax, %eax
	jne	.L8319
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
	je	.L8291
	imulq	$7902, %rsi, %r11
	addq	$4, %r11
	salq	$4, %r11
	addq	%r13, %r11
	.p2align 4,,10
.L8293:
	movq	%r11, %rdx
	movq	%rbx, %rcx
	call	hrdbf_write_blank
	testl	%eax, %eax
	je	.L8292
	cmpl	$3, %eax
	jne	.L8320
.L8292:
	movzwl	36(%rdi), %eax
	addl	$1, %ebp
	addq	$16, %r11
	cmpl	%ebp, %eax
	ja	.L8293
	movl	60(%rsp), %eax
.L8291:
	imulq	$126432, %rsi, %rcx
	movl	%eax, %edx
	addq	%r13, %rcx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L8321
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	$0, 119280(%r13,%rax)
	call	hrdbf_app_rebuild_index
	call	hrdbf_app_sync_relation
	movl	60(%rsp), %eax
.L8272:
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
.L8274:
	call	hrdbf_app_require_writable
	cmpl	$3, %ebx
	jne	.L8278
	imulq	$126432, %r12, %rax
	movl	34024(%r13,%rax), %ecx
	testl	%ecx, %ecx
	jne	.L8278
	leaq	.LC302(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L8280:
	movl	36080(%rbx), %r14d
	movl	%r14d, %r8d
	sall	$10, %r8d
	testl	%r14d, %r14d
	leal	1536(%r8), %r11d
	je	.L8284
	leal	-1(%r14), %eax
	imulq	$208, %rax, %rax
	cmpl	$1, %r14d
	leaq	34444(%rbx), %r15
	leaq	34652(%rbx,%rax), %rax
	movq	%rax, 32(%rsp)
	je	.L8322
.L8285:
	movzwl	(%r15), %edx
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	ja	.L8287
.L8323:
	movq	%rsi, %rcx
	call	hrcdx_tree_capacity.part.16
	testq	%rax, %rax
	je	.L8287
	movl	$67108864, %edx
	subq	%rax, %rdx
	cmpq	%r11, %rdx
	jb	.L8287
	addq	%rax, %r11
	addq	$208, %r15
	cmpq	32(%rsp), %r15
	je	.L8284
	cmpl	$1, %r14d
	jne	.L8285
.L8322:
	movzwl	34236(%rbx), %edx
	leal	-1(%rdx), %eax
	cmpl	$239, %eax
	jbe	.L8323
.L8287:
	leaq	.LC304(%rip), %rcx
	call	hrdbf_app_fail
.L8318:
	movl	34024(%rax), %r8d
	testl	%r8d, %r8d
	jne	.L8275
	movl	$1, hrdbf_neterr(%rip)
	xorl	%eax, %eax
	jmp	.L8272
.L8295:
	xorl	%r8d, %r8d
	jmp	.L8279
.L8317:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L8320:
	leaq	.LC306(%rip), %rcx
	call	hrdbf_app_fail
.L8319:
	leaq	.LC305(%rip), %rcx
	call	hrdbf_app_fail
.L8321:
	leaq	.LC307(%rip), %rcx
	call	hrdbf_app_fail
.L8281:
	leaq	.LC303(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC308:
	.ascii "hbc: NTX replacement requires an open bag\12\0"
	.align 8
.LC309:
	.ascii "hbc: NTX replacement requires a clean NTX bag\12\0"
	.align 8
.LC310:
	.ascii "hbc: NTX replacement invalid key\12\0"
	.align 8
.LC311:
	.ascii "hbc: NTX replacement path too long\12\0"
.LC312:
	.ascii ".hr-new\0"
	.align 8
.LC313:
	.ascii "hbc: NTX replacement backup or staging exists\12\0"
	.align 8
.LC314:
	.ascii "hbc: NTX replacement allocation failed\12\0"
	.align 8
.LC315:
	.ascii "hbc: NTX replacement staging failed\12\0"
	.align 8
.LC316:
	.ascii "hbc: NTX replacement rollback failed; backup retained\12\0"
	.align 8
.LC317:
	.ascii "hbc: NTX replacement old snapshot close failed\12\0"
	.align 8
.LC318:
	.ascii "hbc: NTX replacement failed; original retained\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_replace_ntx;	.scl	3;	.type	32;	.endef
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
	js	.L8393
	movslq	132(%rsp), %rdi
	imulq	$1928, %rdi, %rcx
	movq	%rdi, 120(%rsp)
	leaq	34208(%rcx,%rax), %r8
	addq	%rcx, %rax
	movq	%rax, 104(%rsp)
	leaq	(%r15,%r8), %rdi
	movq	%rax, %rbx
	leaq	34208+hrdbf_wa_tab(%rip), %rax
	movq	%rdi, 136(%rsp)
	cmpq	$0, 1920(%rax,%rbx)
	jne	.L8326
	cmpq	$0, 36088(%r15,%rbx)
	je	.L8326
	movq	24(%rbp), %r8
	movq	%r14, %r9
	movq	%r13, %rcx
	call	nxshape
	testl	%eax, %eax
	je	.L8328
	movzbl	(%r12), %edx
	xorl	%ecx, %ecx
	leaq	624(%rsp), %rdi
	leaq	352(%rsp), %rsi
	testb	%dl, %dl
	je	.L8330
	leaq	624(%rsp), %rdi
	xorl	%eax, %eax
	leaq	352(%rsp), %rsi
	jmp	.L8329
	.p2align 4,,10
.L8394:
	cmpq	$259, %rcx
	movq	%rcx, %rax
	je	.L8358
.L8329:
	movb	%dl, (%rdi,%rax)
	leaq	1(%rax), %rcx
	movb	%dl, (%rsi,%rax)
	movzbl	1(%r12,%rax), %edx
	testb	%dl, %dl
	jne	.L8394
	addq	$10, %rax
	cmpq	$260, %rax
	ja	.L8358
.L8330:
	leaq	.LC312(%rip), %r9
	xorl	%eax, %eax
	movl	$46, %edx
	leaq	(%rsi,%rcx), %r8
	.p2align 4,,10
.L8332:
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	movzbl	(%r9,%rax), %edx
	testb	%dl, %dl
	jne	.L8332
	leaq	2480(%rsp), %rbx
	movl	$46, %edx
	leaq	.LC219(%rip), %r9
	addq	%rbx, %rax
	movb	$0, -2128(%rcx,%rax)
	leaq	(%rdi,%rcx), %r8
	xorl	%eax, %eax
	.p2align 4,,10
.L8333:
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	movzbl	(%r9,%rax), %edx
	testb	%dl, %dl
	jne	.L8333
	leaq	2480(%rsp), %rbx
	addq	%rbx, %rcx
	movb	$0, -1856(%rax,%rcx)
	movq	%rdi, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.L8335
	movq	%rsi, %rcx
	call	hrntx_file_missing
	testl	%eax, %eax
	je	.L8335
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	movl	$1928, %edx
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %rbx
	je	.L8395
	leaq	1928(%rax), %rdx
	.p2align 4,,10
.L8337:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L8337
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
	jne	.L8396
	cmpq	$0, 1880(%rbx)
	je	.L8343
	leaq	1912(%rbx), %rcx
	movq	%rsi, %rdx
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.L8392
.L8343:
	movq	136(%rsp), %rax
	cmpq	$0, 1880(%rax)
	je	.L8340
	movq	136(%rsp), %rax
	movq	%r12, %rdx
	leaq	1912(%rax), %rcx
	call	hrntx_file_sync.isra.38.part.39
	testl	%eax, %eax
	jne	.L8392
.L8340:
	leaq	896(%rsp), %r13
	movq	%r12, %rcx
	movq	%r13, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L8392
	leaq	1424(%rsp), %r14
	movq	%rsi, %rcx
	leaq	1952(%rsp), %r12
	movq	%r14, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L8349
	movq	%r12, %rdx
	movq	%rdi, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L8349
	movq	%r12, %rdx
	movq	%r13, %rcx
	movq	__imp_MoveFileW(%rip), %rdi
	call	*%rdi
	testl	%eax, %eax
	je	.L8349
	movq	%r13, %rdx
	movq	%r14, %rcx
	call	*%rdi
	testl	%eax, %eax
	je	.L8397
	movq	136(%rsp), %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L8398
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
	leaq	36128+hrdbf_wa_tab(%rip), %rcx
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
	je	.L8354
	leal	-1(%rax), %r8d
	movq	104(%rsp), %rax
	leaq	(%r15,%rax), %rcx
	xorl	%eax, %eax
	jmp	.L8353
	.p2align 4,,10
.L8360:
	movq	%rdx, %rax
.L8353:
	movzbl	64(%rbx,%rax), %edx
	cmpq	%r8, %rax
	movb	%dl, 34272(%rcx,%rax)
	leaq	1(%rax), %rdx
	jne	.L8360
.L8354:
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
	je	.L8352
	movq	104(%rsp), %rdx
	leaq	152(%rbx), %rax
	subl	$1, %ecx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	158(%rbx,%rcx,2), %r8
	addq	%r15, %rdx
	.p2align 4,,10
.L8356:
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
	jne	.L8356
.L8352:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rbx, %rcx
	call	*__imp_VirtualFree(%rip)
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	8704+hrdbf_wa_tab(%rip), %rdx
	imulq	$8704, 120(%rsp), %r9
	movl	132(%rsp), %eax
	imulq	$126432, %rcx, %r8
	movl	%eax, 119264(%r15,%r8)
	leaq	(%r9,%r8), %rax
	addq	%r8, %rdx
	addq	%r15, %rax
	addq	%r9, %rdx
	.p2align 4,,10
.L8355:
	movl	$0, 49648(%rax)
	addq	$1088, %rax
	movl	$0, 49104(%rax)
	cmpq	%rdx, %rax
	jne	.L8355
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
.L8397:
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	*%rdi
	testl	%eax, %eax
	jne	.L8349
	leaq	.LC316(%rip), %rcx
	call	hrdbf_app_fail
.L8392:
	leaq	1952(%rsp), %r12
.L8349:
	movq	%rbx, %rcx
	call	hrntx_file_close
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%rbx, %rcx
	call	*__imp_VirtualFree(%rip)
	movq	%r12, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	jne	.L8399
.L8357:
	leaq	.LC318(%rip), %rcx
	call	hrdbf_app_fail
.L8399:
	movq	%r12, %rcx
	call	*__imp_DeleteFileW(%rip)
	jmp	.L8357
.L8398:
	leaq	.LC317(%rip), %rcx
	call	hrdbf_app_fail
.L8396:
	movq	%rbx, %rcx
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
	leaq	.LC315(%rip), %rcx
	call	hrdbf_app_fail
.L8395:
	leaq	.LC314(%rip), %rcx
	call	hrdbf_app_fail
.L8335:
	leaq	.LC313(%rip), %rcx
	call	hrdbf_app_fail
.L8358:
	leaq	.LC311(%rip), %rcx
	call	hrdbf_app_fail
.L8328:
	leaq	.LC310(%rip), %rcx
	call	hrdbf_app_fail
.L8326:
	leaq	.LC309(%rip), %rcx
	call	hrdbf_app_fail
.L8393:
	leaq	.LC308(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC319:
	.ascii "hbc: OrdCreate requires a writable exclusive area\12\0"
	.align 8
.LC320:
	.ascii "hbc: OrdCreate invalid bag, tag or key length\12\0"
	.align 8
.LC321:
	.ascii "hbc: OrdCreate key contains NUL\12\0"
	.align 8
.LC322:
	.ascii "hbc: OrdCreate bag contains NUL\12\0"
	.align 8
.LC323:
	.ascii "hbc: OrdCreate bag extension does not match RDD\12\0"
	.align 8
.LC324:
	.ascii "hbc: OrdCreate CUSTOM requires CDX\12\0"
	.align 8
.LC325:
	.ascii "hbc: OrdCreate NTX requires a bag filename\12\0"
	.align 8
.LC326:
	.ascii "hbc: OrdCreate NTX tag must match bag stem or be empty\12\0"
	.align 8
.LC327:
	.ascii "hbc: OrdCreate CDX requires a tag name\12\0"
	.align 8
.LC328:
	.ascii "hbc: OrdCreate independent CDX must differ from DBF stem\12\0"
	.text
	.p2align 4,,15
	.def	hrdbf_app_ordcreate_internal;	.scl	3;	.type	32;	.endef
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
	jne	.L8528
	cmpb	$0, 40(%rax)
	je	.L8529
	movl	34028(%rax), %r15d
	movl	$0, 119296(%rax)
	movl	$0, 119292(%rax)
	movq	$0, 119304(%rax)
	testl	%r15d, %r15d
	je	.L8403
	movl	121876(%rax), %r14d
	testl	%r14d, %r14d
	jne	.L8403
	leaq	-1(%rsi), %rax
	cmpq	$199, %rax
	ja	.L8405
	cmpq	$255, %rdx
	ja	.L8405
	cmpq	$10, %r9
	ja	.L8405
	cmpb	$0, (%rdi)
	je	.L8406
	xorl	%eax, %eax
	jmp	.L8407
	.p2align 4,,10
.L8408:
	cmpb	$0, (%rdi,%rax)
	je	.L8406
.L8407:
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.L8408
	testq	%rdx, %rdx
	je	.L8466
	movzbl	(%rcx), %r11d
	testb	%r11b, %r11b
	je	.L8411
	leaq	144(%rsp), %r10
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	jmp	.L8410
	.p2align 4,,10
.L8412:
	cmpq	%rax, %rdx
	je	.L8530
.L8414:
	movzbl	(%rcx,%rax), %r11d
	movq	%rax, %r14
	testb	%r11b, %r11b
	je	.L8411
.L8410:
	movb	%r11b, (%r10,%r14)
	leaq	1(%r14), %rax
	cmpb	$47, %r11b
	je	.L8474
	cmpb	$92, %r11b
	jne	.L8412
.L8474:
	cmpq	%rax, %rdx
	movq	%rax, %rbx
	jne	.L8414
.L8530:
	cmpq	%rax, %rbx
	jnb	.L8531
	movq	%rbx, %r10
	jmp	.L8417
	.p2align 4,,10
.L8468:
	movq	%r11, %r10
.L8417:
	cmpb	$46, (%rcx,%r10)
	leaq	1(%r10), %r11
	cmove	%r10, %rdx
	cmpq	%r10, %r14
	jne	.L8468
	cmpq	%rax, %rbx
	je	.L8418
	cmpq	%rdx, %rbx
	je	.L8418
	cmpq	%rax, %rdx
	je	.L8419
	movq	%rax, %r10
	subq	%rdx, %r10
	cmpq	$4, %r10
	jne	.L8418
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
	jne	.L8418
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
	jne	.L8418
	movzbl	3(%rcx,%rdx), %ecx
	leal	-97(%rcx), %r11d
	leal	-32(%rcx), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %ecx
	cmpb	$88, %cl
	jne	.L8418
.L8409:
	testq	%r9, %r9
	movb	$0, 144(%rsp,%rax)
	je	.L8425
.L8536:
	leaq	134(%rsp), %rcx
	xorl	%r11d, %r11d
	.p2align 4,,10
.L8427:
	movzbl	(%r8,%r11), %r10d
	leal	-97(%r10), %r15d
	leal	-32(%r10), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %r10d
	movb	%r10b, (%rcx,%r11)
	addq	$1, %r11
	cmpq	%r11, %r9
	jne	.L8427
	imulq	$126432, %r13, %r8
	movl	119512(%r12,%r8), %r8d
	testl	%r8d, %r8d
	je	.L8460
	testq	%rax, %rax
	je	.L8438
	imulq	$260, %r13, %r14
	leaq	hrdbf_app_struct_path(%rip), %rax
	addq	%rax, %r14
	movzbl	(%r14), %eax
	testb	%al, %al
	je	.L8439
	movzbl	144(%rsp), %r9d
	testb	%r9b, %r9b
	je	.L8439
	xorl	%r10d, %r10d
	jmp	.L8445
	.p2align 4,,10
.L8532:
	leal	-97(%r9), %r8d
	cmpb	$25, %r8b
	ja	.L8441
	subl	$32, %r9d
	cmpb	$92, %al
	je	.L8439
.L8442:
	leal	-97(%rax), %r15d
	leal	-32(%rax), %r8d
	cmpb	$26, %r15b
	cmovb	%r8d, %eax
.L8443:
	cmpb	%r9b, %al
	jne	.L8439
.L8459:
	addq	$1, %r10
	movzbl	144(%rsp,%r10), %r9d
	movzbl	(%r14,%r10), %eax
	testb	%r9b, %r9b
	je	.L8444
	testb	%al, %al
	je	.L8439
.L8445:
	cmpb	$92, %r9b
	jne	.L8532
	cmpb	$92, %al
	movl	$47, %r9d
	jne	.L8442
	jmp	.L8459
.L8444:
	testb	%al, %al
	je	.L8438
	.p2align 4,,10
.L8439:
	imulq	$126432, %r13, %r13
	movq	96(%rsp), %rax
	xorl	%r9d, %r9d
	movq	119776(%r12,%r13), %r10
	leaq	(%r12,%rax), %r13
	xorl	%eax, %eax
	testq	%r10, %r10
	jne	.L8448
	jmp	.L8533
	.p2align 4,,10
.L8535:
	cmpb	$92, %r8b
	je	.L8475
	cmpq	%r10, %rax
	je	.L8534
.L8448:
	movzbl	119516(%r13,%rax), %r8d
	addq	$1, %rax
	cmpb	$47, %r8b
	jne	.L8535
.L8475:
	cmpq	%r10, %rax
	movq	%rax, %r9
	jne	.L8448
.L8534:
	subq	%rbx, %rdx
	subq	%r9, %rax
	cmpq	%rax, %rdx
	jne	.L8527
	testq	%rdx, %rdx
	je	.L8453
	addq	96(%rsp), %r9
	leaq	144(%rsp), %r10
	addq	%r10, %rbx
	addq	%r9, %r12
	xorl	%r9d, %r9d
	jmp	.L8454
	.p2align 4,,10
.L8457:
	addq	$1, %r9
	cmpq	%r9, %rdx
	je	.L8453
.L8454:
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
	je	.L8457
	cmpq	%r9, %rdx
	jne	.L8450
	jmp	.L8453
.L8531:
	je	.L8418
	je	.L8418
.L8419:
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
	jne	.L8536
.L8425:
	imulq	$126432, %r13, %r13
	movl	119512(%r12,%r13), %r10d
	testl	%r10d, %r10d
	jne	.L8537
.L8460:
	movl	124(%rsp), %r12d
	testl	%r12d, %r12d
	jne	.L8538
	testq	%rax, %rax
	je	.L8539
	leaq	144(%rsp), %r10
	testq	%r9, %r9
	je	.L8431
	subq	%rbx, %rdx
	cmpq	%r9, %rdx
	jne	.L8434
	leaq	134(%rsp), %rcx
	leaq	144(%rsp), %r10
	addq	%rcx, %r9
	addq	%r10, %rbx
	.p2align 4,,10
.L8435:
	movzbl	(%rbx), %edx
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r11b
	cmovb	%r8d, %edx
	cmpb	%dl, (%rcx)
	jne	.L8434
	addq	$1, %rcx
	addq	$1, %rbx
	cmpq	%rcx, %r9
	jne	.L8435
.L8431:
	movl	64(%rbp), %r11d
	testl	%r11d, %r11d
	je	.L8436
	movq	112(%rsp), %rax
	movq	%rsi, %r8
	movq	%rdi, %rdx
	movq	%r10, %rcx
	movl	120(%rsp), %r9d
	movq	%rax, 40(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	hrdbf_app_replace_ntx
.L8400:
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
.L8436:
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
	jmp	.L8400
.L8527:
	leaq	144(%rsp), %r10
.L8450:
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
	jmp	.L8400
	.p2align 4,,10
.L8441:
	cmpb	$92, %al
	jne	.L8442
	movl	$47, %eax
	jmp	.L8443
.L8438:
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
	jmp	.L8400
.L8466:
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	jmp	.L8409
.L8533:
	cmpq	%rdx, %rbx
	jne	.L8527
.L8453:
	leaq	.LC328(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L8406:
	leaq	.LC321(%rip), %rcx
	call	hrdbf_app_fail
.L8411:
	leaq	.LC322(%rip), %rcx
	call	hrdbf_app_fail
.L8434:
	leaq	.LC326(%rip), %rcx
	call	hrdbf_app_fail
.L8528:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L8537:
	leaq	.LC327(%rip), %rcx
	call	hrdbf_app_fail
.L8529:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L8418:
	leaq	.LC323(%rip), %rcx
	call	hrdbf_app_fail
.L8538:
	leaq	.LC324(%rip), %rcx
	call	hrdbf_app_fail
.L8405:
	leaq	.LC320(%rip), %rcx
	call	hrdbf_app_fail
.L8403:
	leaq	.LC319(%rip), %rcx
	call	hrdbf_app_fail
.L8539:
	leaq	.LC325(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordcreate
	.def	hrdbfw_app_ordcreate;	.scl	2;	.type	32;	.endef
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
	.def	hrdbfw_app_ordcreate_replace;	.scl	2;	.type	32;	.endef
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
	.def	hrdbfw_app_relation;	.scl	2;	.type	32;	.endef
hrdbfw_app_relation:
	subq	$56, %rsp
	movl	$0, 32(%rsp)
	call	hrdbf_app_relation_set
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_relation_add
	.def	hrdbfw_app_relation_add;	.scl	2;	.type	32;	.endef
hrdbfw_app_relation_add:
	subq	$56, %rsp
	movl	$1, 32(%rsp)
	call	hrdbf_app_relation_set
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_ordselect
	.def	hrdbfw_app_ordselect;	.scl	2;	.type	32;	.endef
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
	jne	.L8574
	movl	hrdbf_wa_cur(%rip), %edi
	leaq	hrdbf_wa_tab(%rip), %rsi
	imulq	$126432, %rdi, %rdx
	leaq	(%rsi,%rdx), %rax
	cmpb	$0, 40(%rax)
	je	.L8575
	testq	%rcx, %rcx
	jle	.L8554
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	cmpq	$0, 34208(%rsi,%rax)
	je	.L8576
.L8553:
	imulq	$126432, %rdi, %r10
	movl	119268(%rsi,%r10), %r9d
	testl	%r9d, %r9d
	je	.L8554
	leaq	34208(%rsi,%r10), %rdx
	jmp	.L8564
	.p2align 4,,10
.L8556:
	addl	$1, %ebx
	subq	%rax, %rcx
	addq	$1928, %rdx
	cmpl	%ebx, %r9d
	je	.L8554
.L8564:
	movl	1924(%rdx), %r13d
	movl	1872(%rdx), %eax
	testl	%r13d, %r13d
	movl	%eax, %r8d
	jne	.L8555
	movl	$1, %r8d
	movl	$1, %eax
.L8555:
	cmpq	%r8, %rcx
	ja	.L8556
	imulq	$126432, %rdi, %rax
	movl	%ebx, %r11d
	imulq	$1928, %r11, %r8
	movl	%ebx, 119264(%rsi,%rax)
	leaq	(%r8,%rax), %rbp
	addq	%rsi, %rbp
	movl	36132(%rbp), %r12d
	testl	%r12d, %r12d
	je	.L8557
	cmpl	$1, 36080(%rbp)
	jbe	.L8557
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
	je	.L8562
	leal	-1(%rax), %r12d
	addq	%r10, %r8
	xorl	%eax, %eax
	addq	%r13, %r8
	addq	%rsi, %r8
	jmp	.L8561
	.p2align 4,,10
.L8566:
	movq	%r13, %rax
.L8561:
	movzbl	34480(%r8,%rax), %r13d
	cmpq	%r12, %rax
	movb	%r13b, 64(%rdx,%rax)
	leaq	1(%rax), %r13
	jne	.L8566
.L8562:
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
	je	.L8560
	leaq	152(%rdx), %rax
	addq	%r10, %r8
	leal	-1(%r12), %r10d
	addq	%rbp, %r8
	leaq	(%r10,%r10,2), %r10
	addq	%rsi, %r8
	leaq	158(%rdx,%r10,2), %r10
	.p2align 4,,10
.L8563:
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
	jne	.L8563
.L8560:
	imulq	$126432, %rdi, %rdx
	imulq	$1928, %r11, %rax
	addq	%rdx, %rax
	movl	%r9d, 36084(%rsi,%rax)
	movl	119268(%rsi,%rdx), %r9d
.L8557:
	testq	%rcx, %rcx
	jle	.L8554
	cmpl	%r9d, %ebx
	je	.L8554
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
.L8554:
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
.L8576:
	movq	%rcx, 40(%rsp)
	call	hrdbf_app_struct_check
	movq	40(%rsp), %rcx
	jmp	.L8553
.L8574:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L8575:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_orddestroy
	.def	hrdbfw_app_orddestroy;	.scl	2;	.type	32;	.endef
hrdbfw_app_orddestroy:
	subq	$56, %rsp
	movl	$0, 32(%rsp)
	call	hrdbf_app_orddestroy_internal
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_orddestroy_last
	.def	hrdbfw_app_orddestroy_last;	.scl	2;	.type	32;	.endef
hrdbfw_app_orddestroy_last:
	subq	$56, %rsp
	movl	$1, 32(%rsp)
	call	hrdbf_app_orddestroy_internal
	addq	$56, %rsp
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_orddescend_set
	.def	hrdbfw_app_orddescend_set;	.scl	2;	.type	32;	.endef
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
	jne	.L8601
	imulq	$126432, %rbx, %rdi
	xorl	%eax, %eax
	movq	%rcx, 128(%rsp)
	leaq	hrdbf_wa_tab(%rip), %r12
	leaq	(%r12,%rdi), %rdx
	cmpb	$0, 40(%rdx)
	je	.L8581
	movl	119284(%rdx), %r9d
	testl	%r9d, %r9d
	je	.L8581
	movl	119264(%rdx), %r14d
	imulq	$1928, %r14, %r8
	leaq	(%r8,%rdi), %r15
	movq	%r8, 32(%rsp)
	leaq	(%r12,%r15), %rbp
	cmpq	$0, 34208(%rbp)
	je	.L8581
	movl	34412(%rbp), %ecx
	movl	121876(%rdx), %r8d
	testl	%ecx, %ecx
	setne	%sil
	testl	%r8d, %r8d
	movb	%sil, 47(%rsp)
	jne	.L8584
	call	hrdbf_app_scope_active
	movzbl	47(%rsp), %r9d
	testl	%eax, %eax
	movq	32(%rsp), %r8
	movq	128(%rsp), %rcx
	jne	.L8584
	testq	%rcx, %rcx
	setne	%al
	cmpb	%sil, %al
	jne	.L8602
.L8586:
	movzbl	%r9b, %eax
.L8581:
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
.L8584:
	movzbl	%sil, %eax
	jmp	.L8581
	.p2align 4,,10
.L8602:
	movl	36132(%rbp), %edx
	leaq	34208(%rdi,%r8), %rcx
	movq	%r8, 32(%rsp)
	addq	%r12, %rcx
	call	hrntx_reverse_view
	cmpl	$1, 36080(%rbp)
	movq	32(%rsp), %r8
	ja	.L8587
.L8590:
	imulq	$126432, %rbx, %rbx
	imulq	$1928, %r14, %r14
	movq	24(%r12,%rbx), %rcx
	addq	%r14, %rbx
	call	hrdbf_app_cursor_replant
	movl	34412(%r12,%rbx), %eax
	testl	%eax, %eax
	setne	%r9b
	jmp	.L8586
	.p2align 4,,10
.L8587:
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
	leaq	34224+hrdbf_wa_tab(%rip), %r9
	movq	8(%r9,%r15), %r11
	movq	%r11, 216(%r9,%r10)
	movzwl	34240(%rbp), %r9d
	movw	%r9w, 34448(%rdx)
	leaq	34400+hrdbf_wa_tab(%rip), %r9
	movq	8(%r9,%r15), %r11
	movq	%r11, 216(%r9,%r10)
	movl	34336(%rbp), %r9d
	movl	%r9d, 34544(%rdx)
	movl	34244(%rbp), %r9d
	movl	%r9d, 34452(%rdx)
	leaq	34240+hrdbf_wa_tab(%rip), %r9
	movq	8(%r9,%r15), %r11
	movq	%r11, 216(%r9,%r10)
	movq	34256(%rbp), %r11
	movl	34268(%rbp), %r9d
	movq	%r11, 34464(%rdx)
	leaq	34256+hrdbf_wa_tab(%rip), %rdx
	movq	8(%rdx,%r15), %r11
	testl	%r9d, %r9d
	movq	%r11, 216(%rdx,%r10)
	je	.L8592
	leaq	1+hrdbf_wa_tab(%rip), %rdx
	addq	%rdx, %rdi
	leal	-1(%r9), %edx
	addq	%rdi, %r8
	addq	%rdx, %r8
	.p2align 4,,10
.L8591:
	movzbl	34272(%rbp), %edx
	addq	$1, %rbp
	movb	%dl, 34479(%rbp,%rcx)
	cmpq	%r8, %rbp
	jne	.L8591
.L8592:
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
	leaq	34352+hrdbf_wa_tab(%rip), %rcx
	movq	(%rcx,%r10), %r10
	testl	%r8d, %r8d
	movq	%r10, 208(%rcx,%rdx)
	leaq	(%r12,%r15), %rdx
	je	.L8590
	.p2align 4,,10
.L8593:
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
	jne	.L8593
	jmp	.L8590
.L8601:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC329:
	.ascii "hbc: DBF order name allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordsetfocus
	.def	hrdbfw_app_ordsetfocus;	.scl	2;	.type	32;	.endef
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
	jne	.L8624
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdi
	movq	%rdx, %rsi
	imulq	$126432, %rax, %rax
	leaq	(%rdi,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.L8625
	movl	119284(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.L8626
	leaq	64(%rsp), %rbx
	xorl	%edx, %edx
.L8606:
	movq	%rbx, %rcx
	call	*%r9
	testq	%rax, %rax
	movq	%rax, 40(%rsp)
	je	.L8627
	cmpq	$0, 32(%rbp)
	je	.L8608
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rax, %rax
	leaq	(%rdi,%rax), %rdx
	movl	119268(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L8609
	addq	$34208, %rax
	xorl	%edi, %edi
	xorl	%r12d, %r12d
	movq	%rdx, 48(%rsp)
	movq	%rax, 56(%rsp)
	leaq	336(%rsp), %r15
.L8610:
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
	jmp	.L8618
	.p2align 4,,10
.L8612:
	addl	$1, %esi
.L8618:
	movl	1924(%rbx), %eax
	testl	%eax, %eax
	movl	%r13d, %eax
	cmovne	1872(%rbx), %eax
	cmpl	%eax, %esi
	jnb	.L8628
	movq	%r15, %r8
	movl	%esi, %edx
	movl	%r12d, %ecx
	call	hrdbf_app_order_name
	addl	$1, %edi
	cmpq	%rax, 32(%rbp)
	jne	.L8612
	xorl	%ecx, %ecx
	jmp	.L8615
	.p2align 4,,10
.L8629:
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jbe	.L8614
.L8615:
	movzbl	(%r14,%rcx), %edx
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %edx
	cmpb	%dl, (%r15,%rcx)
	je	.L8629
.L8614:
	cmpq	%rcx, %rax
	jne	.L8612
	movl	%edi, %ecx
.L8623:
	call	hrdbfw_app_ordselect
	movq	16(%rbp), %rax
	movq	40(%rsp), %rdi
	movq	$4, (%rax)
	movq	%rdi, 8(%rax)
.L8603:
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
.L8628:
	movq	48(%rsp), %rax
	addl	$1, %r12d
	movq	%r14, %rsi
	cmpl	%r12d, 119268(%rax)
	ja	.L8610
.L8609:
	movq	16(%rbp), %rax
	movq	40(%rsp), %rdi
	movq	$4, (%rax)
	movq	%rdi, 8(%rax)
	jmp	.L8603
.L8626:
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
	jmp	.L8606
.L8608:
	xorl	%ecx, %ecx
	jmp	.L8623
.L8624:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L8627:
	leaq	.LC329(%rip), %rcx
	call	hrdbf_app_fail
.L8625:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC330:
	.ascii "hbc: OrdScope expects 0 (top), 1 (bottom), or 2 with bound/NIL (both)\12\0"
	.align 8
.LC331:
	.ascii "hbc: OrdScope allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordscope
	.def	hrdbfw_app_ordscope;	.scl	2;	.type	32;	.endef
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
	ja	.L8631
	cmpq	$1, %r8
	ja	.L8631
	cmpq	$2, %rdx
	movq	%rcx, %rsi
	movq	%rdx, %rbx
	jne	.L8632
	testb	$1, %r8b
	je	.L8631
.L8632:
	movl	hrdbf_callback_mode(%rip), %r13d
	testl	%r13d, %r13d
	jne	.L8664
	movl	hrdbf_wa_cur(%rip), %r15d
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %r15, %rdx
	leaq	(%rdi,%rdx), %rax
	movl	119284(%rax), %ecx
	testl	%ecx, %ecx
	je	.L8634
	movl	119264(%rax), %r12d
	imulq	$1928, %r12, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.L8634
	cmpq	$2, %rbx
	movl	36132(%rax), %edx
	je	.L8665
	xorl	%r13d, %r13d
	xorl	%r10d, %r10d
	testl	%edx, %edx
	je	.L8641
	movl	36084(%rax), %r10d
	imulq	$1088, %r10, %r13
.L8641:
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
	jne	.L8666
	xorl	%r14d, %r14d
	movl	$1, %r13d
.L8642:
	testq	%r8, %r8
	je	.L8644
	cmpb	$1, %r9b
	jne	.L8645
	imulq	$544, %rbx, %rdx
	imulq	$126432, %r15, %r15
	imulq	$1088, %r10, %r10
	imulq	$8704, %r12, %r12
	addq	%r15, %rdx
	addq	%r10, %rdx
	addq	%r12, %rdx
	movl	$0, 49648(%rdi,%rdx)
.L8644:
	movq	%r13, (%rsi)
	movq	%r14, 8(%rsi)
	jmp	.L8630
	.p2align 4,,10
.L8665:
	testl	%edx, %edx
	je	.L8638
	movl	36084(%rax), %r13d
.L8638:
	cmpb	$1, %r9b
	jne	.L8639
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
.L8634:
	movq	$1, (%rsi)
	movq	$0, 8(%rsi)
.L8630:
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
.L8666:
	movq	49632(%rax), %r13
	cmpq	$4, %r13
	je	.L8643
	movq	49640(%rax), %r14
	jmp	.L8642
	.p2align 4,,10
.L8645:
	movq	48(%rbp), %r8
	leaq	49632(%rdi,%r11), %rcx
	movq	%r9, %rdx
	call	hrdbf_app_scope_encode
	jmp	.L8644
.L8639:
	leaq	48(%rsp), %r10
	movl	$544, %r8d
	xorl	%edx, %edx
	movq	%r9, 40(%rbp)
	movq	%r10, %rcx
	call	memset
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
.L8640:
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
	jne	.L8640
	jmp	.L8634
.L8631:
	leaq	.LC330(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L8643:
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
	jne	.L8642
	leaq	.LC331(%rip), %rcx
	call	hrdbf_app_fail
.L8664:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeycount
	.def	hrdbfw_app_ordkeycount;	.scl	2;	.type	32;	.endef
hrdbfw_app_ordkeycount:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.L8682
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	xorl	%esi, %esi
	imulq	$126432, %rax, %r8
	leaq	(%rcx,%r8), %rdx
	cmpb	$0, 40(%rdx)
	je	.L8667
	movl	119284(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L8683
.L8670:
	imulq	$126432, %rax, %rax
	movl	16(%rcx,%rax), %edi
.L8671:
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	movq	%rdi, %rsi
	je	.L8667
	testq	%rdi, %rdi
	je	.L8667
	xorl	%esi, %esi
	xorl	%ebx, %ebx
	.p2align 4,,10
.L8673:
	movq	%rbx, %rcx
	call	hrdbf_app_view_visible
	cmpl	$1, %eax
	sbbq	$-1, %rsi
	addq	$1, %rbx
	cmpq	%rdi, %rbx
	jne	.L8673
.L8667:
	addq	$32, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
.L8683:
	movl	119264(%rdx), %edx
	imulq	$1928, %rdx, %rdx
	addq	%r8, %rdx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%rdx)
	je	.L8670
	movl	34232(%rdx), %edi
	jmp	.L8671
.L8682:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeyno
	.def	hrdbfw_app_ordkeyno;	.scl	2;	.type	32;	.endef
hrdbfw_app_ordkeyno:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	testl	%r9d, %r9d
	jne	.L8711
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rbx, %rdx
	leaq	(%rdi,%rdx), %rax
	cmpb	$0, 40(%rax)
	je	.L8686
	cmpb	$0, 39(%rax)
	jne	.L8686
	movl	119284(%rax), %esi
	testl	%esi, %esi
	je	.L8687
	movl	119264(%rax), %ecx
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rdx
	addq	%rdi, %rdx
	cmpq	$0, 34208(%rdx)
	je	.L8687
	movl	34232(%rdx), %ebp
	movq	24(%rax), %r12
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.L8689
.L8688:
	imulq	$126432, %rbx, %rbx
	movq	%r12, %rsi
	leaq	(%rdi,%rbx), %rdx
	movl	119264(%rdx), %eax
	imulq	$1928, %rax, %rax
	addq	%rax, %rbx
	addq	%rbx, %rdi
	cmpq	$0, 34208(%rdi)
	je	.L8684
	movl	119288(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.L8686
	movq	119272(%rdx), %rax
	cmpq	%rbp, %rax
	jnb	.L8686
	movq	34224(%rdi), %rdx
	movl	(%rdx,%rax,8), %edx
	cmpq	%r12, %rdx
	jne	.L8686
	leaq	1(%rax), %rsi
	jmp	.L8684
	.p2align 4,,10
.L8686:
	xorl	%esi, %esi
.L8684:
	addq	$32, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.L8687:
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	movl	16(%rax), %ebp
	movq	24(%rax), %r12
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.L8689
	testl	%esi, %esi
	jne	.L8688
	movq	%r12, %rsi
	jmp	.L8684
	.p2align 4,,10
.L8689:
	xorl	%esi, %esi
	xorl	%ebx, %ebx
	testq	%rbp, %rbp
	jne	.L8691
	jmp	.L8686
	.p2align 4,,10
.L8712:
	movl	119264(%rdx), %edx
	imulq	$1928, %rdx, %rdx
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.L8694
	movq	34224(%rax), %rax
	movl	(%rax,%rbx,8), %eax
.L8695:
	cmpq	%r12, %rax
	je	.L8684
.L8693:
	addq	$1, %rbx
	cmpq	%rbp, %rbx
	je	.L8686
.L8691:
	movq	%rbx, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L8693
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rsi
	imulq	$126432, %rax, %rax
	leaq	(%rdi,%rax), %rdx
	movl	119284(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.L8712
.L8694:
	leaq	1(%rbx), %rax
	jmp	.L8695
.L8711:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.def	hrdbf_app_meta_keypos;	.scl	3;	.type	32;	.endef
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
	jne	.L8763
	movl	hrdbf_wa_cur(%rip), %r14d
	leaq	hrdbf_wa_tab(%rip), %rbx
	imulq	$126432, %r14, %rax
	cmpb	$0, 40(%rbx,%rax)
	je	.L8736
	movzbl	%cl, %eax
	cmpl	$1, %eax
	je	.L8762
	cmpl	$9, %eax
	je	.L8737
	testl	%eax, %eax
	jne	.L8717
.L8737:
	testq	%rdx, %rdx
	je	.L8762
.L8717:
	movq	%rcx, 48(%rsp)
	leaq	76(%rsp), %r8
	movq	%rdx, 56(%rsp)
	leaq	48(%rsp), %rcx
	leaq	72(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.L8736
	imulq	$126432, %r14, %rdx
	leaq	(%rbx,%rdx), %rax
	movl	119284(%rax), %edi
	testl	%edi, %edi
	je	.L8721
	movl	119264(%rax), %eax
	movq	%rax, %rcx
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%rbx, %rax
	cmpq	$0, 34208(%rax)
	je	.L8721
	cmpl	%ecx, 72(%rsp)
	je	.L8764
.L8721:
	cmpq	$-11, %r13
	je	.L8765
.L8724:
	movl	72(%rsp), %ecx
	imulq	$126432, %r14, %r8
	movl	76(%rsp), %edx
	imulq	$1928, %rcx, %rax
	addq	%r8, %rax
	leaq	(%rbx,%rax), %r9
	movl	36132(%r9), %r10d
	testl	%r10d, %r10d
	jne	.L8766
.L8725:
	leaq	34208(%rbx,%rax), %rsi
.L8726:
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
	je	.L8767
	testl	%r12d, %r12d
	je	.L8736
	addq	%r8, %rax
	addq	%r10, %rax
	movl	49648(%rbx,%rax), %eax
.L8735:
	imulq	$1088, %rdx, %rdx
	xorl	%r12d, %r12d
	xorl	%r15d, %r15d
	imulq	$126432, %r14, %r14
	imulq	$8704, %rcx, %rcx
	addq	%r14, %rdx
	addq	%rcx, %rdx
	addq	%rdx, %rbx
	jmp	.L8734
	.p2align 4,,10
.L8730:
	movq	%r15, %r8
	movq	%rdi, %rdx
	movq	%rsi, %rcx
	call	hrdbf_app_scope_match.part.22
	testl	%eax, %eax
	jne	.L8731
.L8732:
	movl	24(%rsi), %eax
	addq	$1, %r15
	cmpq	%r15, %rax
	jbe	.L8768
.L8733:
	movl	49648(%rbx), %eax
.L8734:
	testl	%eax, %eax
	jne	.L8730
	movl	50192(%rbx), %eax
	testl	%eax, %eax
	jne	.L8730
.L8731:
	movq	16(%rsi), %rax
	leaq	0(,%r15,8), %r14
	movl	(%rax,%r15,8), %ecx
	call	hrdbf_app_visible
	testl	%eax, %eax
	je	.L8732
	addq	$1, %r12
	cmpq	$-11, %r13
	jne	.L8732
	movq	16(%rsi), %rax
	movl	(%rax,%r14), %eax
	cmpq	40(%rsp), %rax
	je	.L8713
	movl	24(%rsi), %eax
	addq	$1, %r15
	cmpq	%r15, %rax
	ja	.L8733
	.p2align 4,,10
.L8768:
	cmpq	$-10, %r13
	je	.L8713
.L8736:
	xorl	%r12d, %r12d
.L8713:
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
.L8764:
	movl	36132(%rax), %r11d
	testl	%r11d, %r11d
	je	.L8722
	movl	36084(%rax), %esi
.L8722:
	cmpl	%esi, 76(%rsp)
	jne	.L8721
	.p2align 4,,10
.L8762:
	cmpq	$-10, %r13
	je	.L8769
	call	hrdbfw_app_ordkeyno
	movq	%rax, %r12
	jmp	.L8713
	.p2align 4,,10
.L8766:
	cmpl	$1, 36080(%r9)
	jbe	.L8725
	leaq	1(%rdx), %r9
	imulq	$208, %r9, %r9
	leaq	34208(%r9,%rax), %rsi
	addq	%rbx, %rsi
	jmp	.L8726
	.p2align 4,,10
.L8769:
	call	hrdbfw_app_ordkeycount
	movq	%rax, %r12
	jmp	.L8713
	.p2align 4,,10
.L8765:
	imulq	$126432, %r14, %rax
	cmpb	$0, 39(%rbx,%rax)
	je	.L8724
	jmp	.L8736
	.p2align 4,,10
.L8767:
	addq	%r8, %rax
	leaq	(%rax,%r10), %r8
	addq	%rbx, %r8
	movl	49648(%r8), %eax
	testl	%eax, %eax
	jne	.L8729
	movl	hrdbf_app_set_del(%rip), %r10d
	orl	50192(%r8), %r10d
	jne	.L8729
	cmpq	$0, 122320(%r9)
	jne	.L8729
	movl	121996(%r9), %r8d
	testl	%r8d, %r8d
	je	.L8713
	.p2align 4,,10
.L8729:
	testl	%r12d, %r12d
	jne	.L8735
	jmp	.L8736
.L8763:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeygoto
	.def	hrdbfw_app_ordkeygoto;	.scl	2;	.type	32;	.endef
hrdbfw_app_ordkeygoto:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L8789
	movl	hrdbf_wa_cur(%rip), %ebp
	leaq	hrdbf_wa_tab(%rip), %r12
	imulq	$126432, %rbp, %rdx
	leaq	(%r12,%rdx), %rax
	cmpb	$0, 40(%rax)
	je	.L8779
	testq	%rcx, %rcx
	movq	%rcx, %rbx
	jle	.L8779
	movl	119284(%rax), %ecx
	testl	%ecx, %ecx
	je	.L8775
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rax, %rdx
	addq	%r12, %rdx
	cmpq	$0, 34208(%rdx)
	je	.L8775
	movl	34232(%rdx), %edi
	movq	%rbx, %rsi
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	je	.L8777
.L8791:
	xorl	%ebx, %ebx
	testq	%rdi, %rdi
	je	.L8779
	.p2align 4,,10
.L8778:
	movq	%rbx, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L8781
	subq	$1, %rsi
	je	.L8790
.L8781:
	addq	$1, %rbx
	cmpq	%rdi, %rbx
	jne	.L8778
.L8779:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
.L8775:
	imulq	$126432, %rbp, %rax
	movq	%rbx, %rsi
	movl	16(%r12,%rax), %edi
	call	hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.L8791
.L8777:
	cmpq	%rdi, %rbx
	ja	.L8779
	subq	$1, %rbx
.L8780:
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
.L8790:
	movl	hrdbf_wa_cur(%rip), %ebp
	jmp	.L8780
.L8789:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordnumber
	.def	hrdbfw_app_ordnumber;	.scl	2;	.type	32;	.endef
hrdbfw_app_ordnumber:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$126432, %rax, %rax
	cmpb	$0, 40(%r8,%rax)
	je	.L8793
	jmp	hrdbfw_app_ordnumber.part.69
	.p2align 4,,10
.L8793:
	xorl	%eax, %eax
	ret
	.section .rdata,"dr"
	.align 8
.LC332:
	.ascii "hbc: OrdName allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordname
	.def	hrdbfw_app_ordname;	.scl	2;	.type	32;	.endef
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
	je	.L8807
	testq	%rdx, %rdx
	jne	.L8796
	movl	119284(%rax), %r11d
	testl	%r11d, %r11d
	jne	.L8811
	.p2align 4,,10
.L8807:
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
.L8795:
	movq	%rdi, %rcx
	call	*%rsi
	testq	%rax, %rax
	je	.L8812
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
.L8796:
	jle	.L8807
	movl	119268(%rax), %r10d
	testl	%r10d, %r10d
	je	.L8807
	xorl	%ecx, %ecx
	jmp	.L8800
	.p2align 4,,10
.L8814:
	movl	%r8d, %r9d
.L8798:
	cmpq	%r9, %rdx
	jbe	.L8813
	addl	$1, %ecx
	subq	%r8, %rdx
	addq	$1928, %rax
	cmpl	%r10d, %ecx
	je	.L8807
.L8800:
	movl	36132(%rax), %r9d
	movl	36080(%rax), %r8d
	testl	%r9d, %r9d
	jne	.L8814
	movl	$1, %r9d
	movl	$1, %r8d
	jmp	.L8798
	.p2align 4,,10
.L8811:
	movl	119264(%rax), %eax
	movq	%rax, %rcx
	imulq	$1928, %rax, %rax
	addq	%rax, %r8
	addq	%r8, %r9
	cmpq	$0, 34208(%r9)
	je	.L8807
	movl	36132(%r9), %r10d
	testl	%r10d, %r10d
	je	.L8797
	movl	36084(%r9), %edx
.L8797:
	leaq	32(%rsp), %rdi
	movq	%rdi, %r8
	call	hrdbf_app_order_name
	movq	%rax, %rdx
	jmp	.L8795
	.p2align 4,,10
.L8813:
	leaq	32(%rsp), %rdi
	subl	$1, %edx
	movq	%rdi, %r8
	call	hrdbf_app_order_name
	movq	%rax, %rdx
	jmp	.L8795
.L8812:
	leaq	.LC332(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeychange
	.def	hrdbfw_app_ordkeychange;	.scl	2;	.type	32;	.endef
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
	jne	.L8833
	imulq	$126432, %rbx, %rax
	leaq	hrdbf_wa_tab(%rip), %rsi
	addq	%rsi, %rax
	cmpb	$0, 40(%rax)
	je	.L8819
	movl	34028(%rax), %r11d
	testl	%r11d, %r11d
	je	.L8819
	movl	121876(%rax), %r10d
	testl	%r10d, %r10d
	jne	.L8819
	cmpl	$1, 121864(%rax)
	jne	.L8819
	cmpb	$0, 39(%rax)
	jne	.L8819
	movq	%r8, %rdi
	movq	24(%rax), %r8
	testq	%r8, %r8
	je	.L8819
	movl	16(%rax), %eax
	cmpq	%rax, %r8
	jbe	.L8834
	.p2align 4,,10
.L8819:
	xorl	%eax, %eax
.L8815:
	leaq	-32(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
.L8834:
	movq	%rcx, 64(%rsp)
	leaq	92(%rsp), %r8
	movq	%rdx, 72(%rsp)
	leaq	64(%rsp), %rcx
	leaq	88(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.L8819
	movl	88(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.L8819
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
	je	.L8819
	movl	hrdbf_wa_cur(%rip), %edx
	movl	$1, %eax
	imulq	$126432, %rdx, %rdx
	leaq	(%rsi,%rdx), %rcx
	movl	119284(%rcx), %r8d
	testl	%r8d, %r8d
	je	.L8815
	movl	119264(%rcx), %ecx
	movq	%rcx, %r8
	imulq	$1928, %rcx, %rcx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%rsi,%rdx)
	je	.L8815
	cmpl	%r8d, 88(%rsp)
	jne	.L8815
	movq	24(%r12), %rcx
	movq	%rax, 56(%rsp)
	call	hrdbf_app_cursor_replant
	movq	56(%rsp), %rax
	jmp	.L8815
.L8833:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_ordkeycount_raw
	.def	hrdbfw_app_ordkeycount_raw;	.scl	2;	.type	32;	.endef
hrdbfw_app_ordkeycount_raw:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$64, %rsp
	testq	%r8, %r8
	je	.L8857
	movl	hrdbf_callback_mode(%rip), %r11d
	testl	%r11d, %r11d
	jne	.L8858
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rsi
	imulq	$126432, %rbx, %rax
	cmpb	$0, 40(%rsi,%rax)
	je	.L8844
	movzbl	%cl, %eax
	cmpl	$1, %eax
	je	.L8840
	testl	%eax, %eax
	je	.L8846
	cmpl	$9, %eax
	jne	.L8841
.L8846:
	testq	%rdx, %rdx
	je	.L8840
.L8841:
	movq	%rcx, 32(%rsp)
	leaq	60(%rsp), %r8
	movq	%rdx, 40(%rsp)
	leaq	32(%rsp), %rcx
	leaq	56(%rsp), %rdx
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	je	.L8844
	movl	56(%rsp), %eax
	imulq	$126432, %rbx, %r8
	imulq	$1928, %rax, %rcx
	leaq	(%rcx,%r8), %rdx
	addq	%rsi, %rdx
	movl	36132(%rdx), %r9d
	testl	%r9d, %r9d
	je	.L8845
	cmpl	$1, 36080(%rdx)
	jbe	.L8845
	movl	60(%rsp), %eax
	imulq	$208, %rax, %rax
	addq	%r8, %rax
	addq	%rcx, %rax
	movl	34440(%rsi,%rax), %eax
	jmp	.L8835
	.p2align 4,,10
.L8840:
	imulq	$126432, %rbx, %r8
	leaq	(%rsi,%r8), %rax
	movl	119284(%rax), %r10d
	testl	%r10d, %r10d
	je	.L8843
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%r8, %rax
	cmpq	$0, 34208(%rsi,%rax)
	jne	.L8841
.L8843:
	imulq	$126432, %rbx, %rbx
	movl	16(%rsi,%rbx), %eax
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L8844:
	xorl	%eax, %eax
.L8835:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L8857:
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
.L8845:
	imulq	$1928, %rax, %rax
	imulq	$126432, %rbx, %rbx
	addq	%rax, %rbx
	movl	34232(%rsi,%rbx), %eax
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
.L8858:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC333:
	.ascii ".cdx\0"
.LC334:
	.ascii ".ntx\0"
	.align 8
.LC335:
	.ascii "hbc: DbOrderInfo unsupported read-only selector\12\0"
	.align 8
.LC336:
	.ascii "hbc: DBCMD/2001 ORDKEY: Workarea not in use\12\0"
	.align 8
.LC337:
	.ascii "hbc: order metadata allocation failed\12\0"
	.align 8
.LC338:
	.ascii "hbc: OrdCount expects bag name\12\0"
	.align 8
.LC339:
	.ascii "hbc: invalid CDX metadata directory\12\0"
	.align 8
.LC340:
	.ascii "hbc: invalid NTX key expression\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_ordmeta
	.def	hrdbfw_app_ordmeta;	.scl	2;	.type	32;	.endef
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
	jle	.L9017
	cmpq	$40, %rdx
	jg	.L8863
	cmpq	$39, %rdx
	jge	.L8861
	leaq	-24(%rdx), %rdx
	cmpq	$2, %rdx
	jbe	.L8861
.L8862:
	cmpq	$10, %rax
	ja	.L9018
.L8861:
	cmpq	$1, %rax
	jbe	.L9019
.L8864:
	movl	hrdbf_wa_cur(%rip), %r13d
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %r13, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	jne	.L8866
	cmpq	$-4, %rbx
	je	.L9020
	cmpq	$-3, %rbx
	je	.L8900
	cmpq	$-9, %rbx
	je	.L8910
	leaq	8(%rbx), %rax
	cmpq	$1, %rax
	jbe	.L8897
	testq	%rbx, %rbx
	jns	.L8910
.L9013:
	leaq	.LC239(%rip), %rcx
	xorl	%edx, %edx
.L9015:
	call	*48(%rbp)
	testq	%rax, %rax
	jne	.L9011
	jmp	.L8876
	.p2align 4,,10
.L8863:
	cmpq	$52, %rdx
	je	.L8861
	cmpq	$111, %rdx
	jne	.L8862
	cmpq	$1, %rax
	ja	.L8864
.L9019:
	leaq	112(%rsp), %rdx
	movq	%rbx, %rcx
	movq	%r8, 112(%rsp)
	movq	%r9, 120(%rsp)
	call	hrdbf_app_meta_keypos
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.L8859
	.p2align 4,,10
.L9017:
	cmpq	$11, %rdx
	jge	.L8861
	testq	%rdx, %rdx
	jle	.L8862
	cmpq	$3, %rdx
	jle	.L8861
	leaq	-5(%rdx), %rdx
	cmpq	$4, %rdx
	ja	.L8862
	jmp	.L8861
	.p2align 4,,10
.L8866:
	cmpq	$-2, %rbx
	je	.L8942
	cmpq	$8, %rbx
	je	.L8942
	cmpq	$-3, %rbx
	je	.L8943
	cmpq	$9, %rbx
	je	.L8943
	cmpq	$111, %rbx
	je	.L9021
	cmpq	$3, %rbx
	je	.L9022
	cmpq	$26, %rbx
	je	.L9023
	leaq	-39(%rbx), %rdx
	cmpq	$1, %rdx
	jbe	.L9024
	cmpq	$52, %rbx
	je	.L9025
	movq	%r8, 112(%rsp)
	leaq	144(%rsp), %rdx
	leaq	112(%rsp), %rcx
	movq	%r9, 120(%rsp)
	leaq	148(%rsp), %r8
	call	hrdbf_app_meta_order
	testl	%eax, %eax
	jne	.L8896
	cmpq	$-9, %rbx
	je	.L8910
	leaq	8(%rbx), %rax
	cmpq	$1, %rax
	jbe	.L8897
	movq	%rbx, %rdx
	shrq	$63, %rdx
	cmpq	$24, %rbx
	movl	%edx, %eax
	ja	.L8898
	movl	$16777382, %eax
	movl	%ebx, %ecx
	shrq	%cl, %rax
	andl	$1, %eax
	orl	%edx, %eax
.L8898:
	testb	%al, %al
	jne	.L9013
	subq	$11, %rbx
	cmpq	$2, %rbx
	ja	.L8900
	.p2align 4,,10
.L8897:
	movq	$3, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.L8859
	.p2align 4,,10
.L8942:
	imulq	$126432, %r13, %r13
	movl	$4, %edx
	leaq	.LC333(%rip), %rcx
	movl	119512(%rdi,%r13), %eax
	testl	%eax, %eax
	leaq	.LC334(%rip), %rax
	cmove	%rax, %rcx
	call	*48(%rbp)
	testq	%rax, %rax
	je	.L8876
.L9011:
	movq	$4, (%rsi)
	movq	%rax, 8(%rsi)
.L8859:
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
.L8943:
	movzbl	%r8b, %r8d
	leal	-2(%r8), %eax
	andl	$-3, %eax
	je	.L9026
	cmpl	$1, %r8d
	jne	.L9027
	movq	$0, 80(%rsp)
	xorl	%r12d, %r12d
.L8880:
	imulq	$126432, %r13, %r14
	xorl	%r13d, %r13d
	leaq	(%rdi,%r14), %rax
	movl	119268(%rax), %r15d
	testl	%r15d, %r15d
	je	.L8881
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
.L8888:
	movq	88(%rsp), %r9
	movl	%esi, %ecx
	movl	%esi, %ebx
	movq	96(%rsp), %r8
	movq	104(%rsp), %rdx
	call	hrdbf_app_bag_parts
	testq	%r12, %r12
	je	.L8882
	imulq	$260, %rbx, %rax
	movq	168(%rsp), %r11
	leaq	119784(%r14,%rax), %r9
	addq	%rdi, %r9
	cmpq	%r12, %r11
	jne	.L8883
	movq	80(%rsp), %rcx
	movq	%r9, %r8
	movq	%r12, %rdx
	movq	%r11, 56(%rsp)
	movq	%r9, 64(%rsp)
	call	hrdbf_app_meta_eq.part.24
	movq	64(%rsp), %r9
	testl	%eax, %eax
	movq	56(%rsp), %r11
	je	.L8883
.L8884:
	imulq	$1928, %rbx, %rbx
	movq	16(%rbp), %rsi
	leaq	34208(%r14,%rbx), %rax
	addq	%rax, %rdi
	movl	1924(%rdi), %eax
	testl	%eax, %eax
	jne	.L8934
	movl	$1, %eax
.L8935:
	addq	%rax, %r13
	jmp	.L8881
	.p2align 4,,10
.L8882:
	imulq	$1928, %rbx, %rbx
	addq	72(%rsp), %rbx
	addq	%rdi, %rbx
	movl	1924(%rbx), %ecx
	movl	1872(%rbx), %eax
	testl	%ecx, %ecx
	je	.L9028
	addq	%rax, %r13
.L8886:
	addl	$1, %esi
	cmpl	%esi, 119268(%r15)
	ja	.L8888
	movq	16(%rbp), %rsi
.L8881:
	movq	$0, (%rsi)
	movq	%r13, 8(%rsi)
	jmp	.L8859
	.p2align 4,,10
.L8883:
	movq	152(%rsp), %rax
	leaq	(%r9,%rax), %r8
	subq	%rax, %r11
	cmpq	%r12, %r11
	jne	.L8885
	movq	80(%rsp), %rcx
	movq	%r12, %rdx
	call	hrdbf_app_meta_eq.part.24
	testl	%eax, %eax
	jne	.L8884
	jmp	.L8886
	.p2align 4,,10
.L8885:
	movq	160(%rsp), %rcx
	subq	%rax, %rcx
	cmpq	%r12, %rcx
	jne	.L8886
	movq	80(%rsp), %rcx
	movq	%r12, %rdx
	call	hrdbf_app_meta_eq.part.24
	testl	%eax, %eax
	je	.L8886
	imulq	$1928, %rbx, %rbx
	movq	16(%rbp), %rsi
	leaq	34208(%r14,%rbx), %rax
	addq	%rax, %rdi
	movl	1924(%rdi), %edx
	movl	1872(%rdi), %eax
	testl	%edx, %edx
	jne	.L8935
	addq	$1, %r13
	jmp	.L8881
	.p2align 4,,10
.L8910:
	movq	$1, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.L8859
	.p2align 4,,10
.L9028:
	addq	$1, %r13
	jmp	.L8886
	.p2align 4,,10
.L8900:
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.L8859
	.p2align 4,,10
.L9025:
	imulq	$126432, %r13, %rdx
	leaq	(%rdi,%rdx), %rax
	movl	119284(%rax), %ebx
	testl	%ebx, %ebx
	je	.L8894
	movl	119264(%rax), %eax
	imulq	$1928, %rax, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	cmpq	$0, 34208(%rax)
	je	.L8894
	movl	34232(%rax), %eax
.L9012:
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.L8859
.L9018:
	leaq	.LC335(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9026:
	movq	%r9, 80(%rsp)
	movq	-8(%r9), %r12
	jmp	.L8880
	.p2align 4,,10
.L9021:
	movl	119268(%rax), %eax
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.L8859
	.p2align 4,,10
.L8896:
	movl	144(%rsp), %edx
	imulq	$126432, %r13, %r12
	imulq	$1928, %rdx, %rax
	movq	%rdx, %rcx
	addq	%r12, %rax
	leaq	(%rdi,%rax), %r8
	movl	36132(%r8), %r9d
	testl	%r9d, %r9d
	je	.L8901
	cmpl	$1, 36080(%r8)
	jbe	.L8901
	movl	148(%rsp), %r8d
	addq	$1, %r8
	imulq	$208, %r8, %r8
	leaq	34208(%r8,%rax), %r14
	addq	%rdi, %r14
.L8902:
	cmpq	$2, %rbx
	je	.L8903
	jle	.L9029
	cmpq	$11, %rbx
	je	.L8913
	jle	.L9030
	cmpq	$13, %rbx
	je	.L8908
	jl	.L8907
	cmpq	$24, %rbx
	je	.L8917
	cmpq	$25, %rbx
	jne	.L8910
	movzwl	28(%r14), %eax
	jmp	.L9012
	.p2align 4,,10
.L9029:
	cmpq	$-6, %rbx
	je	.L8905
	jg	.L8906
	cmpq	$-8, %rbx
	je	.L8907
	jg	.L8908
	cmpq	$-9, %rbx
	jne	.L8910
	imulq	$126432, %r13, %rax
	addq	%rdi, %rax
	cmpb	$0, 39(%rax)
	jne	.L8910
	movq	24(%rax), %r8
	testq	%r8, %r8
	je	.L8910
	movl	16(%rax), %eax
	cmpq	%rax, %r8
	ja	.L8910
	cmpl	$8, 128(%r14)
	jne	.L8927
	cmpl	$1, 148(%r14)
	je	.L9031
.L8928:
	leaq	176(%rsp), %rbx
	movq	%r14, %rcx
	leaq	(%rdi,%r12), %rdx
	movq	%rbx, %r9
	call	hrntx_key_encode
	movzwl	28(%r14), %edx
	movq	%rbx, %rcx
	call	*48(%rbp)
	testq	%rax, %rax
	jne	.L9011
.L8876:
	leaq	.LC337(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L8906:
	cmpq	$-1, %rbx
	je	.L8911
	testq	%rbx, %rbx
	jns	.L8912
	cmpq	$-4, %rbx
	jg	.L8910
.L8903:
	imulq	$1928, %rdx, %rax
	xorl	%edx, %edx
	imulq	$126432, %r13, %r13
	addq	%r13, %rax
	addq	%rax, %rdi
	testl	%r9d, %r9d
	movq	36088(%rdi), %rax
	leaq	22(%rax), %rcx
	jne	.L9032
	.p2align 4,,10
.L8922:
	cmpb	$0, 22(%rax,%rdx)
	je	.L9015
	addq	$1, %rdx
	cmpq	$256, %rdx
	jne	.L8922
	leaq	.LC340(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L8912:
	cmpq	$1, %rbx
	jne	.L8910
.L8905:
	movl	44(%r14), %r11d
	leaq	.LC239(%rip), %rcx
	xorl	%edx, %edx
	testl	%r11d, %r11d
	je	.L9015
	movl	56(%r14), %edx
	movq	48(%r14), %rcx
	jmp	.L9015
	.p2align 4,,10
.L9030:
	cmpq	$6, %rbx
	je	.L8915
	cmpq	$7, %rbx
	je	.L8911
	cmpq	$5, %rbx
	jne	.L8910
	movl	148(%rsp), %edx
	leaq	432(%rsp), %rbx
	movq	%rbx, %r8
	call	hrdbf_app_order_name
	movq	%rbx, %rcx
	movq	%rax, %rdx
	call	*48(%rbp)
	testq	%rax, %rax
	jne	.L9011
	jmp	.L8876
	.p2align 4,,10
.L8901:
	leaq	34208(%rdi,%rax), %r14
	jmp	.L8902
	.p2align 4,,10
.L8894:
	imulq	$126432, %r13, %r13
	movl	16(%rdi,%r13), %eax
	jmp	.L9012
.L9024:
	movq	48(%rbp), %rax
	movl	$1, %r9d
	xorl	%r8d, %r8d
	movq	%rsi, %rcx
	movq	$0, 32(%rsp)
	movq	%rax, 40(%rsp)
	call	hrdbfw_app_ordscope
	jmp	.L8859
.L9022:
	call	hrdbfw_app_ordkeyno
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.L8859
.L9023:
	call	hrdbfw_app_ordkeycount
	movq	$0, (%rsi)
	movq	%rax, 8(%rsi)
	jmp	.L8859
.L8934:
	movl	1872(%rdi), %eax
	addq	%rax, %r13
	jmp	.L8881
.L8913:
	movl	44(%r14), %r10d
	xorl	%eax, %eax
	movq	$3, (%rsi)
	testl	%r10d, %r10d
	setne	%al
	movq	%rax, 8(%rsi)
	jmp	.L8859
.L8911:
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
	jne	.L9011
	jmp	.L8876
	.p2align 4,,10
.L8907:
	movl	204(%r14), %r9d
	xorl	%eax, %eax
	movq	$3, (%rsi)
	testl	%r9d, %r9d
	setne	%al
	movq	%rax, 8(%rsi)
	jmp	.L8859
.L8908:
	movl	36(%r14), %r8d
	xorl	%eax, %eax
	movq	$3, (%rsi)
	testl	%r8d, %r8d
	setne	%al
	movq	%rax, 8(%rsi)
	jmp	.L8859
.L8917:
	cmpl	$8, 128(%r14)
	movl	$67, %eax
	je	.L8929
	imulq	$7902, %r13, %r13
	movzwl	30(%r14), %eax
	leaq	4(%rax,%r13), %rax
	salq	$4, %rax
	movzbl	11(%rdi,%rax), %eax
.L8929:
	movb	%al, 143(%rsp)
	leaq	143(%rsp), %rcx
	movl	$1, %edx
	jmp	.L9015
.L8915:
	imulq	$126432, %r13, %r13
	xorl	%eax, %eax
	cmpb	$0, 40(%rdi,%r13)
	je	.L9012
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	hrdbfw_app_ordnumber.part.69
	jmp	.L9012
.L9032:
	movq	36104(%rdi), %rdx
	leaq	432(%rsp), %r8
	movq	%rax, %rcx
	call	hrcdx_directory
	movl	148(%rsp), %edx
	cmpl	%eax, %edx
	jnb	.L9033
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
	jmp	.L9015
.L9020:
	leaq	.LC336(%rip), %rcx
	call	hrdbf_app_fail
.L9031:
	cmpb	$2, 156(%r14)
	jbe	.L8928
.L8927:
	movzwl	30(%r14), %edx
	movq	%rsi, %rcx
	movq	48(%rbp), %r8
	addq	$1, %rdx
	call	hrdbfw_app_get_ord
	jmp	.L8859
.L9027:
	leaq	.LC338(%rip), %rcx
	call	hrdbf_app_fail
.L9033:
	leaq	.LC339(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC341:
	.ascii "hbc: DbStruct allocation failed\12\0"
	.align 8
.LC342:
	.ascii "hbc: DbStruct row allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_dbstruct
	.def	hrdbfw_app_dbstruct;	.scl	2;	.type	32;	.endef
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
	je	.L9045
	movzwl	36(%rax), %r12d
	movq	%r12, %rdi
	movq	%r12, %rbp
	salq	$4, %rdi
	addq	$8, %rdi
.L9035:
	call	*304(%rsp)
	testq	%rax, %rax
	je	.L9037
	movq	%rax, %rdx
	movq	%rbp, (%rax)
	addq	$8, %rdx
	movq	%rdx, 56(%rsp)
	je	.L9037
	testl	%r12d, %r12d
	je	.L9034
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
.L9042:
	xorl	%r14d, %r14d
	.p2align 4,,10
.L9044:
	cmpb	$0, 64(%r15,%r14)
	je	.L9039
	addq	$1, %r14
	cmpq	$11, %r14
	jne	.L9044
.L9039:
	movzbl	77(%r15), %eax
	movl	$72, %edi
	movzbl	76(%r15), %r13d
	movq	%rax, 40(%rsp)
	call	*304(%rsp)
	testq	%rax, %rax
	movq	%rax, %r12
	je	.L9041
	movq	$4, (%rax)
	addq	$8, %rax
	je	.L9041
	movq	%rax, -8(%rbx)
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movq	$4, (%rbx)
	movq	$4, 8(%r12)
	call	*312(%rsp)
	testq	%rax, %rax
	movq	%rax, 16(%r12)
	je	.L9041
	movq	$4, 24(%r12)
	leaq	11(%rbp), %rdi
	movl	$1, %esi
	call	*312(%rsp)
	testq	%rax, %rax
	movq	%rax, 32(%r12)
	je	.L9041
	movq	40(%rsp), %rax
	addq	$16, %rbp
	addq	$16, %r15
	addq	$16, %rbx
	cmpq	%rbx, 48(%rsp)
	movq	%r13, 48(%r12)
	movq	$9, 40(%r12)
	movq	$9, 56(%r12)
	movq	%rax, 64(%r12)
	jne	.L9042
.L9034:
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
.L9041:
	leaq	.LC342(%rip), %rcx
	call	hrdbf_app_fail
.L9045:
	movl	$8, %edi
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L9035
.L9037:
	leaq	.LC341(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC343:
	.ascii "hbc: RddList expects RDT_FULL or RDT_TRANSFER\12\0"
	.align 8
.LC344:
	.ascii "hbc: RddList allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rddlist
	.def	hrdbfw_app_rddlist;	.scl	2;	.type	32;	.endef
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
	ja	.L9090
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
	je	.L9074
	movq	%r13, (%rax)
	movq	%rax, %r13
	addq	$8, %r13
	je	.L9074
	testl	%ebx, %ebx
	je	.L9070
	movq	$2, 8(%rax)
	movl	$6, %esi
	leaq	.LC15(%rip), %rdi
	call	*%r12
	testq	%rax, %rax
	movq	%rax, 16(%rbp)
	je	.L9074
	movq	$2, 24(%rbp)
	movl	$6, %esi
	leaq	.LC16(%rip), %rdi
	call	*%r12
	testq	%rax, %rax
	movq	%rax, 32(%rbp)
	je	.L9074
.L9070:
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
.L9074:
	leaq	.LC344(%rip), %rcx
	call	hrdbf_app_fail
.L9090:
	leaq	.LC343(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC345:
	.ascii "hbc: invalid relation metadata operation\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_relmeta
	.def	hrdbfw_app_relmeta;	.scl	2;	.type	32;	.endef
hrdbfw_app_relmeta:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	cmpq	$1, %rdx
	ja	.L9107
	leaq	-1(%r8), %rax
	movq	%rcx, %rbx
	cmpq	$7, %rax
	ja	.L9093
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r11
	imulq	$126432, %r10, %rsi
	leaq	(%r11,%rsi), %rax
	cmpb	$0, 40(%rax)
	je	.L9093
	xorl	%ecx, %ecx
	jmp	.L9098
	.p2align 4,,10
.L9094:
	addl	$1, %ecx
	addq	$4, %rax
	cmpl	$8, %ecx
	je	.L9093
.L9098:
	cmpl	%r8d, 122192(%rax)
	jne	.L9094
	cmpl	$0, 122160(%rax)
	je	.L9094
	cmpq	$1, %rdx
	je	.L9108
	imulq	$126432, %r10, %rax
	addq	%r11, %rax
	movzbl	122224(%rcx,%rax), %edx
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rcx,%rax,2), %rax
	leaq	122232(%rsi,%rax), %rcx
	addq	%r11, %rcx
	call	*%r9
	testq	%rax, %rax
	jne	.L9106
.L9100:
	leaq	.LC337(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9093:
	cmpq	$1, %rdx
	je	.L9109
	leaq	.LC239(%rip), %rcx
	xorl	%edx, %edx
	call	*%r9
	testq	%rax, %rax
	je	.L9100
.L9106:
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
.L9091:
	addq	$40, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L9109:
	movq	$0, (%rbx)
	movq	%rbx, %rax
	movq	$0, 8(%rbx)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.L9108:
	leal	1(%rcx), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9091
.L9107:
	leaq	.LC345(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC346:
	.ascii "hbc: invalid RddInfo driver mode\12\0"
.LC347:
	.ascii ".dbf\0"
	.align 8
.LC348:
	.ascii "hbc: RddInfo unsupported read-only selector\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rddinfo
	.def	hrdbfw_app_rddinfo;	.scl	2;	.type	32;	.endef
hrdbfw_app_rddinfo:
	pushq	%rbx
	subq	$32, %rsp
	cmpq	$2, %r8
	ja	.L9138
	movl	hrdbf_default_cdx(%rip), %eax
	movq	%rcx, %rbx
	cmove	%rax, %r8
	cmpq	$7, %rdx
	je	.L9113
	jle	.L9139
	cmpq	$11, %rdx
	je	.L9118
	cmpq	$15, %rdx
	je	.L9118
	cmpq	$10, %rdx
	je	.L9115
.L9117:
	leaq	.LC348(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9139:
	cmpq	$1, %rdx
	je	.L9115
	cmpq	$5, %rdx
	jne	.L9117
	leaq	.LC347(%rip), %rcx
	movl	$4, %edx
	call	*%r9
	testq	%rax, %rax
	je	.L9122
.L9137:
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.L9115:
	movq	$3, (%rbx)
	movq	%rbx, %rax
	movq	$1, 8(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.L9118:
	movq	$3, (%rbx)
	movq	%rbx, %rax
	movq	$0, 8(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
.L9113:
	leaq	.LC334(%rip), %rax
	testq	%r8, %r8
	movl	$4, %edx
	leaq	.LC333(%rip), %rcx
	cmove	%rax, %rcx
	call	*%r9
	testq	%rax, %rax
	jne	.L9137
.L9122:
	leaq	.LC337(%rip), %rcx
	call	hrdbf_app_fail
.L9138:
	leaq	.LC346(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC349:
	.ascii "hbc: DbFieldInfo unsupported read-only selector\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_fieldinfo
	.def	hrdbfw_app_fieldinfo;	.scl	2;	.type	32;	.endef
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
	ja	.L9148
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rcx, %rbx
	imulq	$126432, %rax, %rcx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rcx, %rax
	cmpb	$0, 40(%rax)
	je	.L9142
	testq	%r8, %r8
	movq	%r8, %rdx
	jle	.L9142
	movzwl	36(%rax), %eax
	cmpq	%r8, %rax
	jl	.L9142
	leaq	32(%rsp), %rcx
	movq	%r9, 40(%rbp)
	leal	-1(%rsi), %r8d
	call	hrdbf_app_fieldmeta
	cmpq	$2, %rsi
	movq	32(%rsp), %rcx
	movq	40(%rsp), %rdx
	jg	.L9145
	movq	40(%rbp), %r9
	call	*%r9
	testq	%rax, %rax
	je	.L9149
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L9142:
	movq	$1, (%rbx)
	movq	%rbx, %rax
	movq	$0, 8(%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
.L9145:
	movq	$0, (%rbx)
	movq	%rbx, %rax
	movq	%rcx, 8(%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
.L9148:
	leaq	.LC349(%rip), %rcx
	call	hrdbf_app_fail
.L9149:
	leaq	.LC337(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC350:
	.ascii "hbc: DbRecordInfo unsupported read-only selector\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_recordinfo
	.def	hrdbfw_app_recordinfo;	.scl	2;	.type	32;	.endef
hrdbfw_app_recordinfo:
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	leaq	-1(%rdx), %rcx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	cmpq	$6, %rcx
	ja	.L9186
	imulq	$126432, %rax, %rcx
	leaq	hrdbf_wa_tab(%rip), %r11
	addq	%r11, %rcx
	cmpb	$0, 40(%rcx)
	je	.L9166
	testq	%r8, %r8
	js	.L9166
	jne	.L9156
	movq	24(%rcx), %r8
.L9156:
	cmpq	$3, %rdx
	je	.L9187
	cmpq	$4, %rdx
	je	.L9188
	testq	%r8, %r8
	je	.L9159
	imulq	$126432, %rax, %r10
	leaq	(%r11,%r10), %rsi
	movl	16(%rsi), %r10d
	cmpq	%r8, %r10
	jb	.L9159
	cmpq	$6, %rdx
	jg	.L9162
	cmpq	$5, %rdx
	jge	.L9163
	cmpq	$1, %rdx
	je	.L9164
	cmpq	$2, %rdx
	jne	.L9166
	movl	121876(%rsi), %ecx
	movl	$1, %edx
	testl	%ecx, %ecx
	je	.L9168
	movl	32992(%rsi), %ecx
	testl	%ecx, %ecx
	je	.L9173
	imulq	$126432, %rax, %rdx
	movl	32996(%r11,%rdx), %r9d
	cmpq	%r9, %r8
	je	.L9175
	imulq	$31608, %rax, %rax
	subl	$1, %ecx
	leaq	33000(%r11,%rdx), %rdx
	addq	%rcx, %rax
	leaq	33000+hrdbf_wa_tab(%rip), %rcx
	leaq	(%rcx,%rax,4), %rcx
	jmp	.L9169
	.p2align 4,,10
.L9170:
	movl	(%rdx), %eax
	addq	$4, %rdx
	cmpq	%rax, %r8
	je	.L9175
.L9169:
	cmpq	%rcx, %rdx
	jne	.L9170
.L9173:
	xorl	%edx, %edx
.L9168:
	movq	$3, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L9150
	.p2align 4,,10
.L9159:
	imulq	$126432, %rax, %rax
	cmpq	%r8, 24(%r11,%rax)
	jne	.L9166
	cmpq	$1, %rdx
	je	.L9163
	.p2align 4,,10
.L9166:
	movq	$1, (%rbx)
	movq	$0, 8(%rbx)
.L9150:
	addq	$40, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L9163:
	movq	$3, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.L9150
	.p2align 4,,10
.L9187:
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
.L9188:
	movq	$0, (%rbx)
	movq	%r8, 8(%rbx)
	jmp	.L9150
	.p2align 4,,10
.L9162:
	cmpq	$7, %rdx
	jne	.L9166
	movzwl	34(%rsi), %edx
	leaq	-1(%r8), %rcx
	movzwl	32(%rsi), %eax
	imulq	%rdx, %rcx
	addq	%rax, %rcx
	addq	(%rsi), %rcx
	call	*%r9
	testq	%rax, %rax
	je	.L9189
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9150
	.p2align 4,,10
.L9164:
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
	jmp	.L9150
.L9175:
	movl	$1, %edx
	jmp	.L9168
.L9186:
	leaq	.LC350(%rip), %rcx
	call	hrdbf_app_fail
.L9189:
	leaq	.LC337(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC351:
	.ascii "hbc: DbInfo unsupported read-only selector\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_dbinfo
	.def	hrdbfw_app_dbinfo;	.scl	2;	.type	32;	.endef
hrdbfw_app_dbinfo:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	cmpq	$-1, %rdx
	movl	hrdbf_wa_cur(%rip), %eax
	je	.L9278
	cmpq	$-2, %rdx
	je	.L9279
	cmpq	$20, %rdx
	je	.L9198
	jle	.L9280
	cmpq	$31, %rdx
	jle	.L9281
	cmpq	$36, %rdx
	je	.L9198
	cmpq	$129, %rdx
	je	.L9198
	cmpq	$33, %rdx
	je	.L9198
.L9201:
	leaq	.LC351(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9279:
	imulq	$126432, %rax, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	leaq	.LC239(%rip), %rcx
	addq	%rdx, %rax
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	jne	.L9282
	.p2align 4,,10
.L9277:
	call	*%r8
	testq	%rax, %rax
	je	.L9197
.L9274:
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
.L9190:
	movq	%rbx, %rax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L9281:
	cmpq	$26, %rdx
	jge	.L9198
	cmpq	$22, %rdx
	jne	.L9201
	.p2align 4,,10
.L9198:
	imulq	$126432, %rax, %r10
	leaq	hrdbf_wa_tab(%rip), %rcx
	leaq	(%rcx,%r10), %r9
	cmpb	$0, 40(%r9)
	je	.L9212
	cmpq	$26, %rdx
	je	.L9205
	jle	.L9283
	cmpq	$30, %rdx
	je	.L9216
	jle	.L9284
	cmpq	$33, %rdx
	je	.L9221
	jle	.L9285
	cmpq	$36, %rdx
	je	.L9224
	cmpq	$129, %rdx
	jne	.L9212
	movl	34028(%r9), %r8d
	xorl	%edx, %edx
	testl	%r8d, %r8d
	jne	.L9229
	imulq	$126432, %rax, %rax
	xorl	%edx, %edx
	cmpl	$4, 34020(%rcx,%rax)
	setne	%dl
.L9229:
	movq	$3, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9283:
	cmpq	$7, %rdx
	je	.L9207
	jg	.L9208
	cmpq	$3, %rdx
	je	.L9209
	cmpq	$4, %rdx
	je	.L9210
	cmpq	$1, %rdx
	je	.L9286
.L9212:
	movq	$1, (%rbx)
.L9273:
	movq	$0, 8(%rbx)
	movq	%rbx, %rax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L9208:
	cmpq	$20, %rdx
	je	.L9213
	cmpq	$22, %rdx
	je	.L9214
	cmpq	$9, %rdx
	jne	.L9212
	leaq	.LC347(%rip), %rcx
	movl	$4, %edx
	call	*%r8
	testq	%rax, %rax
	jne	.L9274
.L9197:
	leaq	.LC337(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9284:
	cmpq	$28, %rdx
	je	.L9218
	jg	.L9287
	xorl	%eax, %eax
	cmpb	$0, 39(%r9)
	movq	$3, (%rbx)
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9285:
	cmpq	$31, %rdx
	jne	.L9212
	movl	32992(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9280:
	cmpq	$4, %rdx
	jg	.L9200
	cmpq	$3, %rdx
	jge	.L9198
	cmpq	$1, %rdx
	jne	.L9201
	jmp	.L9198
	.p2align 4,,10
.L9200:
	cmpq	$7, %rdx
	je	.L9198
	cmpq	$9, %rdx
	jne	.L9201
	jmp	.L9198
	.p2align 4,,10
.L9278:
	imulq	$126432, %rax, %r9
	xorl	%edx, %edx
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rcx, %r9
	cmpb	$0, 40(%r9)
	je	.L9192
	movq	126424(%r9), %rdx
.L9192:
	imulq	$126432, %rax, %rax
	leaq	122328(%rcx,%rax), %rcx
	jmp	.L9277
	.p2align 4,,10
.L9282:
	movl	119512(%rax), %eax
	leaq	.LC16(%rip), %rcx
	movl	$6, %edx
	testl	%eax, %eax
	leaq	.LC15(%rip), %rax
	cmove	%rax, %rcx
	jmp	.L9277
	.p2align 4,,10
.L9224:
	movl	121876(%r9), %r9d
	xorl	%eax, %eax
	movq	$3, (%rbx)
	testl	%r9d, %r9d
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9287:
	movl	119280(%r9), %r10d
	xorl	%eax, %eax
	movq	$3, (%rbx)
	testl	%r10d, %r10d
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9210:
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
	jne	.L9273
	movq	%r11, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9286:
	movq	$3, (%rbx)
	movq	$1, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9214:
	xorl	%eax, %eax
	xorl	%edx, %edx
	.p2align 4,,10
.L9228:
	cmpl	$1, 122160(%r9,%rax,4)
	sbbl	$-1, %edx
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9228
	movl	%edx, %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9209:
	movzwl	32(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9213:
	movl	34024(%r9), %r11d
	xorl	%eax, %eax
	movq	$3, (%rbx)
	testl	%r11d, %r11d
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9218:
	leaq	122328(%rcx,%r10), %rcx
	movq	126424(%r9), %rdx
	call	*%r8
	testq	%rax, %rax
	jne	.L9274
	jmp	.L9197
	.p2align 4,,10
.L9207:
	movzwl	34(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9205:
	xorl	%eax, %eax
	cmpb	$0, 38(%r9)
	movq	$3, (%rbx)
	setne	%al
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9216:
	movzwl	36(%r9), %eax
	movq	$0, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9190
	.p2align 4,,10
.L9221:
	leaq	121880(%rcx,%r10), %rcx
	movq	121944(%r9), %rdx
	jmp	.L9277
	.p2align 4,,15
	.globl	hrdbfw_app_bof
	.def	hrdbfw_app_bof;	.scl	2;	.type	32;	.endef
hrdbfw_app_bof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L9293
	movzbl	38(%rax), %eax
	ret
.L9293:
	leaq	.LC152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_eof
	.def	hrdbfw_app_eof;	.scl	2;	.type	32;	.endef
hrdbfw_app_eof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L9299
	movzbl	39(%rax), %eax
	ret
.L9299:
	leaq	.LC152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_deleted
	.def	hrdbfw_app_deleted;	.scl	2;	.type	32;	.endef
hrdbfw_app_deleted:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$126432, %rdx, %rax
	leaq	hrdbf_wa_tab(%rip), %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.L9307
	movq	24(%rdx), %rcx
	xorl	%eax, %eax
	movl	16(%rdx), %r8d
	cmpq	%r8, %rcx
	ja	.L9300
	movzwl	34(%rdx), %eax
	subq	$1, %rcx
	imulq	%rax, %rcx
	movzwl	32(%rdx), %eax
	addq	(%rdx), %rcx
	cmpb	$42, (%rcx,%rax)
	sete	%al
	movzbl	%al, %eax
.L9300:
	ret
.L9307:
	leaq	.LC152(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_codepage
	.def	hrdbfw_app_codepage;	.scl	2;	.type	32;	.endef
hrdbfw_app_codepage:
	movl	hrdbf_wa_cur(%rip), %r9d
	leaq	hrdbf_wa_tab(%rip), %r10
	imulq	$126432, %r9, %rax
	addq	%r10, %rax
	cmpb	$0, 40(%rax)
	je	.L9332
	movq	(%rax), %r8
	xorl	%edx, %edx
	testq	%r8, %r8
	je	.L9310
	cmpq	$31, 8(%rax)
	ja	.L9347
.L9310:
	cmpq	$-1, %rcx
	je	.L9348
	cmpq	$-2, %rcx
	je	.L9349
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9350
	testq	%rcx, %rcx
	je	.L9313
	cmpq	$437, %rcx
	setne	%r8b
	cmpq	$850, %rcx
	setne	%al
	testb	%al, %r8b
	je	.L9333
	cmpq	$1252, %rcx
	jne	.L9332
.L9333:
	testl	%edx, %edx
	je	.L9332
.L9313:
	imulq	$126432, %r9, %rax
	cmpl	%ecx, 121872(%r10,%rax)
	je	.L9315
	leaq	8704+hrdbf_wa_tab(%rip), %r8
	leaq	78336+hrdbf_wa_tab(%rip), %rdx
	addq	%rax, %r8
	addq	%rdx, %rax
.L9316:
	leaq	-8704(%r8), %rdx
	.p2align 4,,10
.L9320:
	movl	49648(%rdx), %r11d
	testl	%r11d, %r11d
	je	.L9318
	cmpq	$4, 49632(%rdx)
	je	.L9332
.L9318:
	movl	50192(%rdx), %r11d
	testl	%r11d, %r11d
	je	.L9319
	cmpq	$4, 50176(%rdx)
	je	.L9332
.L9319:
	addq	$1088, %rdx
	cmpq	%r8, %rdx
	jne	.L9320
	addq	$8704, %r8
	cmpq	%rax, %r8
	jne	.L9316
.L9315:
	imulq	$126432, %r9, %r9
	movq	%rcx, %rax
	movl	%ecx, 121872(%r10,%r9)
	ret
	.p2align 4,,10
.L9332:
	movq	$-1, %rax
	ret
	.p2align 4,,10
.L9348:
	movl	%edx, %eax
	ret
	.p2align 4,,10
.L9347:
	movzbl	29(%r8), %eax
	movl	$437, %edx
	cmpl	$1, %eax
	je	.L9310
	cmpl	$2, %eax
	movl	$850, %edx
	je	.L9310
	cmpl	$3, %eax
	movl	$1252, %edx
	movl	$0, %eax
	cmovne	%eax, %edx
	jmp	.L9310
	.p2align 4,,10
.L9349:
	imulq	$126432, %r9, %r9
	movl	121872(%r10,%r9), %eax
	ret
.L9350:
	leaq	.LC169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC352:
	.ascii "hbc: DBF codepage read failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_get
	.def	hrdbfw_app_get;	.scl	2;	.type	32;	.endef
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
	je	.L9352
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.L9352
	testq	%rdx, %rdx
	jle	.L9352
	movzwl	36(%rax), %ecx
	cmpq	%rdx, %rcx
	jge	.L9417
	.p2align 4,,10
.L9352:
	movq	%r14, %r8
	movq	%rbx, %rcx
	call	hrdbfw_app_get_ord
.L9351:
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
.L9417:
	imulq	$7902, %rsi, %rcx
	leaq	-1(%rdx), %r15
	leaq	4(%r15,%rcx), %rcx
	salq	$4, %rcx
	cmpb	$67, 11(%rdi,%rcx)
	jne	.L9352
	movl	16(%rax), %ecx
	cmpq	%rcx, 24(%rax)
	ja	.L9352
	cmpb	$0, 39(%rax)
	jne	.L9352
	cmpb	$0, 40(%rax)
	je	.L9353
	movq	(%rax), %rcx
	xorl	%r13d, %r13d
	testq	%rcx, %rcx
	je	.L9354
	cmpq	$31, 8(%rax)
	jbe	.L9354
	movzbl	29(%rcx), %eax
	cmpl	$1, %eax
	je	.L9376
	cmpl	$2, %eax
	je	.L9377
	cmpl	$3, %eax
	movl	$1252, %eax
	cmove	%eax, %r13d
.L9354:
	imulq	$126432, %rsi, %rcx
	leaq	32(%rsp), %r8
	addq	%rdi, %rcx
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L9353
	cmpb	$67, 32(%rsp)
	jne	.L9353
	cmpl	$437, %r13d
	je	.L9379
	cmpl	$850, %r13d
	je	.L9380
	leaq	hrdbf_cp1252(%rip), %r10
	cmpl	$1252, %r13d
	jne	.L9353
.L9355:
	leaq	hrdbf_cp437(%rip), %rcx
	cmpl	$437, %r12d
	je	.L9372
	cmpl	$850, %r12d
	je	.L9384
	leaq	hrdbf_cp1252(%rip), %rcx
	cmpl	$1252, %r12d
	jne	.L9353
.L9372:
	movq	40(%rsp), %r12
	movzbl	33(%rsp), %r11d
	testq	%r12, %r12
	jne	.L9386
	testq	%r11, %r11
	jne	.L9353
.L9386:
	xorl	%r9d, %r9d
.L9358:
	xorl	%r8d, %r8d
	testq	%r11, %r11
	jne	.L9365
	jmp	.L9367
	.p2align 4,,10
.L9360:
	movzwl	%dx, %r13d
.L9362:
	testl	%r9d, %r9d
	je	.L9364
	movb	%r13b, 112(%rsp,%r8)
.L9364:
	addq	$1, %r8
	cmpq	%r8, %r11
	je	.L9367
.L9365:
	movzbl	(%r12,%r8), %edx
	testb	%dl, %dl
	jns	.L9360
	movzwl	-256(%r10,%rdx,2), %edx
	cmpw	$-1, %dx
	je	.L9353
	cmpw	$127, %dx
	movl	$128, %eax
	jbe	.L9360
	.p2align 4,,10
.L9361:
	cmpw	-256(%rcx,%rax,2), %dx
	movl	%eax, %r13d
	je	.L9362
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.L9361
.L9353:
	leaq	.LC352(%rip), %rcx
	call	hrdbf_app_fail
.L9379:
	leaq	hrdbf_cp437(%rip), %r10
	jmp	.L9355
.L9380:
	leaq	hrdbf_cp850(%rip), %r10
	jmp	.L9355
.L9384:
	leaq	hrdbf_cp850(%rip), %rcx
	jmp	.L9372
.L9367:
	subl	$1, %r9d
	jne	.L9418
	imulq	$7902, %rsi, %rsi
	leaq	112(%rsp), %rcx
	leaq	4(%r15,%rsi), %rax
	salq	$4, %rax
	movzbl	12(%rdi,%rax), %edx
	call	*%r14
	testq	%rax, %rax
	je	.L9419
	movq	$4, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L9351
.L9377:
	movl	$850, %r13d
	jmp	.L9354
.L9376:
	movl	$437, %r13d
	jmp	.L9354
.L9419:
	leaq	.LC154(%rip), %rcx
	call	hrdbf_app_fail
.L9418:
	movl	$1, %r9d
	jmp	.L9358
	.p2align 4,,15
	.globl	hrdbfw_app_get_name
	.def	hrdbfw_app_get_name;	.scl	2;	.type	32;	.endef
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
	je	.L9421
	movzwl	36(%rdx), %esi
	testl	%esi, %esi
	je	.L9423
	imulq	$7902, %r10, %r10
	movq	%r9, %rdi
	xorl	%r12d, %r12d
	addq	$4, %r10
	salq	$4, %r10
	leaq	(%r10,%rcx), %rdx
	.p2align 4,,10
.L9433:
	xorl	%r10d, %r10d
	.p2align 4,,10
.L9424:
	cmpb	$0, (%rdx,%r10)
	je	.L9425
	addq	$1, %r10
	cmpq	$11, %r10
	jne	.L9424
.L9425:
	cmpq	%r10, %r8
	je	.L9444
.L9427:
	addl	$1, %r12d
	addq	$16, %rdx
	cmpl	%r12d, %esi
	jne	.L9433
.L9423:
	movq	%r8, %rdx
	movq	%rax, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
.L9444:
	testq	%r8, %r8
	je	.L9428
	xorl	%ecx, %ecx
	jmp	.L9432
	.p2align 4,,10
.L9445:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.L9428
.L9432:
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
	je	.L9445
	cmpq	%rcx, %r8
	jne	.L9427
.L9428:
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
.L9421:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC353:
	.ascii "hbc: DBF refresh unlock failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_refresh
	.def	hrdbfw_app_refresh;	.scl	2;	.type	32;	.endef
hrdbfw_app_refresh:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.L9464
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$126432, %rbx, %rax
	leaq	hrdbf_wa_tab(%rip), %rbx
	addq	%rax, %rbx
	cmpb	$0, 40(%rbx)
	je	.L9450
	cmpl	$1, 34020(%rbx)
	jle	.L9456
	movl	34024(%rbx), %eax
	testl	%eax, %eax
	jne	.L9456
	cmpl	$4, 121864(%rbx)
	je	.L9450
	movq	34040(%rbx), %rcx
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	call	hrdbf_guard_take.isra.28
	testl	%eax, %eax
	jne	.L9465
.L9450:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L9456:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L9465:
	movq	%rbx, %rcx
	call	hrdbf_file_refresh_locked
	testl	%eax, %eax
	movl	%eax, %esi
	je	.L9466
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	je	.L9453
.L9454:
	xorl	%eax, %eax
	testl	%esi, %esi
	sete	%al
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L9466:
	call	hrdbf_app_reload_production
	movq	34040(%rbx), %rcx
	call	hrdbfw_unlock_native
	testl	%eax, %eax
	je	.L9453
	call	hrdbf_app_sync_relation
	jmp	.L9454
.L9464:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L9453:
	leaq	.LC353(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_skip
	.def	hrdbfw_app_skip;	.scl	2;	.type	32;	.endef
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
	jne	.L9562
	movl	hrdbf_wa_cur(%rip), %ebx
	leaq	hrdbf_wa_tab(%rip), %rdi
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	cmpb	$0, 40(%rax)
	movl	119264(%rax), %esi
	je	.L9563
	movl	$0, 119280(%rax)
	testq	%rcx, %rcx
	movq	%rcx, %rbp
	je	.L9564
.L9470:
	call	hrdbf_app_view_active
	testl	%eax, %eax
	jne	.L9565
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L9566
	imulq	$1928, %rsi, %rdx
	imulq	$126432, %rbx, %rax
	addq	%rax, %rdx
	cmpq	$0, 34208(%rdi,%rdx)
	je	.L9498
	addq	%rdi, %rax
	movl	119284(%rax), %edx
	testl	%edx, %edx
	je	.L9498
	testq	%rbp, %rbp
	je	.L9471
	testq	%rbp, %rbp
	movb	$0, 38(%rax)
	movq	%rbp, %rdx
	jle	.L9500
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
.L9503:
	call	hrdbf_app_order_sync
.L9471:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_sync_relation
	.p2align 4,,10
.L9564:
	movl	121876(%rax), %r11d
	testl	%r11d, %r11d
	je	.L9470
	call	hrdbfw_app_refresh
	jmp	.L9471
	.p2align 4,,10
.L9498:
	testq	%rbp, %rbp
	je	.L9471
	imulq	$126432, %rbx, %rcx
	movq	%rbp, %rdx
	addq	%rdi, %rcx
	call	hrdbf_skip.part.40
	jmp	.L9471
	.p2align 4,,10
.L9500:
	movq	119272(%rax), %rdx
	movq	%rbp, %rcx
	negq	%rcx
	cmpq	%rdx, %rcx
	jbe	.L9504
	movq	$0, 119272(%rax)
	movb	$1, 38(%rax)
	jmp	.L9503
	.p2align 4,,10
.L9565:
	imulq	$126432, %rbx, %rdx
	leaq	(%rdi,%rdx), %rax
	movl	119284(%rax), %r10d
	testl	%r10d, %r10d
	je	.L9473
	imulq	$1928, %rsi, %rcx
	addq	%rcx, %rdx
	cmpq	$0, 34208(%rdi,%rdx)
	je	.L9473
	movl	119288(%rax), %r9d
	testl	%r9d, %r9d
	jne	.L9474
	xorl	%eax, %eax
	testq	%rbp, %rbp
	je	.L9471
.L9505:
	imulq	$126432, %rbx, %rdx
	imulq	$1928, %rsi, %rsi
	addq	%rdx, %rsi
	movl	34232(%rdi,%rsi), %r13d
	movq	119272(%rdi,%rdx), %rsi
.L9477:
	cmpq	%r13, %rsi
	movq	%rbp, %r12
	cmova	%r13, %rsi
	testq	%rbp, %rbp
	jle	.L9567
.L9480:
	cmpq	%rsi, %r13
	jbe	.L9482
	xorl	$1, %eax
	cmpb	$1, %al
	sbbq	$-1, %rsi
.L9482:
	cmpq	%rsi, %r13
	jbe	.L9485
	.p2align 4,,10
.L9484:
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L9483
	subq	$1, %r12
	je	.L9561
.L9483:
	addq	$1, %rsi
	cmpq	%rsi, %r13
	jne	.L9484
.L9485:
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	hrdbf_app_view_place
	jmp	.L9471
	.p2align 4,,10
.L9566:
	testq	%rbp, %rbp
	je	.L9471
	imulq	$126432, %rbx, %rax
	movq	%rbp, %r10
	addq	%rdi, %rax
	testq	%rbp, %rbp
	movb	$0, 38(%rax)
	jle	.L9488
	movl	16(%rax), %r11d
	movq	24(%rax), %rcx
	.p2align 4,,10
.L9508:
	cmpq	%rcx, %r11
	jnb	.L9489
	jmp	.L9568
	.p2align 4,,10
.L9570:
	movzwl	34(%rax), %edx
	movzwl	32(%rax), %r9d
	imulq	%rcx, %rdx
	movq	%r8, %rcx
	addq	(%rax), %rdx
	cmpb	$42, (%rdx,%r9)
	jne	.L9569
.L9489:
	leaq	1(%rcx), %r8
	cmpq	%r8, %r11
	jnb	.L9570
	imulq	$126432, %rbx, %rbx
	addq	%rbx, %rdi
	movq	%r8, 24(%rdi)
	movb	$1, 39(%rdi)
	jmp	.L9471
	.p2align 4,,10
.L9569:
	subq	$1, %r10
	movq	%r8, 24(%rax)
	jne	.L9508
	movb	$0, 39(%rax)
	jmp	.L9471
	.p2align 4,,10
.L9473:
	testq	%rbp, %rbp
	je	.L9471
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	movq	24(%rax), %rsi
	movl	16(%rax), %r13d
	testq	%rsi, %rsi
	jne	.L9478
	xorl	%eax, %eax
	testq	%rbp, %rbp
	movq	%rbp, %r12
	jg	.L9480
.L9479:
	imulq	$126432, %rbx, %rbx
	xorl	%ecx, %ecx
	call	hrdbf_app_view_edge
	movb	$1, 38(%rdi,%rbx)
	jmp	.L9471
	.p2align 4,,10
.L9474:
	testq	%rbp, %rbp
	movl	$1, %eax
	jne	.L9505
	jmp	.L9471
	.p2align 4,,10
.L9504:
	addq	%rbp, %rdx
	movq	%rdx, 119272(%rax)
	jmp	.L9503
	.p2align 4,,10
.L9478:
	subq	$1, %rsi
	xorl	%eax, %eax
	jmp	.L9477
	.p2align 4,,10
.L9488:
	movl	16(%rax), %edx
	negq	%rbp
	movq	%rax, %r8
	movq	24(%rax), %r9
	leal	1(%rdx), %ecx
	.p2align 4,,10
.L9506:
	cmpq	%r9, %rcx
	movq	%r9, %rax
	cmovbe	%rcx, %rax
	jmp	.L9495
	.p2align 4,,10
.L9492:
	movzwl	34(%r8), %r10d
	subq	$2, %rax
	imulq	%r10, %rax
	movzwl	32(%r8), %r10d
	addq	(%r8), %rax
	movq	%rax, %r11
	movq	%r9, %rax
	cmpb	$42, (%r11,%r10)
	jne	.L9571
.L9495:
	movq	%rax, %r9
	subq	$1, %r9
	jne	.L9492
	testq	%rdx, %rdx
	je	.L9510
	imulq	$126432, %rbx, %rax
	addq	%rdi, %rax
	movq	(%rax), %r8
	movzwl	32(%rax), %ecx
	movzwl	34(%rax), %eax
	cmpb	$42, (%r8,%rcx)
	jne	.L9510
	leaq	1(%rdx), %r9
	addq	%rax, %rcx
	movq	%rax, %r10
	addq	%r8, %rcx
	negq	%r10
	movl	$1, %r8d
.L9497:
	leaq	1(%r8), %r11
	cmpq	%r8, %rdx
	je	.L9493
	addq	%rax, %rcx
	movq	%r11, %r8
	cmpb	$42, (%rcx,%r10)
	je	.L9497
	movq	%r11, %r9
	.p2align 4,,10
.L9493:
	imulq	$126432, %rbx, %rbx
	movl	$1, %ecx
	leaq	32+hrdbf_wa_tab(%rip), %rax
	movq	%r9, 24(%rdi,%rbx)
	movw	%cx, 6(%rax,%rbx)
	jmp	.L9471
	.p2align 4,,10
.L9571:
	subq	$1, %rbp
	movq	%r9, 24(%r8)
	jne	.L9506
	movb	$0, 39(%r8)
	jmp	.L9471
	.p2align 4,,10
.L9567:
	negq	%rbp
	.p2align 4,,10
.L9560:
	testq	%rsi, %rsi
	je	.L9479
	subq	$1, %rsi
	movq	%rsi, %rcx
	call	hrdbf_app_view_visible
	testl	%eax, %eax
	je	.L9560
	subq	$1, %rbp
	jne	.L9560
.L9561:
	xorl	%edx, %edx
	movq	%rsi, %rcx
	call	hrdbf_app_view_place
	jmp	.L9471
	.p2align 4,,10
.L9510:
	movl	$1, %r9d
	jmp	.L9493
	.p2align 4,,10
.L9568:
	imulq	$126432, %rbx, %rbx
	movb	$1, 39(%rdi,%rbx)
	jmp	.L9471
.L9563:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L9562:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC354:
	.ascii "hbc: invalid DBEval scope\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_eval
	.def	hrdbfw_app_eval;	.scl	2;	.type	32;	.endef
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
	jne	.L9608
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r12
	movq	%rdx, %rdi
	imulq	$126432, %rax, %rdx
	cmpb	$0, 40(%r12,%rdx)
	je	.L9609
	cmpq	$-1, %r9
	movq	%rcx, %r13
	movq	%r9, %rbx
	setl	%cl
	cmpq	$-1, %rsi
	setl	%dl
	orb	%dl, %cl
	jne	.L9575
	testq	%r13, %r13
	je	.L9575
	movq	%r9, %rcx
	movq	%rsi, %rdx
	notq	%rcx
	notq	%rdx
	shrq	$63, %rcx
	shrq	$63, %rdx
	testb	%dl, %cl
	jne	.L9575
	testq	%rsi, %rsi
	je	.L9575
	testq	%r9, %r9
	je	.L9572
	testq	%rsi, %rsi
	movq	%r8, %rbp
	jns	.L9610
	movq	%r8, %rdx
	orq	136(%rsp), %rdx
	jne	.L9607
	cmpq	$-1, %r9
	jne	.L9607
	call	hrdbfw_app_top
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.L9607
	.p2align 4,,10
.L9585:
	testq	%rdi, %rdi
	je	.L9583
	movl	$1, %edx
	movq	%rdi, %rcx
	call	hrdbf_app_call_block
	testq	%rax, %rax
	je	.L9586
.L9583:
	movl	$2, %edx
	movq	%r13, %rcx
	call	hrdbf_app_call_block
	call	hrdbf_app_sync_relation
.L9586:
	testq	%rsi, %rsi
	jns	.L9572
	testq	%rbx, %rbx
	jle	.L9587
	subq	$1, %rbx
	je	.L9572
.L9587:
	movl	$1, %ecx
	call	hrdbfw_app_skip
	movl	hrdbf_wa_cur(%rip), %eax
.L9607:
	imulq	$126432, %rax, %rax
	cmpb	$0, 39(%r12,%rax)
	jne	.L9572
	testq	%rbp, %rbp
	je	.L9585
	movl	$1, %edx
	movq	%rbp, %rcx
	call	hrdbf_app_call_block
	testq	%rax, %rax
	jne	.L9585
.L9572:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
.L9610:
	movq	%rsi, %rcx
	call	hrdbfw_app_goto
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.L9607
.L9575:
	leaq	.LC354(%rip), %rcx
	call	hrdbf_app_fail
.L9609:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L9608:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_flock
	.def	hrdbfw_app_flock;	.scl	2;	.type	32;	.endef
hrdbfw_app_flock:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9625
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rbx
	imulq	$126432, %rcx, %rcx
	addq	%rbx, %rcx
	cmpb	$0, 40(%rcx)
	je	.L9626
	movl	34024(%rcx), %esi
	call	hrdbf_file_lock
	xorl	%edx, %edx
	testl	%eax, %eax
	je	.L9611
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	cmpl	$3, 34020(%rbx,%rax)
	jne	.L9616
	testl	%esi, %esi
	je	.L9627
.L9616:
	movl	$1, %edx
.L9611:
	addq	$40, %rsp
	movq	%rdx, %rax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L9627:
	call	hrdbf_app_reload_production
	movl	$1, %edx
	jmp	.L9611
.L9625:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L9626:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_rlock
	.def	hrdbfw_app_rlock;	.scl	2;	.type	32;	.endef
hrdbfw_app_rlock:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %ecx
	testl	%ecx, %ecx
	jne	.L9635
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$126432, %r8, %rdx
	addq	%rcx, %rdx
	cmpb	$0, 40(%rdx)
	je	.L9636
	cmpl	$3, 34020(%rdx)
	jne	.L9631
	cmpl	$1, 121864(%rdx)
	je	.L9637
.L9631:
	imulq	$126432, %r8, %r8
	addq	%r8, %rcx
	call	hrdbf_file_rlock
	cltq
.L9628:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.L9637:
	movl	34024(%rdx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L9631
	jmp	.L9628
.L9635:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L9636:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_rlock_at
	.def	hrdbfw_app_rlock_at;	.scl	2;	.type	32;	.endef
hrdbfw_app_rlock_at:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.L9646
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %r10, %r8
	addq	%r9, %r8
	cmpb	$0, 40(%r8)
	je	.L9647
	cmpl	$3, 34020(%r8)
	je	.L9648
.L9641:
	xorl	%eax, %eax
	testq	%rcx, %rcx
	jle	.L9638
	imulq	$126432, %r10, %r10
	movq	%rcx, %rdx
	addq	%r10, %r9
	movq	%r9, %rcx
	call	hrdbf_file_rlock_at
	cltq
.L9638:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.L9648:
	cmpl	$1, 121864(%r8)
	jne	.L9641
	movl	34024(%r8), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L9641
	jmp	.L9638
.L9646:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L9647:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC355:
	.ascii "hbc: DBF record unlock failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_runlock_at
	.def	hrdbfw_app_runlock_at;	.scl	2;	.type	32;	.endef
hrdbfw_app_runlock_at:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9657
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %r8
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.L9658
	testq	%rcx, %rcx
	jg	.L9659
.L9649:
	addq	$40, %rsp
	ret
	.p2align 4,,10
.L9659:
	movq	%rcx, %rdx
	movq	%rax, %rcx
	call	hrdbf_file_runlock_at
	testl	%eax, %eax
	je	.L9649
	leaq	.LC355(%rip), %rcx
	call	hrdbf_app_fail
.L9658:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L9657:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC356:
	.ascii "hbc: DBF lock list allocation failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_rlock_list
	.def	hrdbfw_app_rlock_list;	.scl	2;	.type	32;	.endef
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
	je	.L9669
	testl	%ebp, %ebp
	movq	%rax, %r8
	movq	%rbp, (%rax)
	leaq	8(%rax), %rax
	je	.L9662
	movl	hrdbf_wa_cur(%rip), %ecx
	leal	-1(%rbp), %r9d
	movq	%rax, %rdx
	salq	$4, %r9
	leaq	24(%r8,%r9), %r8
	imulq	$126432, %rcx, %rcx
	leaq	32996(%r12,%rcx), %rcx
	.p2align 4,,10
.L9663:
	movl	(%rcx), %esi
	movq	$9, (%rdx)
	addq	$16, %rdx
	addq	$4, %rcx
	movq	%rsi, -8(%rdx)
	cmpq	%r8, %rdx
	jne	.L9663
.L9662:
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
.L9669:
	leaq	.LC356(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC357:
	.ascii "hbc: DBF unlock failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_unlock
	.def	hrdbfw_app_unlock;	.scl	2;	.type	32;	.endef
hrdbfw_app_unlock:
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9675
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$126432, %rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.L9676
	call	hrdbf_file_unlock
	testl	%eax, %eax
	jne	.L9677
	addq	$40, %rsp
	ret
.L9675:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L9677:
	leaq	.LC357(%rip), %rcx
	call	hrdbf_app_fail
.L9676:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_unlock_all
	.def	hrdbfw_app_unlock_all;	.scl	2;	.type	32;	.endef
hrdbfw_app_unlock_all:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L9684
	leaq	hrdbf_wa_tab(%rip), %rbx
	leaq	1011456(%rbx), %rsi
	.p2align 4,,10
.L9681:
	movq	%rbx, %rcx
	call	hrdbf_file_unlock
	testl	%eax, %eax
	jne	.L9685
	addq	$126432, %rbx
	cmpq	%rsi, %rbx
	jne	.L9681
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.L9685:
	leaq	.LC357(%rip), %rcx
	call	hrdbf_app_fail
.L9684:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC358:
	.ascii "hbc: DBF field write requires a positioned record\12\0"
	.align 8
.LC359:
	.ascii "hbc: DBF field ordinal outside the open area\12\0"
	.align 8
.LC360:
	.ascii "hbc: HRVFP field is read-only\12\0"
	.align 8
.LC361:
	.ascii "hbc: DBF memo conversion allocation failed\12\0"
	.align 8
.LC362:
	.ascii "hbc: DBF memo codepage write failed\12\0"
	.align 8
.LC363:
	.ascii "hbc: DBF memo write requires a writable memo table open\12\0"
	.align 8
.LC364:
	.ascii "hbc: DBF memo write commit failed\12\0"
	.align 8
.LC365:
	.ascii "hbc: indexed or shared numeric field update exceeds stored precision\12\0"
	.align 8
.LC366:
	.ascii "hbc: DBF numeric NTX key cannot represent field update\12\0"
	.align 8
.LC367:
	.ascii "hbc: DBF field write type mismatch\12\0"
	.align 8
.LC368:
	.ascii "hbc: DBF field write encoding rejected\12\0"
	.align 8
.LC369:
	.ascii "hbc: DBF field write commit failed\12\0"
	.align 8
.LC370:
	.ascii "hbc: undefined CP1252 byte in Spanish key\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_fieldput
	.def	hrdbfw_app_fieldput;	.scl	2;	.type	32;	.endef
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
	jne	.L9687
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L10000
	cmpb	$0, 40(%r10)
	je	.L10001
	movl	119268(%r10), %eax
	testl	%eax, %eax
	jne	.L10002
.L9690:
	imulq	$126432, %r12, %rax
	addq	%rsi, %rax
	cmpb	$0, 39(%rax)
	jne	.L9691
	movq	24(%rax), %rdx
	testq	%rdx, %rdx
	je	.L9691
	movl	16(%rax), %ecx
	cmpq	%rcx, %rdx
	ja	.L9691
	testq	%rbx, %rbx
	jle	.L9693
	movzwl	36(%rax), %eax
	cmpq	%rbx, %rax
	movq	%rax, %rcx
	jl	.L9693
	imulq	$7902, %r12, %rax
	leaq	-1(%rbx), %rdi
	leaq	4(%rdi,%rax), %r14
	leaq	4(%rdi,%rax), %rax
	salq	$4, %r14
	salq	$4, %rax
	addq	%rsi, %r14
	cmpl	$4, %r9d
	movzbl	11(%rsi,%rax), %r8d
	je	.L10003
.L9695:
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
	je	.L9697
	jbe	.L10004
	cmpb	$77, %r8b
	je	.L9705
	ja	.L9706
	cmpb	$73, %r8b
	je	.L9707
	cmpb	$76, %r8b
	jne	.L9702
	cmpl	$3, %r9d
	je	.L10005
.L9750:
	cmpl	$1, %r9d
	je	.L10006
.L9702:
	leaq	.LC367(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L10004:
	cmpb	$66, %r8b
	je	.L9699
	jbe	.L10007
	cmpb	$67, %r8b
	je	.L9703
	cmpb	$68, %r8b
	jne	.L9702
	cmpl	$11, %r9d
	jne	.L9750
	movq	72(%rsp), %rcx
	movl	%r13d, %r8d
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_date
	movq	64(%rsp), %r10
	jmp	.L9739
	.p2align 4,,10
.L9706:
	cmpb	$78, %r8b
	je	.L9697
	cmpb	$84, %r8b
	jne	.L9702
.L9701:
	cmpl	$17, %r9d
	je	.L10008
	cmpl	$11, %r9d
	jne	.L9702
	xorl	%r8d, %r8d
	testl	%r13d, %r13d
	movl	%r13d, %r9d
	je	.L9748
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
	ja	.L9749
	subq	$1, %rcx
	addq	$1379, %r8
	movabsq	$737869762948382065, %rdx
	movq	%rcx, %r11
	shrq	$4, %r11
	movq	%r11, %rax
	mulq	%rdx
	imulq	$400, %rdx, %rax
	movq	%rdx, %r11
	subq	%rax, %rcx
.L9991:
	movabsq	$-3689348814741910323, %rdx
	movq	%r8, %rax
	mulq	%rdx
	movl	%r9d, %eax
	imulq	$146097, %r11, %r11
	shrq	$2, %rdx
	movq	%rdx, %r8
	movl	$1374389535, %edx
	mull	%edx
	movl	%edx, %eax
	movabsq	$2951479051793528259, %rdx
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
.L9748:
	movq	72(%rsp), %rcx
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_ts
	movq	64(%rsp), %r10
	jmp	.L9739
	.p2align 4,,10
.L10007:
	cmpb	$64, %r8b
	je	.L9701
	jmp	.L9702
	.p2align 4,,10
.L9687:
	movq	%r10, 64(%rsp)
	movl	%r9d, 72(%rsp)
	call	hrdbf_app_require_writable
	movq	64(%rsp), %r10
	movl	72(%rsp), %r9d
	jmp	.L9690
	.p2align 4,,10
.L10003:
	leal	-67(%r8), %eax
	cmpb	$11, %al
	ja	.L9696
	movl	$2627, %r9d
	btq	%rax, %r9
	jc	.L9695
.L9696:
	leaq	.LC360(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9703:
	leal	-2(%r9), %r15d
	andl	$-3, %r15d
	jne	.L9750
	movl	121872(%rax), %r9d
	movq	-8(%r13), %rdx
	testl	%r9d, %r9d
	jne	.L10009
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
	je	.L9734
	leaq	0(%r13,%rdx), %r9
	movq	%rcx, %r8
	subq	%r13, %r8
	.p2align 4,,10
.L9735:
	movzbl	0(%r13), %eax
	movb	%al, (%r8,%r13)
	addq	$1, %r13
	cmpq	%r13, %r9
	jne	.L9735
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	12(%rsi,%rax), %eax
.L9734:
	cmpq	%rax, %rdx
	jnb	.L9732
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %r8
	salq	$4, %r8
	addq	%rsi, %r8
	.p2align 4,,10
.L9736:
	movb	$32, (%rcx,%rdx)
	movzbl	12(%r8), %eax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.L9736
.L9732:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	11(%rsi,%rax), %eax
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.L9752
.L9800:
	imulq	$126432, %r12, %rax
	cmpl	$3, 34020(%rsi,%rax)
	je	.L9753
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119268(%rsi,%rax), %edx
	testl	%edx, %edx
	jne	.L9753
.L9801:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %r15
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	11(%rsi,%rax), %eax
	cmpb	$67, %al
	je	.L9836
	cmpb	$78, %al
	jne	.L9814
	movl	hrdbf_wa_cur(%rip), %edi
	xorl	%r13d, %r13d
	imulq	$126432, %rdi, %rdi
	addq	%rsi, %rdi
	movl	119268(%rdi), %eax
	testl	%eax, %eax
	je	.L9814
	leal	-1(%rbx), %r11d
	movq	%r15, 64(%rsp)
	movq	%rdi, %r15
	movq	%rbx, 16(%rbp)
	movl	%r11d, %ebx
	movq	%r10, 56(%rsp)
	jmp	.L9813
	.p2align 4,,10
.L9812:
	addl	$1, %r13d
	addq	$1928, %rdi
	cmpl	%r13d, 119268(%r15)
	jbe	.L9984
.L9813:
	cmpl	$7, 34336(%rdi)
	jne	.L9812
	movzwl	34238(%rdi), %eax
	cmpl	%ebx, %eax
	jne	.L9812
	movq	64(%rsp), %rax
	leaq	80(%rsp), %r8
	movq	%r14, %rcx
	salq	$4, %rax
	movzwl	14(%rsi,%rax), %edx
	addq	72(%rsp), %rdx
	call	nxnum_record
	testl	%eax, %eax
	jne	.L9812
	leaq	.LC366(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9707:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	12(%rsi,%rax), %eax
	cmpb	$8, %al
	je	.L10010
	cmpl	$12, %r9d
	je	.L10011
	testl	%r9d, %r9d
	je	.L9865
	cmpl	$9, %r9d
	je	.L9865
	cmpl	$5, %r9d
	jne	.L9702
	testq	%r15, %r15
	jns	.L9773
	movq	0(%r13), %r13
.L9773:
	cmpb	$4, %al
	jne	.L9702
	movq	72(%rsp), %rcx
	movq	%r13, %xmm2
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_int32_double.part.46
	movq	64(%rsp), %r10
	jmp	.L9739
	.p2align 4,,10
.L9699:
	cmpl	$12, %r9d
	je	.L10012
	testl	%r9d, %r9d
	je	.L9863
	cmpl	$9, %r9d
	je	.L9863
	cmpl	$5, %r9d
	jne	.L9702
	testq	%r15, %r15
	jns	.L9762
	movq	0(%r13), %r13
.L9762:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	cmpb	$8, 12(%rdx)
	jne	.L9702
	movzwl	14(%rdx), %edx
	xorl	%eax, %eax
	addq	72(%rsp), %rdx
.L9763:
	movq	%r13, %r15
	leal	0(,%rax,8), %ecx
	shrq	%cl, %r15
	movb	%r15b, (%rdx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9763
	jmp	.L9732
	.p2align 4,,10
.L9697:
	cmpl	$12, %r9d
	je	.L10013
	testl	%r9d, %r9d
	je	.L9862
	cmpl	$9, %r9d
	je	.L9862
	cmpl	$5, %r9d
	jne	.L9750
	testq	%r15, %r15
	jns	.L9744
	movq	0(%r13), %r13
.L9744:
	movq	72(%rsp), %rcx
	movq	%r13, %xmm2
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_number_double
	movq	64(%rsp), %r10
	jmp	.L9739
	.p2align 4,,10
.L9705:
	leal	-2(%r9), %edx
	andl	$-3, %edx
	movl	%edx, 64(%rsp)
	jne	.L9774
	movq	-8(%r13), %r11
	testq	%r11, %r11
	je	.L9996
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.L9779
	movq	(%rax), %rcx
	movl	%ebx, %edx
	sall	$5, %edx
	addl	$18, %edx
	testb	$4, (%rcx,%rdx)
	jne	.L9779
	movl	121872(%rax), %r15d
	testl	%r15d, %r15d
	je	.L9779
	cmpq	$1073741824, %r11
	ja	.L9781
	xorl	%ecx, %ecx
	movq	%r10, 40(%rsp)
	movl	$4, %r9d
	movq	%r11, %rdx
	movl	$12288, %r8d
	movq	%r11, 48(%rsp)
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, 56(%rsp)
	je	.L9781
	imulq	$126432, %r12, %rax
	addq	%rsi, %rax
	cmpb	$0, 40(%rax)
	je	.L9782
	movq	(%rax), %rdx
	testq	%rdx, %rdx
	je	.L9782
	cmpq	$31, 8(%rax)
	jbe	.L9782
	movzbl	29(%rdx), %eax
	movq	48(%rsp), %r11
	movq	40(%rsp), %r10
	cmpl	$1, %eax
	je	.L10014
	cmpl	$2, %eax
	je	.L10015
	cmpl	$3, %eax
	je	.L10016
.L9782:
	movq	56(%rsp), %rcx
	call	hrdbf_transfer_release.isra.61
	leaq	.LC362(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L9774:
	cmpl	$1, %r9d
	jne	.L9702
.L9996:
	movq	72(%rsp), %rcx
	xorl	%r8d, %r8d
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_memo_ptr
	movq	64(%rsp), %r10
	jmp	.L9739
.L10006:
	movq	72(%rsp), %rcx
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_blank
	movq	64(%rsp), %r10
	.p2align 4,,10
.L9739:
	testl	%eax, %eax
	je	.L9732
	cmpl	$3, %eax
	je	.L9702
	jmp	.L9715
	.p2align 4,,10
.L9753:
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
	je	.L9801
	leaq	.LC365(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L10018:
	addq	$1928, %rdx
	cmpq	%rbx, %rdx
	jne	.L9805
.L9984:
	movq	56(%rsp), %r10
	movq	16(%rbp), %rbx
.L9814:
	imulq	$126432, %r12, %r12
	movq	%r10, %rcx
	movq	24(%rsi,%r12), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L9825
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$126432, %rdi, %r11
	addq	%rsi, %r11
	movl	119268(%r11), %eax
	testl	%eax, %eax
	je	.L9820
	cmpl	$1, 36080(%r11)
	ja	.L9815
	leal	-1(%rax), %r12d
	imulq	$1928, %r12, %r12
	leal	-1(%rbx), %r13d
	addq	%r11, %r12
	.p2align 4,,10
.L9826:
	leaq	34208(%r11), %rcx
	movl	%ebx, %edx
	call	hrntx_filter_uses
	testl	%eax, %eax
	jne	.L9815
	cmpl	$8, 34336(%r11)
	jne	.L9816
	movl	34356(%r11), %r8d
	testl	%r8d, %r8d
	je	.L9817
	movzwl	34360(%r11), %eax
	cmpl	%eax, %r13d
	je	.L9815
	movq	%r11, %rdx
	xorl	%eax, %eax
	jmp	.L9818
	.p2align 4,,10
.L9819:
	movzwl	34366(%rdx), %ecx
	addq	$6, %rdx
	cmpl	%ecx, %r13d
	je	.L9815
.L9818:
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.L9819
.L9817:
	cmpq	%r11, %r12
	je	.L9820
	addq	$1928, %r11
	cmpl	$1, 36080(%r11)
	jbe	.L9826
	.p2align 4,,10
.L9815:
	call	hrdbf_app_rebuild_index
	movl	hrdbf_wa_cur(%rip), %edi
.L9820:
	imulq	$126432, %rdi, %rdi
	xorl	%eax, %eax
	addq	%rdi, %rsi
	.p2align 4,,10
.L9824:
	cmpl	%ebx, 122160(%rsi,%rax,4)
	je	.L10017
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9824
.L9686:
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
.L9816:
	movzwl	34238(%r11), %eax
	cmpl	%eax, %r13d
	jne	.L9817
	jmp	.L9815
	.p2align 4,,10
.L10017:
	call	hrdbf_app_sync_relation
	jmp	.L9686
.L10005:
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
	je	.L9800
.L9752:
	cmpb	$67, %al
	jne	.L9814
.L9836:
	imulq	$126432, %r12, %rax
	movq	(%rsi,%rax), %rax
	cmpb	$3, 29(%rax)
	jne	.L9814
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$126432, %rax, %rax
	movl	119268(%rsi,%rax), %ecx
	testl	%ecx, %ecx
	je	.L9814
	leal	-1(%rcx), %r8d
	movq	$-34208, %r13
	movq	%rbx, 16(%rbp)
	imulq	$1928, %r8, %r8
	subq	%rsi, %r13
	movq	%r10, 56(%rsp)
	leaq	36136+hrdbf_wa_tab(%rip), %rcx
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
.L9805:
	movl	1872(%rdx), %r8d
	leaq	0(%r13,%rdx), %rcx
	leaq	(%r15,%rcx), %r9
	movl	$1, %ecx
	leaq	208(%rdx), %rax
	testl	%r8d, %r8d
	cmovne	%r8, %rcx
	imulq	$208, %rcx, %rcx
	addq	%r9, %rcx
	jmp	.L9811
	.p2align 4,,10
.L9807:
	addq	$208, %rax
	cmpq	%rax, %rcx
	je	.L10018
.L9811:
	cmpl	$1, %r8d
	movq	%rdx, %r9
	cmova	%rax, %r9
	cmpl	$8, 128(%r9)
	jne	.L9807
	cmpl	$1, 148(%r9)
	jne	.L9807
	cmpb	$5, 156(%r9)
	jne	.L9807
	movzwl	30(%r9), %r9d
	cmpl	%edi, %r9d
	jne	.L9807
	movq	64(%rsp), %r11
	movzbl	12(%r11), %r10d
	movzwl	14(%r11), %r11d
	testq	%r10, %r10
	je	.L9807
	movq	72(%rsp), %r9
	movzbl	(%r9,%r11), %r9d
	cmpb	$-1, 512(%r14,%r9)
	je	.L9808
	movq	72(%rsp), %r9
	addq	%r11, %r10
	leaq	1(%r9,%r11), %r9
	movq	72(%rsp), %r11
	addq	%r10, %r11
	.p2align 4,,10
.L9809:
	cmpq	%r9, %r11
	je	.L9807
	movzbl	(%r9), %r10d
	addq	$1, %r9
	cmpb	$-1, 512(%r14,%r10)
	jne	.L9809
.L9808:
	leaq	.LC370(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L10011:
	cmpb	$4, %al
	movq	%r10, 64(%rsp)
	jne	.L9702
	movl	%r15d, %eax
	movzbl	%ah, %eax
	movl	%eax, %r9d
.L9995:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	call	hrdbf_write_int32_scaled.part.45
	movq	64(%rsp), %r10
	jmp	.L9739
.L10008:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_ts
	movq	64(%rsp), %r10
	jmp	.L9739
.L9863:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	cmpb	$8, 12(%rdx)
	jne	.L9702
	pxor	%xmm3, %xmm3
	cvtsi2sdq	%r13, %xmm3
	movzwl	14(%rdx), %r8d
	xorl	%eax, %eax
	addq	72(%rsp), %r8
	movq	%xmm3, %r13
.L9761:
	leal	0(,%rax,8), %ecx
	movq	%r13, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%r8,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9761
	jmp	.L9732
.L10009:
	cmpb	$0, 40(%rax)
	jne	.L10019
.L9715:
	leaq	.LC368(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
.L10012:
	movl	%r15d, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%r13, %xmm0
	movzbl	%ah, %edx
	leal	-1(%rdx), %eax
	testl	%edx, %edx
	je	.L9756
	movsd	.LC1(%rip), %xmm1
	.p2align 4,,10
.L9757:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	cmpl	$-1, %eax
	jne	.L9757
.L9756:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rcx
	salq	$4, %rcx
	addq	%rsi, %rcx
	cmpb	$8, 12(%rcx)
	jne	.L9702
	movzwl	14(%rcx), %r8d
	movq	%xmm0, %rdx
	xorl	%eax, %eax
	addq	72(%rsp), %r8
.L9758:
	movq	%rdx, %r15
	leal	0(,%rax,8), %ecx
	shrq	%cl, %r15
	movb	%r15b, (%r8,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L9758
	jmp	.L9732
.L10010:
	cmpl	$12, %r9d
	je	.L10020
	testl	%r9d, %r9d
	je	.L9864
	cmpl	$9, %r9d
	je	.L9864
	cmpl	$5, %r9d
	jne	.L9702
	testq	%r15, %r15
	jns	.L9769
	movq	0(%r13), %r13
.L9769:
	movq	72(%rsp), %rcx
	movq	%r13, %xmm2
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	call	hrdbf_write_int64_double.part.44
	movq	64(%rsp), %r10
	jmp	.L9739
	.p2align 4,,10
.L9779:
	movq	%r10, %rcx
	movq	%r11, %r8
	movq	%r13, %rdx
	movq	%r10, 64(%rsp)
	leaq	80(%rsp), %r9
	call	hrdbf_file_write_memo
	movq	64(%rsp), %r10
.L9777:
	cmpl	$6, %eax
	je	.L10021
	testl	%eax, %eax
	jne	.L10022
	movl	80(%rsp), %r8d
	movq	%r14, %rdx
	movq	%r10, 64(%rsp)
	movq	72(%rsp), %rcx
	call	hrdbf_write_memo_ptr
	movq	64(%rsp), %r10
	jmp	.L9739
.L9862:
	movq	%r10, 64(%rsp)
	xorl	%r9d, %r9d
.L9993:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	call	hrdbf_write_number_scaled
	movq	64(%rsp), %r10
	jmp	.L9739
.L9865:
	cmpb	$4, %al
	movq	%r10, 64(%rsp)
	jne	.L9702
	xorl	%r9d, %r9d
	jmp	.L9995
.L10013:
	movl	%r15d, %eax
	movq	%r10, 64(%rsp)
	movzbl	%ah, %eax
	movl	%eax, %r9d
	jmp	.L9993
.L9864:
	movq	%r10, 64(%rsp)
	xorl	%r9d, %r9d
.L9994:
	movq	72(%rsp), %rcx
	movq	%r13, %r8
	movq	%r14, %rdx
	call	hrdbf_write_int64_scaled.part.43
	movq	64(%rsp), %r10
	jmp	.L9739
.L10020:
	movl	%r15d, %eax
	movq	%r10, 64(%rsp)
	movzbl	%ah, %eax
	cmpl	$17, %eax
	movl	%eax, %r9d
	jbe	.L9994
	jmp	.L9715
.L10019:
	movq	(%rax), %r11
	xorl	%r8d, %r8d
	testq	%r11, %r11
	je	.L9712
	cmpq	$31, 8(%rax)
	movl	%r15d, %r8d
	jbe	.L9712
	movzbl	29(%r11), %eax
	movl	$437, %r8d
	cmpl	$1, %eax
	je	.L9712
	cmpl	$2, %eax
	movl	$850, %r8d
	je	.L9712
	cmpl	$3, %eax
	movl	$0, %r8d
	movl	$1252, %eax
	cmove	%eax, %r8d
.L9712:
	cmpl	%ecx, %ebx
	ja	.L9702
	imulq	$7902, %r12, %rax
	leal	-1(%rbx), %ecx
	leaq	4(%rcx,%rax), %rax
	salq	$4, %rax
	addq	%rsi, %rax
	cmpb	$67, 11(%rax)
	jne	.L9702
	movzbl	12(%rax), %eax
	cmpq	%rax, %rdx
	ja	.L9715
	cmpl	$437, %r9d
	je	.L9843
	cmpl	$850, %r9d
	je	.L9844
	leaq	hrdbf_cp1252(%rip), %r11
	cmpl	$1252, %r9d
	jne	.L9715
.L9716:
	leaq	hrdbf_cp437(%rip), %r9
	cmpl	$437, %r8d
	je	.L9833
	leaq	hrdbf_cp850(%rip), %r9
	cmpl	$850, %r8d
	je	.L9833
	cmpl	$1252, %r8d
	jne	.L9715
	leaq	hrdbf_cp1252(%rip), %r9
.L9833:
	testq	%r13, %r13
	jne	.L9861
	testq	%rdx, %rdx
	jne	.L9715
.L9861:
	leaq	0(%r13,%rdx), %rax
	movq	%rdi, 48(%rsp)
	movq	%rax, 64(%rsp)
	leaq	80(%rsp), %rax
	subq	%r13, %rax
	movq	%rax, 56(%rsp)
.L9719:
	testq	%rdx, %rdx
	movq	%r13, %rcx
	jne	.L9726
	jmp	.L9729
	.p2align 4,,10
.L9721:
	movzwl	%ax, %edi
.L9723:
	testl	%r15d, %r15d
	je	.L9725
	movq	56(%rsp), %rax
	movb	%dil, (%rax,%rcx)
.L9725:
	addq	$1, %rcx
	cmpq	%rcx, 64(%rsp)
	je	.L9729
.L9726:
	movzbl	(%rcx), %eax
	testb	%al, %al
	jns	.L9721
	movzwl	-256(%r11,%rax,2), %eax
	cmpw	$-1, %ax
	je	.L9715
	cmpw	$127, %ax
	movl	$128, %r8d
	ja	.L9722
	jmp	.L9721
	.p2align 4,,10
.L9724:
	addq	$1, %r8
	cmpq	$256, %r8
	je	.L9715
.L9722:
	cmpw	-256(%r9,%r8,2), %ax
	movl	%r8d, %edi
	jne	.L9724
	jmp	.L9723
.L9749:
	movq	%rcx, %r11
	subq	$457, %r8
	movabsq	$737869762948382065, %rdx
	shrq	$4, %r11
	movq	%r11, %rax
	mulq	%rdx
	imulq	$400, %rdx, %rax
	movq	%rdx, %r11
	subq	%rax, %rcx
	jmp	.L9991
.L9691:
	leaq	.LC358(%rip), %rcx
	call	hrdbf_app_fail
.L10002:
	leaq	.LC251(%rip), %rcx
	call	hrdbf_app_fail
.L10000:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
.L9729:
	subl	$1, %r15d
	jne	.L10023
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
	je	.L9831
.L9730:
	movzbl	(%r9,%rax), %r8d
	movb	%r8b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L9730
.L9831:
	imulq	$7902, %r12, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	addq	%rsi, %rax
	movzbl	12(%rax), %r8d
	cmpq	%r8, %rdx
	jnb	.L9732
.L9731:
	movb	$32, (%rcx,%rdx)
	movzbl	12(%rax), %r8d
	addq	$1, %rdx
	cmpq	%r8, %rdx
	jb	.L9731
	jmp	.L9732
.L10023:
	movl	$1, %r15d
	jmp	.L9719
.L9844:
	leaq	hrdbf_cp850(%rip), %r11
	jmp	.L9716
.L9843:
	leaq	hrdbf_cp437(%rip), %r11
	jmp	.L9716
.L10016:
	cmpl	$437, %r15d
	je	.L9855
	cmpl	$850, %r15d
	je	.L9856
	leaq	hrdbf_cp1252(%rip), %rcx
	cmpl	$1252, %r15d
	jne	.L9782
.L9787:
	leaq	hrdbf_cp1252(%rip), %r15
.L9786:
	testq	%r13, %r13
	je	.L9782
	leaq	0(%r13,%r11), %rax
	movq	%rax, 48(%rsp)
	movq	56(%rsp), %rax
	subq	%r13, %rax
	movq	%rax, 40(%rsp)
.L9788:
	movq	%r13, %r8
	jmp	.L9795
.L9790:
	movzwl	%dx, %r9d
.L9792:
	movl	64(%rsp), %eax
	testl	%eax, %eax
	je	.L9794
	movq	40(%rsp), %rax
	movb	%r9b, (%rax,%r8)
.L9794:
	addq	$1, %r8
	cmpq	48(%rsp), %r8
	je	.L10024
.L9795:
	movzbl	(%r8), %edx
	testb	%dl, %dl
	jns	.L9790
	movzwl	-256(%rcx,%rdx,2), %edx
	cmpw	$-1, %dx
	je	.L9782
	cmpw	$127, %dx
	movl	$128, %eax
	ja	.L9791
	jmp	.L9790
	.p2align 4,,10
.L9793:
	addq	$1, %rax
	cmpq	$256, %rax
	je	.L9782
.L9791:
	cmpw	-256(%r15,%rax,2), %dx
	movl	%eax, %r9d
	jne	.L9793
	jmp	.L9792
.L10024:
	cmpl	$1, 64(%rsp)
	jne	.L10025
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
	jmp	.L9777
.L9856:
	leaq	hrdbf_cp850(%rip), %rcx
	jmp	.L9787
.L10015:
	cmpl	$437, %r15d
	je	.L9852
	cmpl	$850, %r15d
	je	.L9853
	cmpl	$1252, %r15d
	jne	.L9782
	leaq	hrdbf_cp850(%rip), %r15
	leaq	hrdbf_cp1252(%rip), %rcx
	jmp	.L9786
.L10014:
	cmpl	$437, %r15d
	je	.L9849
	cmpl	$850, %r15d
	je	.L9850
	leaq	hrdbf_cp1252(%rip), %rcx
	cmpl	$1252, %r15d
	jne	.L9782
.L9784:
	leaq	hrdbf_cp437(%rip), %r15
	jmp	.L9786
.L9853:
	leaq	hrdbf_cp850(%rip), %r15
	movq	%r15, %rcx
	jmp	.L9786
.L9852:
	leaq	hrdbf_cp850(%rip), %r15
	leaq	hrdbf_cp437(%rip), %rcx
	jmp	.L9786
.L9855:
	leaq	hrdbf_cp437(%rip), %rcx
	jmp	.L9787
.L10025:
	movl	$1, 64(%rsp)
	jmp	.L9788
.L9850:
	leaq	hrdbf_cp850(%rip), %rcx
	jmp	.L9784
.L9849:
	leaq	hrdbf_cp437(%rip), %rcx
	jmp	.L9784
.L9825:
	leaq	.LC369(%rip), %rcx
	call	hrdbf_app_fail
.L9781:
	leaq	.LC361(%rip), %rcx
	call	hrdbf_app_fail
.L10022:
	leaq	.LC364(%rip), %rcx
	call	hrdbf_app_fail
.L10021:
	leaq	.LC363(%rip), %rcx
	call	hrdbf_app_fail
.L10001:
	leaq	.LC152(%rip), %rcx
	call	hrdbf_app_fail
.L9693:
	leaq	.LC359(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC371:
	.ascii "hbc: DBF delete commit failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_delete
	.def	hrdbfw_app_delete;	.scl	2;	.type	32;	.endef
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
	jbe	.L10035
.L10026:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L10035:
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
	jne	.L10036
	call	hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.L10026
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_rebuild_index
.L10036:
	leaq	.LC371(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC372:
	.ascii "hbc: DBF recall commit failed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_recall
	.def	hrdbfw_app_recall;	.scl	2;	.type	32;	.endef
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
	jbe	.L10046
.L10037:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
.L10046:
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
	jne	.L10047
	call	hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.L10037
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_rebuild_index
.L10047:
	leaq	.LC372(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_commit
	.def	hrdbfw_app_commit;	.scl	2;	.type	32;	.endef
hrdbfw_app_commit:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L10053
	movl	$1, %ecx
	jmp	hrdbf_app_commit_current
.L10053:
	leaq	.LC169(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_commit_all
	.def	hrdbfw_app_commit_all;	.scl	2;	.type	32;	.endef
hrdbfw_app_commit_all:
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	movl	hrdbf_wa_cur(%rip), %esi
	testl	%ebx, %ebx
	jne	.L10061
	.p2align 4,,10
.L10055:
	movl	%ebx, hrdbf_wa_cur(%rip)
	xorl	%ecx, %ecx
	addl	$1, %ebx
	call	hrdbf_app_commit_current
	cmpl	$8, %ebx
	jne	.L10055
	movl	%esi, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.L10061:
	leaq	.LC169(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC373:
	.ascii "hbc: DBF export failed and the incomplete new path could not be removed\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_copy_snapshot
	.def	hrdbfw_app_copy_snapshot;	.scl	2;	.type	32;	.endef
hrdbfw_app_copy_snapshot:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.L10127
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
	je	.L10065
	movq	32960(%rbx), %rax
	testq	%rax, %rax
	je	.L10065
	movl	121876(%rbx), %r12d
	testl	%r12d, %r12d
	jne	.L10065
	cmpb	$3, (%rax)
	movl	%r8d, %esi
	movq	%rdx, %r15
	movq	%rcx, %r14
	jne	.L10066
	movzbl	28(%rax), %eax
	testb	$-2, %al
	jne	.L10066
	cmpq	$0, 48(%rbx)
	je	.L10067
	.p2align 4,,10
.L10066:
	movq	%rbx, %rcx
	call	hrdbf_transfer_memo_profile
	testl	%eax, %eax
	je	.L10065
.L10067:
	leaq	-5(%r15), %rax
	cmpq	$254, %rax
	ja	.L10065
	cmpb	$46, -4(%r14,%r15)
	leaq	-4(%r15), %r11
	jne	.L10065
	movzbl	-3(%r14,%r15), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.L10065
	movzbl	-2(%r14,%r15), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.L10065
	movzbl	-1(%r14,%r15), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.L10065
	xorl	%eax, %eax
	.p2align 4,,10
.L10071:
	movzbl	(%r14,%rax), %edx
	testb	%dl, %dl
	je	.L10065
	movb	%dl, 64(%rsp,%rax)
	leaq	64(%rsp), %r10
	addq	$1, %rax
	cmpq	%rax, %r15
	jne	.L10071
	movb	$0, 64(%rsp,%r15)
	leaq	1120(%rsp), %r15
	movq	%r10, %rcx
	movq	%r15, %rdx
	movq	%r11, 40(%rsp)
	movq	%r10, 48(%rsp)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L10065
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
	jne	.L10065
	cmpw	$32, %cx
	jbe	.L10065
	addq	$1, %rax
	testl	%esi, %esi
	movq	48(%rsp), %r10
	movq	%rax, 56(%rsp)
	movq	40(%rsp), %r11
	je	.L10073
	leaq	1(%rcx), %rax
	movq	%rax, 56(%rsp)
.L10073:
	xorl	%ecx, %ecx
	movq	%r10, 40(%rsp)
	movl	$4, %r9d
	movl	$12288, %r8d
	movq	%r11, 48(%rsp)
	movq	56(%rsp), %rdx
	call	*__imp_VirtualAlloc(%rip)
	testq	%rax, %rax
	movq	%rax, %r14
	je	.L10065
	movq	56(%rsp), %r8
	movq	48(%rsp), %r11
	movq	40(%rsp), %r10
	subq	$1, %r8
	je	.L10074
	imulq	$126432, %rdi, %rcx
	xorl	%eax, %eax
	addq	%r13, %rcx
.L10075:
	movq	32960(%rcx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	%r8, %rax
	jne	.L10075
.L10074:
	testl	%esi, %esi
	je	.L10076
	movl	$0, 4(%r14)
.L10076:
	imulq	$126432, %rdi, %rdi
	movb	$0, 28(%r14)
	movb	$26, (%r14,%r8)
	cmpq	$0, 48(%r13,%rdi)
	je	.L10077
	leaq	608(%rsp), %rdx
	movl	$64, %ecx
	xorl	%eax, %eax
	movq	32976(%rbx), %r15
	movq	%rdx, %rdi
	movq	32984(%rbx), %rbx
	rep stosq
	leaq	336(%rsp), %r8
	jmp	.L10078
.L10091:
	movq	%rcx, %rax
.L10078:
	movzbl	(%r10,%rax), %ecx
	movb	%cl, (%r8,%rax)
	leaq	1(%rax), %rcx
	cmpq	%rcx, %r11
	ja	.L10091
	movb	$46, 336(%rsp,%rcx)
	leaq	2(%rax), %r9
	leaq	4(%rax), %r11
	leaq	5(%rax), %rcx
	addq	$3, %rax
	cmpb	$-11, (%r14)
	je	.L10128
	movb	$100, 336(%rsp,%r9)
	testl	%esi, %esi
	movb	$98, 336(%rsp,%rax)
	movb	$116, 336(%rsp,%r11)
	movb	$0, 336(%rsp,%rcx)
	je	.L10081
	movb	$1, 608(%rsp)
	movl	$512, %ebx
	movq	%rdx, %r15
	movb	$2, 613(%rsp)
.L10081:
	leaq	1648(%rsp), %rsi
	movq	%r10, %rcx
	movq	%r8, 48(%rsp)
	movq	%rsi, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L10087
	movq	48(%rsp), %r8
	leaq	2176(%rsp), %rdi
	movq	%rdi, %rdx
	movq	%r8, %rcx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L10087
	movl	%ebx, %r8d
	movq	%r15, %rdx
	movq	%rdi, %rcx
	call	hrdbfw_create_new
	cmpl	$1, %eax
	movl	%eax, %r12d
	je	.L10129
.L10087:
	xorl	%edx, %edx
	movl	$32768, %r8d
	movq	%r14, %rcx
	call	*__imp_VirtualFree(%rip)
	testl	%r12d, %r12d
	js	.L10130
.L10088:
	xorl	%eax, %eax
	subl	$1, %r12d
	sete	%al
	jmp	.L10062
	.p2align 4,,10
.L10065:
	xorl	%eax, %eax
.L10062:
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
.L10127:
	xorl	%eax, %eax
	ret
.L10077:
	movl	56(%rsp), %r8d
	movq	%r14, %rdx
	movq	%r15, %rcx
	call	hrdbfw_create_new
	movl	%eax, %r12d
	jmp	.L10087
.L10128:
	movb	$102, 336(%rsp,%r9)
	testl	%esi, %esi
	movb	$112, 336(%rsp,%rax)
	movb	$116, 336(%rsp,%r11)
	movb	$0, 336(%rsp,%rcx)
	je	.L10081
	movb	$8, 611(%rsp)
	movl	$512, %ebx
	movq	%rdx, %r15
	movb	$64, 615(%rsp)
	jmp	.L10081
.L10130:
	leaq	.LC373(%rip), %rcx
	call	hrdbf_app_write
	jmp	.L10088
.L10129:
	movl	56(%rsp), %r8d
	movq	%r14, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_create_new
	cmpl	$1, %eax
	movl	%eax, %r12d
	je	.L10087
	movq	%rdi, %rcx
	call	*__imp_DeleteFileW(%rip)
	testl	%eax, %eax
	movl	$-1, %eax
	cmove	%eax, %r12d
	jmp	.L10087
	.section .rdata,"dr"
	.align 8
.LC374:
	.ascii "hbc: COPY TO DELIMITED rejected (requires supported exclusive DBF view and new CSV/TXT path)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_export_csv
	.def	hrdbfw_app_export_csv;	.scl	2;	.type	32;	.endef
hrdbfw_app_export_csv:
	pushq	%rbx
	xorl	%r9d, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_export_text_impl
	testq	%rax, %rax
	jne	.L10131
	testl	%ebx, %ebx
	jne	.L10140
.L10131:
	addq	$48, %rsp
	popq	%rbx
	ret
.L10140:
	leaq	.LC374(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC375:
	.ascii "hbc: COPY TO SDF rejected (requires supported exclusive DBF view and new SDF/TXT path)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_export_sdf
	.def	hrdbfw_app_export_sdf;	.scl	2;	.type	32;	.endef
hrdbfw_app_export_sdf:
	pushq	%rbx
	movl	$1, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_export_text_impl
	testq	%rax, %rax
	jne	.L10141
	testl	%ebx, %ebx
	jne	.L10150
.L10141:
	addq	$48, %rsp
	popq	%rbx
	ret
.L10150:
	leaq	.LC375(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC376:
	.ascii "hbc: scoped COPY TO rejected (invalid fields, scope, path or view)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_export_text_scope
	.def	hrdbfw_app_export_text_scope;	.scl	2;	.type	32;	.endef
hrdbfw_app_export_text_scope:
	subq	$56, %rsp
	testq	%r8, %r8
	je	.L10152
	movq	%r8, 32(%rsp)
	movl	48(%r8), %r9d
	movl	$1, %r8d
	call	hrdbf_app_export_text_impl
	testq	%rax, %rax
	je	.L10152
	movl	$1, %eax
	addq	$56, %rsp
	ret
	.p2align 4,,10
.L10152:
	leaq	.LC376(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC377:
	.ascii "hbc: APPEND FROM rejected (requires compatible DBF with exclusive destination and maintained indexes)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_append_from
	.def	hrdbfw_app_append_from;	.scl	2;	.type	32;	.endef
hrdbfw_app_append_from:
	pushq	%rbx
	movl	%r8d, %ebx
	subq	$32, %rsp
	call	hrdbf_app_append_from_impl
	testq	%rax, %rax
	jne	.L10161
	testl	%ebx, %ebx
	jne	.L10170
.L10161:
	addq	$32, %rsp
	popq	%rbx
	ret
.L10170:
	leaq	.LC377(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC378:
	.ascii "hbc: APPEND FROM DELIMITED rejected (requires valid CSV/TXT and supported exclusive unindexed DBF)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_import_csv
	.def	hrdbfw_app_import_csv;	.scl	2;	.type	32;	.endef
hrdbfw_app_import_csv:
	pushq	%rbx
	xorl	%r9d, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_import_text_impl
	testq	%rax, %rax
	jne	.L10171
	testl	%ebx, %ebx
	jne	.L10180
.L10171:
	addq	$48, %rsp
	popq	%rbx
	ret
.L10180:
	leaq	.LC378(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC379:
	.ascii "hbc: APPEND FROM SDF rejected (requires valid SDF/TXT and supported exclusive unindexed DBF)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_import_sdf
	.def	hrdbfw_app_import_sdf;	.scl	2;	.type	32;	.endef
hrdbfw_app_import_sdf:
	pushq	%rbx
	movl	$1, %r9d
	movl	%r8d, %ebx
	subq	$48, %rsp
	movq	$0, 32(%rsp)
	call	hrdbf_app_import_text_impl
	testq	%rax, %rax
	jne	.L10181
	testl	%ebx, %ebx
	jne	.L10190
.L10181:
	addq	$48, %rsp
	popq	%rbx
	ret
.L10190:
	leaq	.LC379(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC380:
	.ascii "hbc: scoped APPEND FROM rejected (invalid fields, scope, input or destination)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_import_text_scope
	.def	hrdbfw_app_import_text_scope;	.scl	2;	.type	32;	.endef
hrdbfw_app_import_text_scope:
	subq	$56, %rsp
	testq	%r8, %r8
	je	.L10192
	movq	%r8, 32(%rsp)
	movl	48(%r8), %r9d
	movl	$1, %r8d
	call	hrdbf_app_import_text_impl
	testq	%rax, %rax
	je	.L10192
	movl	$1, %eax
	addq	$56, %rsp
	ret
	.p2align 4,,10
.L10192:
	leaq	.LC380(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC381:
	.ascii "hbc: SORT TO rejected (supported exclusive DBF view, field keys and new DBF path required)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_sort_to
	.def	hrdbfw_app_sort_to;	.scl	2;	.type	32;	.endef
hrdbfw_app_sort_to:
	subq	$56, %rsp
	movl	$0, 32(%rsp)
	call	hrdbf_sort_total_impl
	testq	%rax, %rax
	jne	.L10201
	movl	96(%rsp), %edx
	testl	%edx, %edx
	jne	.L10210
.L10201:
	addq	$56, %rsp
	ret
.L10210:
	leaq	.LC381(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC382:
	.ascii "hbc: TOTAL TO rejected (supported exclusive DBF view, key and numeric FIELDS, non-overflowing sum and new DBF path required)\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_total_to
	.def	hrdbfw_app_total_to;	.scl	2;	.type	32;	.endef
hrdbfw_app_total_to:
	subq	$56, %rsp
	movl	$1, 32(%rsp)
	call	hrdbf_sort_total_impl
	testq	%rax, %rax
	jne	.L10211
	movl	96(%rsp), %edx
	testl	%edx, %edx
	jne	.L10220
.L10211:
	addq	$56, %rsp
	ret
.L10220:
	leaq	.LC382(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_pack
	.def	hrdbfw_app_pack;	.scl	2;	.type	32;	.endef
hrdbfw_app_pack:
	xorl	%ecx, %ecx
	jmp	hrdbf_app_compact
	.p2align 4,,15
	.globl	hrdbfw_app_zap
	.def	hrdbfw_app_zap;	.scl	2;	.type	32;	.endef
hrdbfw_app_zap:
	movl	$1, %ecx
	jmp	hrdbf_app_compact
	.p2align 4,,15
	.globl	hrdbfw_app_reindex
	.def	hrdbfw_app_reindex;	.scl	2;	.type	32;	.endef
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
	.def	hrdbfw_app_set_name;	.scl	2;	.type	32;	.endef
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
	je	.L10226
	imulq	$7902, %rax, %rax
	xorl	%r12d, %r12d
	addq	$4, %rax
	salq	$4, %rax
	addq	%rax, %r8
	.p2align 4,,10
.L10236:
	xorl	%eax, %eax
	.p2align 4,,10
.L10227:
	cmpb	$0, (%r8,%rax)
	je	.L10228
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L10227
.L10228:
	cmpq	%rbp, %rax
	je	.L10249
.L10230:
	addl	$1, %r12d
	addq	$16, %r8
	cmpl	%r12d, %ecx
	jne	.L10236
.L10226:
	movq	%rbp, %rdx
	movq	%rdi, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
.L10249:
	testq	%rbp, %rbp
	je	.L10231
	xorl	%r11d, %r11d
	jmp	.L10235
	.p2align 4,,10
.L10250:
	addq	$1, %r11
	cmpq	%r11, %rbp
	je	.L10231
.L10235:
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
	je	.L10250
	cmpq	%r11, %rbp
	jne	.L10230
.L10231:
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
	.def	hrdbfw_app_append;	.scl	2;	.type	32;	.endef
hrdbfw_app_append:
	xorl	%ecx, %ecx
	jmp	hrdbf_app_append_impl
	.p2align 4,,15
	.globl	hrdbfw_app_try_append
	.def	hrdbfw_app_try_append;	.scl	2;	.type	32;	.endef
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
.LC383:
	.ascii "hbc: DBF scalar render rejected\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_render
	.def	hrdbfw_app_render;	.scl	2;	.type	32;	.endef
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
	jne	.L10257
	movq	56(%rsp), %rax
	leave
	ret
.L10257:
	leaq	.LC383(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC384:
	.ascii "hbc: DBF decimal numeric cannot enter I64 operation\12\0"
	.align 8
.LC385:
	.ascii "hbc: DBF scalar cannot enter I64 operation\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_integer
	.def	hrdbfw_app_integer;	.scl	2;	.type	32;	.endef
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
	je	.L10262
	testl	%eax, %eax
	jne	.L10263
	movq	56(%rsp), %rax
	leave
	ret
.L10262:
	leaq	.LC384(%rip), %rcx
	call	hrdbf_app_fail
.L10263:
	leaq	.LC385(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC386:
	.ascii "hbc: DBF scalar comparison is outside this increment\12\0"
	.text
	.p2align 4,,15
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
	jne	.L10267
	movslq	76(%rsp), %rax
	leave
	ret
.L10267:
	leaq	.LC386(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC387:
	.ascii "hbc: DBF invalid Date comparison\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_compare
	.def	hrdbfw_app_compare;	.scl	2;	.type	32;	.endef
hrdbfw_app_compare:
	pushq	%rbp
	movq	%rdx, %r11
	movq	%rsp, %rbp
	pushq	%rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	cmpb	$11, %cl
	jne	.L10269
	cmpb	$11, %r8b
	je	.L10276
.L10269:
	movq	%rcx, 48(%rsp)
	leaq	32(%rsp), %rdx
	movq	%r8, 32(%rsp)
	leaq	48(%rsp), %rcx
	leaq	72(%rsp), %r8
	movq	%r11, 56(%rsp)
	movq	%r9, 40(%rsp)
	call	hrv_compare
	testl	%eax, %eax
	jne	.L10277
	movq	72(%rsp), %rax
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
.L10276:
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
	jne	.L10271
	movq	%rbx, %rcx
	movq	%r8, 48(%rsp)
	movq	%r9, 56(%rsp)
	movq	%r9, 40(%rbp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L10271
	movq	40(%rbp), %r9
	xorl	%eax, %eax
	movq	$-1, %rdx
	movq	-8(%rbp), %rbx
	leave
	cmpq	%r9, %r11
	seta	%al
	cmovb	%rdx, %rax
	ret
.L10277:
	leaq	.LC386(%rip), %rcx
	call	hrdbf_app_fail
.L10271:
	leaq	.LC387(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC388:
	.ascii "hbc: DBF scalar Empty rejected\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_empty
	.def	hrdbfw_app_empty;	.scl	2;	.type	32;	.endef
hrdbfw_app_empty:
	movzbl	%cl, %eax
	leal	-2(%rax), %r8d
	andl	$-3, %r8d
	jne	.L10279
	movq	-8(%rdx), %rcx
	testq	%rcx, %rcx
	je	.L10288
	movzbl	(%rdx), %r9d
	xorl	%eax, %eax
	cmpb	$32, %r9b
	ja	.L10297
	movabsq	$4294977024, %r8
	btq	%r9, %r8
	jnc	.L10297
	leaq	1(%rdx), %rax
	addq	%rcx, %rdx
	.p2align 4,,10
.L10281:
	cmpq	%rdx, %rax
	je	.L10288
	movzbl	(%rax), %ecx
	cmpb	$32, %cl
	ja	.L10294
	addq	$1, %rax
	btq	%rcx, %r8
	jc	.L10281
.L10294:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
.L10279:
	cmpl	$8, %eax
	je	.L10300
	cmpl	$5, %eax
	je	.L10301
	cmpl	$7, %eax
	je	.L10294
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
	jne	.L10302
	movslq	60(%rsp), %rax
	leave
	ret
	.p2align 4,,10
.L10288:
	movl	$1, %eax
	ret
	.p2align 4,,10
.L10297:
	ret
	.p2align 4,,10
.L10300:
	testq	%rdx, %rdx
	movl	$1, %eax
	je	.L10297
	xorl	%eax, %eax
	cmpq	$0, -8(%rdx)
	sete	%al
	ret
	.p2align 4,,10
.L10301:
	testq	%rcx, %rcx
	js	.L10303
.L10286:
	movq	%rdx, %xmm0
	pxor	%xmm1, %xmm1
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	%xmm1, %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.L10303:
	movq	(%rdx), %rdx
	jmp	.L10286
.L10302:
	leaq	.LC388(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC389:
	.ascii "hbc: DBF arithmetic division by zero\12\0"
	.align 8
.LC390:
	.ascii "hbc: DBF arithmetic on a NIL or non-numeric operand\12\0"
.LC391:
	.ascii "hbc: DBF arithmetic rejected\12\0"
	.text
	.p2align 4,,15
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
	je	.L10309
	cmpl	$1, %eax
	je	.L10310
	testl	%eax, %eax
	jne	.L10311
	movdqa	64(%rsp), %xmm0
	movq	%rbx, %rax
	movups	%xmm0, (%rbx)
	movq	-8(%rbp), %rbx
	leave
	ret
.L10309:
	leaq	.LC389(%rip), %rcx
	call	hrdbf_app_fail
.L10311:
	leaq	.LC391(%rip), %rcx
	call	hrdbf_app_fail
.L10310:
	leaq	.LC390(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC392:
	.ascii "hbc: DBF-active dynamic scalar consumer is outside the admitted subset\12\0"
	.text
	.p2align 4,,15
	.globl	hrdbfw_app_unsupported
	.def	hrdbfw_app_unsupported;	.scl	2;	.type	32;	.endef
hrdbfw_app_unsupported:
	leaq	.LC392(%rip), %rcx
	subq	$40, %rsp
	call	hrdbf_app_fail
	.p2align 4,,15
	.globl	hrdbfw_app_fieldpos
	.def	hrdbfw_app_fieldpos;	.scl	2;	.type	32;	.endef
hrdbfw_app_fieldpos:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r9
	imulq	$126432, %rax, %r8
	addq	%r9, %r8
	cmpb	$0, 40(%r8)
	je	.L10328
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzwl	36(%r8), %edi
	testl	%edi, %edi
	je	.L10329
	imulq	$7902, %rax, %r11
	xorl	%ebp, %ebp
	addq	$4, %r11
	salq	$4, %r11
	addq	%r9, %r11
	.p2align 4,,10
.L10327:
	xorl	%eax, %eax
	.p2align 4,,10
.L10316:
	cmpb	$0, (%r11,%rax)
	je	.L10336
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L10316
	cmpq	$11, %rdx
	movq	%rdx, %rax
	je	.L10320
.L10319:
	addl	$1, %ebp
	addq	$16, %r11
	cmpl	%ebp, %edi
	jne	.L10327
.L10329:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
.L10336:
	cmpq	%rax, %rdx
	jne	.L10319
	testq	%rdx, %rdx
	je	.L10326
.L10320:
	xorl	%r10d, %r10d
	jmp	.L10321
	.p2align 4,,10
.L10325:
	addq	$1, %r10
	cmpq	%rax, %r10
	jnb	.L10322
.L10321:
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
	je	.L10325
.L10322:
	cmpq	%r10, %rax
	jne	.L10319
.L10326:
	movl	%ebp, %eax
	popq	%rbx
	addq	$1, %rax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
.L10328:
	movq	$-1, %rax
	ret
	.p2align 4,,15
	.globl	hrdbfw_app_metadata
	.def	hrdbfw_app_metadata;	.scl	2;	.type	32;	.endef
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
CSWTCH.1663:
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
days.1950:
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
days.1810:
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
.lcomm hrdbf_import_source,34208,32
.lcomm hrdbf_maintenance_view,32960,32
	.align 32
hrdbf_app_pre_field:
	.ascii "hbc: DBF field not found in the open area: \0"
hrdbf_app_vt_t:
	.byte	84
hrdbf_app_vt_n:
	.byte	78
.lcomm hrdbf_app_set_del,4,4
.lcomm hrdbf_app_stage_set,4,4
.lcomm hrdbf_app_stage_len,8,8
.lcomm hrdbf_app_stage,64,32
.lcomm hrdbf_neterr,4,4
.lcomm hrdbf_app_data_stem,2080,32
.lcomm hrdbf_app_struct_path,2080,32
.lcomm hrdbf_callback_mode,4,4
.lcomm hrdbf_default_cdx,4,4
.lcomm hrdbf_wa_cur,4,4
.lcomm hrdbf_wa_tab,1011456,32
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
.lcomm hrdbf_open_conflict,4,4
.lcomm hrdbfw_snapshot_conflict,4,4
.lcomm fsink_len,4,4
.lcomm fsink,160,32
.lcomm hrdbf_open_tmp,32960,32
	.align 8
.LC1:
	.long	0
	.long	1076101120
	.align 8
.LC19:
	.long	0
	.long	1138753536
	.align 8
.LC20:
	.long	0
	.long	-1008730112
	.align 8
.LC21:
	.long	0
	.long	1071644672
	.align 8
.LC22:
	.long	0
	.long	-1075838976
	.align 8
.LC23:
	.long	-4194304
	.long	1105199103
	.align 8
.LC24:
	.long	0
	.long	-1042284544
	.align 8
.LC61:
	.long	0
	.long	0
	.align 8
.LC62:
	.long	-798530048
	.long	1138748221
	.align 8
.LC63:
	.long	-798530048
	.long	-1008735427
	.align 8
.LC147:
	.long	-1
	.long	2146435071
	.align 8
.LC148:
	.long	-1
	.long	-1048577
	.align 8
.LC187:
	.long	0
	.long	1072693248
	.align 16
.LC188:
	.long	0
	.long	-2147483648
	.long	0
	.long	0
	.def	memset;	.scl	2;	.type	32;	.endef
