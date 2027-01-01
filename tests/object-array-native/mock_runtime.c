// Tests actual x86-64 hbc_aadd and hrobj allocation/reference routines.
// Only host allocation/free and unreachable helpers are replaced by stubs.
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct { uint64_t tag; void *value; } Cell;
typedef struct { Cell *data; uint64_t len; } Array;
typedef struct {
    void *name, *parent;
    uint32_t own_start, count, slots, padding;
    void *methods, *init, *template_cells, *free_list;
    uint64_t slab_remaining;
    void *slab_next;
} Desc;
typedef struct { Desc *desc; uint64_t refs; Cell fields[]; } Obj;
_Static_assert(sizeof(Desc)==80, "actual class descriptor layout");
_Static_assert(sizeof(Cell)==16 && sizeof(Array)==16, "array ABI");

// On Windows all C functions use the native Microsoft ABI. Assembly-only
// adapters translate to/from the HarbourRust internal RDI/RSI contract.
// HR_OARR_MSABI exercises those same adapters under Linux GCC.
#if defined(_WIN32) || defined(HR_OARR_MSABI)
# if defined(_WIN32)
#  define INTERNAL
# else
#  define INTERNAL __attribute__((ms_abi))
# endif
# define ALIGNED INTERNAL
# define hrobj_new hr_call_hrobj_new
# define hrobj_release hr_call_hrobj_release
# define hbc_oarr_append hr_call_hbc_oarr_append
# define hbc_oarr_get hr_call_hbc_oarr_get
# define hbc_oarr_clear hr_call_hbc_oarr_clear
# define hbc_alloc hr_mock_alloc
# define hbc_free hr_mock_free
# define hbc_freestr hr_mock_freestr
# define hbc_strcpy hr_mock_strcpy
# define hbc_float_clone hr_mock_float_clone
# define hbc_oom hr_mock_oom
#else
# define INTERNAL
# define ALIGNED __attribute__((force_align_arg_pointer))
#endif
extern Obj *INTERNAL hrobj_new(Desc *);
extern void INTERNAL hrobj_release(Obj *);
extern int INTERNAL hbc_oarr_append(Array *, Obj *);
extern Obj *INTERNAL hbc_oarr_get(Array *, int64_t);
extern void INTERNAL hbc_oarr_clear(Array *);

static struct { void *p; size_t n; } allocations[64];
static unsigned allocs, frees;
// The real Linux internal hbc_aadd call ABI differs from host C's stack
// assumptions. Align stack in allocator adapters, preserving registers.
void *ALIGNED hbc_alloc(size_t n) {
    void *p=calloc(1,n); assert(p&&n&&allocs<64);
    allocations[allocs].p=p; allocations[allocs++].n=n;
    return p;
}
void ALIGNED hbc_free(Cell *p, size_t elem_size) {
    assert(p && elem_size==16);
    void *base=(uint64_t *)p-1;
    uint64_t cap=((uint64_t *)p)[-1];
    assert(cap>=4 && cap<=64);
    for (unsigned i=0; i<allocs; ++i) {
        if (allocations[i].p==base) {
            assert(allocations[i].n==8+cap*elem_size);
            allocations[i].p=NULL; ++frees; free(base); return;
        }
    }
    assert(!"free missing, duplicate or invalid array allocation");
}
void ALIGNED hbc_freestr(void *p) {(void)p; assert(!"unexpected string free");}
void *ALIGNED hbc_strcpy(void *p, size_t n) {(void)p;(void)n;assert(!"unexpected string copy");return NULL;}
// Not reached by this scalar-DATA fixture. No cross-ABI struct return.
_Noreturn void ALIGNED hbc_float_clone(void) {assert(!"unexpected float clone");abort();}
_Noreturn void ALIGNED hbc_oom(void) {assert(!"unexpected oom");abort();}

int main(void) {
    Desc desc={.count=1};
    Obj *a=hrobj_new(&desc), *b=hrobj_new(&desc);
    assert(a && b && a!=b && a->refs==1 && b->refs==1);
    assert(a->desc==&desc && a->fields[0].tag==1);
    Array list={0};
    assert(!hbc_oarr_append(NULL,a));
    assert(!hbc_oarr_append(&list,NULL));
    assert(!hbc_oarr_get(NULL,1) && !hbc_oarr_get(&list,1));
    hbc_oarr_clear(NULL); hbc_oarr_clear(&list);
    assert(!list.data && !list.len);
    // Exercise real doubling allocation, with repeated object aliases.
    for (unsigned i=0;i<9;++i) {
        Obj *p=(i%2==0)?a:b;
        assert(hbc_oarr_append(&list,p));
        assert(list.len==i+1);
        assert(list.data[i].tag==13 && list.data[i].value==p);
        assert(((uint64_t *)list.data)[-1]>=list.len);
    }
    assert(a->refs==6 && b->refs==5);
    assert(frees==2); // 4 -> 8 -> 16
    Obj *ret=hbc_oarr_get(&list,3);
    assert(ret==a && a->refs==7);
    assert(!hbc_oarr_get(&list,0) && !hbc_oarr_get(&list,-1));
    assert(!hbc_oarr_get(&list,10) && !hbc_oarr_get(&list,INT64_MAX));
    assert(a->refs==7 && b->refs==5 && list.len==9);
    // Original aliases can disappear; array and acquired reference own
    // their copies. Final releases return actual objects to the slab list.
    hrobj_release(a); hrobj_release(b);
    assert(a->refs==6 && b->refs==4);
    hbc_oarr_clear(&list);
    assert(!list.data && !list.len && frees==3 && ret->refs==1);
    assert(desc.free_list==b);
    hbc_oarr_clear(&list); assert(frees==3);
    hrobj_release(ret); assert(desc.free_list==a);
    Obj *reused=hrobj_new(&desc);
    assert(reused==a && reused->refs==1 && reused->fields[0].tag==1);
    assert(hbc_oarr_append(&list,reused) && reused->refs==2);
    hbc_oarr_clear(&list); assert(reused->refs==1 && frees==4);
    // Repeated owner cycles: alias, acquire, clear, release.
    for (unsigned cycle=0;cycle<20;++cycle) {
        assert(reused->refs==1 && !list.data && !list.len);
        assert(hbc_oarr_append(&list,reused));
        assert(hbc_oarr_append(&list,reused) && reused->refs==3);
        ret=hbc_oarr_get(&list,2);
        assert(ret==reused && reused->refs==4);
        hbc_oarr_clear(&list); hbc_oarr_clear(&list);
        assert(reused->refs==2 && frees==5+cycle);
        hrobj_release(ret);
    }
    assert(reused->refs==1 && frees==24);
    hrobj_release(reused);
    // Legacy object runtime keeps slab and DATA template until process exit.
    // The host fixture owns those test allocations, not the array.
    unsigned outstanding=0;
    for (unsigned i=0;i<allocs;++i) {
        if (allocations[i].p) {++outstanding;free(allocations[i].p);}
    }
    assert(outstanding==2);
    puts("object-array A0: OK (growth, aliases, bounds, 20 clear cycles, ownership, slab reuse)");
}
