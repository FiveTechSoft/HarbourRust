#include "hrdyn.h"
/* Own MIT compiler-facing single-area adapter. */
#include "hrdbf_file.h"
#include "hrvalue.h"
#ifdef _WIN32
#define HRDBF_APP_PATH_MAX 260
#else
#define HRDBF_APP_PATH_MAX 4096
#endif
/* C static storage supplies zero-init by construction. No caller-init grant. */
/* D6a: work-area table. All per-area state of the single-area adapter now lives in one
 * slot; the old names are macros over the selected slot, so a program that only uses
 * slot 0 runs the same code as before. HRDBF_NAREAS is a declared limit (Harbour
 * allows many more); area numbers are 1-based like Select(). */
#define HRDBF_NAREAS 8
#define HRDBF_ALIAS_MAX 64
typedef struct {
 hrdbf_file state;
 hrntx_file order;
 uint64_t pos;
 unsigned found_flag;
 unsigned order_active;
 unsigned cdx;
 unsigned char basename[HRDBF_APP_PATH_MAX];
 size_t baselen;
 char ntxpath[HRDBF_APP_PATH_MAX];
 unsigned structural;
 int shared;
 unsigned char alias[HRDBF_ALIAS_MAX];
 size_t alias_len;
} hrdbf_wa;
static hrdbf_wa hrdbf_wa_tab[HRDBF_NAREAS];
static unsigned hrdbf_wa_cur;
#ifndef _WIN32
static char hrdbf_app_struct_path[HRDBF_NAREAS][HRDBF_APP_PATH_MAX];
#endif
#define hrdbf_app_state (hrdbf_wa_tab[hrdbf_wa_cur].state)
#define hrdbf_app_order (hrdbf_wa_tab[hrdbf_wa_cur].order)
#define hrdbf_app_pos (hrdbf_wa_tab[hrdbf_wa_cur].pos)
#define hrdbf_app_found_flag (hrdbf_wa_tab[hrdbf_wa_cur].found_flag)
#define hrdbf_app_order_active (hrdbf_wa_tab[hrdbf_wa_cur].order_active)
#define hrdbf_app_cdx (hrdbf_wa_tab[hrdbf_wa_cur].cdx)
#define hrdbf_app_basename (hrdbf_wa_tab[hrdbf_wa_cur].basename)
#define hrdbf_app_baselen (hrdbf_wa_tab[hrdbf_wa_cur].baselen)
#define hrdbf_app_ntxpath (hrdbf_wa_tab[hrdbf_wa_cur].ntxpath)
#define hrdbf_app_struct (hrdbf_wa_tab[hrdbf_wa_cur].structural)
#define hrdbf_app_shared (hrdbf_wa_tab[hrdbf_wa_cur].shared)
/* C static storage supplies zero-init by construction. No caller-init grant. */




/* x4: the single admitted order can be deselected (dbSetOrder(0) or an
 * order number outside the bag) while its entries stay open for a later
 * dbSetOrder(1) re-selection, exactly as Harbour keeps the bag open. */




/* D7: the saved path of the one admitted NTX index, for the close-time
 * flush of a dirty (rebuilt) index image. Empty for CDX bags, which stay
 * write-rejected. */

/* Structural CDX (measured against real Harbour, native Windows): a DBFCDX
 * open also opens <dir>/<base>.cdx whenever that file exists, with or
 * without the production flag in header byte 28; a missing file is silent.
 * The bag opens with no controlling order (natural order, AUTORDER 0);
 * dbSetOrder(1) selects it and ordListAdd() of the same bag selects it and
 * goes top. 0 none, 1 open bag, 2 present on a writable open (index writes
 * are outside this increment), 3 present but not admitted by the reader,
 * 4 present on a shared open (the index lock protocol is outside this
 * increment). */

/* shared=.T. readonly=.T.: the table is snapshotted at open while other
 * processes may keep it open for writing; no index is admitted. */

/* Path character for "same file, other extension": ASCII case-insensitive,
 * and on Windows '\' and '/' are one separator. */
static unsigned char hrdbf_app_pathc(unsigned char c){
#ifdef _WIN32
 if(c=='\\')c='/';
#endif
 return cxupper(c);
}
static void hrdbf_app_write(const char *msg){
 size_t n=0;while(msg[n])n++;
#ifdef _WIN32
 {DWORD written;WriteFile(GetStdHandle(STD_ERROR_HANDLE),msg,(DWORD)n,&written,0);}
#else
 syscall3(1,2,(long)msg,n);
#endif
}
static void hrdbf_app_exit(void){
 unsigned k;
 for(k=0;k<HRDBF_NAREAS;k++){hrntx_file_close(&hrdbf_wa_tab[k].order);hrdbf_file_close(&hrdbf_wa_tab[k].state);}
#ifdef _WIN32
 ExitProcess(1);
#else
 syscall3(60,1,0,0);
#endif
 __builtin_unreachable();
}
static void hrdbf_app_fail(const char *msg){hrdbf_app_write(msg);hrdbf_app_exit();}
static void hrdbf_app_fail2(const char *prefix,const char *detail){
 hrdbf_app_write(prefix);hrdbf_app_write(detail);hrdbf_app_write("\n");hrdbf_app_exit();
}
#ifndef _WIN32
/* Create new files only. Finish the auxiliary first and never truncate an
 * existing path. Roll back only names this call created. */
static int hrdbf_app_create_new(const char *path,const unsigned char *data,size_t len){
 long fd,w;size_t pos=0;
 do{fd=syscall3(2,(long)path,0x800c1,0666);}while(fd==-4); /* CLOEXEC|EXCL|CREAT|WRONLY */
 if(fd<0)return 0;
 while(pos<len){
  w=syscall3(1,fd,(long)(data+pos),len-pos);
  if(w==-4)continue;
  if(w<=0)break;
  pos+=(size_t)w;
 } /* A successful write must cover every byte. */
 w=syscall3(3,fd,0,0);
 if(pos==len&&w>=0)return 1;
 if(syscall3(87,(long)path,0,0)<0)return -1;
 return 0;
} /* end of exclusive single-file creation */
static const unsigned char hrdbf_app_empty_memo[512]={1,0,0,0,0,2,0,0,72,97,114,98,111,117,114};
uint64_t hrdbf_app_creatememo(const unsigned char *name,size_t len,const unsigned char *dbf,size_t size){
 char path[HRDBF_APP_PATH_MAX],memo[HRDBF_APP_PATH_MAX];size_t stem=len;int result;
 if(!len||len>sizeof(path)-5||name[len-1]=='/')hrdbf_app_fail("hbc: DBF memo creation path is invalid\n");
 for(size_t i=0;i!=len;++i){
  unsigned char ch=name[i];
  if(ch==0)hrdbf_app_fail("hbc: DBF memo creation path contains NUL\n");
  path[i]=(char)ch;
 } /* Copy and validate the complete path before looking for its suffix. */
 path[len]=0;
 for(size_t cursor=len;cursor!=0;){
  const char ch=path[--cursor];
  if(ch=='/')break;
  if(ch=='.'){stem=cursor;break;}
 } /* Scan backward so an earlier dot or directory cannot replace the final suffix. */
 if(len-stem==4&&path[stem+1]=='d'&&path[stem+2]=='b'&&path[stem+3]=='t')
  hrdbf_app_fail("hbc: DBF and memo paths must differ\n");
 for(size_t prefix=0;prefix!=stem;++prefix)memo[prefix]=path[prefix];
 memo[stem]='.';memo[stem+1]='d';memo[stem+2]='b';memo[stem+3]='t';memo[stem+4]=0;
 result=hrdbf_app_create_new(memo,hrdbf_app_empty_memo,sizeof hrdbf_app_empty_memo);
 if(result<0)hrdbf_app_fail("hbc: DBF memo auxiliary creation failed and its incomplete file could not be removed\n");
 if(!result)hrdbf_app_fail("hbc: DBF memo auxiliary creation failed (new files only)\n");
 result=hrdbf_app_create_new(path,dbf,size);
 if(result<=0){
  int failed=syscall3(87,(long)memo,0,0)<0;
  if(result<0||failed)hrdbf_app_fail("hbc: DBF memo table creation failed and rollback could not remove all new files\n");
  hrdbf_app_fail("hbc: DBF memo table creation failed (new files only)\n");
 } /* Never replace an existing DBF, even if its DBT was missing. */
 return 1;
} /* end of DBF+DBT creation */
#endif
static void hrdbf_app_require(void){if(!hrdbf_app_state.area.open)hrdbf_app_fail("hbc: DBF no workarea is open\n");}
void hrdbf_app_close(void){
 hrdbf_error a,b;
 if(hrntx_file_flush(&hrdbf_app_order,hrdbf_app_ntxpath))hrdbf_app_fail("hbc: DBF index flush failed\n");
 a=hrntx_file_close(&hrdbf_app_order);b=hrdbf_file_close(&hrdbf_app_state);
 hrdbf_app_found_flag=0;hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_struct=0;hrdbf_app_shared=0;hrdbf_app_ntxpath[0]=0;hrdbf_wa_tab[hrdbf_wa_cur].alias_len=0;
 if(a||b)hrdbf_app_fail("hbc: DBF/NTX close failed\n");
}
/* D6a: program exit and fatal exits close every open area (flushing dirty indexes). */
void hrdbf_app_close_all(void){
 unsigned k;
 for(k=0;k<HRDBF_NAREAS;k++){hrdbf_wa_cur=k;hrdbf_app_close();}
 hrdbf_wa_cur=0;
}
static void hrdbf_app_open_impl(const unsigned char *p,size_t len,uint64_t new_area,uint64_t cdx,uint64_t writable,const unsigned char *ap,size_t alen){
 char path[HRDBF_APP_PATH_MAX];size_t i,start=0,end;hrdbf_error e;
 if(new_area){unsigned k;for(k=0;k<HRDBF_NAREAS;k++)if(!hrdbf_wa_tab[k].state.area.open)break;
  if(k==HRDBF_NAREAS)hrdbf_app_fail("hbc: DBF only 8 workareas are supported (USE NEW with all of them open)\n");
  hrdbf_wa_cur=k;}
 if(!len||len>=sizeof path)hrdbf_app_fail("hbc: DBF filename length outside supported range\n");
 for(i=0;i<len;i++){if(!p[i])hrdbf_app_fail("hbc: DBF filename contains NUL\n");path[i]=(char)p[i];}path[len]=0;
 if(hrntx_file_close(&hrdbf_app_order))hrdbf_app_fail("hbc: DBF index close failed\n");
 hrdbf_app_found_flag=0;hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_struct=0;hrdbf_app_ntxpath[0]=0;
 hrdbf_app_cdx=cdx!=0;
 /* writable: 0 readonly exclusive, 1 read-write exclusive, 2 readonly shared. */
 if(writable>2)hrdbf_app_fail("hbc: DBF open mode outside supported range\n");
 hrdbf_app_shared=writable==2;
 for(i=0;i<len;i++)if(p[i]=='/'
#ifdef _WIN32
 ||p[i]=='\\'
#endif
 )start=i+1;
 end=len;for(i=start;i<len;i++)if(p[i]=='.')end=i;
 /* The table path without its extension (pathc-folded): an index with the
  * same stem is the structural bag, one in another directory is not. */
 hrdbf_app_baselen=end;
 for(i=0;i<end;i++)hrdbf_app_basename[i]=hrdbf_app_pathc(p[i]);
 {/* D6a: alias = ALIAS name, else the upper-cased file stem; unique among the open areas. */
  unsigned char al[HRDBF_ALIAS_MAX];size_t an=0,k;
  if(ap){for(k=0;k<alen;k++){if(an>=HRDBF_ALIAS_MAX-1)hrdbf_app_fail("hbc: DBF alias longer than 63 characters\n");al[an++]=cxupper(ap[k]);}}
  else{for(k=start;k<end;k++){if(an>=HRDBF_ALIAS_MAX-1)hrdbf_app_fail("hbc: DBF alias longer than 63 characters\n");al[an++]=cxupper(p[k]);}}
  for(k=0;k<HRDBF_NAREAS;k++){
   if(k==hrdbf_wa_cur||!hrdbf_wa_tab[k].state.area.open||hrdbf_wa_tab[k].alias_len!=an)continue;
   {size_t j;for(j=0;j<an;j++)if(hrdbf_wa_tab[k].alias[j]!=al[j])break;
    if(j==an)hrdbf_app_fail("hbc: DBF alias already in use by another open workarea\n");}
  }
  for(k=0;k<an;k++)hrdbf_wa_tab[hrdbf_wa_cur].alias[k]=al[k];
  hrdbf_wa_tab[hrdbf_wa_cur].alias_len=an;
 }
 e=hrdbf_file_open(&hrdbf_app_state,path,(int)writable);
 if(e){
  /* D1.1: exact reason from the OS layer or the decoder, code fallback. */
  const char *d=hrdbf_app_state.diag[0]?hrdbf_app_state.diag:hrdbf_app_state.area.diag;
  if(!d[0])d=e==HRDBF_IO?"I/O error":e==HRDBF_MEMORY?"out of memory":
            e==HRDBF_LIMIT?"size or field-count limit exceeded":
            e==HRDBF_VERSION?"unsupported table version or header flags":
            e==HRDBF_TYPE?"unsupported field type":
            e==HRDBF_DATA?"record content invalid":"table format not supported";
  hrdbf_app_fail2("hbc: DBF open rejected: ",d);
 }
#ifndef _WIN32
 hrdbf_app_struct_path[hrdbf_wa_cur][0]=0;
#endif
  if(hrdbf_app_cdx&&end+4<sizeof path){
   path[end]='.';path[end+1]='c';path[end+2]='d';path[end+3]='x';path[end+4]=0;
#ifndef _WIN32
   for(size_t off=0;off<=end+4;off++)hrdbf_app_struct_path[hrdbf_wa_cur][off]=path[off];
#endif
   if(!hrntx_file_missing(path)){
    /* D7b: a structural CDX on a writable open opens like the readonly
     * case - index maintenance now covers it. The shared-open lock
     * protocol stays outside (struct 4). */
    if(hrdbf_app_shared)hrdbf_app_struct=4;
    else{
     hrdbf_app_struct=hrntx_file_open(&hrdbf_app_order,path,&hrdbf_app_state.area,1)?3:1;
     if(hrdbf_app_struct==1){size_t k;for(k=0;k<=end+4&&k<sizeof hrdbf_app_ntxpath;k++)hrdbf_app_ntxpath[k]=path[k];}
    }
   }
 }
}
static void hrdbf_app_struct_check(void){
 if(hrdbf_app_struct==2)hrdbf_app_fail("hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\n");
 if(hrdbf_app_struct==3)hrdbf_app_fail("hbc: structural CDX present but not admitted (one tag, subset, size or format)\n");
 if(hrdbf_app_struct==4)hrdbf_app_fail("hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\n");
}
static void hrdbf_app_order_sync(void){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 d->recno=hrdbf_app_pos<x->count?x->entries[hrdbf_app_pos].recno:(uint64_t)d->count+1;
 d->eof=hrdbf_app_pos>=x->count;
}
/* The compiler stages the literal ALIAS name just before the open call (two-argument call, so the
 * open entry keeps its five-argument ABI in both blobs); the open consumes it. With nothing staged
 * the alias is the upper-cased file stem. */
static unsigned char hrdbf_app_stage[HRDBF_ALIAS_MAX];
static size_t hrdbf_app_stage_len;
static unsigned hrdbf_app_stage_set;
void hrdbf_app_alias_stage(const unsigned char *p,size_t len){
 size_t i;
 if(len>=HRDBF_ALIAS_MAX)hrdbf_app_fail("hbc: DBF alias longer than 63 characters\n");
 for(i=0;i<len;i++)hrdbf_app_stage[i]=p[i];
 hrdbf_app_stage_len=len;hrdbf_app_stage_set=1;
}
void hrdbf_app_open(const unsigned char *p,size_t len,uint64_t new_area,uint64_t cdx,uint64_t writable){
 const unsigned char *ap=hrdbf_app_stage_set?hrdbf_app_stage:0;size_t alen=hrdbf_app_stage_len;
 hrdbf_app_stage_set=0;hrdbf_app_stage_len=0;
 hrdbf_app_open_impl(p,len,new_area,cdx,writable,ap,alen);
}
/* D6a: area selection. Numbers are 1-based; 0 selects the first free area. */
void hrdbf_app_select(int64_t n){
 if(n==0){unsigned k;for(k=0;k<HRDBF_NAREAS;k++)if(!hrdbf_wa_tab[k].state.area.open)break;
  if(k==HRDBF_NAREAS)hrdbf_app_fail("hbc: DBF SELECT 0 with all 8 supported workareas open\n");
  hrdbf_wa_cur=k;return;}
 if(n<1||n>HRDBF_NAREAS)hrdbf_app_fail("hbc: DBF SELECT outside the 8 supported workareas\n");
 hrdbf_wa_cur=(unsigned)(n-1);
}
int64_t hrdbf_app_alias_area(const unsigned char *p,size_t len){
 unsigned k;size_t j;
 for(k=0;k<HRDBF_NAREAS;k++){
  if(!hrdbf_wa_tab[k].state.area.open||hrdbf_wa_tab[k].alias_len!=len)continue;
  for(j=0;j<len;j++)if(hrdbf_wa_tab[k].alias[j]!=cxupper(p[j]))break;
  if(j==len)return (int64_t)k+1;
 }
 return 0;
}
void hrdbf_app_select_alias(const unsigned char *p,size_t len){
 int64_t a=hrdbf_app_alias_area(p,len);
 if(!a)hrdbf_app_fail("hbc: DBF SELECT: alias is not open\n");
 hrdbf_wa_cur=(unsigned)(a-1);
}
/* D6b: select the area of an alias for one access; returns the previous 1-based area, 0 when the alias is not open. */
int64_t hrdbf_app_alias_enter(const unsigned char *p,size_t len){
 int64_t a=hrdbf_app_alias_area(p,len),prev=(int64_t)hrdbf_wa_cur+1;
 if(!a)return 0;
 hrdbf_wa_cur=(unsigned)(a-1);return prev;
}
int64_t hrdbf_app_selected(void){return (int64_t)hrdbf_wa_cur+1;}
uint64_t hrdbf_app_used(void){return hrdbf_app_state.area.open!=0;}
hrv_cell hrdbf_app_alias(int64_t n,void *(*copy)(const void*,size_t)){
 hrv_cell c;const hrdbf_wa *w=&hrdbf_wa_tab[hrdbf_wa_cur];
 if(n!=0){if(n<1||n>HRDBF_NAREAS)w=0;else w=&hrdbf_wa_tab[n-1];}
 c.tag=HRV_STR_OWN;
 c.payload=(uint64_t)copy(w&&w->state.area.open?w->alias:(const unsigned char*)"",w&&w->state.area.open?w->alias_len:0);
 if(!c.payload)hrdbf_app_fail("hbc: DBF alias string allocation failed\n");
 return c;
}
/* MEMO-2 (SET DELETED): global flag, physical order only. Semantics measured on the oracle: top/bottom and every
 * skip step land on the nearest record whose delete flag is blank; explicit goto is never filtered; running out
 * forwards leaves Eof at count+1; running out backwards lands on the first visible record with Bof set (all
 * records deleted: record count+1 with Bof set and Eof clear after a skip, both set after top/bottom). */
static int hrdbf_app_set_del;
int64_t hrdbf_app_setdel(int64_t v){int64_t o=hrdbf_app_set_del;if(v>=0)hrdbf_app_set_del=v!=0;return o;}
static int hrdbf_app_dl(const hrdbf_area*d,uint64_t r){return d->bytes[d->header+(size_t)(r-1)*d->record]=='*';}
static void hrdbf_app_del_index_check(void){
 if(hrdbf_app_order.index.bytes&&hrdbf_app_order_active)hrdbf_app_fail("hbc: SET DELETED ON with an active index order is outside the admitted subset\n");
}
static void hrdbf_app_del_first(hrdbf_area*d){
 uint64_t r=1;while(r<=d->count&&hrdbf_app_dl(d,r))r++;
 d->recno=r;d->bof=d->eof=r>d->count;
}
static void hrdbf_app_del_last(hrdbf_area*d){
 uint64_t r=d->count;while(r&&hrdbf_app_dl(d,r))r--;
 if(r){d->recno=r;d->bof=d->eof=0;}else{d->recno=(uint64_t)d->count+1;d->bof=d->eof=1;}
}
static void hrdbf_app_del_skip(hrdbf_area*d,int64_t n){
 uint64_t k,r;
 if(!n)return;
 d->bof=0;
 if(n>0){
  for(k=(uint64_t)n;k;k--){
   r=d->recno;
   if(r>d->count){d->eof=1;return;}
   do r++;while(r<=d->count&&hrdbf_app_dl(d,r));
   d->recno=r;
   if(r>d->count){d->eof=1;return;}
  }
  d->eof=0;return;
 }
 for(k=(uint64_t)(-(n+1))+1;k;k--){
  r=d->recno;if(r>d->count+1)r=d->count+1;
  do r--;while(r&&hrdbf_app_dl(d,r));
  if(!r){
   hrdbf_app_del_first(d);d->bof=1;d->eof=0;return;
  }
  d->recno=r;
 }
 d->eof=0;
}
void hrdbf_app_top(void){
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(hrdbf_app_set_del){hrdbf_app_del_index_check();hrdbf_app_del_first(&hrdbf_app_state.area);return;}
 if(!(hrdbf_app_order.index.bytes&&hrdbf_app_order_active)){hrdbf_top(&hrdbf_app_state.area);return;}
 hrdbf_app_pos=0;hrdbf_app_order_sync();hrdbf_app_state.area.bof=!hrdbf_app_order.index.count;
}
void hrdbf_app_bottom(void){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(hrdbf_app_set_del){hrdbf_app_del_index_check();hrdbf_app_del_last(d);return;}
 if(!(x->bytes&&hrdbf_app_order_active)){d->recno=d->count?d->count:1;d->bof=d->eof=!d->count;return;}
 hrdbf_app_pos=x->count?x->count-1:0;hrdbf_app_order_sync();d->bof=!x->count;
}
void hrdbf_app_skip(int64_t n){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;uint64_t m;
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(hrdbf_app_set_del){hrdbf_app_del_index_check();hrdbf_app_del_skip(d,n);return;}
 if(!(x->bytes&&hrdbf_app_order_active)){hrdbf_skip(d,n);return;}
 if(!n)return;
 d->bof=0;
 if(n>0){m=(uint64_t)n;hrdbf_app_pos=m>x->count-hrdbf_app_pos?x->count:hrdbf_app_pos+m;}
 else{m=(uint64_t)(-(n+1))+1;if(m>hrdbf_app_pos){hrdbf_app_pos=0;d->bof=1;}else hrdbf_app_pos-=m;}
 hrdbf_app_order_sync();
}

/* TYPES-10: INDEX ON <field> TO <file> [DESCENDING], native creation. The
 * oracle (probes t10 c1/o1/o2/st2/x1) creates or silently truncates the
 * file (open or not), closes any open order, installs the new one as the
 * active order and leaves the pointer at its top; without an open table it
 * raises DBCMD/2001 (a GUI box that hangs under -gtstd, so a named failure
 * here). The key is one bare field: character (raw bytes), date (8 raw
 * bytes) or timestamp (17-byte encoded, TYPES-8). Numeric keys are
 * measured but unimplemented (negative-key complement code, probe k3). */
uint64_t hrdbf_app_indexon(const unsigned char*fp,size_t flen,const unsigned char*pp,size_t plen,uint64_t desc){
 char path[HRDBF_APP_PATH_MAX];size_t i,dot=0,last=0;unsigned field;hrdbf_error err;
 hrdbf_app_require();
 if(!plen||plen>sizeof(path)-5)hrdbf_app_fail("hbc: DBF index filename length outside supported range\n");
 for(i=0;i<plen;i++){if(!pp[i])hrdbf_app_fail("hbc: DBF index filename contains NUL\n");path[i]=(char)pp[i];if(pp[i]=='/'
#ifdef _WIN32
 ||pp[i]=='\\'
#endif
 )last=i+1;}
 for(i=last;i<plen;i++)if(pp[i]=='.')dot=1;
 if(!dot){path[plen++]='.';path[plen++]='n';path[plen++]='t';path[plen++]='x';}path[plen]=0;
 field=HRDBF_MAX_FIELDS;
 for(i=0;i<hrdbf_app_state.area.nfields&&flen<=11;i++){
  size_t j;const hrdbf_field*fd=&hrdbf_app_state.area.fields[i];
  for(j=0;j<flen&&j<11&&fd->name[j]&&cxupper(fp[j])==cxupper(fd->name[j]);j++);
  if(j==flen&&(j==11||!fd->name[j])){field=(unsigned)i;break;}
 }
 if(field==HRDBF_MAX_FIELDS)hrdbf_app_fail("hbc: DBF index key field not found in the open table\n");
 {unsigned ty=hrdbf_app_state.area.fields[field].type;
  if(ty=='N')hrdbf_app_fail("hbc: DBF INDEX ON over a numeric field is outside this increment (negative-key encoding measured, unimplemented)\n");
  if(ty!='C'&&ty!='D'&&ty!='@'&&ty!='T')hrdbf_app_fail("hbc: DBF INDEX ON over this field type is outside this increment (character, date and timestamp keys)\n");}
 if(hrdbf_app_shared)hrdbf_app_fail("hbc: DBF index creation on a shared=.T. open is outside this increment (index lock protocol)\n");
 {unsigned ty=hrdbf_app_state.area.fields[field].type;uint32_t w=(ty=='@'||ty=='T')?17:hrdbf_app_state.area.fields[field].width;uint32_t mx=(1022/(w+8+2))-1;mx&=~1u;
  if((uint32_t)hrdbf_app_state.area.count>mx)hrdbf_app_fail("hbc: DBF INDEX ON over more than one index page is outside this increment (the oracle's page split follows the physical record order, probe mp1)\n");}
 if(hrdbf_app_order.index.bytes){
  if(hrntx_file_flush(&hrdbf_app_order,hrdbf_app_ntxpath))hrdbf_app_fail("hbc: DBF index flush failed\n");
  if(hrntx_file_close(&hrdbf_app_order))hrdbf_app_fail("hbc: DBF index close failed\n");
  hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_ntxpath[0]=0;
 }
 err=hrntx_file_create(&hrdbf_app_order,path,&hrdbf_app_state.area,field,fp,flen,desc?1:0);
 if(err)hrdbf_app_fail(err==HRDBF_LIMIT?"hbc: DBF INDEX ON over more than one index page is outside this increment (the oracle's page split follows the physical record order, probe mp1)\n":err==HRDBF_TYPE?"hbc: DBF INDEX ON over this field type is outside this increment (character, date and timestamp keys)\n":"hbc: DBF index creation failed (format or I/O)\n");
 {size_t k;for(k=0;k<=plen&&k<sizeof hrdbf_app_ntxpath;k++)hrdbf_app_ntxpath[k]=path[k];}
 hrdbf_app_order_active=1;hrdbf_app_top();return 1;
}

#ifndef _WIN32
uint64_t hrdbf_app_indextag(const unsigned char *field,size_t fl,const unsigned char *tag,size_t tl){
 hrdbf_file *f=&hrdbf_app_state;hrdbf_area *d=&f->area;
 const char *path=hrdbf_app_struct_path[hrdbf_wa_cur];
 size_t pos,which=d->nfields,got,sort_size;unsigned width;
 unsigned char *image,*work,flag;hrntx_index shape={0};
 hrdbf_app_require();
 if(!hrdbf_app_cdx)hrdbf_app_fail("hbc: INDEX ON TAG requires a DBFCDX workarea\n");
 if(!f->writable||hrdbf_app_shared||!*path)hrdbf_app_fail("hbc: INDEX ON TAG requires a writable exclusive DBFCDX workarea\n");
 if(hrdbf_app_order.index.bytes||!hrntx_file_missing(path))hrdbf_app_fail("hbc: adding a tag to an existing CDX is outside this increment\n");
 if(tl==0||tl>10||fl==0||fl>10)hrdbf_app_fail("hbc: CDX field and tag names must be 1 to 10 characters\n");
 for(pos=0;pos<tl;pos++){
  unsigned ch=tag[pos];
  if(!(ch=='_'||(ch>='A'&&ch<='Z')||(ch>='0'&&ch<='9')))hrdbf_app_fail("hbc: CDX tag requires an ordinary identifier\n");
 } /* The directory entry stores the normalized tag. */
 for(pos=0;pos<d->nfields;pos++){
  const unsigned char *nm=d->fields[pos].name;size_t k=0;
  while(k<fl&&cxupper(nm[k])==field[k])++k;
  if(k==fl&&nm[k]==0){which=pos;break;}
 } /* Resolve the declared field in the current table. */
 if(which==d->nfields||d->fields[which].type!='C')hrdbf_app_fail("hbc: first structural CDX tag requires a character field\n");
 width=d->fields[which].width;
 /* The existing writer uses at most four entry bytes when the count is
  * this small. Bound by its uncompressed leaf capacity, not the oracle's
  * larger compressed capacity. */
 if(width>240||d->count>488u/(width+4u))hrdbf_app_fail("hbc: first structural CDX tag exceeds the single-leaf subset\n");
 flag=f->owned[28];
 if(flag&1)hrdbf_app_fail("hbc: DBF already declares a structural index\n");
 image=allocate(3072);sort_size=(size_t)(d->count+1)*16;work=allocate(sort_size);
 if(!image||!work)hrdbf_app_fail("hbc: CDX creation allocation failed\n");
 shape.width=(uint16_t)width;shape.field=(uint16_t)which;
 hrcdx_seed_first(image,tag,tl,field,fl,width);
 got=hrcdx_build(image,image,3072,&shape,d,work,sort_size);
 if(got!=3072)hrdbf_app_fail("hbc: CDX single-leaf image construction failed\n");
 {int made=hrdbf_app_create_new(path,image,got);
  if(made<0)hrdbf_app_fail("hbc: CDX creation failed and the incomplete new index could not be removed\n");
  if(!made)hrdbf_app_fail("hbc: CDX exclusive creation failed; existing files are not replaced\n");
 } /* A failed exclusive open never owns an existing path. */
 syscall3(11,(long)image,3072,0);syscall3(11,(long)work,sort_size,0);
 if(hrntx_file_open(&hrdbf_app_order,path,d,1)){
  if(syscall3(87,(long)path,0,0)<0)hrdbf_app_fail("hbc: CDX reopen failed and the new index could not be removed\n");
  hrdbf_app_fail("hbc: CDX creation could not reopen the new tag\n");
 } /* Do not mark the DBF before its new index can be read. */
 {long r;unsigned char marked=(unsigned char)(flag|1);
  do{r=syscall4(18,f->fd,(long)&marked,1,28);}while(r==-4);
  if(r!=1){
   if(syscall3(87,(long)path,0,0)<0)hrdbf_app_fail("hbc: DBF structural flag write failed and the new CDX could not be removed\n");
   hrdbf_app_fail("hbc: CDX creation could not mark the DBF header\n");
  } /* On error remove only the index exclusively created above. */
  f->owned[28]=marked;
 }
 for(size_t off=0;;off++){hrdbf_app_ntxpath[off]=path[off];if(!path[off])break;}
 hrdbf_app_struct=1;hrdbf_app_order_active=1;hrdbf_app_top();return 1;
} /* end of first structural CDX creation */
#endif

uint64_t hrdbf_app_order_add(const unsigned char*p,size_t len){
 char path[HRDBF_APP_PATH_MAX];size_t i,last=0,end;int dot=0,same=1;hrdbf_error err;
 hrdbf_app_require();
 if(!len||len>sizeof(path)-5)hrdbf_app_fail("hbc: DBF index filename length outside supported range\n");
 for(i=0;i<len;i++){if(!p[i])hrdbf_app_fail("hbc: DBF index filename contains NUL\n");path[i]=(char)p[i];if(p[i]=='/'
#ifdef _WIN32
 ||p[i]=='\\'
#endif
 )last=i+1;}
 end=len;for(i=last;i<len;i++)if(p[i]=='.'){dot=1;end=i;}
 if(hrdbf_app_cdx&&end==hrdbf_app_baselen){
  for(i=0;i<end;i++)if(hrdbf_app_pathc(p[i])!=hrdbf_app_basename[i])same=0;
 }else same=0;
 /* The structural bag is already open: Harbour selects its order and goes
  * top (measured), it does not open a second copy. */
 if(same&&hrdbf_app_struct==1){hrdbf_app_order_active=1;hrdbf_app_top();return 1;}
 if(same)hrdbf_app_struct_check();
 if(hrdbf_app_shared)hrdbf_app_fail("hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\n");
 if(hrdbf_app_order.index.bytes)hrdbf_app_fail("hbc: DBF index only one index is supported\n");
 if(!dot){path[len++]='.';path[len++]=hrdbf_app_cdx?'c':'n';path[len++]=hrdbf_app_cdx?'d':'t';path[len++]='x';}path[len]=0;
  err=hrntx_file_open(&hrdbf_app_order,path,&hrdbf_app_state.area,hrdbf_app_cdx);
  if(err)hrdbf_app_fail(hrdbf_app_cdx&&err==HRDBF_TYPE?"hbc: CDX direct character key field width must be <=240\n":"hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\n");
  {size_t k;for(k=0;k<=len&&k<sizeof hrdbf_app_ntxpath;k++)hrdbf_app_ntxpath[k]=path[k];}
  hrdbf_app_order_active=1;hrdbf_app_top();return 1;
}
void hrdbf_app_order_clear(void){
 hrdbf_app_require();
 if(hrntx_file_flush(&hrdbf_app_order,hrdbf_app_ntxpath))hrdbf_app_fail("hbc: DBF index flush failed\n");
 if(hrntx_file_close(&hrdbf_app_order))hrdbf_app_fail("hbc: DBF index close failed\n");
 hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_ntxpath[0]=0;
}
/* D7: LOCATE sets the found flag of the selected area. */
void hrdbf_app_set_found(int64_t v){hrdbf_app_require();hrdbf_app_found_flag=v!=0;}
uint64_t hrdbf_app_found(void){hrdbf_app_require();return hrdbf_app_found_flag;}
uint64_t hrdbf_app_seek(const unsigned char*p,size_t n,uint64_t soft,uint64_t last){
 int found;hrntx_index*x=&hrdbf_app_order.index;hrdbf_app_require();
 /* Harbour DBFNTX/1201: a seek without the controlling order is a
  * run-time error, not a natural-order scan; the bag may still be open
  * after dbSetOrder(0), so the active flag is what decides here. */
 if(!(x->bytes&&hrdbf_app_order_active))hrdbf_app_fail("hbc: DBF index seek requires an open index\n");
 hrdbf_app_pos=hrntx_seek(x,p,n,soft!=0,last!=0,&found);hrdbf_app_found_flag=found;hrdbf_app_order_sync();hrdbf_app_state.area.bof=!hrdbf_app_cdx&&!x->count;return found;
}
/* Dyn seek entry: a field read or a Dyn local. Measured against real
 * Harbour (o7-o14, native Windows):
 * - character cells (owned/borrowed, length header at payload[-1]) seek
 *   by bytes, width-truncated like the ordinary path;
 * - numeric cells convert to a ZERO-padded integer key string with the
 *   index key width: the value rounds half away from zero first
 *   (3.4->"000003", 3.6->"000004", 2.5->"000003", -1 below the range);
 * - every other kind (NIL, logical, date) is a guaranteed miss with the
 *   cursor past the last entry (recno count+1, Eof .T., Found .F.) for
 *   soft and hard seeks alike.
 * The zero-pad does not truncate: a value wider than the key simply
 * sorts past the range, exactly like the literal form. */
static void hrdbf_app_seek_miss_end(hrntx_index *x){
 hrdbf_app_pos=x->count;hrdbf_app_found_flag=0;hrdbf_app_order_sync();hrdbf_app_state.area.bof=!hrdbf_app_cdx&&!x->count;
}
static size_t hrdbf_app_pad_ll(long long r,unsigned width,char *buf){
 unsigned char tmp[24];size_t n=0,i,len,zeros;int neg=r<0;unsigned long long m=neg?(unsigned long long)(-(r+1))+1:(unsigned long long)r;
 if(!m)tmp[n++]='0';
 while(m){tmp[n++]=(unsigned char)('0'+(m%10));m/=10;}
 len=0;
 if(neg)buf[len++]='-';
 zeros=(size_t)width-n-len;
 for(i=0;i<zeros;i++)buf[len++]='0';
 for(i=n;i>0;i--)buf[len++]=tmp[i-1];
 return len;
}
uint64_t hrdbf_app_seek_dyn(uint64_t tag,uint64_t pay,uint64_t soft,uint64_t last){
 unsigned k=(unsigned)(tag&255u);hrntx_index*x=&hrdbf_app_order.index;hrdbf_app_require();
 if(!(x->bytes&&hrdbf_app_order_active))hrdbf_app_fail("hbc: DBF index seek requires an open index\n");
 if(k==HRV_STR_OWN||k==HRV_STR_BORROW){
  if(!pay)hrdbf_app_fail("hbc: DBF index seek expects a character key value\n");
  return hrdbf_app_seek((const unsigned char*)pay,(size_t)((const uint64_t*)pay)[-1],soft,last);
 }
 if(k==HRV_I64||k==HRV_I64_LITERAL){
  char buf[280];size_t n=hrdbf_app_pad_ll((long long)(int64_t)pay,x->width,buf);
  return hrdbf_app_seek((const unsigned char*)buf,n,soft,last);
 }
 if(k==HRV_DOUBLE){
  union{uint64_t u;double d;}z;z.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;
  double v=z.d;long long r;
  char buf[280];size_t n;
  if(v>9.2e18)r=(long long)9223372036854775807LL;else if(v<-9.2e18)r=(-9223372036854775807LL-1);
  else r=v<0?(long long)(v-0.5):(long long)(v+0.5);
  n=hrdbf_app_pad_ll(r,x->width,buf);
  return hrdbf_app_seek((const unsigned char*)buf,n,soft,last);
 }
 if(k==HRV_FIELD_NUMERIC){
  hrv_cell c={tag,pay};unsigned d=hrv_decimals(c);double v=(double)(int64_t)pay;long long r;
  char buf[280];size_t n;
  while(d--)v/=10.0;
  if(v>9.2e18)r=(long long)9223372036854775807LL;else if(v<-9.2e18)r=(-9223372036854775807LL-1);
  else r=v<0?(long long)(v-0.5):(long long)(v+0.5);
  n=hrdbf_app_pad_ll(r,x->width,buf);
  return hrdbf_app_seek((const unsigned char*)buf,n,soft,last);
 }
 if((k==17||k==HRV_DATE)&&!pay&&!(k==HRV_DATE&&x->field<HRDBF_MAX_FIELDS&&hrdbf_app_state.area.fields[x->field].type=='D')){hrdbf_app_seek_miss_end(x);return 0;}
 /* TYPES-8: an empty date or timestamp cell never seeks, even though the
  * blank record's key is all zeros (oracle capture types8 p5). TYPES-10:
  * on a DATE index an empty date seeks the blank key (eight spaces) and
  * hits the blank record (oracle ds1), so the miss above skips it. */
 if(k==17){
  /* TYPES-8: a timestamp cell (static hb_DateTime or '@'/'T' field read)
   * seeks by its 17-byte ASCII index key (oracle capture t8-i2: exact hit;
   * a 500 ms miss lands past the last entry). hrntx_ts_key is visible here
   * through the unity build (hrntx.c is included first). */
  unsigned char buf[17];
  hrntx_ts_key((uint32_t)(pay>>32),(uint32_t)pay,buf);
  return hrdbf_app_seek(buf,17,soft,last);
 }
 if(k==HRV_DATE&&x->field<HRDBF_MAX_FIELDS&&(hrdbf_app_state.area.fields[x->field].type=='@'||hrdbf_app_state.area.fields[x->field].type=='T')){
  /* TYPES-9: on a DESCENDING timestamp index the oracle's date seeks are
   * internally inconsistent (an exact seek for a day with a midnight
   * record misses it, the next day hits it); fail by name instead of
   * guessing (declared gap, t9 probes d5/d6/iso). */
  if(x->desc>0)hrdbf_app_fail("hbc: DBF date seek on a descending timestamp index is unmeasured\n");
  /* TYPES-8: on a timestamp index a date cell seeks by its 8-byte day
   * prefix "YYYYMMDD" (oracle captures: CToD("12/10/2026") hits the first
   * entry of that day, a day with no entries misses; earlier 2-digit-year
   * probes missed because CToD("12/10/26") parses as 1926). The payload is
   * the packed YYYYMMDD integer, so the key is its zero-padded decimal.
   * On a character index a date cell stays a guaranteed miss below. */
  unsigned char buf[8];unsigned v=(unsigned)pay,i;
  for(i=8;i>0;i--){buf[i-1]=(unsigned char)('0'+v%10);v/=10;}
  return hrdbf_app_seek(buf,8,soft,last);
 }
 if(k==HRV_DATE&&x->field<HRDBF_MAX_FIELDS&&hrdbf_app_state.area.fields[x->field].type=='D'){
  /* TYPES-10: on a date index a date cell seeks the 8-byte day key
   * "YYYYMMDD"; an empty date seeks the blank key of eight spaces (oracle
   * ds1: both hit the blank record, a soft miss lands past the end). */
  unsigned char buf[8];unsigned v=(unsigned)pay,i;
  if(!pay){for(i=0;i<8;i++)buf[i]=' ';}
  else for(i=8;i>0;i--){buf[i-1]=(unsigned char)('0'+v%10);v/=10;}
  return hrdbf_app_seek(buf,8,soft,last);
 }
 hrdbf_app_seek_miss_end(x);return 0;
}
uint64_t hrdbf_app_recno(void){hrdbf_app_require();return hrdbf_app_state.area.recno;}
/* TYPES-6: ValType(field) by ordinal reports the DECLARED type the way the
 * oracle does: a memo field reads "M" (not "C"), the numeric family F/I/B
 * reads "N", the rest their own letter (oracle captures). The letter rides
 * back as (pointer, length) like the compiler's own ValType letters. */
static const unsigned char hrdbf_app_vt_n='N';
static const unsigned char hrdbf_app_vt_t='T';
hrv_cell hrdbf_app_valtype_pos(int64_t n){
 /* Points at the descriptor's own type byte (immutable while the area is
  * open) or at a constant 'N' for the numeric family, so several results
  * can coexist in one print list without a shared scratch byte. */
 hrv_cell c;unsigned char *t;
 t=&hrdbf_app_state.area.fields[n-1].type;
 if(*t=='F'||*t=='I'||*t=='B')t=(unsigned char*)&hrdbf_app_vt_n;
 /* 5b: the on-disk timestamp descriptor byte is '@' (TYPES-5); its declared
  * type still reports "T" like the authentic 'T' byte (oracle capture). */
 if(*t=='@'||*t=='=')t=(unsigned char*)&hrdbf_app_vt_t;
 c.tag=(uint64_t)t;c.payload=1;return c;
}
uint64_t hrdbf_app_lastrec(void){hrdbf_app_require();return hrdbf_app_state.area.count;}
/* TYPES-5: RecCount() is the physical record count like LastRec(), but the
 * oracle returns 0 when no workarea is open where LastRec() raises (oracle
 * captures). */
uint64_t hrdbf_app_reccount(void){if(!hrdbf_app_state.area.open)return 0;return hrdbf_app_state.area.count;}
uint64_t hrdbf_app_fcount(void){hrdbf_app_require();return hrdbf_app_state.area.nfields;}
/* x5: dbGoto(n), measured against real Harbour (native Windows, o1/o3):
 * n in 1..LastRec() -> physical record n, Eof/Bof .F., Found() reset; with
 * the controlling order selected the index cursor is re-planted on record
 * n's entry (a following dbSkip follows the order). n<=0 or n>LastRec()
 * -> record count+1 with BOTH Eof and Bof .T. in every measured case,
 * natural or indexed; the indexed cursor rests past the last entry so a
 * following dbSkip(-1) walks back to the last entry. Every admitted index
 * contains every record, so an exact entry always exists for 1..count. */
static void hrdbf_app_cursor_replant(uint64_t rec){
 hrntx_index*x=&hrdbf_app_order.index;uint32_t i;
 for(i=0;i<x->count;i++)if(x->entries[i].recno==rec){hrdbf_app_pos=i;return;}
 hrdbf_app_pos=x->count;
}
void hrdbf_app_goto(int64_t n){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(n<1||(uint64_t)n>d->count){d->recno=(uint64_t)d->count+1;d->eof=1;d->bof=1;}
 else{d->recno=(uint64_t)n;d->eof=0;d->bof=0;}
 if(x->bytes&&hrdbf_app_order_active)hrdbf_app_cursor_replant(d->recno);
}
/* x4: dbSetOrder(n) with a one-entry bag (measured o2/o4/o5): n==1 selects
 * the open order and re-plants the index cursor on the current record's
 * entry; n==0 and any other number deselect (natural order, bag open,
 * record pointer, Eof/Bof and Found() all untouched). Re-selection needs
 * no movement, so dbSetOrder itself never moves or resets anything. */
void hrdbf_app_ordselect(int64_t n){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 hrdbf_app_require();
 if(n>=1&&!x->bytes)hrdbf_app_struct_check();
 if(n!=1||!x->bytes){hrdbf_app_order_active=0;return;}
 hrdbf_app_order_active=1;hrdbf_app_cursor_replant(d->recno);
}
#ifndef _WIN32
/* Return a view of the validated snapshot. The caller copies it before
 * running any other operation that can close or switch the order. */
typedef struct {const unsigned char *text;size_t length;} hrdbf_key_view;
hrdbf_key_view hrdbf_app_indexkey(void){
 const hrntx_index *index=&hrdbf_app_order.index;
 hrdbf_key_view key={(const unsigned char *)"",0};
 if(!hrdbf_app_state.area.open)
  hrdbf_app_fail("hbc: DBCMD/2001 ORDKEY: Workarea not in use\n");
 if(!hrdbf_app_order_active||!index->bytes)return key;
 if(hrdbf_app_order.cdx)hrdbf_app_fail("hbc: IndexKey() requires an active NTX order, not CDX\n");
 key.text=index->bytes+22;
 while(key.length<256&&key.text[key.length])key.length++;
 if(key.length==256)hrdbf_app_fail("hbc: IndexKey() encountered an invalid NTX expression\n");
 return key;
}
#endif
uint64_t hrdbf_app_bof(void){hrdbf_app_require();return hrdbf_app_state.area.bof;}
uint64_t hrdbf_app_eof(void){hrdbf_app_require();return hrdbf_app_state.area.eof;}
uint64_t hrdbf_app_deleted(void){unsigned char d;hrdbf_app_require();hrdbf_deleted(&hrdbf_app_state.area,&d);return d;}
/* Harbour BASE/1003 equivalent for a bare field identifier: explicit
 * fail-fast naming the missing field, never a silent NIL. */
static const char hrdbf_app_pre_field[]="hbc: DBF field not found in the open area: ";
static void hrdbf_app_field_missing(const unsigned char *p,size_t len){
#ifdef _WIN32
 {DWORD w;WriteFile(GetStdHandle(STD_ERROR_HANDLE),hrdbf_app_pre_field,(DWORD)(sizeof hrdbf_app_pre_field-1),&w,0);
  WriteFile(GetStdHandle(STD_ERROR_HANDLE),p,(DWORD)len,&w,0);
  WriteFile(GetStdHandle(STD_ERROR_HANDLE),"\n",1,&w,0);}
#else
 syscall3(1,2,(long)hrdbf_app_pre_field,sizeof hrdbf_app_pre_field-1);
 syscall3(1,2,(long)p,len);
 syscall3(1,2,(long)"\n",1);
#endif
 hrntx_file_close(&hrdbf_app_order);
 hrdbf_file_close(&hrdbf_app_state);
#ifdef _WIN32
 ExitProcess(1);
#else
 syscall3(60,1,0,0);
#endif
 __builtin_unreachable();
}
static hrv_cell hrdbf_app_get_ord(int64_t n,void *(*copy)(const void*,size_t)){
 hrdbf_value v;hrv_cell c={HRV_NIL,0};unsigned char spaces[255];size_t i;
 hrdbf_app_require();
 if(n<1||n>hrdbf_app_state.area.nfields)return c;
 if(hrdbf_get(&hrdbf_app_state.area,(unsigned)n,&v))hrdbf_app_fail("hbc: DBF field decoding failed\n");
 if(v.type=='C'){
  if(!v.text){for(i=0;i<v.width;i++)spaces[i]=' ';v.text=spaces;}
  c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy(v.text,v.width);if(!c.payload)hrdbf_app_fail("hbc: DBF field string allocation failed\n");return c;
 }
 if(v.type=='M'){
  unsigned char none[1];none[0]=0;
  c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy(v.text?v.text:none,v.len);if(!c.payload)hrdbf_app_fail("hbc: DBF memo string allocation failed\n");return c;
 }
 if(v.type=='B'&&v.dbl_valid){union{double d;uint64_t u;}b;b.d=v.dbl;{hrv_cell c={HRV_DOUBLE|((uint64_t)v.decimals<<8),b.u};return c;}}
 if(v.type=='N'||v.type=='F'||v.type=='I'||v.type=='B')return hrv_number(v.scaled,v.width,v.decimals);
 if(v.type=='D')return hrv_date(v.date);
 /* TYPES-5: a timestamp field reads as a tag-17 Dyn timestamp cell, the
  * same packing hbc_ts_* uses, so '?', ValType and Empty behave exactly
  * like a hb_DateTime value (fixture: identical to the oracle capture). */
 if(v.type=='@'||v.type=='T'||v.type=='='){hrv_cell t={17,v.ts};return t;}
 c.tag=HRV_LOGICAL;c.payload=v.logical;return c;
}
hrv_cell hrdbf_app_get(int64_t n,void *(*copy)(const void*,size_t)){
 return hrdbf_app_get_ord(n,copy);
}
/* Bare field identifier: case-insensitive name lookup against the open
 * workarea, then the ordinary ordinal path. Field names are NUL-padded in
 * the header; the source identifier carries no padding. */
hrv_cell hrdbf_app_get_name(const unsigned char *p,size_t len,void *(*copy)(const void*,size_t)){
 const hrdbf_area *a=&hrdbf_app_state.area;unsigned i;size_t j;
 hrdbf_app_require();
 for(i=0;i<a->nfields;i++){
  const unsigned char *nm=a->fields[i].name;size_t nl=0;
  while(nl<sizeof a->fields[i].name&&nm[nl])nl++;
  if(nl!=len)continue;
  for(j=0;j<len;j++)if(cxupper(p[j])!=cxupper(nm[j]))break;
  if(j==len)return hrdbf_app_get_ord((int64_t)i+1,copy);
 }
 hrdbf_app_field_missing(p,len);
 __builtin_unreachable();
}
/* D2: field writes (encoders ported from OpenADS dbf_common.cpp, MIT).
 * Writes mutate the owned snapshot through hrdbf_write_* and commit back
 * immediately (hrdbf_file_write_record), matching Harbour exclusive-mode
 * visibility. Admitted value matrix is same-type only: C<-string,
 * N/F<-numeric kinds, D<-Date, L<-logical, '@'/'T'<-timestamp or Date;
 * anything else fails fast naming the mismatch, never a silent conversion. A write with an open index is
 * outside this increment (indexes stay read-only snapshots). */
#include "hrdbf_write.h"
/* The oracle updates modification stamps at record commit. Until that
 * lifecycle is supported, no record mutation may leave a stale stamp. */
static void hrdbf_app_guard_record_layout(void){
 const hrdbf_area *a=&hrdbf_app_state.area;unsigned i;
 for(i=0;i<a->nfields;i++)if(a->fields[i].type=='=')
  hrdbf_app_fail("hbc: DBF record mutation on a table with a modification stamp is outside this increment\n");
 for(i=0;i<a->nfields;i++)if(a->fields[i].type=='M'&&a->fields[i].width==4)
  hrdbf_app_fail("hbc: DBF record mutation on a table with a four-byte memo pointer is outside this increment\n");
} /* end of record-layout write guard */
static void hrdbf_app_require_writable(void){
 hrdbf_app_require();
 if(!hrdbf_app_state.writable)hrdbf_app_fail("hbc: DBF field write requires a readonly=.F. open\n");
 hrdbf_app_guard_record_layout();
 /* D7: an open NTX or CDX index is maintained on writes (rebuild at the
  * key write, flush at close; D7b extends the rebuild to the CDX codec). */
}
/* D7: rebuild the live NTX index from the current table snapshot after a
 * key change (oracle-measured: the new key is visible to dbSeek
 * immediately, the old key is gone, and the change persists over
 * close/reopen). The cursor re-parks on the current record's entry, or
 * past the last one at EOF. */
static void hrdbf_app_rebuild_index(void){
 hrntx_index*x=&hrdbf_app_order.index;uint64_t r;size_t i;
 if(!x->bytes)return;
 if(hrntx_file_rebuild(&hrdbf_app_order,&hrdbf_app_state.area))hrdbf_app_fail("hbc: DBF NTX index rebuild failed\n");
 r=hrdbf_app_state.area.recno;hrdbf_app_pos=x->count;
 for(i=0;i<x->count;i++)if(x->entries[i].recno==r){hrdbf_app_pos=i;break;}
 hrdbf_app_order_sync();
}
/* TYPES-5: YYYYMMDD -> Julian day number, own civil-to-days conversion
 * (the blob links no hbc_ts_* helper: it is generated standalone and must
 * keep an empty undefined-symbol list). 0 stays 0 (blank). */
static uint64_t hrdbf_app_date_julian(uint32_t ymd){
 uint64_t y=ymd/10000,m=(ymd/100)%100,d=ymd%100,era,yoe,doy,doe;
 if(!ymd)return 0;
 if(m<=2)y--;
 era=y/400;yoe=y-era*400;
 doy=(153*(m>2?m-3:m+9)+2)/5+d-1;
 doe=yoe*365+yoe/4-yoe/100+doy;
 return era*146097+doe-719468+2440588;
}
void hrdbf_app_fieldput(int64_t n,uint64_t tag,uint64_t pay){
 hrdbf_file *f=&hrdbf_app_state;const hrdbf_field *fd;unsigned char *rec;
 unsigned k;hrdbf_error e=HRDBF_OK;hrv_cell c={tag,pay};
 hrdbf_app_require_writable();
 if(n<1||n>f->area.nfields)hrdbf_app_fail("hbc: DBF field ordinal outside the open area\n");
 fd=&f->area.fields[n-1];
 rec=f->owned+f->area.header+(size_t)(f->area.recno-1)*f->area.record;
 k=hrv_kind(c);
 switch(fd->type){
 case 'C':
  if(k==HRV_STR_OWN||k==HRV_STR_BORROW)e=hrdbf_write_char(rec,fd,(const unsigned char*)pay,((const uint64_t*)pay)[-1]);
  else if(k==HRV_NIL)e=hrdbf_write_blank(rec,fd);
  else e=HRDBF_TYPE;
  break;
 /* TYPES-1: F (Float) takes the same numeric values as N; it is the same
  * right-justified decimal text on disk (oracle byte dumps). */
 case 'F':
 case 'N':
  if(k==HRV_FIELD_NUMERIC)e=hrdbf_write_number_scaled(rec,fd,(int64_t)pay,hrv_decimals(c));
  else if(k==HRV_I64||k==HRV_I64_LITERAL)e=hrdbf_write_number_scaled(rec,fd,(int64_t)pay,0);
  else if(k==HRV_DOUBLE){union{uint64_t u;double d;}v;v.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;e=hrdbf_write_number_double(rec,fd,v.d);}
  else if(k==HRV_NIL)e=hrdbf_write_blank(rec,fd);
  else e=HRDBF_TYPE;
  break;
 case 'D':
  if(k==HRV_DATE)e=hrdbf_write_date(rec,fd,(uint32_t)pay);
  else if(k==HRV_NIL)e=hrdbf_write_blank(rec,fd);
  else e=HRDBF_TYPE;
  break;
 /* TYPES-5: '@'/'T' <- a tag-17 timestamp cell (payload as on disk, two
  * little-endian int32: Julian day, milliseconds) or a Date cell, which
  * the oracle stores as that day at midnight (probe t6). NIL or anything
  * else is a type mismatch, where the oracle shows a DBFNTX/1020 box
  * (hbc names it, declared gap). */
 case '@':
 case 'T':
  if(k==17)e=hrdbf_write_ts(rec,fd,pay);
  else if(k==HRV_DATE)e=hrdbf_write_ts(rec,fd,hrdbf_app_date_julian((uint32_t)pay)<<32);
  else e=HRDBF_TYPE;
  break;
 case 'L':
  if(k==HRV_LOGICAL)e=hrdbf_write_logical(rec,fd,(unsigned char)(pay!=0));
  else if(k==HRV_NIL)e=hrdbf_write_blank(rec,fd);
  else e=HRDBF_TYPE;
  break;
 /* MEMO-2: M <- string. The value appends to the .dbt (hrdbf_file_write_memo:
  * end append, truncate after the last terminator, header next-block advance,
  * all oracle-measured) and the record field takes the new block pointer.
  * An empty string or NIL writes no block: the field goes back to spaces,
  * the state an untouched memo field carries (oracle w5). A 0x1A inside the
  * value is written whole; reads cut there (oracle w9), which the existing
  * memo reader already does. */
 /* TYPES-2: I <- numeric kinds as a little-endian int32 scaled by
  * 10^decimals; truncation/rounding and the range limit are oracle-measured
  * (hrdbf_write_int32_*). NIL or a non-numeric is a type mismatch, where the
  * oracle shows a DBFNTX/1020 box (hbc names it, declared gap). */
 case 'B': /* TYPES-4: raw IEEE double; any double fits, no range limit */
  if(k==HRV_FIELD_NUMERIC){double d=(double)(int64_t)pay;unsigned dd=hrv_decimals(c);while(dd--)d/=10.0;e=hrdbf_write_double_raw(rec,fd,d);}
  else if(k==HRV_I64||k==HRV_I64_LITERAL)e=hrdbf_write_double_raw(rec,fd,(double)(int64_t)pay);
  else if(k==HRV_DOUBLE){union{uint64_t u;double d;}v;v.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;e=hrdbf_write_double_raw(rec,fd,v.d);}
  else e=HRDBF_TYPE;
  break;
 case 'I':
  if(fd->width==8){ /* TYPES-3: int64 (the on-disk DBFNTX Currency form) */
   if(k==HRV_FIELD_NUMERIC)e=hrdbf_write_int64_scaled(rec,fd,(int64_t)pay,hrv_decimals(c));
   else if(k==HRV_I64||k==HRV_I64_LITERAL)e=hrdbf_write_int64_scaled(rec,fd,(int64_t)pay,0);
   else if(k==HRV_DOUBLE){union{uint64_t u;double d;}v;v.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;e=hrdbf_write_int64_double(rec,fd,v.d);}
   else e=HRDBF_TYPE;
  }
  else if(k==HRV_FIELD_NUMERIC)e=hrdbf_write_int32_scaled(rec,fd,(int64_t)pay,hrv_decimals(c));
  else if(k==HRV_I64||k==HRV_I64_LITERAL)e=hrdbf_write_int32_scaled(rec,fd,(int64_t)pay,0);
  else if(k==HRV_DOUBLE){union{uint64_t u;double d;}v;v.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;e=hrdbf_write_int32_double(rec,fd,v.d);}
  else e=HRDBF_TYPE;
  break;
 /* TYPES-3: Y <- numeric kinds as a little-endian int64 scaled by 10^4;
  * rounding and the range limit are oracle-measured (hrdbf_write_int64_*).
  * NIL or a non-numeric is a type mismatch, where the oracle shows a
  * DBFNTX/1020 box (hbc names it, declared gap). */
 case 'M':
  if(k==HRV_STR_OWN||k==HRV_STR_BORROW){
   size_t vl=((const uint64_t*)pay)[-1];
   if(!vl)e=hrdbf_write_memo_ptr(rec,fd,0);
   else{
    uint32_t blk;hrdbf_error we=hrdbf_file_write_memo(f,(const unsigned char*)pay,vl,&blk);
    if(we==HRDBF_CLOSED)hrdbf_app_fail("hbc: DBF memo write requires a writable memo table open\n");
    if(we)hrdbf_app_fail("hbc: DBF memo write commit failed\n");
    e=hrdbf_write_memo_ptr(rec,fd,blk);
   }
  }
  else if(k==HRV_NIL)e=hrdbf_write_memo_ptr(rec,fd,0);
  else e=HRDBF_TYPE;
  break;
 default:e=HRDBF_TYPE;break;
 }
 if(e==HRDBF_TYPE)hrdbf_app_fail("hbc: DBF field write type mismatch\n");
 if(e)hrdbf_app_fail("hbc: DBF field write encoding rejected\n");
 if(hrdbf_file_write_record(f,f->area.recno))hrdbf_app_fail("hbc: DBF field write commit failed\n");
 if(hrdbf_app_order.index.bytes&&(uint64_t)n==(uint64_t)hrdbf_app_order.index.field+1)hrdbf_app_rebuild_index();
}
/* D6: delete-flag writes. Oracle-measured (Harbour 3.2 mingw64 native,
 * November 24, 2026): dbDelete marks rec[0]='*' and dbRecall marks ' '
 * on the CURRENT record with the same immediate-commit contract as the
 * field writes (D2); Deleted() reports it through the existing reader.
 * At EOF (recno > LastRec) the oracle dbDelete is a silent no-op
 * (d6_eof probe: Eof()=.T., Deleted() stays .F., rc=0), so the
  * positioned-record check of the field-write path is NOT a named
  * failure here. A readonly open keeps the named rejection (the oracle
  * raises DBFCDX/1025 "Write not allowed" at a positioned record;
  * hbc names it at runtime with its own line). Writes with an open
  * index are supported (index propagation is D7). */
static void hrdbf_app_require_flag_writable(void){
 hrdbf_app_require();
 if(!hrdbf_app_state.writable)hrdbf_app_fail("hbc: DBF delete/recall requires a readonly=.F. open\n");
 /* D7b: CDX index maintenance covers delete/recall neutrality the same way. */
}
void hrdbf_app_delete(void){
 unsigned char *rec;
 hrdbf_app_require_flag_writable();
 if(hrdbf_app_state.area.recno>hrdbf_app_state.area.count)return;
 hrdbf_app_guard_record_layout();
 rec=hrdbf_app_state.owned+hrdbf_app_state.area.header+(size_t)(hrdbf_app_state.area.recno-1)*hrdbf_app_state.area.record;
 hrdbf_write_deleted(rec,1);
 if(hrdbf_file_write_record(&hrdbf_app_state,hrdbf_app_state.area.recno))hrdbf_app_fail("hbc: DBF delete commit failed\n");
}
void hrdbf_app_recall(void){
 unsigned char *rec;
 hrdbf_app_require_flag_writable();
 if(hrdbf_app_state.area.recno>hrdbf_app_state.area.count)return;
 hrdbf_app_guard_record_layout();
 rec=hrdbf_app_state.owned+hrdbf_app_state.area.header+(size_t)(hrdbf_app_state.area.recno-1)*hrdbf_app_state.area.record;
 hrdbf_write_deleted(rec,0);
 if(hrdbf_file_write_record(&hrdbf_app_state,hrdbf_app_state.area.recno))hrdbf_app_fail("hbc: DBF recall commit failed\n");
}
/* D6: dbCommit is a named no-op. Oracle-measured (d6_sem/d6_commit
 * probes): dbCommit() and dbCommit(1) on a writable exclusive open
 * print nothing and return 0; the adapter's writes are already
 * synchronous (field/record writes hit the OS immediately). Reopen
 * persistence was measured the same way: a marked record stays marked
 * after dbCloseArea + dbUseArea (the '*' is in the file). */
void hrdbf_app_commit(void){}

/* Bare field identifier write: same case-insensitive lookup as get_name. */void hrdbf_app_set_name(const unsigned char *p,size_t len,uint64_t tag,uint64_t pay){
 const hrdbf_area *a=&hrdbf_app_state.area;unsigned i;size_t j;
 hrdbf_app_require_writable();
 for(i=0;i<a->nfields;i++){
  const unsigned char *nm=a->fields[i].name;size_t nl=0;
  while(nl<sizeof a->fields[i].name&&nm[nl])nl++;
  if(nl!=len)continue;
  for(j=0;j<len;j++)if(cxupper(p[j])!=cxupper(nm[j]))break;
  if(j==len){hrdbf_app_fieldput((int64_t)i+1,tag,pay);return;}
 }
 hrdbf_app_field_missing(p,len);
}
/* D2: APPEND BLANK primitive: blank record, EOF marker, header count and
 * UTC date rewrite; the cursor moves to the new record. */
uint64_t hrdbf_app_append(void){
 uint32_t recno;unsigned i;unsigned char *rec;
 hrdbf_app_require_writable();
 if(hrdbf_file_append(&hrdbf_app_state,&recno))hrdbf_app_fail("hbc: DBF append failed\n");
 /* TYPES-5: the file layer space-fills the new record; the oracle blanks
  * binary fields (I, B, '@'/'T') to zero bytes instead (measured dumps),
  * so re-blank every field through its own encoder and recommit. For the
  * space-blank types this rewrites the same bytes. */
 rec=hrdbf_app_state.owned+hrdbf_app_state.area.header+(size_t)(recno-1)*hrdbf_app_state.area.record;
 for(i=0;i<hrdbf_app_state.area.nfields;i++){
  hrdbf_error be=hrdbf_write_blank(rec,&hrdbf_app_state.area.fields[i]);
  /* 5b: a type the blank encoder does not know (memo, ...) keeps the
   * file-layer space fill: the oracle's appended record on a memo table is
   * space bytes there too (byte dump), so only a real error is fatal. */
  if(be&&be!=HRDBF_TYPE)hrdbf_app_fail("hbc: DBF append blank fill failed\n");
 }
 if(hrdbf_file_write_record(&hrdbf_app_state,recno))hrdbf_app_fail("hbc: DBF append blank commit failed\n");
 hrdbf_app_found_flag=0;
 hrdbf_app_rebuild_index();
 return recno;
}
size_t hrdbf_app_render(uint64_t tag,uint64_t pay,unsigned char *out){
 hrv_cell c={tag,pay};size_t n=0;hrv_error e=hrv_render(c,out,256,&n);
 if(e)hrdbf_app_fail("hbc: DBF scalar render rejected\n");return n;
}
int64_t hrdbf_app_integer(uint64_t tag,uint64_t pay){
 hrv_cell c={tag,pay};int64_t n;hrv_error e=hrv_i64(c,&n);
 if(e==HRV_DECIMAL_I64)hrdbf_app_fail("hbc: DBF decimal numeric cannot enter I64 operation\n");
 if(e)hrdbf_app_fail("hbc: DBF scalar cannot enter I64 operation\n");return n;
}
uint64_t hrdbf_app_equal(uint64_t ta,uint64_t pa,uint64_t tb,uint64_t pb){
 hrv_cell a={ta,pa},b={tb,pb};int yes;hrv_error e=hrv_equal(a,b,&yes);
 if(e)hrdbf_app_fail("hbc: DBF scalar comparison is outside this increment\n");return (uint64_t)yes;
}
/* D4: ordering comparisons widen numerics by value (hrv_compare); the
 * DATE x DATE arm stays here. A decimal field or a float cell against a
 * non-numeric is the same clean typed failure as before (Harbour's
 * BASE/1073-1076 dialog is the registered failure-mode difference). */
int64_t hrdbf_app_compare(uint64_t ta,uint64_t pa,uint64_t tb,uint64_t pb){
 hrv_cell a={ta,pa},b={tb,pb};int64_t r;hrv_error e;
 if(hrv_kind(a)==HRV_DATE&&hrv_kind(b)==HRV_DATE){if(hrv_validate(a)||hrv_validate(b))hrdbf_app_fail("hbc: DBF invalid Date comparison\n");return pa<pb?-1:pa>pb;}
 e=hrv_compare(a,b,&r);if(e)hrdbf_app_fail("hbc: DBF scalar comparison is outside this increment\n");return r;
}
uint64_t hrdbf_app_empty(uint64_t t,uint64_t p){
 hrv_cell c={t,p};unsigned k=hrv_kind(c);int yes;hrv_error e;
 if(k==HRV_STR_OWN||k==HRV_STR_BORROW){size_t i,n=((const uint64_t*)p)[-1];const unsigned char*s=(const unsigned char*)p;for(i=0;i<n;i++)if(s[i]!=' '&&s[i]!=9&&s[i]!=10&&s[i]!=13)return 0;return 1;}
 if(k==HRV_ARRAY)return !p||!((const uint64_t*)p)[-1];
 if(k==HRV_DOUBLE){union{uint64_t u;double d;}v;v.u=(t&HR_DYN_FLOAT_HEAP)?((const uint64_t*)p)[0]:p;return v.d==0.0;}
 if(k==HRV_BLOCK)return 0;
 e=hrv_empty(c,&yes);if(e)hrdbf_app_fail("hbc: DBF scalar Empty rejected\n");return (uint64_t)yes;
}
/* D3: Dyn numeric arithmetic entry point. The compiler emits this call for
 * +,-,*,/ with a Dyn operand while DBF is active; the result rides back as
 * the (tag,pay) pair in rax:rdx (SysV struct return), an integer cell on the
 * fast path or a legacy inline float cell after widening. */
hrv_cell hrdbf_app_arith(uint64_t op,uint64_t ta,uint64_t pa,uint64_t tb,uint64_t pb){
 hrv_cell a={ta,pa},b={tb,pb},r;hrv_error e=hrv_arith((unsigned)op,a,b,&r);
 if(e==HRV_ZERODIV)hrdbf_app_fail("hbc: DBF arithmetic division by zero\n");
 if(e==HRV_TYPE)hrdbf_app_fail("hbc: DBF arithmetic on a NIL or non-numeric operand\n");
 if(e)hrdbf_app_fail("hbc: DBF arithmetic rejected\n");
 return r;
}
void hrdbf_app_unsupported(void){hrdbf_app_fail("hbc: DBF-active dynamic scalar consumer is outside the admitted subset\n");}

/* D6a: field lookup by name over the SELECTED work area. -1: no workarea is open;
 * 0: no such field; else the 1-based ordinal. */
int64_t hrdbf_app_fieldpos(const unsigned char *name,uint64_t len){
 const hrdbf_area *a=&hrdbf_app_state.area;unsigned f;
 if(!a->open)return -1;
 for(f=0;f<a->nfields;f++){
  const unsigned char *fn=a->fields[f].name;uint64_t k=0,j=0;
  while(k<11&&fn[k])k++;
  if(k!=len)continue;
  while(j<k&&cxupper(fn[j])==cxupper(name[j]))j++;
  if(j==k)return (int64_t)f+1;
 }
 return 0;
}
