/* B12C: test the existing native ABI routines targeted by command lowering.
 * Setup creates two indexes; exercise opens readonly. The Python gate compares
 * all disk contents after exercise. Parser and lowering are tested separately. */
#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_alias_stage hrdbfw_app_alias_stage
#define hrdbf_app_createindex hrdbfw_app_createindex
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_order_clear hrdbfw_app_order_clear
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_ordsetfocus hrdbfw_app_ordsetfocus
#define hrdbf_app_ordname hrdbfw_app_ordname
#define hrdbf_app_ordnumber hrdbfw_app_ordnumber
#define hrdbf_app_ordmeta hrdbfw_app_ordmeta
#define hrdbf_app_ordscope hrdbfw_app_ordscope
#define hrdbf_app_ordkeycount hrdbfw_app_ordkeycount
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_bottom hrdbfw_app_bottom
#define hrdbf_app_recno hrdbfw_app_recno
#endif

#define S(s) (const unsigned char *)(s), sizeof(s)-1
typedef struct { uint64_t tag, payload; } cell;
typedef void *(*copyfn)(const void *, size_t);
enum { I64=0, NIL=1, BORROW=2, OWN=4 };

void hrdbf_app_open(const unsigned char *,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close_all(void);
void hrdbf_app_alias_stage(const unsigned char *,size_t);
void hrdbf_app_createindex(const unsigned char *,size_t,const unsigned char *,size_t);
uint64_t hrdbf_app_order_add(const unsigned char *,size_t);
void hrdbf_app_order_clear(void);
void hrdbf_app_ordselect(int64_t);
cell hrdbf_app_ordsetfocus(const unsigned char *,size_t,copyfn);
cell hrdbf_app_ordname(int64_t,copyfn);
uint64_t hrdbf_app_ordnumber(const unsigned char *,size_t);
cell hrdbf_app_ordmeta(int64_t,uint64_t,uint64_t,copyfn);
cell hrdbf_app_ordscope(int64_t,uint64_t,uint64_t,uint64_t,copyfn);
uint64_t hrdbf_app_ordkeycount(void);
void hrdbf_app_top(void);
void hrdbf_app_bottom(void);
uint64_t hrdbf_app_recno(void);

static void *cp(const void *p,size_t n){
 uint64_t *mem=malloc(sizeof *mem+n+1);
 unsigned char *dst;
 assert(mem);
 *mem=n;
 dst=(unsigned char *)(mem+1);
 if(n) memcpy(dst,p,n);
 dst[n]=0;
 return dst;
}
static void drop(cell c){
 if((c.tag&255)==OWN) free(((uint64_t *)(uintptr_t)c.payload)-1);
}
static void text(cell c,const char *s){
 assert((c.tag&255)==OWN && c.payload);
 assert(((const uint64_t *)(uintptr_t)c.payload)[-1]==strlen(s));
 assert(!memcmp((const void *)(uintptr_t)c.payload,s,strlen(s)));
 drop(c);
}
static void scope(int side,const char *s){
 if(s){
  void *p=cp(s,strlen(s));
  drop(hrdbf_app_ordscope(side,1,BORROW,(uint64_t)(uintptr_t)p,cp));
  free(((uint64_t *)p)-1);
 }else drop(hrdbf_app_ordscope(side,1,NIL,0,cp));
}
static void bound(int side,const char *s){
 cell c=hrdbf_app_ordscope(side,0,NIL,0,cp);
 if(s) text(c,s);
 else { assert((c.tag&255)==NIL); drop(c); }
}
static void view(const char *top,const char *bottom,uint64_t n){
 bound(0,top);
 bound(1,bottom);
 assert(hrdbf_app_ordkeycount()==n);
}
static void focus(const char *s){
 drop(hrdbf_app_ordsetfocus((const unsigned char *)s,strlen(s),cp));
 text(hrdbf_app_ordname(0,cp),s);
}
static void orders(uint64_t n){
 cell c=hrdbf_app_ordmeta(-3,NIL,0,cp); /* OrdCount() */
 assert(c.tag==I64 && c.payload==n);
}
static void open_work(int writable){
 hrdbf_app_alias_stage(S("WORK"));
 hrdbf_app_open(S("work.dbf"),1,0,writable);
}
static void setup(void){
 open_work(1);
 hrdbf_app_createindex(S("main.ntx"),S("KEY"));
 hrdbf_app_createindex(S("second.ntx"),S("KEY"));
 hrdbf_app_close_all();
}
static void exercise(void){
 open_work(0);
 /* SET INDEX TO main, (cSecond) */
 hrdbf_app_order_clear();
 assert(hrdbf_app_order_add(S("main")));
 assert(hrdbf_app_order_add(S("second.ntx")));
 orders(2);
 hrdbf_app_ordselect(2);
 text(hrdbf_app_ordname(0,cp),"SECOND");
 focus("MAIN");
 assert(hrdbf_app_ordnumber(NULL,0)==1);

 /* SET SCOPE TO "B", "D" */
 scope(0,"B"); scope(1,"D"); view("B","D",5);
 hrdbf_app_top(); assert(hrdbf_app_recno()==3);
 hrdbf_app_bottom(); assert(hrdbf_app_recno()==5);

 scope(1,"C"); view("B","C",4);
 scope(0,NULL); view(NULL,"C",6);
 scope(0,"B"); scope(1,"C"); view("B","C",4); /* omitted top */
 scope(0,"B"); scope(1,"B"); view("B","B",3); /* inclusive prefix */
 scope(1,NULL); view("B",NULL,6);

 focus("SECOND"); view(NULL,NULL,8);
 focus("MAIN"); view("B",NULL,6);
 scope(0,NULL); scope(1,NULL); view(NULL,NULL,8);
 hrdbf_app_ordselect(0); hrdbf_app_top();
 assert(hrdbf_app_ordnumber(NULL,0)==0 && hrdbf_app_recno()==1);

 hrdbf_app_order_clear();
 assert(hrdbf_app_order_add(S("main.ntx"))); orders(1);
 assert(hrdbf_app_order_add(S("second.ntx"))); orders(2); /* ADDITIVE */
 focus("SECOND");
 hrdbf_app_order_clear(); orders(0);
 hrdbf_app_close_all();
}
int main(int argc,char **argv){
 assert(argc==2);
 if(!strcmp(argv[1],"setup")) setup();
 else if(!strcmp(argv[1],"exercise")) exercise();
 else return 2;
 return 0;
}
