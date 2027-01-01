/* Native gate for NTX UNIQUE, compound FOR, multi-bag maintenance. */
#include <assert.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_indexon_opts hrdbfw_app_indexon_opts
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_skip hrdbfw_app_skip
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_seek_dyn hrdbfw_app_seek_dyn
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_commit hrdbfw_app_commit
#define hrdbf_app_eof hrdbfw_app_eof
#define hrdbf_app_delete hrdbfw_app_delete
#define hrdbf_app_recall hrdbfw_app_recall
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);
uint64_t hrdbf_app_indexon_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_order_add(const unsigned char*,size_t);
void hrdbf_app_ordselect(int64_t);
void hrdbf_app_top(void);
void hrdbf_app_skip(int64_t);
void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
uint64_t hrdbf_app_seek_dyn(uint64_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
void hrdbf_app_commit(void);
uint64_t hrdbf_app_eof(void);
void hrdbf_app_delete(void);
void hrdbf_app_recall(void);
static void expect(const unsigned *v,unsigned n){
 unsigned i;hrdbf_app_top();for(i=0;i<n;i++){assert(!hrdbf_app_eof());assert(hrdbf_app_recno()==v[i]);hrdbf_app_skip(1);}assert(hrdbf_app_eof());
}
static void change(unsigned r,unsigned f,int b){hrdbf_app_goto(r);hrdbf_app_fieldput(f,3,b);}
static void filtered(void){
 const unsigned live[]={2,3,4},uniq[]={1,2,4,5},after[]={1,3,4},rev[]={4,2},rev2[]={4,3,1},deleted[]={1,3};
 hrdbf_app_open(S("pred.dbf"),1,0,1);
 assert(hrdbf_app_indexon_opts(S("NAME"),S("live.ntx"),S("0(ACTIVE .OR. VIP) .AND. .NOT. DELETED()")));
 expect(live,3);
 assert(hrdbf_app_indexon_opts(S("NAME"),S("uniq.ntx"),S("2")));
 expect(uniq,4);
 assert(hrdbf_app_indexon_opts(S("NAME"),S("rev.ntx"),S("3(ACTIVE .OR. VIP) .AND. .NOT. DELETED()")));
 expect(rev,2);
 change(1,3,1);change(2,2,0);
 expect(rev2,3);assert(hrdbf_app_seek(S("B"),0,0)&&hrdbf_app_recno()==3);
 hrdbf_app_ordselect(1);expect(after,3);
 hrdbf_app_goto(4);hrdbf_app_delete();expect(deleted,2);
 hrdbf_app_goto(4);hrdbf_app_recall();expect(after,3);
 hrdbf_app_ordselect(3);expect(rev2,3);
 hrdbf_app_goto(2);hrdbf_app_skip(1);assert(hrdbf_app_recno()==3);
 hrdbf_app_goto(2);hrdbf_app_skip(-1);assert(hrdbf_app_recno()==4);
 change(1,3,0);change(3,3,0);change(4,2,0);change(4,3,0);
 expect(0,0);
 hrdbf_app_commit();hrdbf_app_close();
 hrdbf_app_open(S("pred.dbf"),1,0,1);
 assert(hrdbf_app_order_add(S("live.ntx")));expect(0,0);
 assert(hrdbf_app_order_add(S("uniq.ntx")));expect(uniq,4);
 assert(hrdbf_app_order_add(S("rev.ntx")));expect(0,0);
 change(3,3,1);assert(hrdbf_app_seek(S("B"),0,0)&&hrdbf_app_recno()==3);
 hrdbf_app_close();
}
static void numeric(void){
 const unsigned initial[]={4,2,1},after[]={4,3,1};
 hrdbf_app_open(S("num.dbf"),1,0,1);
 assert(hrdbf_app_indexon_opts(S("AMOUNT"),S("num.ntx"),S("3ACTIVE")));
 expect(initial,3);change(2,2,0);expect(after,3);
 assert(hrdbf_app_seek_dyn(12|(2<<8),(uint64_t)(int64_t)-325,0,0)&&hrdbf_app_recno()==3);
 hrdbf_app_goto(2);hrdbf_app_skip(1);assert(hrdbf_app_recno()==3);
 hrdbf_app_close();
}
static void many(void){
 unsigned i;
 hrdbf_app_open(S("many.dbf"),1,0,1);
 assert(hrdbf_app_indexon_opts(S("NAME"),S("many.ntx"),S("2ACTIVE")));
 hrdbf_app_top();assert(hrdbf_app_recno()==1);
 for(i=0;i<200;i++){assert(!hrdbf_app_eof());hrdbf_app_skip(1);}
 assert(hrdbf_app_eof());hrdbf_app_close();
}
int main(int argc,char**argv){
 if(argc>1){hrdbf_app_open(S("pred.dbf"),1,0,1);
  if(!strcmp(argv[1],"open")){hrdbf_app_order_add(S("broken.ntx"));return 99;}
  hrdbf_app_indexon_opts(S("NAME"),S("bad.ntx"),(const unsigned char*)argv[1],strlen(argv[1]));return 99;}
 filtered();numeric();many();return 0;
}
