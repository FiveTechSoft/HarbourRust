/* Explicit area-aware conversion; raw codec and index keys remain unchanged. */
#ifndef HRDBF_CODEPAGE_AREA_H
#define HRDBF_CODEPAGE_AREA_H
#include "hrdbf.h"
#include "hrdbf_codepage.h"
static inline unsigned hrdbf_area_codepage(const hrdbf_area *a) {
 return a && a->open && a->bytes && a->size>=32 ? hrdbf_codepage_ldid(a->bytes[29]):0;
}
static inline hrdbf_error hrdbf_area_get_char_cp(const hrdbf_area *a,unsigned field,unsigned target,unsigned char *out,size_t capacity) {
 hrdbf_value v; hrdbf_error e; unsigned source=hrdbf_area_codepage(a);
 if(!a || !a->open) return HRDBF_CLOSED;
 e=hrdbf_get(a,field,&v); if(e) return e;
 if(v.type!='C') return HRDBF_TYPE;
 if(capacity<v.width || !out) return HRDBF_LIMIT;
 if(!hrdbf_cp_convert(v.text,out,v.width,source,target)) return HRDBF_DATA;
 return HRDBF_OK;
}
/* Prepare bytes for the existing writer; never mutate a record here. */
static inline hrdbf_error hrdbf_area_encode_char_cp(const hrdbf_area *a,unsigned field,unsigned source,const unsigned char *input,size_t n,unsigned char *out,size_t capacity) {
 unsigned target=hrdbf_area_codepage(a);
 if(!a || !a->open) return HRDBF_CLOSED;
 if(!field || field>a->nfields || a->fields[field-1].type!='C') return HRDBF_TYPE;
 if(n>a->fields[field-1].width || n>capacity) return HRDBF_LIMIT;
 return hrdbf_cp_convert(input,out,n,source,target)?HRDBF_OK:HRDBF_DATA;
}
#endif
