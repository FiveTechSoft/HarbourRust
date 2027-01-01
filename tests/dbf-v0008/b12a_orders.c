/* B12A actual adapter: order scopes, logical positions, and order metadata.
 * Fixtures are synthetic. No Harbour library or reference codec is linked. */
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
static cell set_scope(int which,const char*s){
 void*p=cp(s,strlen(s));cell c=hrdbf_app_ordscope(which,1,BORROW,(uint64_t)(uintptr_t)p,cp);
 /* Setter must own its key and the return must not alias this argument. */
 memset(p,'?',strlen(s));free(((uint64_t*)p)-1);return c;
}
static cell get_scope(int which){return hrdbf_app_ordscope(which,0,NIL,0,cp);}
static cell clear_scope(int which){return hrdbf_app_ordscope(which,1,NIL,0,cp);}
static void set_key(const char*s){
 void *p=cp(s,strlen(s));hrdbf_app_fieldput(1,BORROW,(uint64_t)(uintptr_t)p);free(((uint64_t*)p)-1);
}
static void rec(unsigned n){assert(hrdbf_app_recno()==n);}
static void count(unsigned n){assert(hrdbf_app_ordkeycount()==n);}
static void pos(unsigned n){assert(hrdbf_app_ordkeyno()==n);}
static void open_as(const char*path,const char*alias,int cdx,int writable){
 hrdbf_app_alias_stage((const unsigned char*)alias,strlen(alias));
 hrdbf_app_open((const unsigned char*)path,strlen(path),1,cdx,writable);
}
static void create_orders(int cdx){
 if(cdx){
  assert(hrdbf_app_indextag_opts(S("KEY"),S("ALPHA"),S("0")));
  assert(hrdbf_app_indextag_opts(S("KEY"),S("ZETA"),S("1")));
 }else{
  assert(hrdbf_app_indexon_opts(S("KEY"),S("alpha.ntx"),S("0")));
  assert(hrdbf_app_indexon_opts(S("KEY"),S("zeta.ntx"),S("1")));
 }
}
static void assert_sequence(const unsigned *rows,size_t n){
 size_t i;count(n);
 for(i=0;i<n;i++){
  assert(hrdbf_app_ordkeygoto((int64_t)i+1));rec(rows[i]);pos((unsigned)i+1);
 }
 assert(!hrdbf_app_ordkeygoto((int64_t)n+1));
}
static void views(int cdx){
 const char*path=cdx?"scope_cdx.dbf":"scope_ntx.dbf";
 const unsigned all[]={2,4,3,7,8,1,5,6},range[]={3,7,8,1,5},prefix[]={3,7,8},
                filtered[]={7,8,1,5},deleted[]={7,1,5},edited[]={3,7,1,5};
 cell c;
 open_as(path,"MAIN",cdx,1);create_orders(cdx);
 assert(hrdbf_app_ordnumber(S("alpha"))==1);
 assert(hrdbf_app_ordnumber(S("ZETA"))==2);
 assert(hrdbf_app_ordnumber(S("MISSING"))==0);
 is_text(hrdbf_app_ordname(1,cp),"ALPHA");
 is_text(hrdbf_app_ordname(2,cp),"ZETA");
 is_text(hrdbf_app_ordname(99,cp),"");
 hrdbf_app_ordselect(1);is_text(hrdbf_app_ordname(0,cp),"ALPHA");
 assert(hrdbf_app_ordnumber(0,0)==1);
 assert_sequence(all,8);
 assert(!hrdbf_app_ordkeygoto(0));
 is_nil(get_scope(0));is_nil(get_scope(1));
 is_nil(set_scope(0,"B"));is_nil(set_scope(1,"D"));
 is_text(get_scope(0),"B");is_text(get_scope(1),"D");
 c=get_scope(0);assert(c.payload);((char*)(uintptr_t)c.payload)[0]='Q';drop(c);
 is_text(get_scope(0),"B");
 hrdbf_app_top();rec(3);pos(1);count(5);
 hrdbf_app_skip(2);rec(8);pos(3);
 hrdbf_app_bottom();rec(5);pos(5);hrdbf_app_skip(1);assert(hrdbf_app_eof());pos(0);
 hrdbf_app_top();hrdbf_app_skip(-1);rec(3);assert(hrdbf_app_bof());
 hrdbf_app_goto(2);rec(2);pos(0);count(5); /* physical GOTO unaffected */
 assert_sequence(range,5);
 assert(hrdbf_app_seek(S("B "),0,0));rec(3);
 assert(hrdbf_app_seek(S("B "),0,1));rec(7);
 assert(!hrdbf_app_seek(S("A"),0,0));assert(hrdbf_app_eof());
 assert(!hrdbf_app_seek(S("A"),1,0));rec(3);assert(!hrdbf_app_found());
 assert(!hrdbf_app_seek(S("E"),1,0));assert(hrdbf_app_eof());
 is_text(set_scope(1,"B"),"D");assert_sequence(prefix,3);
 is_text(set_scope(1,"D"),"B");assert_sequence(range,5);
 assert(hrdbf_app_filter(S("ACTIVE")));assert_sequence(filtered,4);
 hrdbf_app_goto(8);hrdbf_app_delete();hrdbf_app_setdel(1);assert_sequence(deleted,3);
 hrdbf_app_goto(8);hrdbf_app_recall();assert_sequence(filtered,4);
 hrdbf_app_setdel(0);assert(hrdbf_app_filter(0,0));
 hrdbf_app_goto(8);set_key("ZZ");assert_sequence(edited,4);
 hrdbf_app_goto(8);set_key("BC");assert_sequence(range,5);
 /* Descending scope endpoints follow traversal direction. Independent scope
  * per open order, not per selected area or a globally overwritten value. */
 hrdbf_app_ordselect(2);
 is_text(hrdbf_app_ordname(0,cp),"ZETA");assert(hrdbf_app_ordnumber(0,0)==2);
 is_nil(get_scope(0));is_nil(get_scope(1));count(8);
 is_nil(set_scope(0,"D"));is_nil(set_scope(1,"B"));
 hrdbf_app_top();rec(5);pos(1);count(5);
 hrdbf_app_skip(1);rec(1);pos(2);
 hrdbf_app_ordselect(1);assert_sequence(range,5);
 is_text(get_scope(0),"B");is_text(get_scope(1),"D");
 hrdbf_app_ordselect(2);count(5);is_text(get_scope(0),"D");is_text(get_scope(1),"B");
 hrdbf_app_ordselect(1);
 if(cdx){
  /* CDX tags are sorted by name: inserting one ahead of a scoped tag
   * changes its ordinal, not its logical scope ownership. */
  assert(hrdbf_app_indextag_opts(S("KEY"),S("AARDVARK"),S("0")));
  assert(hrdbf_app_ordnumber(S("ALPHA"))==2);
  assert(hrdbf_app_ordnumber(S("ZETA"))==3);
  hrdbf_app_ordselect(1);is_nil(get_scope(0));is_nil(get_scope(1));count(8);
  hrdbf_app_ordselect(3);is_text(get_scope(0),"D");is_text(get_scope(1),"B");
  hrdbf_app_ordselect(2);assert_sequence(range,5);
 }
 hrdbf_app_ordselect(0);is_text(hrdbf_app_ordname(0,cp),"");
 assert(hrdbf_app_ordnumber(0,0)==0);count(8);
 assert(hrdbf_app_ordkeygoto(2));rec(2);pos(2);
 hrdbf_app_ordselect((int64_t)hrdbf_app_ordnumber(S("ALPHA")));
 assert_sequence(range,5);
 /* Invalid direction for this ASC order produces an empty logical view. */
 is_text(set_scope(0,"Z"),"B");count(0);
 hrdbf_app_top();assert(hrdbf_app_bof()&&hrdbf_app_eof());pos(0);
 assert(!hrdbf_app_ordkeygoto(1));is_text(set_scope(0,"B"),"Z");
 /* A second work area has no inherited scopes. */
 open_as("other.dbf","OTHER",0,1);
 assert(hrdbf_app_indexon_opts(S("KEY"),S("other.ntx"),S("0")));
 count(8);is_nil(get_scope(0));is_nil(get_scope(1));
 assert(hrdbf_app_selected()==2);hrdbf_app_select(1);
 assert_sequence(range,5);
 is_text(clear_scope(0),"B");is_text(clear_scope(1),"D");assert_sequence(all,8);
 /* Scope is normally transient across close/reopen. */
 is_nil(set_scope(0,"B"));is_nil(set_scope(1,"D"));
 hrdbf_app_close();open_as(path,"MAIN",cdx,0);
 if(!cdx){assert(hrdbf_app_order_add(S("alpha.ntx")));assert(hrdbf_app_order_add(S("zeta.ntx")));}
 hrdbf_app_ordselect((int64_t)hrdbf_app_ordnumber(S("ALPHA")));is_text(hrdbf_app_ordname(0,cp),"ALPHA");
 is_nil(get_scope(0));is_nil(get_scope(1));assert_sequence(all,8);
 hrdbf_app_close_all();
}
static void scalar(cell c,uint64_t tag,uint64_t value){
 assert(c.tag==tag&&c.payload==value);
}
static void typed_views(int cdx){
 const unsigned amount_rows[]={2,5,3,1},date_rows[]={3,5,1,4};
 union {double f;uint64_t u;} upper={12.5};
 uint64_t decimal=FIELDNUM|(UINT64_C(2)<<8);
 open_as(cdx?"typed_cdx.dbf":"typed_ntx.dbf","TYPED",cdx,1);
 if(cdx){
  assert(hrdbf_app_indextag_opts(S("AMOUNT"),S("AMOUNT"),S("0")));
  assert(hrdbf_app_indextag_opts(S("DAY"),S("DAY"),S("0")));
 }else{
  assert(hrdbf_app_indexon_opts(S("AMOUNT"),S("amount.ntx"),S("0")));
  assert(hrdbf_app_indexon_opts(S("DAY"),S("day.ntx"),S("0")));
 }
 hrdbf_app_ordselect((int64_t)hrdbf_app_ordnumber(S("AMOUNT")));
 is_nil(hrdbf_app_ordscope(0,1,decimal,(uint64_t)(int64_t)-325,cp));
 is_nil(hrdbf_app_ordscope(1,1,DOUBLE,upper.u,cp));
 scalar(get_scope(0),decimal,(uint64_t)(int64_t)-325);
 scalar(get_scope(1),DOUBLE,upper.u);
 assert_sequence(amount_rows,4);
 scalar(hrdbf_app_ordscope(0,1,I64,0,cp),decimal,(uint64_t)(int64_t)-325);
 count(2);hrdbf_app_top();rec(3);
 scalar(clear_scope(0),I64,0);scalar(clear_scope(1),DOUBLE,upper.u);count(6);
 hrdbf_app_ordselect((int64_t)hrdbf_app_ordnumber(S("DAY")));
 is_nil(hrdbf_app_ordscope(0,1,DATE,20260102,cp));
 is_nil(hrdbf_app_ordscope(1,1,DATE,20260104,cp));
 scalar(get_scope(0),DATE,20260102);scalar(get_scope(1),DATE,20260104);
 assert_sequence(date_rows,4);
 scalar(clear_scope(0),DATE,20260102);scalar(clear_scope(1),DATE,20260104);count(6);
 hrdbf_app_close_all();
}
int main(int argc,char **argv){
 if(argc>1){
  open_as("scope_ntx.dbf","MAIN",0,0);
  assert(hrdbf_app_order_add(S("alpha.ntx")));
  if(!strcmp(argv[1],"badside"))drop(hrdbf_app_ordscope(2,0,NIL,0,cp));
  else if(!strcmp(argv[1],"badtype"))drop(hrdbf_app_ordscope(0,1,I64,20,cp));
  return 99;
 }
 views(0);views(1);typed_views(0);typed_views(1);return 0;
}
