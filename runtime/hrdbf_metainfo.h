/* Own MIT. Scalar DB information and compiler-owned array layout.
 * The native and optional Harbour adapters share the same row ABI. */
#ifndef HRDBF_METAINFO_H
#define HRDBF_METAINFO_H
typedef void*(__attribute__((sysv_abi)) *hrmeta_alloc)(size_t);
typedef void*(__attribute__((sysv_abi)) *hrmeta_copy)(const void*,size_t);
static int hrmeta_query(int64_t op){
 switch(op){
 case 1: case 3: case 4: case 7: case 9: case 20: case 22:
 case 26: case 27: case 28: case 29: case 30: case 31: case 33:
 case 36: case 129: return 1;
 default: return 0;
 }
}
static uint64_t*hrmeta_array(hrmeta_alloc alloc,size_t n){
 uint64_t*p;if(n>(SIZE_MAX-8)/16)return 0;
 p=alloc(8+n*16);if(!p)return 0;*p=n;return p+1;
}
/* DArr2: outer ptr/length pairs; child is a mixed scalar cell array.
 * DArrS uses owned string payloads with tag 2, unlike Dyn cells (tag 4). */
static int hrmeta_string(uint64_t*cell,uint64_t tag,hrmeta_copy copy,const void*p,size_t n){
 cell[0]=tag;cell[1]=(uint64_t)(uintptr_t)copy(p,n);return cell[1]!=0;
}
static int hrmeta_row(uint64_t*outer,hrmeta_alloc alloc,hrmeta_copy copy,
                      const void*name,size_t n,const void*type,size_t t,uint64_t width,uint64_t dec){
 uint64_t*row=hrmeta_array(alloc,4);
 if(!row)return 0;
 outer[0]=(uint64_t)(uintptr_t)row;outer[1]=4;
 if(!hrmeta_string(row,4,copy,name,n)||!hrmeta_string(row+2,4,copy,type,t))return 0;
 row[4]=9;row[5]=width;row[6]=9;row[7]=dec;return 1;
}
#endif
