/* B12B2 real native ABI, not a mock. All allocations use SysV callbacks. */
#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_alias_stage hrdbfw_app_alias_stage
#define hrdbf_app_select hrdbfw_app_select
#define hrdbf_app_used hrdbfw_app_used
#define hrdbf_app_dbstruct hrdbfw_app_dbstruct
#define hrdbf_app_dbinfo hrdbfw_app_dbinfo
#define hrdbf_app_rddlist hrdbfw_app_rddlist
#define hrdbf_app_filter hrdbfw_app_filter
#define hrdbf_app_filter_block hrdbfw_app_filter_block
#define hrdbf_app_filter_block_text hrdbfw_app_filter_block_text
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_rlock_at hrdbfw_app_rlock_at
#define hrdbf_app_unlock hrdbfw_app_unlock
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_bottom hrdbfw_app_bottom
#define hrdbf_app_skip hrdbfw_app_skip
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
#define SYS __attribute__((sysv_abi))
typedef struct{uint64_t tag,payload;} cell;
typedef void*(SYS *allocfn)(size_t);
typedef void*(SYS *copyfn)(const void*,size_t);
/* Scalar copy is ordinary C ABI for Windows; arrays use compiler SysV. */
typedef void*(*scalarcopy)(const void*,size_t);
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);void hrdbf_app_close_all(void);
void hrdbf_app_alias_stage(const unsigned char*,size_t);void hrdbf_app_select(int64_t);
uint64_t hrdbf_app_used(void);uint64_t hrdbf_app_recno(void);
uint64_t*hrdbf_app_dbstruct(allocfn,copyfn);
uint64_t*hrdbf_app_rddlist(int64_t,allocfn,copyfn);
cell hrdbf_app_dbinfo(int64_t,scalarcopy);
uint64_t hrdbf_app_filter(const unsigned char*,size_t);
uint64_t hrdbf_app_filter_block(uint64_t);
uint64_t hrdbf_app_filter_block_text(uint64_t,const unsigned char*,size_t);
uint64_t hrdbf_app_rlock_at(int64_t);uint64_t hrdbf_app_flock(void);
void hrdbf_app_unlock(void);void hrdbf_app_bottom(void);void hrdbf_app_skip(int64_t);
static size_t live;
static void* SYS alloc(size_t n){void*p=malloc(n);assert(p);live++;return p;}
static void* SYS cp(const void*p,size_t n){
 uint64_t*m=alloc(8+n+1);*m=n;if(n)memcpy(m+1,p,n);((char*)(m+1))[n]=0;return m+1;
}
static void* scalar_cp(const void*p,size_t n){return cp(p,n);}
static void drop(void*p){assert(live&&p);free((uint64_t*)p-1);live--;}
static void text(uint64_t pay,const char*s){const char*p=(const char*)(uintptr_t)pay;
 assert(p&&((const uint64_t*)p)[-1]==strlen(s)&&!memcmp(p,s,strlen(s)));
}
static void string(cell c,const char*s){assert(c.tag==4);text(c.payload,s);drop((void*)(uintptr_t)c.payload);}
static void value(cell c,uint64_t tag,uint64_t val){assert(c.tag==tag&&c.payload==val);}
static cell q(int64_t op){return hrdbf_app_dbinfo(op,scalar_cp);}
static void row(uint64_t*a,size_t i,const char*name,const char*typ,unsigned width,unsigned dec){
 uint64_t*r=(uint64_t*)(uintptr_t)a[i*2];assert(a[i*2+1]==4&&r[-1]==4);
 assert(r[0]==4&&r[2]==4&&r[4]==9&&r[6]==9);
 text(r[1],name);text(r[3],typ);assert(r[5]==width&&r[7]==dec);
}
static void free_rows(uint64_t*a){
 size_t i,n=a[-1];for(i=0;i<n;i++){uint64_t*r=(uint64_t*)(uintptr_t)a[i*2];
 drop((void*)(uintptr_t)r[1]);drop((void*)(uintptr_t)r[3]);drop(r);}drop(a);
}
static void list(int kind,size_t n){
 uint64_t*a=hrdbf_app_rddlist(kind,alloc,cp);assert(a[-1]==n);
 if(n){assert(a[0]==2&&a[2]==2);text(a[1],"DBFNTX");text(a[3],"DBFCDX");drop((void*)(uintptr_t)a[1]);drop((void*)(uintptr_t)a[3]);}
 drop(a);
}
static uint64_t SYS yes(void){return 1;}
int main(int argc,char**argv){
 uint64_t*a,*b,rec;cell saved;char*filter;
 if(argc>1){hrdbf_app_open(S("meta.dbf"),1,0,0);
  if(!strcmp(argv[1],"invalid"))(void)q(130);else (void)hrdbf_app_rddlist(3,alloc,cp);
  return 2;}
 list(-1,2);list(0,2);list(1,2);list(2,0);
 a=hrdbf_app_dbstruct(alloc,cp);assert(a[-1]==0);free_rows(a);
 string(q(-1),"");string(q(-2),"");value(q(1),1,0);
 hrdbf_app_alias_stage(S("META"));hrdbf_app_open(S("meta.dbf"),1,0,3);
 string(q(-2),"DBFNTX");value(q(1),3,1);value(q(3),0,129);
 value(q(4),11,20261228);value(q(7),0,9);string(q(9),".dbf");
 value(q(20),3,0);value(q(22),0,0);value(q(26),3,0);value(q(27),3,0);
 value(q(29),3,0);value(q(30),0,3);value(q(31),0,0);string(q(33),"META");
 value(q(36),3,1);value(q(129),3,0);
 a=hrdbf_app_dbstruct(alloc,cp);assert(a[-1]==3);
 row(a,0,"KEY","C",2,0);row(a,1,"NUM","N",5,0);row(a,2,"ACTIVE","L",1,0);
 assert(hrdbf_app_rlock_at(1));value(q(31),0,1);hrdbf_app_unlock();value(q(31),0,0);
 assert(hrdbf_app_flock());value(q(20),3,1);hrdbf_app_unlock();value(q(20),3,0);
 rec=hrdbf_app_recno();
 filter=malloc(7);assert(filter);memcpy(filter,"ACTIVE",7);
 assert(hrdbf_app_filter((const unsigned char*)filter,6));memset(filter,'?',6);free(filter);
 string(q(-1),"ACTIVE");string(q(28),"ACTIVE");assert(hrdbf_app_recno()==rec);
 saved=q(-1);
 assert(hrdbf_app_filter_block_text((uint64_t)(uintptr_t)yes,S("predicate()")));
 string(q(-1),"predicate()");assert(hrdbf_app_filter_block((uint64_t)(uintptr_t)yes));string(q(-1),"");
 assert(hrdbf_app_filter(S("ACTIVE")));
 hrdbf_app_alias_stage(S("OTHER"));hrdbf_app_open(S("other.dbf"),1,1,0);
 string(q(-2),"DBFCDX");string(q(-1),"");value(q(129),3,1);
 b=hrdbf_app_dbstruct(alloc,cp);assert(b[-1]==2);row(b,0,"AMOUNT","N",10,2);row(b,1,"DAY","D",8,0);
 hrdbf_app_select(1);string(q(-1),"ACTIVE");assert(hrdbf_app_filter(0,0));string(q(28),"");
 hrdbf_app_bottom();hrdbf_app_skip(1);value(q(27),3,1);
 hrdbf_app_close_all();string(saved,"ACTIVE");row(a,0,"KEY","C",2,0);row(b,1,"DAY","D",8,0);
 free_rows(a);free_rows(b);assert(!live);return 0;
}
