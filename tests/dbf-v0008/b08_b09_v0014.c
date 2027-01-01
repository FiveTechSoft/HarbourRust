/* Native V0014 gate, using the same actual runtime entrypoints as PRGs. */
#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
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
uint64_t hrdbf_app_flock(void);
void hrdbf_app_unlock(void);
static void rec(unsigned n){assert(hrdbf_app_recno()==n);}
static void active(unsigned r,int b){hrdbf_app_goto(r);hrdbf_app_fieldput(2,3,b);}
static void filtered(void){
 hrdbf_app_open(S("filter.dbf"),1,1,1);
 assert(hrdbf_app_indextag_opts(S("NAME"),S("LIVE"),S("0ACTIVE")));
 hrdbf_app_top();rec(2);hrdbf_app_skip(1);rec(3);hrdbf_app_skip(1);rec(4);
 assert(!hrdbf_app_seek(S("A"),0,0));assert(hrdbf_app_seek(S("B"),0,0));rec(2);
 hrdbf_app_goto(1);hrdbf_app_skip(1);rec(2);
 hrdbf_app_goto(5);hrdbf_app_skip(-1);rec(4);
 active(1,1);assert(hrdbf_app_seek(S("A"),0,0));rec(1);
 active(2,0);assert(hrdbf_app_seek(S("B"),0,0));rec(3);
 hrdbf_app_commit();hrdbf_app_close();
 hrdbf_app_open(S("filter.dbf"),1,1,1);hrdbf_app_top();rec(1);
 assert(hrdbf_app_indextag_opts(S("NAME"),S("UNIQ"),S("3ACTIVE")));
 hrdbf_app_top();rec(4);hrdbf_app_skip(1);rec(3);hrdbf_app_skip(1);rec(1);
 hrdbf_app_skip(1);assert(hrdbf_app_eof());
 active(2,1);assert(hrdbf_app_seek(S("B"),0,0));rec(2);
 active(1,0);active(2,0);active(3,0);active(4,0);
 hrdbf_app_top();assert(hrdbf_app_eof());
 hrdbf_app_commit();hrdbf_app_close();
 hrdbf_app_open(S("filter.dbf"),1,1,0);hrdbf_app_ordselect(1);hrdbf_app_top();assert(hrdbf_app_eof());
 hrdbf_app_ordselect(2);hrdbf_app_top();assert(hrdbf_app_eof());
 hrdbf_app_ordselect(0);hrdbf_app_top();rec(1);hrdbf_app_commit();hrdbf_app_close();
}
static void unique(void){
 hrdbf_app_open(S("unique.dbf"),1,1,1);
 assert(hrdbf_app_indextag_opts(S("NAME"),S("UNIQ"),S("2")));
 hrdbf_app_top();rec(1);hrdbf_app_skip(1);rec(2);hrdbf_app_skip(1);rec(4);hrdbf_app_skip(1);rec(5);hrdbf_app_skip(1);assert(hrdbf_app_eof());
 hrdbf_app_goto(3);hrdbf_app_skip(-1);rec(2);
 hrdbf_app_goto(3);hrdbf_app_skip(1);rec(4);
 hrdbf_app_commit();hrdbf_app_close();
 hrdbf_app_open(S("unique.dbf"),1,1,3);assert(hrdbf_app_flock());hrdbf_app_commit();hrdbf_app_unlock();hrdbf_app_close();
}
int main(int argc,char**argv){(void)argv;if(argc>1){hrdbf_app_open(S("filter.dbf"),1,1,1);assert(hrdbf_app_indextag_opts(S("NAME"),S("BAD"),S("0NAME")));return 99;}filtered();unique();return 0;}
