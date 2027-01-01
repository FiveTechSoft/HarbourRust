/* V0015 native regression for persisted boolean CDX FOR predicates. */
#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_indextag_opts hrdbfw_app_indextag_opts
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_skip hrdbfw_app_skip
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_commit hrdbfw_app_commit
#define hrdbf_app_eof hrdbfw_app_eof
#define hrdbf_app_delete hrdbfw_app_delete
#define hrdbf_app_recall hrdbfw_app_recall
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_unlock hrdbfw_app_unlock
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);
uint64_t hrdbf_app_indextag_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
void hrdbf_app_ordselect(int64_t);
void hrdbf_app_top(void);
void hrdbf_app_skip(int64_t);
void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
void hrdbf_app_commit(void);
uint64_t hrdbf_app_eof(void);
void hrdbf_app_delete(void);
void hrdbf_app_recall(void);
uint64_t hrdbf_app_flock(void);
void hrdbf_app_unlock(void);
static void expect(const unsigned *v,unsigned n){
 unsigned i;hrdbf_app_top();
 for(i=0;i<n;i++){assert(!hrdbf_app_eof());assert(hrdbf_app_recno()==v[i]);hrdbf_app_skip(1);}
 assert(hrdbf_app_eof());
}
static void put(unsigned rec,unsigned field,int val){hrdbf_app_goto(rec);hrdbf_app_fieldput(field,3,val);}
int main(int argc,char**argv){
 static const unsigned initial[]={2,3,4},after[]={1,3,4},deleted[]={1,3},rev[]={4,3,1},logic[]={2,4,5};
 hrdbf_app_open(S("pred.dbf"),1,1,1);
 if(argc>1){hrdbf_app_indextag_opts(S("NAME"),S("BAD"),(const unsigned char*)argv[1],strlen(argv[1]));return 99;}
 assert(hrdbf_app_indextag_opts(S("NAME"),S("LIVE"),S("0(ACTIVE .OR. VIP) .AND. .NOT. DELETED()")));
 expect(initial,3);
 put(1,3,1);put(2,2,0);expect(after,3);
 hrdbf_app_goto(4);hrdbf_app_delete();expect(deleted,2);
 hrdbf_app_goto(4);hrdbf_app_recall();expect(after,3);
 assert(hrdbf_app_indextag_opts(S("NAME"),S("REV"),S("3ACTIVE .OR. VIP")));
 expect(rev,3);
 assert(hrdbf_app_indextag_opts(S("NAME"),S("LOGIC"),S("0ACTIVE .OR. VIP .AND. .F. .OR. .NOT. VIP")));
 expect(logic,3);
 hrdbf_app_commit();hrdbf_app_close();
 hrdbf_app_open(S("pred.dbf"),1,1,3);
 assert(hrdbf_app_flock());hrdbf_app_ordselect(1);expect(after,3);
 hrdbf_app_goto(3);hrdbf_app_delete();assert(!hrdbf_app_seek(S("C"),0,0));
 hrdbf_app_goto(3);hrdbf_app_recall();expect(after,3);
 hrdbf_app_ordselect(3);expect(rev,3);
 hrdbf_app_commit();hrdbf_app_unlock();hrdbf_app_close();
 return 0;
}
