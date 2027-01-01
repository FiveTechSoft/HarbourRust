#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_filter hrdbfw_app_filter
#define hrdbf_app_relation hrdbfw_app_relation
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
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_delete hrdbfw_app_delete
#define hrdbf_app_recall hrdbfw_app_recall
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);void hrdbf_app_close_all(void);
void hrdbf_app_alias_stage(const unsigned char*,size_t);
uint64_t hrdbf_app_filter(const unsigned char*,size_t);
uint64_t hrdbf_app_relation(const unsigned char*,size_t,const unsigned char*,size_t);
int64_t hrdbf_app_setdel(int64_t);
void hrdbf_app_select(int64_t);int64_t hrdbf_app_selected(void);
void hrdbf_app_top(void);void hrdbf_app_bottom(void);void hrdbf_app_skip(int64_t);void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_recno(void);uint64_t hrdbf_app_eof(void);uint64_t hrdbf_app_bof(void);uint64_t hrdbf_app_found(void);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
void hrdbf_app_ordselect(int64_t);
uint64_t hrdbf_app_indexon_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indextag_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
void hrdbf_app_delete(void);void hrdbf_app_recall(void);
static void rec(unsigned n){assert(hrdbf_app_recno()==n);}
static void putnum(unsigned f,int64_t n){hrdbf_app_fieldput(f,0,(uint64_t)n);}
static void open_as(const char*path,const char*alias,int cdx,int writable){
 hrdbf_app_alias_stage((const unsigned char*)alias,strlen(alias));
 hrdbf_app_open((const unsigned char*)path,strlen(path),1,cdx,writable);
}
static void index_on(int cdx,int numeric,int desc){
 if(cdx){
  if(numeric)assert(hrdbf_app_indextag_opts(S("NUM"),S("NUMKEY"),S("0")));
  else if(desc)assert(hrdbf_app_indextag_opts(S("KEY"),S("REVERSE"),S("1")));
  else assert(hrdbf_app_indextag_opts(S("KEY"),S("NORMAL"),S("0")));
 }else if(numeric)assert(hrdbf_app_indexon_opts(S("NUM"),S("num.ntx"),S("0")));
 else if(desc)assert(hrdbf_app_indexon_opts(S("KEY"),S("reverse.ntx"),S("1")));
 else assert(hrdbf_app_indexon_opts(S("KEY"),S("normal.ntx"),S("0")));
}
static void view(int cdx){
 open_as(cdx?"view_cdx.dbf":"view_ntx.dbf","VIEW",cdx,1);
 assert(hrdbf_app_filter(S("ACTIVE .AND. NUM >= 2")));
 hrdbf_app_top();rec(2);hrdbf_app_skip(2);rec(5);
 hrdbf_app_skip(-1);rec(4);hrdbf_app_skip(-9);rec(2);assert(hrdbf_app_bof());
 hrdbf_app_bottom();rec(5);hrdbf_app_skip(1);rec(6);assert(hrdbf_app_eof());
 hrdbf_app_goto(1);rec(1);assert(!hrdbf_app_eof());
 index_on(cdx,0,0);
 hrdbf_app_top();rec(2);hrdbf_app_skip(1);rec(4);hrdbf_app_skip(1);rec(5);
 assert(hrdbf_app_seek(S("A"),0,0));rec(2);
 assert(hrdbf_app_seek(S("A"),0,1));rec(2);
 assert(!hrdbf_app_seek(S("B"),0,0));assert(hrdbf_app_eof());
 assert(!hrdbf_app_seek(S("B"),1,0));rec(4);assert(!hrdbf_app_found());
 hrdbf_app_setdel(1);hrdbf_app_goto(2);hrdbf_app_delete();
 assert(!hrdbf_app_seek(S("A"),0,0));assert(hrdbf_app_eof());
 hrdbf_app_top();rec(4);hrdbf_app_goto(2);hrdbf_app_recall();hrdbf_app_top();rec(2);
 hrdbf_app_setdel(0);
 index_on(cdx,0,1);hrdbf_app_top();rec(5);hrdbf_app_skip(1);rec(4);hrdbf_app_bottom();rec(2);
 hrdbf_app_goto(4);putnum(2,0);hrdbf_app_top();rec(5);hrdbf_app_skip(1);rec(2);
 assert(hrdbf_app_filter(S(".F.")));hrdbf_app_top();rec(6);assert(hrdbf_app_eof()&&hrdbf_app_bof());
 assert(!hrdbf_app_seek(S("A"),1,0));assert(hrdbf_app_eof());
 assert(hrdbf_app_filter(0,0));hrdbf_app_setdel(1);hrdbf_app_goto(5);hrdbf_app_delete();hrdbf_app_top();rec(4);
 assert(!hrdbf_app_seek(S("D"),0,0));assert(hrdbf_app_eof());
 hrdbf_app_goto(5);hrdbf_app_recall();hrdbf_app_setdel(0);
 hrdbf_app_ordselect(0);hrdbf_app_top();rec(1);hrdbf_app_close();
 open_as(cdx?"view_cdx.dbf":"view_ntx.dbf","VIEW",cdx,1);hrdbf_app_ordselect(0);hrdbf_app_top();rec(1);hrdbf_app_close();
}
static void childrec(unsigned n){assert(hrdbf_app_selected()==1);hrdbf_app_select(2);rec(n);hrdbf_app_select(1);}
static void relations(int cdx,int numeric){
 open_as("parent.dbf","PARENT",0,1);
 open_as(cdx?(numeric?"child_num_cdx.dbf":"child_cdx.dbf"):(numeric?"child_num_ntx.dbf":"child_ntx.dbf"),"CHILD",cdx,1);
 index_on(cdx,numeric,0);hrdbf_app_select(1);
 assert(numeric?hrdbf_app_relation(S("NUM"),S("CHILD")):hrdbf_app_relation(S("KEY"),S("CHILD")));
 childrec(2);hrdbf_app_skip(1);childrec(1);hrdbf_app_skip(1);childrec(4);
 hrdbf_app_select(2);assert(hrdbf_app_eof());hrdbf_app_select(1);
 hrdbf_app_top();childrec(2);
 if(numeric){putnum(2,2);childrec(1);putnum(2,1);childrec(2);}
 hrdbf_app_select(2);assert(hrdbf_app_filter(S(".F.")));hrdbf_app_select(1);
 hrdbf_app_top();childrec(4);rec(1);hrdbf_app_select(2);hrdbf_app_filter(0,0);hrdbf_app_close();
 open_as("other.dbf","OTHER",0,0);hrdbf_app_goto(3);hrdbf_app_select(1);hrdbf_app_top();childrec(3);hrdbf_app_close_all();
}
static void physical(void){
 open_as("parent.dbf","PARENT",0,0);open_as("other.dbf","CHILD",0,0);hrdbf_app_select(1);
 assert(hrdbf_app_relation(S("NUM"),S("CHILD")));childrec(1);hrdbf_app_skip(1);childrec(2);hrdbf_app_skip(1);childrec(4);
 hrdbf_app_relation(0,0,0,0);hrdbf_app_top();childrec(4);hrdbf_app_close_all();
}
int main(int argc,char**argv){
 if(argc>1){open_as("view_ntx.dbf","VIEW",0,0);
  if(!strcmp(argv[1],"invalid"))hrdbf_app_filter(S("NUM >"));
  else if(!strcmp(argv[1],"cycle"))hrdbf_app_relation(S("NUM"),S("VIEW"));
  return 99;}
 view(0);view(1);relations(0,0);relations(1,0);relations(0,1);relations(1,1);physical();return 0;
}
