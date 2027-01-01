// Run the actual row builder and B01C1 writer. Fake only the Windows
// environment. Decode the resulting bytes with the project's real reader.
#include "hrdbf.h"
#include <assert.h>
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
typedef struct {uint64_t n; char v[16];} Text;
typedef struct {uint64_t t, v;} Cell;
typedef struct {Cell *data; uint64_t n;} Row;
extern size_t hrdbf_build_rows(Row*,size_t,unsigned char*);
extern size_t hrdbf_build_rows_mode(Row*,size_t,unsigned char*,uint64_t);
extern size_t hrdbf_build_dyn_rows(uint64_t,void*,unsigned char*,uint64_t);
typedef struct {uint64_t n,cap,next;Cell *data;uint64_t mark;} Shared;
typedef struct {uint64_t n;Cell data[4];} Owned;
extern long hrdbf_app_createwin_path(const char*,size_t,void*,size_t);
static unsigned char file[3235];
static size_t written;
static int opened;
#define WIN __attribute__((ms_abi))
WIN int hrdbfw_path(const char *s, uint16_t *p){
 assert(!strcmp(s,"example.dbf")); *p=1;return 1;
}
WIN void GetSystemTime(uint16_t *st){st[0]=2026;st[1]=12;st[3]=27;}
WIN long CreateFileW(uint16_t *p,unsigned mode,unsigned share,void *sa,unsigned disp,unsigned attr,void *t){
 assert(*p==1 && mode==0x40000000 && !share && !sa && disp==2 && attr==128 && !t);opened++;return 45;
}
WIN int WriteFile(long h,void *src,unsigned n,unsigned *done,void *over){
 assert(h==45 && n<=sizeof file && !over);memcpy(file,src,n);written=*done=n;return 1;
}
WIN int CloseHandle(long h){assert(h==45);return 1;}
WIN int hrdbfw_create_memo_pair(const uint16_t *p,const unsigned char *img,size_t n){(void)p;(void)img;(void)n;abort();}
WIN void hrdbf_app_fail(char *msg){puts(msg);abort();}
static Row rows[101];static Cell cells[100][4];static Text names[100],types[100];
static void field(int i,const char *s,const char *t,int w,int d){
 names[i].n=strlen(s);strcpy(names[i].v,s);
 types[i].n=strlen(t);strcpy(types[i].v,t);
 cells[i][0]=(Cell){2,(uintptr_t)names[i].v};
 cells[i][1]=(Cell){2,(uintptr_t)types[i].v};
 cells[i][2]=(Cell){9,w};cells[i][3]=(Cell){0,d};
 rows[i]=(Row){cells[i],4};
}
int main(void){
 unsigned char buf[3237]; memset(buf,0x77,sizeof buf);
 hrdbf_area a={0};
 #define BUILD(n) hrdbf_build_rows(rows,n,buf+1)
 assert(!BUILD(0)&&!BUILD(101)&&!BUILD(1));
 field(0,"clave","c",10,0);field(1,"NOMBRE","C",60,0);field(2,"PRECIO","N",12,2);
 field(3,"FECHA","D",8,0);field(4,"ACTIVO","L",1,0);
 cells[0][0].t=4;cells[0][1].t=4; /* owned descriptor cells use same length prefix */
 cells[1][0].t=3;assert(!BUILD(3));cells[1][0].t=4;
 for(int n=3;n<=5;n++){
  size_t z=BUILD(n);assert(z==35+32*n);
  assert(hrdbf_app_createwin_path("example.dbf",n==3?7:11,buf+1,z)==1);
  assert(written==z && file[1]==126 && file[2]==12 && file[3]==27 && file[z-1]==26);
  assert(hrdbf_open(&a,file,z)==HRDBF_OK && a.nfields==n && !a.count);
  assert(!strcmp((char*)a.fields[0].name,"CLAVE") && a.fields[2].decimals==2);
  assert(a.record==(n==3?83:n==4?91:92));hrdbf_close(&a);
 }
 field(1,"CLAVE","N",8,0);assert(!BUILD(2));
 field(1,"1abc","N",8,0);assert(!BUILD(2));
 field(1,"X","N",3,2);assert(!BUILD(2));
 field(1,"X","C",256,0);assert(!BUILD(2));
 field(1,"X","M",4,0);assert(!BUILD(2));
 field(1,"X","C",10,0);rows[1].n=3;assert(!BUILD(2));
 rows[1].n=4;cells[1][2].t=3;assert(!BUILD(2));
 /* Both generic matrix representations borrow exactly the same cells. */
 field(0,"KEY","C",10,0);field(1,"NOTE","M",4,0);
 assert(hrdbf_build_rows_mode(rows,2,buf+1,1)==99);
 assert(buf[1]==0xf5 && buf[1+64+16]==4);
 assert(!hrdbf_build_rows_mode(rows,2,buf+1,2));
 field(1,"NOTE","M",10,0);
 assert(hrdbf_build_rows_mode(rows,2,buf+1,2)==99 && buf[1]==0x83);
 assert(!hrdbf_build_rows_mode(rows,2,buf+1,1));
 Owned x={4,{{0,0}}},y={4,{{0,0}}},outer={2,{{0,0}}};
 memcpy(x.data,cells[0],sizeof x.data);memcpy(y.data,cells[1],sizeof y.data);
 outer.data[0]=(Cell){8,(uintptr_t)x.data};outer.data[1]=(Cell){8,(uintptr_t)y.data};
 assert(hrdbf_build_dyn_rows(8,outer.data,buf+1,2)==99 && buf[1]==0x83);
 Shared sx={4,4,0,x.data,0},sy={4,4,0,y.data,0},so={2,2,0,outer.data,0};
 outer.data[0]=(Cell){16,(uintptr_t)&sx};outer.data[1]=(Cell){16,(uintptr_t)&sy};
 assert(hrdbf_build_dyn_rows(16,&so,buf+1,2)==99 && buf[1]==0x83);
 y.data[3].v=1; assert(!hrdbf_build_dyn_rows(16,&so,buf+1,2));y.data[3].v=0;
 sy.n=3;assert(!hrdbf_build_dyn_rows(16,&so,buf+1,2));sy.n=4;
 so.n=3;assert(!hrdbf_build_dyn_rows(16,&so,buf+1,2));so.n=2;
 outer.data[0].t=0;assert(!hrdbf_build_dyn_rows(16,&so,buf+1,2));outer.data[0].t=16;
 assert(!hrdbf_build_dyn_rows(0,&so,buf+1,2));
 assert(!hrdbf_build_dyn_rows(16,NULL,buf+1,2));
 field(1,"STAMP","=",8,0);
 assert(hrdbf_build_rows_mode(rows,2,buf+1,0)==99 && buf[1+64+11]=='=' && buf[1+64+18]==4);
 field(1,"FLOAT","F",12,3);field(2,"INT","I",4,0);field(3,"CURRENCY","I",8,4);
 field(4,"DOUBLE","B",8,2);field(5,"TIME","T",8,0);field(6,"TS","@",8,0);
 size_t extended=BUILD(7);assert(extended==259);
 assert(hrdbf_open(&a,buf+1,extended)==HRDBF_OK && a.nfields==7);hrdbf_close(&a);
 field(2,"INT","I",6,0);assert(!BUILD(7));field(2,"INT","I",4,0);
 field(4,"DOUBLE","B",4,0);assert(!BUILD(7));
 puts("PASS Dyn tag-8/tag-16 matrices, DBT/FPT, stamp, F/I/B/T/@ and invalid shapes");
 for(int i=0;i<100;i++){char s[12];sprintf(s,"ABCDEF%04d",i);field(i,s,"C",255,0);}
 assert(BUILD(100)==3235 && buf[0]==0x77 && buf[3236]==0x77);
 assert(hrdbf_open(&a,buf+1,3235)==HRDBF_OK && a.record==25501);
 assert(opened==3);puts("rows OK");
}
