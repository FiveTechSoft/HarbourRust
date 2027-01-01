/* Reuse the same DBF driver ABI and fixtures as B10A. */
#define main b10a_main
#include "b10_views.c"
#undef main
#ifdef _WIN32
#define hrdbf_app_filter_block hrdbfw_app_filter_block
#define hrdbf_app_relation_add hrdbfw_app_relation_add
#define hrdbf_app_eval hrdbfw_app_eval
#endif
uint64_t hrdbf_app_filter_block(uint64_t);
uint64_t hrdbf_app_relation_add(const unsigned char*,size_t,const unsigned char*,size_t);
void hrdbf_app_eval(uint64_t,uint64_t,uint64_t,int64_t,int64_t,uint64_t);
#define CALLBACK __attribute__((sysv_abi,aligned(2)))
#define CB(f) ((uint64_t)(uintptr_t)(f))
/* HBC's ordinary native path strips block alignment. Real code pointers
 * can therefore be odd; the DBF ABI receives a raw entry point, not a
 * tagged closure. Force this layout on both ELF and PE/COFF. */
extern __attribute__((sysv_abi)) uint64_t odd_true(void);
__asm__(".text\n.balign 2\n.byte 0x90\n.globl odd_true\n"
        "odd_true:\nmov $1, %eax\nret\n");
static unsigned visits, sum;
static CALLBACK uint64_t even(void){return hrdbf_app_recno()%2==0;}
static CALLBACK uint64_t after1(void){return hrdbf_app_recno()>1;}
static CALLBACK uint64_t before4(void){return hrdbf_app_recno()<4;}
static CALLBACK uint64_t visit(void){visits++;sum+=(unsigned)hrdbf_app_recno();return 1;}
static CALLBACK uint64_t edit(void){putnum(2,42);return 1;}
static CALLBACK uint64_t bad_move(void){hrdbf_app_skip(1);return 1;}
static CALLBACK uint64_t bad_write(void){putnum(2,42);return 1;}
static void counts(unsigned n,unsigned s){assert(visits==n&&sum==s);visits=sum=0;}
static void at(int area,unsigned r){int64_t prior=hrdbf_app_selected();hrdbf_app_select(area);rec(r);hrdbf_app_select(prior);}
int main(int argc,char**argv){
 if(argc>1){
  open_as("view_ntx.dbf","VIEW",0,1);
  if(!strcmp(argv[1],"move"))hrdbf_app_filter_block(CB(bad_move));
  else if(!strcmp(argv[1],"write"))hrdbf_app_filter_block(CB(bad_write));
  else {
   open_as("parent.dbf","PARENT",0,1);hrdbf_app_select(1);
   hrdbf_app_relation(S("NUM"),S("PARENT"));hrdbf_app_select(2);
   hrdbf_app_relation_add(S("NUM"),S("VIEW"));return 99;
  }
  hrdbf_app_top();return 99;
 }
 open_as("view_ntx.dbf","VIEW",0,1);
 {volatile uintptr_t raw=(uintptr_t)odd_true;
  assert(raw&1);
  assert(hrdbf_app_filter_block(raw));hrdbf_app_top();rec(1);
  hrdbf_app_eval(CB(visit),raw,raw,-1,-1,0);counts(5,15);
  hrdbf_app_eval(raw,0,0,-1,1,0);rec(1);
 }
 assert(hrdbf_app_filter_block(CB(even)));hrdbf_app_top();rec(2);hrdbf_app_skip(1);rec(4);
 hrdbf_app_skip(1);assert(hrdbf_app_eof());hrdbf_app_bottom();rec(4);
 index_on(0,0,0);assert(hrdbf_app_seek(S("A"),0,0));rec(2);
 hrdbf_app_eval(CB(visit),0,0,-1,-1,0);counts(2,6);
 hrdbf_app_filter(0,0);hrdbf_app_ordselect(0);
 hrdbf_app_eval(CB(visit),CB(after1),0,-1,-1,0);counts(4,14);
 hrdbf_app_top();hrdbf_app_eval(CB(visit),CB(after1),0,3,-1,0);counts(2,5);
 hrdbf_app_goto(2);hrdbf_app_eval(CB(visit),0,CB(before4),-1,-1,0);counts(2,5);
 hrdbf_app_eval(CB(visit),0,0,-1,4,0);counts(1,4);
 hrdbf_app_goto(4);hrdbf_app_eval(CB(visit),0,0,-1,-1,1);counts(2,9);
 hrdbf_app_eval(CB(edit),0,0,-1,4,0);rec(4);
 hrdbf_app_close_all();
 open_as("view_cdx.dbf","VIEW",1,1);index_on(1,0,0);hrdbf_app_filter_block(CB(even));
 hrdbf_app_top();rec(2);assert(hrdbf_app_seek(S("C"),0,0));rec(4);
 hrdbf_app_setdel(1);hrdbf_app_delete();hrdbf_app_top();rec(2);hrdbf_app_bottom();rec(2);
 hrdbf_app_goto(4);hrdbf_app_recall();hrdbf_app_setdel(0);hrdbf_app_close_all();
 open_as("parent.dbf","PARENT",0,1);
 open_as("child_ntx.dbf","CHILD",0,1);
 open_as("other.dbf","OTHER",0,1);
 open_as("child_cdx.dbf","GRAND",1,1);
 hrdbf_app_select(2);hrdbf_app_relation(S("NUM"),S("GRAND"));
 hrdbf_app_select(1);hrdbf_app_relation(S("NUM"),S("CHILD"));hrdbf_app_relation_add(S("NUM"),S("OTHER"));
 at(2,1);at(3,1);at(4,2);
 hrdbf_app_skip(1);at(2,2);at(3,2);at(4,1);
 hrdbf_app_skip(1);at(2,4);at(3,4);at(4,4);
 hrdbf_app_top();putnum(2,2);at(2,2);at(3,2);at(4,1);putnum(2,1);
 hrdbf_app_select(2);hrdbf_app_close();hrdbf_app_select(1);hrdbf_app_skip(1);at(3,2);
 hrdbf_app_relation(0,0,0,0);hrdbf_app_top();at(3,2);
 hrdbf_app_close_all();return 0;
}
