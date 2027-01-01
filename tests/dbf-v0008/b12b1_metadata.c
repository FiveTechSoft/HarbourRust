/* B12B1 native metadata gate using synthetic DBF fixtures. */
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
#define hrdbf_app_selected hrdbfw_app_selected
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_bottom hrdbfw_app_bottom
#define hrdbf_app_skip hrdbfw_app_skip
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_eof hrdbfw_app_eof
#define hrdbf_app_bof hrdbfw_app_bof
#define hrdbf_app_found hrdbfw_app_found
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_indexon_opts hrdbfw_app_indexon_opts
#define hrdbf_app_indextag_opts hrdbfw_app_indextag_opts
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_filter hrdbfw_app_filter
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_delete hrdbfw_app_delete
#define hrdbf_app_recall hrdbfw_app_recall
#define hrdbf_app_ordscope hrdbfw_app_ordscope
#define hrdbf_app_ordkeycount hrdbfw_app_ordkeycount
#define hrdbf_app_ordkeyno hrdbfw_app_ordkeyno
#define hrdbf_app_ordkeygoto hrdbfw_app_ordkeygoto
#define hrdbf_app_ordname hrdbfw_app_ordname
#define hrdbf_app_ordnumber hrdbfw_app_ordnumber
#define hrdbf_app_ordmeta hrdbfw_app_ordmeta
#define hrdbf_app_order_clear hrdbfw_app_order_clear
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
typedef struct {uint64_t tag,payload;} cell;
typedef void *(*copyfn)(const void *,size_t);
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);void hrdbf_app_close_all(void);
void hrdbf_app_alias_stage(const unsigned char*,size_t);
void hrdbf_app_select(int64_t);int64_t hrdbf_app_selected(void);
void hrdbf_app_top(void);void hrdbf_app_bottom(void);void hrdbf_app_skip(int64_t);void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_recno(void);uint64_t hrdbf_app_eof(void);uint64_t hrdbf_app_bof(void);uint64_t hrdbf_app_found(void);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
void hrdbf_app_ordselect(int64_t);
uint64_t hrdbf_app_indexon_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indextag_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_order_add(const unsigned char*,size_t);
uint64_t hrdbf_app_filter(const unsigned char*,size_t);int64_t hrdbf_app_setdel(int64_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);void hrdbf_app_delete(void);void hrdbf_app_recall(void);
cell hrdbf_app_ordscope(int64_t,uint64_t,uint64_t,uint64_t,copyfn);
uint64_t hrdbf_app_ordkeycount(void);uint64_t hrdbf_app_ordkeyno(void);
uint64_t hrdbf_app_ordkeygoto(int64_t);
cell hrdbf_app_ordname(int64_t,copyfn);
uint64_t hrdbf_app_ordnumber(const unsigned char*,size_t);

enum { I64=0, NIL=1, BORROW=2, OWN=4, DOUBLE=5, DATE=11, FIELDNUM=12 };
static void *cp(const void *p,size_t n){
 uint64_t *mem=malloc(sizeof *mem+n+1);unsigned char *dst;
 assert(mem);
 *mem=n;dst=(unsigned char *)(mem+1);
 if(n)memcpy(dst,p,n);
 dst[n]=0;
 return dst;
}
static void drop(cell c){if((c.tag&255)==OWN)free(((uint64_t*)(uintptr_t)c.payload)-1);}
static void is_nil(cell c){assert((c.tag&255)==NIL);drop(c);}
static void is_text(cell c,const char*s){
 assert((c.tag&255)==OWN);
 assert(c.payload);
 assert(((const uint64_t*)(uintptr_t)c.payload)[-1]==strlen(s));
 assert(!memcmp((const void *)(uintptr_t)c.payload,s,strlen(s)));
 drop(c);
}

cell hrdbf_app_ordmeta(int64_t,uint64_t,uint64_t,copyfn);
void hrdbf_app_order_clear(void);
static cell query(int op){return hrdbf_app_ordmeta(op,NIL,0,cp);}
static cell ordinal(int op,int n){return hrdbf_app_ordmeta(op,I64,(uint64_t)(int64_t)n,cp);}
static cell named(int op,const char*s){
 void*p=cp(s,strlen(s));cell c=hrdbf_app_ordmeta(op,BORROW,(uint64_t)(uintptr_t)p,cp);
 free(((uint64_t*)p)-1);return c;
}
static void number(cell c,uint64_t n){assert(c.tag==I64&&c.payload==n);}
static void logic(cell c,int value){assert(c.tag==3&&c.payload==(unsigned)value);}
static void scope(int side,const char*s){
 void*p=cp(s,strlen(s));is_nil(hrdbf_app_ordscope(side,1,BORROW,(uint64_t)(uintptr_t)p,cp));free(((uint64_t*)p)-1);
}
static void exercise(int cdx){
 const char*file=cdx?"meta_cdx.dbf":"meta_ntx.dbf";const char*bag=cdx?"meta_cdx":"alpha";
 cell saved;uint64_t rec;
 hrdbf_app_open((const unsigned char*)file,strlen(file),1,cdx,1);
 is_text(query(-2),cdx?".cdx":".ntx");number(query(-3),0);
 is_text(query(-1),"");is_text(query(-4),"");
 if(cdx)assert(hrdbf_app_indextag_opts(S("KEY"),S("ALPHA"),S("0")));
 else assert(hrdbf_app_indexon_opts(S("KEY"),S("alpha.ntx"),S("0")));
 is_text(query(-4),"KEY");is_text(query(24),"C");number(query(25),2);
 if(cdx)assert(hrdbf_app_indextag_opts(S("NUM"),S("OMEGA"),S("3ACTIVE")));
 else assert(hrdbf_app_indexon_opts(S("NUM"),S("omega.ntx"),S("3ACTIVE")));
 number(query(-3),2);number(query(9),2);number(query(111),cdx?1:2);
 number(named(-3,bag),cdx?2:1);
 number(named(-3,cdx?"meta_cdx.cdx":"ALPHA.NTX"),cdx?2:1);
 number(named(-3,"missing"),0);
 is_text(ordinal(-1,1),bag);is_text(named(-1,"ALPHA"),bag);
 is_text(ordinal(-4,1),"KEY");is_text(query(-4),"NUM");
 is_text(query(2),"NUM");is_text(query(1),"ACTIVE");
 is_text(query(5),"OMEGA");number(query(6),2);
 is_text(query(7),cdx?"meta_cdx":"omega");
 logic(query(11),1);logic(query(12),1);logic(query(13),1);
 is_text(query(24),"N");
 hrdbf_app_ordselect(1);hrdbf_app_top();rec=hrdbf_app_recno();
 saved=query(-4);is_text(ordinal(-4,2),"NUM");
 assert(hrdbf_app_ordnumber(0,0)==1&&hrdbf_app_recno()==rec);
 logic(query(11),0);logic(query(12),0);logic(query(13),0);
 scope(0,"B");scope(1,"D");is_text(query(39),"B");is_text(query(40),"D");
 number(query(26),5);number(query(52),8);
 assert(hrdbf_app_ordkeygoto(2));number(query(3),2);
 hrdbf_app_ordselect(0);is_text(query(-4),"");number(query(-3),2);
 is_text(ordinal(-4,2),"NUM");is_text(ordinal(-4,99),"");
 hrdbf_app_close();is_text(saved,"KEY");
 hrdbf_app_open((const unsigned char*)file,strlen(file),1,cdx,0);
 if(!cdx){assert(hrdbf_app_order_add(S("alpha.ntx")));assert(hrdbf_app_order_add(S("omega.ntx")));}
 hrdbf_app_ordselect(2);is_text(query(-4),"NUM");is_text(query(1),"ACTIVE");
 hrdbf_app_close_all();
}
int main(int argc,char**argv){
 if(argc>1){
  if(!strcmp(argv[1],"inspect")){
   hrdbf_app_open(S("meta_ntx.dbf"),1,0,0);
   assert(hrdbf_app_order_add(S("alpha.ntx")));assert(hrdbf_app_order_add(S("omega.ntx")));
   number(query(-3),2);is_text(query(-4),"NUM");is_text(ordinal(-4,1),"KEY");
   hrdbf_app_open(S("meta_cdx.dbf"),1,1,0);hrdbf_app_ordselect(2);
   number(query(-3),2);is_text(query(-4),"NUM");is_text(query(1),"ACTIVE");
   hrdbf_app_select(1);number(query(-3),2);is_text(query(-1),"omega");
   hrdbf_app_close_all();return 0;
  }
  if(!strcmp(argv[1],"invalid")){hrdbf_app_open(S("meta_ntx.dbf"),1,0,0);assert(hrdbf_app_order_add(S("alpha.ntx")));drop(query(41));}
  else drop(query(-4));
  return 2;
 }
 exercise(0);exercise(1);return 0;
}
