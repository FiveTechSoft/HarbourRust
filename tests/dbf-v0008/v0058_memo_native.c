/* Native memo append ABI tests. Linux runtime and MinGW use same
 * existing native scalar ABI. */
#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_append_from hrdbfw_app_append_from
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_lastrec hrdbfw_app_lastrec
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_get hrdbfw_app_get
#endif
typedef struct {uint64_t tag,payload;} cell;
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close_all(void);
uint64_t hrdbf_app_append_from(const unsigned char*,size_t,unsigned);
uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_lastrec(void);
void hrdbf_app_goto(int64_t);
cell hrdbf_app_get(int64_t,void*(*)(const void*,size_t));
#define S(s) (const unsigned char*)(s),strlen(s)
static void* cp(const void *p,size_t n){char*r=malloc(n+1);assert(r);if(n)memcpy(r,p,n);r[n]=0;return r;}
static void text(const char *s){
 cell v=hrdbf_app_get(2,cp);char *p=(char*)(uintptr_t)v.payload;assert(p&&!strcmp(p,s));free(p);
}
int main(int ac,char**av){
 assert(ac==4);int cdx=atoi(av[1]);
 hrdbf_app_open(S(av[2]),1,cdx,1);
 assert(hrdbf_app_lastrec()==2);
 assert(hrdbf_app_append_from(S(av[3]),0));
 assert(hrdbf_app_recno()==4&&hrdbf_app_lastrec()==4);
 hrdbf_app_goto(1);text("alpha beta");hrdbf_app_goto(3);text("alpha beta");hrdbf_app_goto(4);text("");
 hrdbf_app_close_all();
 hrdbf_app_open(S(av[2]),1,cdx,0);
 assert(hrdbf_app_lastrec()==4);hrdbf_app_goto(1);text("alpha beta");hrdbf_app_goto(3);text("alpha beta");hrdbf_app_goto(4);text("");
 hrdbf_app_close_all();return 0;
}
