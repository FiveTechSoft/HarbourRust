/* Own MIT. MinGW GCC emits a ___chkstk_ms call at functions with stack
 * frames larger than one page (the 4 KiB app-path buffer); this is the
 * standard probe freestanding: RAX carries the frame bytes to verify and
 * the routine walks the guard pages downward from RSP, touching each one
 * in order (only the current guard page commits on touch, so the walk
 * must be strictly sequential from high to low; every touch is a write of
 * the first byte of a fresh page, safe because nothing below RSP is live).
 * RSP stays unchanged; the caller issues its own sub. One extra page is
 * probed as safety margin for the caller's own pushes. No libc, no CRT. */
#include "hrdbf_file.h"
void ___chkstk_ms(void);
void ___chkstk_ms(void){
  __asm__ volatile(
    "pushq %%rcx\n\t"
    "pushq %%rdx\n\t"
    "movq %%rsp, %%rcx\n\t"
    "subq %%rax, %%rcx\n\t"
    "subq $0x1000, %%rcx\n\t"
    "andq $-0x1000, %%rcx\n\t"
    "movq %%rcx, %%rdx\n\t"
    "leaq -1(%%rsp), %%rcx\n\t"
    "andq $-0x1000, %%rcx\n\t"
    "1:\n\t"
    "cmpq %%rdx, %%rcx\n\t"
    "jb 2f\n\t"
    "movl $0, (%%rcx)\n\t"
    "subq $0x1000, %%rcx\n\t"
    "jmp 1b\n\t"
    "2:\n\t"
    "popq %%rdx\n\t"
    "popq %%rcx"
    ::: "rcx", "rdx", "cc", "memory");
}
