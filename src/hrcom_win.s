# Native x64 COM runtime: internal tagged stack ABI, Win64 system calls.
# No generated DLL, no C bridge, no external assembler.
.data
.align 8
hrcom_initialized: .quad 0
hrcom_error: .quad 0
hrcom_count: .quad 0
hrcom_created: .quad 0
hrcom_released: .quad 0
hrcom_active: .quad 0
hrcom_invokes: .quad 0
hrcom_full: .quad 0
hrcom_handle_base: .quad -9007199254740992
.bss
.align 8
hrcom_objects: .zero 32768
hrcom_ids: .zero 32768
hrcom_api_CoInitializeEx: .zero 8
hrcom_api_CoUninitialize: .zero 8
hrcom_api_CLSIDFromProgID: .zero 8
hrcom_api_CoCreateInstance: .zero 8
hrcom_api_SysAllocStringLen: .zero 8
hrcom_api_SysFreeString: .zero 8
hrcom_api_SysStringLen: .zero 8
hrcom_api_VariantClear: .zero 8
hrcom_api_VarR8FromDec: .zero 8
hrcom_api_VarR8FromCy: .zero 8
hrcom_api_VariantTimeToSystemTime: .zero 8
.section .rdata,"r"
.align 8
hrcom_iid: .byte 0,4,2,0,0,0,0,0,192,0,0,0,0,0,0,70
hrcom_null: .quad 0,0
hrcom_empty: .byte 0
hrcom_errtext: .asciz "COM HRESULT 0x"
hrcom_invalid: .asciz "Invalid COM handle (released or unknown)"
hrcom_hex: .ascii "0123456789ABCDEF"
hrcom_dll_ole32: .asciz "ole32.dll"
hrcom_name_CoInitializeEx: .asciz "CoInitializeEx"
hrcom_name_CoUninitialize: .asciz "CoUninitialize"
hrcom_name_CLSIDFromProgID: .asciz "CLSIDFromProgID"
hrcom_name_CoCreateInstance: .asciz "CoCreateInstance"
hrcom_dll_oleaut32: .asciz "oleaut32.dll"
hrcom_name_SysAllocStringLen: .asciz "SysAllocStringLen"
hrcom_name_SysFreeString: .asciz "SysFreeString"
hrcom_name_SysStringLen: .asciz "SysStringLen"
hrcom_name_VariantClear: .asciz "VariantClear"
hrcom_name_VarR8FromDec: .asciz "VarR8FromDec"
hrcom_name_VarR8FromCy: .asciz "VarR8FromCy"
hrcom_name_VariantTimeToSystemTime: .asciz "VariantTimeToSystemTime"

.text
# Initialize apartment once. Only system DLLs are loaded.
hrcom_init:
    push %rbp
    mov %rsp,%rbp
    sub $48,%rsp
    cmpq $1,hrcom_initialized(%rip)
    je .Lhrci_ok
    lea hrcom_dll_ole32(%rip),%rcx
    call LoadLibraryA
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,32(%rsp)
    mov 32(%rsp),%rcx
    lea hrcom_name_CoInitializeEx(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_CoInitializeEx(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_CoUninitialize(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_CoUninitialize(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_CLSIDFromProgID(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_CLSIDFromProgID(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_CoCreateInstance(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_CoCreateInstance(%rip)
    lea hrcom_dll_oleaut32(%rip),%rcx
    call LoadLibraryA
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,32(%rsp)
    mov 32(%rsp),%rcx
    lea hrcom_name_SysAllocStringLen(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_SysAllocStringLen(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_SysFreeString(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_SysFreeString(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_SysStringLen(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_SysStringLen(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_VariantClear(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_VariantClear(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_VariantTimeToSystemTime(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_VariantTimeToSystemTime(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_VarR8FromCy(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_VarR8FromCy(%rip)
    mov 32(%rsp),%rcx
    lea hrcom_name_VarR8FromDec(%rip),%rdx
    call GetProcAddress
    test %rax,%rax
    jz .Lhrci_missing
    mov %rax,hrcom_api_VarR8FromDec(%rip)

    xor %ecx,%ecx
    mov $2,%edx
    call *hrcom_api_CoInitializeEx(%rip)
    test %eax,%eax
    js .Lhrci_exit
    movq $1,hrcom_initialized(%rip)
.Lhrci_ok:
    xor %eax,%eax
    leave
    ret
.Lhrci_missing:
    mov $0x8007007f,%eax
.Lhrci_exit:
    leave
    ret

# tag/payload pair at rdi -> BSTR (UTF-8, length from owned string).
# Returns null on error. Win32 counts are signed 32 bit.
hrcom_bstr:
    push %rbp
    mov %rsp,%rbp
    sub $80,%rsp
    cmpq $4,(%rdi)
    jne .Lhrcb_bad
    mov 8(%rdi),%rax
    test %rax,%rax
    jz .Lhrcb_bad
    mov %rax,48(%rsp)
    mov -8(%rax),%r9
    cmp $2147483647,%r9
    ja .Lhrcb_bad
    mov %r9,56(%rsp)
    test %r9,%r9
    jz .Lhrcb_empty
    mov $65001,%ecx
    mov $8,%edx
    mov %rax,%r8
    movq $0,32(%rsp)
    movq $0,40(%rsp)
    call MultiByteToWideChar
    test %eax,%eax
    jle .Lhrcb_bad
    mov %eax,64(%rsp)
    xor %ecx,%ecx
    mov %eax,%edx
    call *hrcom_api_SysAllocStringLen(%rip)
    test %rax,%rax
    jz .Lhrcb_bad
    mov %rax,72(%rsp)
    mov $65001,%ecx
    mov $8,%edx
    mov 48(%rsp),%r8
    mov 56(%rsp),%r9
    mov %rax,32(%rsp)
    mov 64(%rsp),%eax
    mov %rax,40(%rsp)
    call MultiByteToWideChar
    test %eax,%eax
    jle .Lhrcb_free
    mov 72(%rsp),%rax
    leave
    ret
.Lhrcb_empty:
    xor %ecx,%ecx
    xor %edx,%edx
    call *hrcom_api_SysAllocStringLen(%rip)
    leave
    ret
.Lhrcb_free:
    mov 72(%rsp),%rcx
    call *hrcom_api_SysFreeString(%rip)
.Lhrcb_bad:
    xor %eax,%eax
    leave
    ret

# BSTR rcx -> owned Harbour UTF-8 pair, or NIL on failure.
hrcom_from_bstr:
    push %rbp
    mov %rsp,%rbp
    sub $112,%rsp
    mov %rcx,64(%rsp)
    test %rcx,%rcx
    jz .Lhrcfb_empty
    call *hrcom_api_SysStringLen(%rip)
    test %eax,%eax
    jz .Lhrcfb_empty
    js .Lhrcfb_bad
    mov %eax,72(%rsp)
    mov $65001,%ecx
    xor %edx,%edx
    mov 64(%rsp),%r8
    mov %eax,%r9d
    movq $0,32(%rsp)
    movq $0,40(%rsp)
    movq $0,48(%rsp)
    movq $0,56(%rsp)
    call WideCharToMultiByte
    test %eax,%eax
    jle .Lhrcfb_bad
    mov %eax,80(%rsp)
    mov %eax,%esi
    call hbc_stralloc
    mov %rax,88(%rsp)
    mov $65001,%ecx
    xor %edx,%edx
    mov 64(%rsp),%r8
    mov 72(%rsp),%r9d
    mov %rax,32(%rsp)
    mov 80(%rsp),%eax
    mov %rax,40(%rsp)
    movq $0,48(%rsp)
    movq $0,56(%rsp)
    call WideCharToMultiByte
    test %eax,%eax
    jle .Lhrcfb_free
    mov 88(%rsp),%rdx
    mov $4,%eax
    leave
    ret
.Lhrcfb_free:
    mov 88(%rsp),%rdi
    call hbc_freestr
.Lhrcfb_bad:
    mov $1,%eax
    xor %edx,%edx
    leave
    ret
.Lhrcfb_empty:
    xor %esi,%esi
    call hbc_stralloc
    mov %rax,%rdx
    mov $4,%eax
    leave
    ret

# Register an owned IDispatch pointer; reuse slots, never reuse IDs.
# Return numeric handle, or release the pointer on capacity exhaustion.
hrcom_register:
    push %rbp
    mov %rsp,%rbp
    sub $32,%rsp
    test %rdi,%rdi
    jz .Lhrcr_bad
    mov hrcom_count(%rip),%rax
    mov $4096,%r10
    lea hrcom_objects(%rip),%r11
.Lhrcr_scan:
    mov %rax,%rdx
    and $4095,%rdx
    cmpq $0,(%r11,%rdx,8)
    je .Lhrcr_found
    inc %rax
    dec %r10
    jnz .Lhrcr_scan
    jmp .Lhrcr_full
.Lhrcr_found:
    incq hrcom_created(%rip)
    incq hrcom_active(%rip)
    mov %rdi,(%r11,%rdx,8)
    lea hrcom_ids(%rip),%r11
    mov %rax,(%r11,%rdx,8)
    lea 1(%rax),%rdx
    mov %rdx,hrcom_count(%rip)
    add hrcom_handle_base(%rip),%rax
    mov %rax,%rdx
    xor %eax,%eax
    leave
    ret
.Lhrcr_full:
    incq hrcom_full(%rip)
    mov %rdi,%rcx
    mov (%rcx),%rax
    call *16(%rax)
.Lhrcr_bad:
    movl $0x8007000e,hrcom_error(%rip)
    mov $1,%eax
    xor %edx,%edx
    leave
    ret

# rdi -> pointer to live registry slot, or null. Validate numeric kind.
hrcom_slot:
    mov (%rdi),%rax
    cmp $0,%al
    je .Lhrcs_int
    cmp $9,%al
    jne .Lhrcs_bad
.Lhrcs_int:
    mov 8(%rdi),%rax
    sub hrcom_handle_base(%rip),%rax
    cmp hrcom_count(%rip),%rax
    jae .Lhrcs_bad
    mov %rax,%rdx
    and $4095,%rdx
    lea hrcom_ids(%rip),%r11
    cmp %rax,(%r11,%rdx,8)
    jne .Lhrcs_bad
    lea hrcom_objects(%rip),%r11
    lea (%r11,%rdx,8),%rax
    cmpq $0,(%rax)
    je .Lhrcs_bad
    ret
.Lhrcs_bad:
    xor %eax,%eax
    ret

# rdi -> cell, rsi -> zero VARIANTARG. Return HRESULT in eax.
hrcom_to_variant:
    push %rbp
    mov %rsp,%rbp
    sub $48,%rsp
    mov %rdi,32(%rsp)
    mov %rsi,40(%rsp)
    mov (%rdi),%rax
    mov 8(%rdi),%rdx
    cmp $0,%al
    je .Lhrct_int
    cmp $9,%al
    je .Lhrct_int
    cmp $1,%al
    je .Lhrct_ok
    cmp $3,%al
    je .Lhrct_bool
    cmp $4,%al
    je .Lhrct_string
    cmp $5,%al
    je .Lhrct_float
    jmp .Lhrct_bad
.Lhrct_int:
    call hrcom_slot
    test %rax,%rax
    jz .Lhrct_num
    mov (%rax),%rcx
    mov 40(%rsp),%rsi
    movw $9,(%rsi)
    mov %rcx,8(%rsi)
    mov (%rcx),%rax
    call *8(%rax)
    jmp .Lhrct_ok
.Lhrct_num:
    mov 32(%rsp),%rdi
    mov 8(%rdi),%rdx
    # Ordinary 32-bit values are VT_I4 for Automation servers.
    movslq %edx,%rax
    cmp %rax,%rdx
    jne .Lhrct_i8
    movw $3,(%rsi)
    mov %edx,8(%rsi)
    jmp .Lhrct_ok
.Lhrct_i8:
    movw $20,(%rsi)
    mov %rdx,8(%rsi)
    jmp .Lhrct_ok
.Lhrct_bool:
    movw $11,(%rsi)
    test %rdx,%rdx
    jz .Lhrct_ok
    movw $-1,8(%rsi)
    jmp .Lhrct_ok
.Lhrct_string:
    call hrcom_bstr
    test %rax,%rax
    jz .Lhrct_bad
    mov 40(%rsp),%rsi
    movw $8,(%rsi)
    mov %rax,8(%rsi)
    jmp .Lhrct_ok
.Lhrct_float:
    test %rax,%rax
    jns .Lhrct_float_bits
    mov (%rdx),%rdx
.Lhrct_float_bits:
    movw $5,(%rsi)
    mov %rdx,8(%rsi)
.Lhrct_ok:
    xor %eax,%eax
    leave
    ret
.Lhrct_bad:
    mov $0x80020005,%eax
    leave
    ret

# rdi -> VARIANT result; detach IDispatch when transferring its ref.
hrcom_from_variant:
    push %rbp
    mov %rsp,%rbp
    sub $64,%rsp
    mov %rdi,32(%rsp)
    movzwl (%rdi),%eax
    cmp $0,%eax
    je .Lhrcv_nil
    cmp $1,%eax
    je .Lhrcv_nil
    cmp $2,%eax
    je .Lhrcv_i2
    cmp $3,%eax
    je .Lhrcv_i4
    cmp $20,%eax
    je .Lhrcv_i8
    cmp $17,%eax
    je .Lhrcv_ui1
    cmp $18,%eax
    je .Lhrcv_ui2
    cmp $19,%eax
    je .Lhrcv_ui4
    cmp $22,%eax
    je .Lhrcv_i4
    cmp $23,%eax
    je .Lhrcv_ui4
    cmp $11,%eax
    je .Lhrcv_bool
    cmp $8,%eax
    je .Lhrcv_str
    cmp $9,%eax
    je .Lhrcv_dispatch
    cmp $6,%eax
    je .Lhrcv_currency
    cmp $7,%eax
    je .Lhrcv_date
    cmp $14,%eax
    je .Lhrcv_decimal
    cmp $5,%eax
    je .Lhrcv_double
    cmp $4,%eax
    je .Lhrcv_single
    movl $0x80020008,hrcom_error(%rip)
    jmp .Lhrcv_nil
.Lhrcv_i2:
    movzwl 8(%rdi),%edx
    shl $16,%edx
    sar $16,%edx
    movslq %edx,%rdx
    jmp .Lhrcv_int
.Lhrcv_i4:
    movslq 8(%rdi),%rdx
    jmp .Lhrcv_int
.Lhrcv_i8:
    mov 8(%rdi),%rdx
    jmp .Lhrcv_int
.Lhrcv_ui1:
    movzbl 8(%rdi),%edx
    jmp .Lhrcv_int
.Lhrcv_ui2:
    movzwl 8(%rdi),%edx
    jmp .Lhrcv_int
.Lhrcv_ui4:
    mov 8(%rdi),%edx
.Lhrcv_int:
    xor %eax,%eax
    leave
    ret
.Lhrcv_bool:
    xor %edx,%edx
    cmpw $0,8(%rdi)
    setne %dl
    mov $3,%eax
    leave
    ret
.Lhrcv_str:
    mov 8(%rdi),%rcx
    call hrcom_from_bstr
    cmp $1,%eax
    jne .Lhrcv_done
    movl $0x80020005,hrcom_error(%rip)
.Lhrcv_done:
    leave
    ret
.Lhrcv_dispatch:
    mov 8(%rdi),%rax
    movq $0,(%rdi)
    movq $0,8(%rdi)
    mov %rax,%rdi
    call hrcom_register
    leave
    ret
# VT_DATE -> Harbour date tag 11, packed YYYYMMDD (time component omitted).
.Lhrcv_date:
    movsd 8(%rdi),%xmm0
    lea 40(%rsp),%rdx
    call *hrcom_api_VariantTimeToSystemTime(%rip)
    test %eax,%eax
    jz .Lhrcv_date_bad
    movzwl 40(%rsp),%edx
    imul $10000,%edx,%edx
    movzwl 42(%rsp),%eax
    imul $100,%eax,%eax
    add %eax,%edx
    movzwl 46(%rsp),%eax
    add %eax,%edx
    mov $11,%eax
    leave
    ret
.Lhrcv_date_bad:
    mov $0x80020005,%eax
    jmp .Lhrcv_conversion_error
# CY is signed scaled int64. Automation converts it to the runtime's
# binary64 numeric representation, keeping four display decimals.
.Lhrcv_currency:
    mov 8(%rdi),%rcx
    lea 40(%rsp),%rdx
    call *hrcom_api_VarR8FromCy(%rip)
    test %eax,%eax
    js .Lhrcv_conversion_error
    mov $2097156,%esi
    mov 40(%rsp),%rdi
    call hbc_float_new
    leave
    ret
# DECIMAL overlays the VARIANT header. Its scale occupies byte 2.
# Use Automation's conversion instead of interpreting its 96-bit mantissa
# as an int64. Display scale is capped at 15 for binary64 precision.
.Lhrcv_decimal:
    movzbl 2(%rdi),%eax
    cmp $15,%eax
    jbe .Lhrcv_decimal_scale
    mov $15,%eax
.Lhrcv_decimal_scale:
    mov %eax,48(%rsp)
    mov %rdi,%rcx
    lea 40(%rsp),%rdx
    call *hrcom_api_VarR8FromDec(%rip)
    test %eax,%eax
    js .Lhrcv_conversion_error
    mov 48(%rsp),%esi
    or $2097152,%esi
    mov 40(%rsp),%rdi
    call hbc_float_new
    leave
    ret
.Lhrcv_conversion_error:
    mov %eax,hrcom_error(%rip)
    jmp .Lhrcv_nil
.Lhrcv_single:
    cvtss2sd 8(%rdi),%xmm0
    movq %xmm0,%rdi
    jmp .Lhrcv_make_float
.Lhrcv_double:
    mov 8(%rdi),%rdi
.Lhrcv_make_float:
    mov $655362,%esi
    call hbc_float_new
    leave
    ret
.Lhrcv_nil:
    mov $1,%eax
    xor %edx,%edx
    leave
    ret

# CreateObject. rax/tag, rdx/value; stack: argc then one tagged cell.
hbc_fn_hbccom_create:
    push %rbp
    mov %rsp,%rbp
    sub $112,%rsp
    movq $0,hrcom_error(%rip)
    call hrcom_init
    test %eax,%eax
    js .Lhrcreate_fail
    lea 32(%rbp),%rdi
    call hrcom_bstr
    test %rax,%rax
    jz .Lhrcreate_type
    mov %rax,64(%rsp)
    mov %rax,%rcx
    lea 72(%rsp),%rdx
    call *hrcom_api_CLSIDFromProgID(%rip)
    mov %eax,96(%rsp)
    mov 64(%rsp),%rcx
    call *hrcom_api_SysFreeString(%rip)
    mov 96(%rsp),%eax
    test %eax,%eax
    js .Lhrcreate_fail
    lea 72(%rsp),%rcx
    xor %edx,%edx
    mov $5,%r8d
    lea hrcom_iid(%rip),%r9
    lea 88(%rsp),%rax
    mov %rax,32(%rsp)
    movq $0,88(%rsp)
    call *hrcom_api_CoCreateInstance(%rip)
    test %eax,%eax
    js .Lhrcreate_fail
    mov 88(%rsp),%rdi
    call hrcom_register
    leave
    ret
.Lhrcreate_type:
    mov $0x80020005,%eax
.Lhrcreate_fail:
    mov %eax,hrcom_error(%rip)
    mov $1,%eax
    xor %edx,%edx
    leave
    ret

# Invoke: flags 3 accepts method/property get; explicit getter uses 2.
hbc_fn_hbccom_invoke:
    mov $3,%r10d
    jmp hrcom_invoke
hbc_fn_hbccom_get:
    mov $2,%r10d
    jmp hrcom_invoke
hbc_fn_hbccom_put:
    mov $4,%r10d
    jmp hrcom_invoke
# 1024-byte fixed frame, Win64 outgoing stack area [0,72).
# object 80, flags 88, argc 96, name 104, dispid 112,
# DISPPARAMS 120..143, result 144..167, return pair 168..183,
# converted count 184, loop index 192, named id 200, status 208,
# VARIANTARG[32] at 224..991.
hrcom_invoke:
    incq hrcom_invokes(%rip)
    push %rbp
    mov %rsp,%rbp
    sub $1024,%rsp
    mov %r10,88(%rsp)
    movq $0,hrcom_error(%rip)
    movq $0,184(%rsp)
    movq $0,144(%rsp)
    movq $0,152(%rsp)
    movq $0,160(%rsp)
    movq $1,168(%rsp)
    movq $0,176(%rsp)
    mov 16(%rbp),%rax
    cmp $2,%rax
    jb .Lhri_type
    cmp $34,%rax
    ja .Lhri_type
    mov %rax,96(%rsp)
    shl $4,%rax
    lea 16(%rbp,%rax),%rdi
    call hrcom_slot
    test %rax,%rax
    jz .Lhri_handle
    mov (%rax),%rax
    mov %rax,80(%rsp)
    mov 96(%rsp),%rax
    shl $4,%rax
    lea (%rbp,%rax),%rdi
    call hrcom_bstr
    test %rax,%rax
    jz .Lhri_type
    mov %rax,104(%rsp)
    mov 80(%rsp),%rcx
    lea hrcom_null(%rip),%rdx
    lea 104(%rsp),%r8
    mov $1,%r9d
    movq $0,32(%rsp)
    lea 112(%rsp),%rax
    mov %rax,40(%rsp)
    mov (%rcx),%rax
    call *40(%rax)
    mov %eax,208(%rsp)
    mov 104(%rsp),%rcx
    call *hrcom_api_SysFreeString(%rip)
    mov 208(%rsp),%eax
    test %eax,%eax
    js .Lhri_fail
    mov 96(%rsp),%rax
    sub $2,%rax
    mov %rax,96(%rsp)
    movq $0,192(%rsp)
.Lhri_convert:
    mov 192(%rsp),%rax
    cmp 96(%rsp),%rax
    jae .Lhri_call
    mov %rax,%r10
    shl $4,%rax
    lea 32(%rbp,%rax),%rdi
    imul $24,%r10,%r10
    lea 224(%rsp,%r10),%rsi
    movq $0,(%rsi)
    movq $0,8(%rsi)
    movq $0,16(%rsi)
    call hrcom_to_variant
    test %eax,%eax
    js .Lhri_fail
    incq 184(%rsp)
    incq 192(%rsp)
    jmp .Lhri_convert
.Lhri_call:
    lea 224(%rsp),%rax
    mov %rax,120(%rsp)
    movq $0,128(%rsp)
    mov 96(%rsp),%eax
    mov %eax,136(%rsp)
    movl $0,140(%rsp)
    cmpq $4,88(%rsp)
    jne .Lhri_call_ready
    movl $-3,200(%rsp)
    lea 200(%rsp),%rax
    mov %rax,128(%rsp)
    movl $1,140(%rsp)
.Lhri_call_ready:
    mov 80(%rsp),%rcx
    mov 112(%rsp),%edx
    lea hrcom_null(%rip),%r8
    xor %r9d,%r9d
    mov 88(%rsp),%rax
    mov %rax,32(%rsp)
    lea 120(%rsp),%rax
    mov %rax,40(%rsp)
    lea 144(%rsp),%rax
    mov %rax,48(%rsp)
    movq $0,56(%rsp)
    movq $0,64(%rsp)
    mov (%rcx),%rax
    call *48(%rax)
    test %eax,%eax
    js .Lhri_fail
    cmpq $4,88(%rsp)
    jne .Lhri_convert_result
    movq $3,168(%rsp)
    movq $1,176(%rsp)
    jmp .Lhri_cleanup
.Lhri_convert_result:
    lea 144(%rsp),%rdi
    call hrcom_from_variant
    mov %rax,168(%rsp)
    mov %rdx,176(%rsp)
    jmp .Lhri_cleanup
.Lhri_type:
    mov $0x80020005,%eax
    jmp .Lhri_fail
.Lhri_handle:
    mov $0x80070006,%eax
.Lhri_fail:
    mov %eax,hrcom_error(%rip)
.Lhri_cleanup:
    cmpq $1,hrcom_initialized(%rip)
    jne .Lhri_return
    lea 144(%rsp),%rcx
    call *hrcom_api_VariantClear(%rip)
.Lhri_clear_args:
    cmpq $0,184(%rsp)
    je .Lhri_return
    decq 184(%rsp)
    mov 184(%rsp),%rax
    imul $24,%rax,%rax
    lea 224(%rsp,%rax),%rcx
    call *hrcom_api_VariantClear(%rip)
    jmp .Lhri_clear_args
.Lhri_return:
    mov 168(%rsp),%rax
    mov 176(%rsp),%rdx
    leave
    ret

hbc_fn_hbccom_release:
    push %rbp
    mov %rsp,%rbp
    sub $32,%rsp
    movq $0,hrcom_error(%rip)
    lea 32(%rbp),%rdi
    call hrcom_slot
    test %rax,%rax
    jz .Lhrrel_invalid
    mov (%rax),%rcx
    movq $0,(%rax)
    incq hrcom_released(%rip)
    decq hrcom_active(%rip)
    mov (%rcx),%rax
    call *16(%rax)
    mov $3,%eax
    mov $1,%edx
    leave
    ret
.Lhrrel_invalid:
    movl $0x80070006,hrcom_error(%rip)
    mov $3,%eax
    xor %edx,%edx
    leave
    ret

hbc_fn_hbccom_clear:
    push %rbp
    mov %rsp,%rbp
    sub $32,%rsp
    movq $0,hrcom_error(%rip)
    call hrcom_release_all
    mov $3,%eax
    mov $1,%edx
    leave
    ret

hrcom_release_all:
    push %rbp
    mov %rsp,%rbp
    sub $48,%rsp
    movq $0,32(%rsp)
.Lhrall_loop:
    mov 32(%rsp),%rax
    cmp $4096,%rax
    jae .Lhrall_done
    lea hrcom_objects(%rip),%r11
    mov (%r11,%rax,8),%rcx
    movq $0,(%r11,%rax,8)
    incq 32(%rsp)
    test %rcx,%rcx
    jz .Lhrall_loop
    incq hrcom_released(%rip)
    decq hrcom_active(%rip)
    mov (%rcx),%rax
    call *16(%rax)
    jmp .Lhrall_loop
.Lhrall_done:
    leave
    ret

hbc_com_shutdown:
    push %rbp
    mov %rsp,%rbp
    sub $32,%rsp
    cmpq $1,hrcom_initialized(%rip)
    jne .Lhrshutdown_done
    call hrcom_release_all
    call *hrcom_api_CoUninitialize(%rip)
    movq $0,hrcom_initialized(%rip)
.Lhrshutdown_done:
    leave
    ret

hbc_fn_hbccom_error:
    push %rbp
    mov %rsp,%rbp
    sub $48,%rsp
    mov hrcom_error(%rip),%eax
    test %eax,%eax
    jz .Lhrerr_empty
    cmp $0x80070006,%eax
    je .Lhrerr_invalid
    mov %eax,32(%rsp)
    # use a fresh 22-byte buffer, copy prefix and hexadecimal HRESULT.
    mov $77,%esi
    call hbc_stralloc
    mov %rax,40(%rsp)
    lea hrcom_errtext(%rip),%rsi
    mov %rax,%rdi
    mov $14,%ecx
    rep movsb
    mov 32(%rsp),%r8d
    lea hrcom_hex(%rip),%r9
    mov $8,%ecx
.Lhrerr_hex:
    mov %r8d,%eax
    shr $28,%eax
    movzbl (%r9,%rax),%edx
    mov %dl,(%rdi)
    inc %rdi
    shl $4,%r8d
    dec %ecx
    jne .Lhrerr_hex
    movb $32,(%rdi)
    movb $67,1(%rdi)
    movb $61,2(%rdi)
    add $3,%rdi
    mov hrcom_created(%rip),%r8d
    mov $8,%ecx
.Lhrerr_created:
    mov %r8d,%eax
    shr $28,%eax
    movzbl (%r9,%rax),%edx
    mov %dl,(%rdi)
    inc %rdi
    shl $4,%r8d
    dec %ecx
    jne .Lhrerr_created
    movb $32,(%rdi)
    movb $82,1(%rdi)
    movb $61,2(%rdi)
    add $3,%rdi
    mov hrcom_released(%rip),%r8d
    mov $8,%ecx
.Lhrerr_released:
    mov %r8d,%eax
    shr $28,%eax
    movzbl (%r9,%rax),%edx
    mov %dl,(%rdi)
    inc %rdi
    shl $4,%r8d
    dec %ecx
    jne .Lhrerr_released
    movb $32,(%rdi)
    movb $65,1(%rdi)
    movb $61,2(%rdi)
    add $3,%rdi
    mov hrcom_active(%rip),%r8d
    mov $8,%ecx
.Lhrerr_active:
    mov %r8d,%eax
    shr $28,%eax
    movzbl (%r9,%rax),%edx
    mov %dl,(%rdi)
    inc %rdi
    shl $4,%r8d
    dec %ecx
    jne .Lhrerr_active
    movb $32,(%rdi)
    movb $73,1(%rdi)
    movb $61,2(%rdi)
    add $3,%rdi
    mov hrcom_invokes(%rip),%r8d
    mov $8,%ecx
.Lhrerr_invokes:
    mov %r8d,%eax
    shr $28,%eax
    movzbl (%r9,%rax),%edx
    mov %dl,(%rdi)
    inc %rdi
    shl $4,%r8d
    dec %ecx
    jne .Lhrerr_invokes
    movb $32,(%rdi)
    movb $70,1(%rdi)
    movb $61,2(%rdi)
    add $3,%rdi
    mov hrcom_full(%rip),%r8d
    mov $8,%ecx
.Lhrerr_full:
    mov %r8d,%eax
    shr $28,%eax
    movzbl (%r9,%rax),%edx
    mov %dl,(%rdi)
    inc %rdi
    shl $4,%r8d
    dec %ecx
    jne .Lhrerr_full
    mov 40(%rsp),%rdx
    mov $4,%eax
    leave
    ret
.Lhrerr_invalid:
    lea hrcom_invalid(%rip),%rdi
    mov $40,%esi
    jmp .Lhrerr_copy
.Lhrerr_empty:
    lea hrcom_empty(%rip),%rdi
    xor %esi,%esi
.Lhrerr_copy:
    call hbc_strcpy
    mov %rax,%rdx
    mov $4,%eax
    leave
    ret
