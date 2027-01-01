#include "hrdyn.h"
/* Own MIT compiler-facing single-area adapter. */
#include "hrdbf_file.h"
#include "hrdbf_write.h"
#include "hrvalue.h"
#include "hrdbf_ordmeta.h"
#include "hrdbf_metainfo.h"
#include "hrdbf_drivers.h"
#include "hrdbf_codepage_area.h"
#include "hrdbf_es1.h"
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
#define HRDBF_MAX_ORDERS 8
/* Scope ownership belongs to a tag, independent of its rebuilt image. */
typedef struct {uint64_t tag,payload;unsigned active,keylen,len;unsigned char key[255],text[255];} hrdbf_scope_bound;
typedef struct {hrdbf_scope_bound edge[2];} hrdbf_scope;
typedef struct {
 hrdbf_file state;
 hrntx_file orders[HRDBF_MAX_ORDERS];
 hrdbf_scope scopes[HRDBF_MAX_ORDERS][HRCDX_MAX_TAGS];
 unsigned order_slot, order_count;
 uint64_t pos;
 unsigned found_flag;
 unsigned order_active,order_gap;
 unsigned cond_desc,cond_custom;size_t cond_len;unsigned char cond_text[200];
 unsigned cdx;
 unsigned char basename[HRDBF_APP_PATH_MAX];
 size_t baselen;
 char ntxpaths[HRDBF_MAX_ORDERS][HRDBF_APP_PATH_MAX];
 unsigned structural,maintenance_closed_bags;
 unsigned app_codepage;
 int shared;
 unsigned char alias[HRDBF_ALIAS_MAX];
 size_t alias_len;
 hrntx_index view_filter; /* transient B08 predicate, not an index */
 unsigned relation_field[HRDBF_NAREAS]; /* child area index -> parent field (1-based) */
 unsigned relation_rank[HRDBF_NAREAS]; /* contiguous 1-based insertion ordinal */
 unsigned char relation_len[HRDBF_NAREAS],relation_text[HRDBF_NAREAS][11];
 uintptr_t filter_block; /* capture-free compiler code pointer */
 unsigned char filter_text[4096];
 size_t filter_len;
} hrdbf_wa;
static hrdbf_wa hrdbf_wa_tab[HRDBF_NAREAS];
static unsigned hrdbf_wa_cur;
/* Default is process-wide, independent of existing workareas and CLOSE ALL. */
static unsigned hrdbf_default_cdx;
/* DBF callbacks use the compiler's existing zero-argument SysV ABI.
 * MinGW knows a SysV call may clobber Win64 nonvolatile SIMD registers. */
typedef uint64_t (__attribute__((sysv_abi)) *hrdbf_callback)(void);
static unsigned hrdbf_callback_mode; /* 0 ordinary, 1 predicate, 2 DBEval action */
static char hrdbf_app_struct_path[HRDBF_NAREAS][HRDBF_APP_PATH_MAX];
static char hrdbf_app_data_stem[HRDBF_NAREAS][HRDBF_APP_PATH_MAX];
#define hrdbf_app_state (hrdbf_wa_tab[hrdbf_wa_cur].state)
#define hrdbf_app_wa (hrdbf_wa_tab[hrdbf_wa_cur])
#define hrdbf_app_order (hrdbf_app_wa.orders[hrdbf_app_wa.order_slot])
#define hrdbf_app_pos (hrdbf_wa_tab[hrdbf_wa_cur].pos)
#define hrdbf_app_found_flag (hrdbf_wa_tab[hrdbf_wa_cur].found_flag)
#define hrdbf_app_order_active (hrdbf_wa_tab[hrdbf_wa_cur].order_active)
#define hrdbf_app_cdx (hrdbf_wa_tab[hrdbf_wa_cur].cdx)
#define hrdbf_app_basename (hrdbf_wa_tab[hrdbf_wa_cur].basename)
#define hrdbf_app_baselen (hrdbf_wa_tab[hrdbf_wa_cur].baselen)
#define hrdbf_app_ntxpath (hrdbf_app_wa.ntxpaths[hrdbf_app_wa.order_slot])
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

/* Shared opens keep a coherent snapshot. V0013 admits marked structural
 * CDX only under the cooperative DBF guard; explicit refresh is available. */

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
 for(k=0;k<HRDBF_NAREAS;k++){unsigned j;for(j=0;j<HRDBF_MAX_ORDERS;j++)hrntx_file_close(&hrdbf_wa_tab[k].orders[j]);hrdbf_file_close(&hrdbf_wa_tab[k].state);}
#ifdef _WIN32
 ExitProcess(1);
#else
 syscall3(60,1,0,0);
#endif
 __builtin_unreachable();
}
static void hrdbf_app_fail(const char *msg){hrdbf_app_write(msg);hrdbf_app_exit();}
static void hrdbf_app_no_callback(void){
 if(hrdbf_callback_mode)hrdbf_app_fail("hbc: DBF navigation, area/lock or order changes inside callback are unsupported\n");
}
static void hrdbf_app_no_predicate_write(void){
 if(hrdbf_callback_mode==1)hrdbf_app_fail("hbc: DBF predicate cannot write a record\n");
}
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
static const unsigned char hrdbf_app_empty_fpt[512]={0,0,0,8,0,0,0,64};
uint64_t hrdbf_app_creatememo(const unsigned char *name,size_t len,const unsigned char *dbf,size_t size){
 char path[HRDBF_APP_PATH_MAX],memo[HRDBF_APP_PATH_MAX];size_t stem=len;int result;
 const int fpt=size&&dbf[0]==0xf5;
 const char a=fpt?'f':'d', b=fpt?'p':'b';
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
 if(len-stem==4&&path[stem+1]==a&&path[stem+2]==b&&path[stem+3]=='t')
  hrdbf_app_fail("hbc: DBF and memo paths must differ\n");
 for(size_t prefix=0;prefix!=stem;++prefix)memo[prefix]=path[prefix];
 memo[stem]='.';memo[stem+1]=a;memo[stem+2]=b;memo[stem+3]='t';memo[stem+4]=0;
 result=hrdbf_app_create_new(memo,fpt?hrdbf_app_empty_fpt:hrdbf_app_empty_memo,sizeof hrdbf_app_empty_memo);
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
/* One owner per bag; stable order numbers follow the insertion order. */
static void hrdbf_app_scope_clear_bag(unsigned bag){
 unsigned t;for(t=0;t<HRCDX_MAX_TAGS;t++){
  hrdbf_app_wa.scopes[bag][t].edge[0].active=0;
  hrdbf_app_wa.scopes[bag][t].edge[1].active=0;
 }
}
static void hrdbf_app_scope_insert_tag(unsigned bag,unsigned at,unsigned count){
 unsigned t;size_t i;
 /* CDX insertion sorts tags by name; keep the existing bounds with each tag. */
 for(t=count-1;t>at;t--){
  volatile unsigned char*d=(volatile unsigned char*)&hrdbf_app_wa.scopes[bag][t];
  const volatile unsigned char*p=(const volatile unsigned char*)&hrdbf_app_wa.scopes[bag][t-1];
  for(i=0;i<sizeof(hrdbf_scope);i++)d[i]=p[i];
 }
 hrdbf_app_wa.scopes[bag][at].edge[0].active=0;
 hrdbf_app_wa.scopes[bag][at].edge[1].active=0;
}
static void hrdbf_app_close_orders(unsigned keep){
 unsigned j;
 if(keep<hrdbf_app_wa.order_count)hrdbf_app_wa.maintenance_closed_bags=1;
 for(j=keep;j<hrdbf_app_wa.order_count;j++){
  if(hrntx_file_flush(&hrdbf_app_wa.orders[j],hrdbf_app_wa.ntxpaths[j]))
   hrdbf_app_fail("hbc: DBF index flush failed\n");
  if(hrntx_file_close(&hrdbf_app_wa.orders[j]))
   hrdbf_app_fail("hbc: DBF index close failed\n");
  hrdbf_app_wa.ntxpaths[j][0]=0;hrdbf_app_scope_clear_bag(j);
 }
 hrdbf_app_wa.order_count=keep;hrdbf_app_wa.order_slot=0;
 hrdbf_app_order_active=0;hrdbf_app_pos=0;
}
static int hrdbf_app_find_bag(const char *path){
 unsigned j;size_t i;
 for(j=0;j<hrdbf_app_wa.order_count;j++){
  const char *old=hrdbf_app_wa.ntxpaths[j];
  for(i=0;old[i]&&path[i];i++){
#ifdef _WIN32
   if(hrdbf_app_pathc(old[i])!=hrdbf_app_pathc(path[i]))break;
#else
   if(old[i]!=path[i])break;
#endif
  }
  if(!old[i]&&!path[i])return (int)j;
 }
 return -1;
}
static void hrdbf_app_new_order(void){
 if(hrdbf_app_wa.order_count==HRDBF_MAX_ORDERS)
  hrdbf_app_fail("hbc: DBF maximum 8 index bags per area\n");
 hrdbf_app_wa.order_slot=hrdbf_app_wa.order_count++;
 hrdbf_app_scope_clear_bag(hrdbf_app_wa.order_slot);
}
/* Keep introspection ordinals dense when either endpoint closes. */
static void hrdbf_app_relation_remove(hrdbf_wa *parent,unsigned child){
 unsigned i,rank=parent->relation_rank[child];
 parent->relation_field[child]=0;parent->relation_rank[child]=0;parent->relation_len[child]=0;
 if(rank)for(i=0;i<HRDBF_NAREAS;i++)if(parent->relation_rank[i]>rank)parent->relation_rank[i]--;
}
static void hrdbf_app_relation_clear(hrdbf_wa *parent){
 unsigned i;for(i=0;i<HRDBF_NAREAS;i++){
  parent->relation_field[i]=0;parent->relation_rank[i]=0;parent->relation_len[i]=0;
 }
}
static void hrdbf_app_clear_view(void){
 unsigned i;
 hrdbf_app_wa.view_filter.filter=0;hrdbf_app_wa.filter_block=0;hrdbf_app_wa.filter_len=0;
 hrdbf_app_wa.cond_len=hrdbf_app_wa.cond_desc=hrdbf_app_wa.cond_custom=0;
 hrdbf_app_relation_clear(&hrdbf_app_wa);
 for(i=0;i<HRDBF_NAREAS;i++)hrdbf_app_relation_remove(&hrdbf_wa_tab[i],hrdbf_wa_cur);
}
void hrdbf_app_close(void){hrdbf_app_no_callback();
 hrdbf_error a,b;
 hrdbf_app_clear_view();
 hrdbf_app_wa.app_codepage=0;
 hrdbf_app_close_orders(0);
 a=HRDBF_OK;b=hrdbf_file_close(&hrdbf_app_state);
 hrdbf_app_found_flag=0;hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_struct=0;hrdbf_app_shared=0;hrdbf_app_ntxpath[0]=0;hrdbf_wa_tab[hrdbf_wa_cur].alias_len=0;
 if(a||b)hrdbf_app_fail("hbc: DBF/NTX close failed\n");
}
/* D6a: program exit and fatal exits close every open area (flushing dirty indexes). */
void hrdbf_app_close_all(void){hrdbf_app_no_callback();
 unsigned k;
 for(k=0;k<HRDBF_NAREAS;k++){hrdbf_wa_cur=k;hrdbf_app_close();}
 hrdbf_wa_cur=0;
}
/* Native runtime is single-threaded; NetErr is independent of workarea. */
static unsigned hrdbf_neterr;
uint64_t hrdbf_app_neterr(int64_t mode){
 unsigned previous=hrdbf_neterr;
 if(mode>=0){hrdbf_app_no_callback();hrdbf_neterr=mode!=0;}
 return previous;
}
static uint64_t hrdbf_app_open_impl(const unsigned char *p,size_t len,uint64_t new_area,uint64_t cdx,uint64_t writable,const unsigned char *ap,size_t alen,int recover){
 char path[HRDBF_APP_PATH_MAX];size_t i,start=0,end;hrdbf_error e;unsigned previous=hrdbf_wa_cur;
 hrdbf_neterr=0;
 if(new_area){unsigned k;for(k=0;k<HRDBF_NAREAS;k++)if(!hrdbf_wa_tab[k].state.area.open)break;
  if(k==HRDBF_NAREAS)hrdbf_app_fail("hbc: DBF only 8 workareas are supported (USE NEW with all of them open)\n");
  hrdbf_wa_cur=k;}
 if(!len||len>=sizeof path)hrdbf_app_fail("hbc: DBF filename length outside supported range\n");
 for(i=0;i<len;i++){if(!p[i])hrdbf_app_fail("hbc: DBF filename contains NUL\n");path[i]=(char)p[i];}path[len]=0;
 hrdbf_app_clear_view();
 hrdbf_app_close_orders(0);
 hrdbf_app_found_flag=0;hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_struct=0;hrdbf_app_ntxpath[0]=0;
 hrdbf_app_cdx=cdx!=0;
 /* writable: 0 readonly exclusive, 1 read-write exclusive, 2 readonly shared. */
 if(writable>3)hrdbf_app_fail("hbc: DBF open mode outside supported range\n");
 hrdbf_app_shared=writable>=2;
 for(i=0;i<len;i++)if(p[i]=='/'
#ifdef _WIN32
 ||p[i]=='\\'
#endif
 )start=i+1;
 end=len;for(i=start;i<len;i++)if(p[i]=='.')end=i;
 /* The table path without its extension (pathc-folded): an index with the
  * same stem is the structural bag, one in another directory is not. */
 hrdbf_app_baselen=end;
 hrdbf_app_wa.maintenance_closed_bags=0;
 for(i=0;i<end;i++){
  hrdbf_app_basename[i]=hrdbf_app_pathc(p[i]);
  hrdbf_app_data_stem[hrdbf_wa_cur][i]=(char)p[i];
 }
 hrdbf_app_data_stem[hrdbf_wa_cur][end]=0;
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
 e=hrdbf_file_open(&hrdbf_app_state,path,cdx==3?HRDBF_VFP_EDIT:(int)writable);
 if(e){
  if(recover&&new_area&&hrdbf_open_conflict){
   hrdbf_app_shared=0;hrdbf_app_wa.alias_len=0;hrdbf_wa_cur=previous;hrdbf_neterr=1;return 0;
  }
  /* D1.1: exact reason from the OS layer or the decoder, code fallback. */
  const char *d=hrdbf_app_state.diag[0]?hrdbf_app_state.diag:hrdbf_app_state.area.diag;
  if(!d[0])d=e==HRDBF_IO?"I/O error":e==HRDBF_MEMORY?"out of memory":
            e==HRDBF_LIMIT?"size or field-count limit exceeded":
            e==HRDBF_VERSION?"unsupported table version or header flags":
            e==HRDBF_TYPE?"unsupported field type":
            e==HRDBF_DATA?"record content invalid":"table format not supported";
  hrdbf_app_fail2("hbc: DBF open rejected: ",d);
 }
 /* A flagged production CDX is the only indexed shared-write case:
  * all writers must enter via this same DBF guard and use FLock. */
 hrdbf_app_struct_path[hrdbf_wa_cur][0]=0;
 if(cdx==3){
  if(end+4>=sizeof path)hrdbf_app_fail("hbc: HRVFP path too long\n");
  /* Check mixed case as well on case-sensitive filesystems. */
  const char *suffixes="cdxntxidx";
  path[end]='.';path[end+4]=0;
  for(unsigned j=0;j<9;j+=3)for(unsigned mask=0;mask<8;mask++){
   for(unsigned k=0;k<3;k++){
    unsigned char ch=(unsigned char)suffixes[j+k];
    path[end+1+k]=(char)((mask&(1u<<k))?cxupper(ch):ch);
   }
   if(!hrntx_file_missing(path))hrdbf_app_fail("hbc: HRVFP sibling index found\n");
  }
  return 1;
 }
 if(writable>=2&&(hrdbf_app_state.owned[28]&1)){
  if(!hrdbf_app_cdx||end+4>=sizeof path){
   if(writable==2){hrdbf_app_struct=4;return 1;}
   hrdbf_app_fail("hbc: shared production CDX requires DBFCDX and a sibling path\n");
  }
  if(!hrdbf_guard_take(&hrdbf_app_state,0,0))hrdbf_app_fail("hbc: shared production CDX snapshot lock conflict\n");
  if(hrdbf_file_refresh_locked(&hrdbf_app_state))hrdbf_app_fail("hbc: shared production CDX DBF refresh failed\n");
  path[end]='.';path[end+1]='n';path[end+2]='t';path[end+3]='x';path[end+4]=0;
  if(writable==3&&!hrntx_file_missing(path))hrdbf_app_fail("hbc: shared write with sibling NTX is not supported\n");
  path[end+1]='c';path[end+2]='d';
  if(hrntx_file_open(&hrdbf_app_order,path,&hrdbf_app_state.area,1)){
   if(writable==3)hrdbf_app_fail("hbc: shared production CDX invalid or missing\n");
   /* Preserve the old natural-order snapshot for a read-only holder
    * whose bag is externally held or outside the validated subset. */
   hrdbf_app_struct=4;
   if(!hrdbf_guard_drop(&hrdbf_app_state))hrdbf_app_fail("hbc: shared production CDX snapshot unlock failed\n");
   return 1;
  }
#ifdef _WIN32
  if(hrdbf_app_order.handle){if(!CloseHandle(hrdbf_app_order.handle))hrdbf_app_fail("hbc: shared CDX snapshot close failed\n");hrdbf_app_order.handle=0;}
#endif
  for(i=0;i<=end+4;i++){hrdbf_app_struct_path[hrdbf_wa_cur][i]=path[i];hrdbf_app_ntxpath[i]=path[i];}
  hrdbf_app_struct=1;hrdbf_app_wa.order_count=1;
  if(!hrdbf_guard_drop(&hrdbf_app_state))hrdbf_app_fail("hbc: shared production CDX snapshot unlock failed\n");
  return 1;
 }
 if(writable==3&&end+4<sizeof path){
  path[end]='.';path[end+1]='n';path[end+2]='t';path[end+3]='x';path[end+4]=0;
  if(!hrntx_file_missing(path))hrdbf_app_fail("hbc: shared write with sibling NTX is not supported\n");
  path[end+1]='c';path[end+2]='d';
  if(!hrntx_file_missing(path))hrdbf_app_fail("hbc: shared write with unmarked sibling CDX is not supported\n");
 }
 if(hrdbf_app_cdx&&end+4<sizeof path){
  path[end]='.';path[end+1]='c';path[end+2]='d';path[end+3]='x';path[end+4]=0;
  for(size_t off=0;off<=end+4;off++)hrdbf_app_struct_path[hrdbf_wa_cur][off]=path[off];
  if(!hrntx_file_missing(path)){
   if(hrdbf_app_shared)hrdbf_app_struct=4;
   else{
    hrdbf_app_struct=hrntx_file_open(&hrdbf_app_order,path,&hrdbf_app_state.area,1)?3:1;
    if(hrdbf_app_struct==1){size_t k;hrdbf_app_wa.order_count=1;for(k=0;k<=end+4&&k<sizeof hrdbf_app_ntxpath;k++)hrdbf_app_ntxpath[k]=path[k];}
   }
  }
 }
 return 1;
}
static void hrdbf_app_struct_check(void){
 if(hrdbf_app_struct==2)hrdbf_app_fail("hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\n");
 if(hrdbf_app_struct==3)hrdbf_app_fail("hbc: structural CDX present but not admitted (one tag, subset, size or format)\n");
 if(hrdbf_app_struct==4)hrdbf_app_fail("hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\n");
}
static void hrdbf_app_order_sync(void){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 hrdbf_app_wa.order_gap=0;
 d->recno=hrdbf_app_pos<x->count?x->entries[hrdbf_app_pos].recno:(uint64_t)d->count+1;
 d->eof=hrdbf_app_pos>=x->count;
}
/* The compiler stages the literal ALIAS name just before the open call (two-argument call, so the
 * open entry keeps its five-argument ABI in both blobs); the open consumes it. With nothing staged
 * the alias is the upper-cased file stem. */
static unsigned char hrdbf_app_stage[HRDBF_ALIAS_MAX];
static size_t hrdbf_app_stage_len;
static unsigned hrdbf_app_stage_set;
void hrdbf_app_alias_stage(const unsigned char *p,size_t len){hrdbf_app_no_callback();
 size_t i;
 if(len>=HRDBF_ALIAS_MAX)hrdbf_app_fail("hbc: DBF alias longer than 63 characters\n");
 for(i=0;i<len;i++)hrdbf_app_stage[i]=p[i];
 hrdbf_app_stage_len=len;hrdbf_app_stage_set=1;
}
/* Additive compiler ABI: resolve a typed variable without mutating the default.
 * Only the restricted native DBF drivers are accepted for an explicit open. */
uint64_t hrdbf_app_driver_mode(const unsigned char*p,size_t len){
 int mode=hrdbf_driver_mode(p,len);
 if(mode<0)hrdbf_app_fail("hbc: DBF driver must be DBFNTX or DBFCDX\n");
 return (uint64_t)mode;
}
void *hrdbf_app_rdddefault(const unsigned char*p,size_t len,hrmeta_copy copy){
 int mode=hrdbf_driver_mode(p,len);
 void *previous;
 if(mode==0||mode==1)hrdbf_app_no_callback();
 previous=copy(hrdbf_default_cdx?"DBFCDX":"DBFNTX",6);
 if(!previous)hrdbf_app_fail("hbc: RddSetDefault allocation failed\n");
 /* Unsupported names and blank/NIL leave the previous default untouched. */
 if(mode==0||mode==1)hrdbf_default_cdx=(unsigned)mode;
 return previous;
}
static uint64_t hrdbf_app_open_staged(const unsigned char *p,size_t len,uint64_t new_area,uint64_t cdx,uint64_t writable,int recover){hrdbf_app_no_callback();
 const unsigned char *ap=hrdbf_app_stage_set?hrdbf_app_stage:0;size_t alen=hrdbf_app_stage_len;
 hrdbf_app_stage_set=0;hrdbf_app_stage_len=0;
 /* Values 0 and 1 keep the pre-B16C open ABI. Value 2 selects default. */
 if(cdx>3||(cdx==3&&(recover||writable!=1)))hrdbf_app_fail("hbc: DBF driver mode outside supported range\n");
 if(recover&&!new_area)hrdbf_app_fail("hbc: HrDbTryUseArea requires NEW\n");
 return hrdbf_app_open_impl(p,len,new_area,cdx==2?hrdbf_default_cdx:cdx,writable,alen?ap:0,alen,recover);
}
void hrdbf_app_open(const unsigned char *p,size_t len,uint64_t new_area,uint64_t cdx,uint64_t writable){
 (void)hrdbf_app_open_staged(p,len,new_area,cdx,writable,0);
}
uint64_t hrdbf_app_try_open(const unsigned char *p,size_t len,uint64_t new_area,uint64_t cdx,uint64_t writable){
 return hrdbf_app_open_staged(p,len,new_area,cdx,writable,1);
}
/* D6a: area selection. Numbers are 1-based; 0 selects the first free area. */
void hrdbf_app_select(int64_t n){hrdbf_app_no_callback();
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
void hrdbf_app_select_alias(const unsigned char *p,size_t len){hrdbf_app_no_callback();
 int64_t a=hrdbf_app_alias_area(p,len);
 if(!a)hrdbf_app_fail("hbc: DBF SELECT: alias is not open\n");
 hrdbf_wa_cur=(unsigned)(a-1);
}
/* D6b: select the area of an alias for one access; returns the previous 1-based area, 0 when the alias is not open. */
int64_t hrdbf_app_alias_enter(const unsigned char *p,size_t len){hrdbf_app_no_callback();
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
int64_t hrdbf_app_setdel(int64_t v){int64_t o=hrdbf_app_set_del;if(v>=0){hrdbf_app_no_callback();hrdbf_app_set_del=v!=0;}return o;}
static int hrdbf_app_dl(const hrdbf_area*d,uint64_t r){return d->bytes[d->header+(size_t)(r-1)*d->record]=='*';}
/* Compile the existing B08 condition once per area, never persist it. */
uint64_t hrdbf_app_filter(const unsigned char*p,size_t len){hrdbf_app_no_callback();
 hrdbf_app_require();
 if(!hrntx_filter_compile(&hrdbf_app_wa.view_filter,&hrdbf_app_state.area,p,len))
  hrdbf_app_fail("hbc: unsupported DBF filter expression\n");
 {size_t i;for(i=0;i<len;i++)hrdbf_app_wa.filter_text[i]=p[i];}
 hrdbf_app_wa.filter_len=len;hrdbf_app_wa.view_filter.filter_text=0;hrdbf_app_wa.filter_block=0;return 1;
}
uint64_t hrdbf_app_filter_block_text(uint64_t addr,const unsigned char*p,size_t len){
 hrdbf_app_no_callback();hrdbf_app_require();
 /* The compiler passes a raw hbc_blk_N entry point after checking the
  * literal has no captures. Ordinary native code need not be aligned.
  * Bit zero is not a closure tag in this private ABI. */
 if(!addr)hrdbf_app_fail("hbc: DBF filter requires a non-null code pointer\n");
 if(len>sizeof hrdbf_app_wa.filter_text||(!p&&len))hrdbf_app_fail("hbc: DBF filter text exceeds storage limit\n");
 {size_t i;for(i=0;i<len;i++)hrdbf_app_wa.filter_text[i]=p[i];}
 hrdbf_app_wa.filter_len=len;hrdbf_app_wa.view_filter.filter=0;hrdbf_app_wa.filter_block=(uintptr_t)addr;return 1;
}
uint64_t hrdbf_app_filter_block(uint64_t addr){return hrdbf_app_filter_block_text(addr,0,0);}

static uint64_t hrdbf_app_call_block(uintptr_t addr,unsigned mode){
 unsigned area=hrdbf_wa_cur;uint64_t rec=hrdbf_app_state.area.recno,result;
 if(!addr||hrdbf_callback_mode)hrdbf_app_fail("hbc: invalid or nested DBF callback\n");
 hrdbf_callback_mode=mode;result=((hrdbf_callback)addr)();hrdbf_callback_mode=0;
 if(area!=hrdbf_wa_cur||!hrdbf_app_state.area.open||rec!=hrdbf_app_state.area.recno)
  hrdbf_app_fail("hbc: DBF callback changed its current record or area\n");
 return result;
}
static int hrdbf_app_ordered(void){return hrdbf_app_order_active&&hrdbf_app_order.index.bytes;}
static hrdbf_scope *hrdbf_app_scope_current(void){
 return &hrdbf_app_wa.scopes[hrdbf_app_wa.order_slot][hrdbf_app_order.cdx?hrdbf_app_order.tag_slot:0];
}
static int hrdbf_app_scope_active(void){
 hrdbf_scope*s=hrdbf_app_scope_current();
 return hrdbf_app_ordered()&&(s->edge[0].active||s->edge[1].active);
}
/* Scope testing can inspect an inactive order without selecting that order. */
static int hrdbf_app_scope_match(const hrntx_index*x,const hrdbf_scope*s,uint64_t pos){
 unsigned i;
 if(!s->edge[0].active&&!s->edge[1].active)return 1;
 if(pos>=x->count)return 0;
 for(i=0;i<2;i++)if(s->edge[i].active){
  int c=nxcmp(x->bytes+x->entries[pos].key_offset,s->edge[i].key,s->edge[i].keylen);
  if(x->desc)c=-c;
  if((i==0&&c<0)||(i==1&&c>0))return 0;
 }
 return 1;
}
static int hrdbf_app_scope_contains(uint64_t pos){
 return !hrdbf_app_ordered()||hrdbf_app_scope_match(&hrdbf_app_order.index,hrdbf_app_scope_current(),pos);
}
static int hrdbf_app_view_active(void){return hrdbf_app_wa.filter_block||hrdbf_app_wa.view_filter.filter||(hrdbf_app_set_del&&hrdbf_app_ordered())||hrdbf_app_scope_active();}
static int hrdbf_app_visible(uint64_t rec){
 hrdbf_area*d=&hrdbf_app_state.area;int v;
 if(!rec||rec>d->count)return 0;
 if(hrdbf_app_set_del&&hrdbf_app_dl(d,rec))return 0;
 if(hrdbf_app_wa.filter_block){
  uint64_t old=d->recno,r;unsigned bof=d->bof,eof=d->eof;
  d->recno=rec;d->bof=d->eof=0;
  r=hrdbf_app_call_block(hrdbf_app_wa.filter_block,1);
  d->recno=old;d->bof=bof;d->eof=eof;
  return r!=0;
 }
 v=hrntx_filter_match(&hrdbf_app_wa.view_filter,d,(uint32_t)rec);
 if(v<0)hrdbf_app_fail("hbc: invalid numeric data in DBF filter\n");
 return v;
}
static uint64_t hrdbf_app_view_count(void){return hrdbf_app_ordered()?hrdbf_app_order.index.count:hrdbf_app_state.area.count;}
static uint64_t hrdbf_app_view_rec(uint64_t pos){return hrdbf_app_ordered()?hrdbf_app_order.index.entries[pos].recno:pos+1;}
static int hrdbf_app_view_visible(uint64_t pos){
 return hrdbf_app_scope_contains(pos)&&hrdbf_app_visible(hrdbf_app_view_rec(pos));
}
static void hrdbf_app_view_place(uint64_t pos,int bof){
 hrdbf_area*d=&hrdbf_app_state.area;uint64_t count=hrdbf_app_view_count();
 if(hrdbf_app_ordered()){hrdbf_app_pos=pos;hrdbf_app_order_sync();}
 else{d->recno=pos<count?pos+1:(uint64_t)d->count+1;d->eof=pos>=count;}
 d->bof=bof!=0;
}
static void hrdbf_app_view_edge(int reverse){
 uint64_t count=hrdbf_app_view_count(),i;
 for(i=0;i<count;i++){uint64_t pos=reverse?count-1-i:i;
  if(hrdbf_app_view_visible(pos)){hrdbf_app_view_place(pos,0);return;}
 }
 hrdbf_app_view_place(count,1);
}
static void hrdbf_app_view_skip(int64_t n){
 hrdbf_area*d=&hrdbf_app_state.area;int ordered=hrdbf_app_ordered();
 uint64_t count=hrdbf_app_view_count(),pos,steps;int gap=ordered&&hrdbf_app_wa.order_gap;
 if(!n)return;
 pos=ordered?hrdbf_app_pos:(d->recno?d->recno-1:0);if(pos>count)pos=count;
 steps=n>0?(uint64_t)n:(uint64_t)(-(n+1))+1;
 if(n>0){
  if(pos<count&&!gap)pos++;
  while(pos<count){if(hrdbf_app_view_visible(pos)&&!--steps){hrdbf_app_view_place(pos,0);return;}pos++;}
  hrdbf_app_view_place(count,0);
 }else{
  while(pos){pos--;if(hrdbf_app_view_visible(pos)&&!--steps){hrdbf_app_view_place(pos,0);return;}}
  hrdbf_app_view_edge(0);d->bof=1;
 }
}
static void hrdbf_app_sync_relation(void);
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
static void hrdbf_app_raw_top(void){
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(hrdbf_app_view_active()){hrdbf_app_view_edge(0);return;}
 if(hrdbf_app_set_del){hrdbf_app_del_first(&hrdbf_app_state.area);return;}
 if(!(hrdbf_app_order.index.bytes&&hrdbf_app_order_active)){hrdbf_top(&hrdbf_app_state.area);return;}
 hrdbf_app_pos=0;hrdbf_app_order_sync();hrdbf_app_state.area.bof=!hrdbf_app_order.index.count;
}
static void hrdbf_app_raw_bottom(void){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(hrdbf_app_view_active()){hrdbf_app_view_edge(1);return;}
 if(hrdbf_app_set_del){hrdbf_app_del_last(d);return;}
 if(!(x->bytes&&hrdbf_app_order_active)){d->recno=d->count?d->count:1;d->bof=d->eof=!d->count;return;}
 hrdbf_app_pos=x->count?x->count-1:0;hrdbf_app_order_sync();d->bof=!x->count;
}
uint64_t hrdbf_app_refresh(void);
static void hrdbf_app_raw_skip(int64_t n){
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;uint64_t m;
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(!n&&hrdbf_app_shared){(void)hrdbf_app_refresh();return;}
 if(hrdbf_app_view_active()){hrdbf_app_view_skip(n);return;}
 if(hrdbf_app_set_del){hrdbf_app_del_skip(d,n);return;}
 if(!(x->bytes&&hrdbf_app_order_active)){hrdbf_skip(d,n);return;}
 if(!n)return;
 d->bof=0;
 if(n>0){m=(uint64_t)n;if(hrdbf_app_wa.order_gap)m--;hrdbf_app_pos=m>x->count-hrdbf_app_pos?x->count:hrdbf_app_pos+m;}
 else{m=(uint64_t)(-(n+1))+1;if(m>hrdbf_app_pos){hrdbf_app_pos=0;d->bof=1;}else hrdbf_app_pos-=m;}
 hrdbf_app_order_sync();
}

void hrdbf_app_top(void){hrdbf_app_no_callback();hrdbf_app_raw_top();hrdbf_app_sync_relation();}
void hrdbf_app_bottom(void){hrdbf_app_no_callback();hrdbf_app_raw_bottom();hrdbf_app_sync_relation();}
void hrdbf_app_skip(int64_t n){hrdbf_app_no_callback();hrdbf_app_raw_skip(n);hrdbf_app_sync_relation();}

/* Advance to a different encoded key in the controlling order, respecting
 * the same filters, scopes and relation synchronization as ordinary SKIP.
 * Positive/negative select a direction, not a number of records. */
uint64_t hrdbf_app_ordskipunique(int64_t direction){
 hrdbf_area*d=&hrdbf_app_state.area;const hrntx_index*x=&hrdbf_app_order.index;
 const unsigned char*reference=0;unsigned char key[255];uint64_t pos,count;
 hrdbf_app_no_callback();
 if(!d->open||!hrdbf_app_ordered()||!direction)return 0;
 count=x->count;pos=hrdbf_app_pos;if(pos>count)pos=count;
 if(!d->eof){
  if(hrdbf_app_wa.order_gap){
   if(hrdbf_app_order.cdx){cxencode(x,d,(uint32_t)d->recno,key);reference=key;}
   else if(nxrecord_key(x,d,(uint32_t)d->recno,key))reference=key;
  }else if(pos<count)reference=x->bytes+x->entries[pos].key_offset;
 }
 hrdbf_app_found_flag=0;
 if(direction>0){
  if(pos<count&&!hrdbf_app_wa.order_gap)pos++;
  while(pos<count){
   if((!reference||nxcmp(reference,x->bytes+x->entries[pos].key_offset,x->width))&&hrdbf_app_view_visible(pos)){
    hrdbf_app_view_place(pos,0);hrdbf_app_sync_relation();return 1;
   }
   pos++;
  }
  hrdbf_app_view_place(count,0);
 }else{
  while(pos){
   pos--;
   if((!reference||nxcmp(reference,x->bytes+x->entries[pos].key_offset,x->width))&&hrdbf_app_view_visible(pos)){
    hrdbf_app_view_place(pos,0);hrdbf_app_sync_relation();return 1;
   }
  }
  hrdbf_app_view_edge(0);d->bof=1;
 }
 hrdbf_app_sync_relation();return 0;
}

/* TYPES-10: INDEX ON <field> TO <file> [DESCENDING], native creation. The
 * oracle (probes t10 c1/o1/o2/st2/x1) creates or silently truncates the
 * file (open or not), closes any open order, installs the new one as the
 * active order and leaves the pointer at its top; without an open table it
 * raises DBCMD/2001 (a GUI box that hangs under -gtstd, so a named failure
 * here). The key is one bare field: character (raw bytes), date (8 raw
 * bytes) or timestamp (17-byte encoded, TYPES-8). Numeric keys are
 * measured but unimplemented (negative-key complement code, probe k3). */
static uint64_t hrdbf_app_indexon_internal(const unsigned char*fp,size_t flen,const unsigned char*pp,size_t plen,uint64_t desc,int unique,const unsigned char *filter,size_t filterlen,int exclusive){
 char path[HRDBF_APP_PATH_MAX];size_t i,dot=0,last=0;hrntx_index shape={0};hrdbf_error err;
 hrdbf_app_require();
 if(!plen||plen>sizeof(path)-5)hrdbf_app_fail("hbc: DBF index filename length outside supported range\n");
 for(i=0;i<plen;i++){if(!pp[i])hrdbf_app_fail("hbc: DBF index filename contains NUL\n");path[i]=(char)pp[i];if(pp[i]=='/'
#ifdef _WIN32
 ||pp[i]=='\\'
#endif
 )last=i+1;}
 for(i=last;i<plen;i++)if(pp[i]=='.')dot=1;
 if(!dot){path[plen++]='.';path[plen++]='n';path[plen++]='t';path[plen++]='x';}path[plen]=0;
 if(hrdbf_app_state.mode==HRDBF_VFP_EDIT)hrdbf_app_fail("hbc: HRVFP disallows indexes\n");
 if(!nxshape(&shape,&hrdbf_app_state.area,fp,flen))hrdbf_app_fail("hbc: DBF index key field not found or unsupported fixed-width expression\n");
 if(hrdbf_app_shared)hrdbf_app_fail("hbc: DBF index creation on a shared=.T. open is outside this increment (index lock protocol)\n");
 {uint32_t mx=(1022/(shape.width+8+2))-1;mx&=~1u;
  if(!hrntx_tree_capacity(hrdbf_app_state.area.count,mx))hrdbf_app_fail("hbc: DBF NTX exceeds capacity\n");}
 if(hrdbf_app_find_bag(path)>=0)hrdbf_app_fail("hbc: DBF index already open\n");
 hrdbf_app_new_order();
 err=hrntx_file_create(&hrdbf_app_order,path,&hrdbf_app_state.area,&shape,fp,flen,desc?1:0,unique,filter,filterlen,exclusive);
 if(err)hrdbf_app_fail(err==HRDBF_LIMIT?"hbc: DBF NTX exceeds capacity\n":err==HRDBF_TYPE?"hbc: DBF INDEX ON over this field type is outside this increment (character, date and timestamp keys)\n":"hbc: DBF index creation failed (format or I/O)\n");
 {size_t k;for(k=0;k<=plen&&k<sizeof hrdbf_app_ntxpath;k++)hrdbf_app_ntxpath[k]=path[k];}
 hrdbf_app_order_active=1;hrdbf_app_top();return 1;
}

uint64_t hrdbf_app_indexon(const unsigned char*fp,size_t flen,const unsigned char*pp,size_t plen,uint64_t desc){hrdbf_app_no_callback();
 return hrdbf_app_indexon_internal(fp,flen,pp,plen,desc,0,0,0,0);
}
uint64_t hrdbf_app_indexon_opts(const unsigned char*fp,size_t flen,const unsigned char*pp,size_t plen,const unsigned char*opts,size_t ol){hrdbf_app_no_callback();
 hrntx_index check={0};
 hrdbf_app_require();
 if(hrdbf_app_cdx)hrdbf_app_fail("hbc: NTX index options require a DBFNTX work area\n");
 if(!ol||opts[0]<'0'||opts[0]>'3'||!hrntx_filter_compile(&check,&hrdbf_app_state.area,opts+1,ol-1))
  hrdbf_app_fail("hbc: NTX FOR requires a logical field or supported boolean expression\n");
 return hrdbf_app_indexon_internal(fp,flen,pp,plen,(opts[0]-'0')&1,(opts[0]-'0')&2,opts+1,ol-1,0);
}

/* Write only the production-index byte via the already open DBF handle. */
static int hrdbf_app_write_struct_flag(unsigned char value){
#ifdef _WIN32
 return write_at(&hrdbf_app_state,28,&value,1)==HRDBF_OK;
#else
 long r;
 do{r=syscall4(18,hrdbf_app_state.fd,(long)&value,1,28);}while(r==-4);
 return r==1;
#endif
}

/* Shared first-tag writer for an independent or a production CDX bag. */
static void hrdbf_app_create_cdx_file(const char *file,const unsigned char *tag,size_t tl,
                                     const unsigned char *key,size_t klen,int structural,int legacy,int desc,int unique,const unsigned char*filter,size_t filterlen,int custom,int replace){
 hrdbf_file *f=&hrdbf_app_state;hrdbf_area *d=&f->area;
 unsigned char *img,*work,flag=f->owned[28];
 size_t i,sort_size,got,cap,imgcap,np,nr;
 unsigned width;hrntx_index shape={0},check={0};int made;
#ifdef _WIN32
 WCHAR wide[260];
#endif
 if(!*file||!tl||tl>10||!klen||klen>200)
  hrdbf_app_fail("hbc: CDX field and tag names must be 1 to 10 characters\n");
 for(i=0;i<tl;i++){
  unsigned c=tag[i];
  if(!(c=='_'||(c>='A'&&c<='Z')||(c>='0'&&c<='9')))
   hrdbf_app_fail("hbc: CDX tag requires an ordinary identifier\n");
 }
 if(!cxshape(&shape,d,key,klen))
  hrdbf_app_fail("hbc: native CDX creation requires a character field or supported fixed-width expression, numeric N <=16 or date field\n");
 shape.desc=desc!=0;shape.unique=unique!=0;shape.custom=custom!=0;
 if(custom&&(!structural||unique||filterlen))hrdbf_app_fail("hbc: custom tag requires structural CDX without FOR or UNIQUE\n");
 if(!hrntx_filter_compile(&shape,d,filter,filterlen))hrdbf_app_fail("hbc: CDX FOR requires a logical field or supported boolean expression\n");
 width=shape.width;
 if((structural&&hrdbf_app_struct==1)||(!structural&&hrdbf_app_find_bag(file)>=0)){
  hrdbf_app_wa.order_slot=structural?0:(unsigned)hrdbf_app_find_bag(file);
  if(replace){
   if(hrntx_file_cdx_replace_tag(&hrdbf_app_order,d,tag,tl,&shape))
    hrdbf_app_fail("hbc: CDX replacement requires an existing non-custom tag\n");
   hrdbf_app_wa.scopes[hrdbf_app_wa.order_slot][hrdbf_app_order.tag_slot].edge[0].active=0;
   hrdbf_app_wa.scopes[hrdbf_app_wa.order_slot][hrdbf_app_order.tag_slot].edge[1].active=0;
  }else{
   if(hrntx_file_cdx_add_tag(&hrdbf_app_order,d,tag,tl,&shape))
    hrdbf_app_fail("hbc: CDX duplicate tag or unsupported bag capacity\n");
   hrdbf_app_scope_insert_tag(hrdbf_app_wa.order_slot,hrdbf_app_order.tag_slot,hrdbf_app_order.tag_count);
  }
  hrdbf_app_order_active=1;hrdbf_app_top();return;
 }
 if(replace)hrdbf_app_fail("hbc: CDX replacement requires an open existing bag\n");
 if(structural&&(hrdbf_app_wa.order_count||hrdbf_app_struct))
  hrdbf_app_fail("hbc: CDX creation requires no existing open order\n");
 if(hrdbf_app_find_bag(file)>=0)hrdbf_app_fail("hbc: CDX index already open\n");
 if(hrdbf_app_wa.order_count==HRDBF_MAX_ORDERS)hrdbf_app_fail("hbc: DBF maximum 8 index bags per area\n");
 if(structural&&(flag&1))hrdbf_app_fail("hbc: DBF already declares a structural index\n");
 imgcap=hrcdx_tree_capacity(d->count,width);
 if(!imgcap||imgcap>HRNTX_MAX_BYTES-2560)hrdbf_app_fail("hbc: CDX creation exceeds capacity\n");
 imgcap+=2560;
#ifdef _WIN32
 if(!hrdbfw_path(file,wide))hrdbf_app_fail("hbc: invalid CDX filename\n");
#endif
 np=(imgcap/512+7)/8;nr=((size_t)d->count+7)/8;
 img=allocate(imgcap);sort_size=(size_t)(d->count+1)*(16+width)+np+nr;work=allocate(sort_size);
 if(!img||!work)hrdbf_app_fail("hbc: CDX creation allocation failed\n");
 for(i=0;i<imgcap;i++)img[i]=0;

 hrcdx_seed_first(img,tag,tl,key,klen,width,legacy);
 cxput16(img+1536+502,desc?1:0);hrcdx_options(img+1536,&shape,d,klen);
 got=hrcdx_build(img,img,3072,&shape,d,work,sort_size);
 cap=(size_t)d->count*sizeof(hrntx_entry);
 if(!got||got>imgcap||hrcdx_open(&check,img,got,d,(hrntx_entry*)work,d->count,work+cap,sort_size-cap))
  hrdbf_app_fail("hbc: CDX creation image validation failed\n");
 hrntx_close(&check);
#ifdef _WIN32
 made=hrdbfw_create_new(wide,img,(DWORD)got);
 hrdbfw_release(img);hrdbfw_release(work);
#else
 made=hrdbf_app_create_new(file,img,got);
 syscall3(11,(long)img,imgcap,0);syscall3(11,(long)work,sort_size,0);
#endif
 if(made<0)hrdbf_app_fail("hbc: CDX creation failed and the incomplete file could not be removed\n");
 if(!made)hrdbf_app_fail("hbc: CDX exclusive creation failed; existing files are not replaced\n");
 hrdbf_app_new_order();
 if(hrntx_file_open(&hrdbf_app_order,file,d,1)){
#ifdef _WIN32
  if(!DeleteFileW(wide))hrdbf_app_fail("hbc: CDX reopen failed and the new file could not be removed\n");
#else
  if(syscall3(87,(long)file,0,0)<0)hrdbf_app_fail("hbc: CDX reopen failed and the new file could not be removed\n");
#endif
  hrdbf_app_fail("hbc: CDX creation could not reopen the new index\n");
 }
 /* Mark the DBF only after the validated new file has been reopened.
  * Close the Windows read handle before attempting rollback deletion.
  * If even restoring the header fails, retain the new index rather than
  * risk leaving a marked DBF with a missing production file. */
 if(structural){
  unsigned char marked=(unsigned char)(flag|1);
  if(!hrdbf_app_write_struct_flag(marked)){
   if(!hrdbf_app_write_struct_flag(flag))
    hrdbf_app_fail("hbc: CDX header write and rollback failed; new index retained\n");
   if(hrntx_file_close(&hrdbf_app_order))
    hrdbf_app_fail("hbc: CDX header write failed; index close failed\n");
#ifdef _WIN32
   if(!DeleteFileW(wide))
#else
   if(syscall3(87,(long)file,0,0)<0)
#endif
    hrdbf_app_fail("hbc: CDX header write failed; new index could not be removed\n");
   hrdbf_app_fail("hbc: CDX creation could not mark the DBF header\n");
  }
  f->owned[28]=marked;
  hrdbf_app_struct=1;
 }
 for(i=0;;i++){hrdbf_app_ntxpath[i]=file[i];if(!file[i])break;}
 hrdbf_app_order_active=1;hrdbf_app_top();
}

static void hrdbf_app_create_cdx(const unsigned char *path,size_t plen,size_t start,size_t dot,const unsigned char *key,size_t klen){
 char file[HRDBF_APP_PATH_MAX];unsigned char tag[10];
 const char *production=hrdbf_app_struct_path[hrdbf_wa_cur];
 size_t i,dbstart=0,tl=dot-start;int structural=0;
 if(!tl||tl>10)hrdbf_app_fail("hbc: CDX filename stem must be 1 to 10 identifier characters\n");
 for(i=0;i<tl;i++)tag[i]=cxupper(path[start+i]);
 /* Match the same full stem as the open DBF, not just its filename.
  * Linux paths are case sensitive; Windows folds case and separators. */
 if(*production&&dot==hrdbf_app_baselen){
  for(i=0;i<dot;i++){
#ifdef _WIN32
   if(hrdbf_app_pathc(path[i])!=hrdbf_app_pathc((unsigned char)production[i]))break;
#else
   if(path[i]!=(unsigned char)production[i])break;
#endif
  }
  structural=i==dot;
 }
 if(structural){
  if(hrdbf_app_struct==1)hrdbf_app_fail("hbc: CDX creation requires no existing open order\n");
  hrdbf_app_create_cdx_file(production,tag,tl,key,klen,1,1,0,0,0,0,0,0);
  return;
 }
 /* Refuse ambiguous alternate paths to the same stem rather than create
  * an unmarked production index (e.g. ./table.cdx vs table.dbf). */
 for(i=0;i<hrdbf_app_baselen;i++)if(hrdbf_app_basename[i]=='/')dbstart=i+1;
 if(hrdbf_app_baselen-dbstart==tl){
  for(i=0;i<tl&&tag[i]==hrdbf_app_basename[dbstart+i];i++);
  if(i==tl)hrdbf_app_fail("hbc: independent CDX must have a different stem from the DBF\n");
 }
 for(i=0;i<plen;i++)file[i]=(char)path[i];
 if(dot==plen){file[plen++]='.';file[plen++]='c';file[plen++]='d';file[plen++]='x';}
 file[plen]=0;
 if(hrdbf_app_find_bag(file)>=0)hrdbf_app_fail("hbc: CDX index already open\n");
 hrdbf_app_create_cdx_file(file,tag,tl,key,klen,0,1,0,0,0,0,0,0);
}

/* Dynamic index creation dispatches on the selected RDD, not the name. */
void hrdbf_app_createindex(const unsigned char *path,size_t plen,const unsigned char *key,size_t klen){hrdbf_app_no_callback();
 size_t i,start=0,dot=plen;
 hrdbf_app_require();
 if(!hrdbf_app_state.writable||hrdbf_app_shared)hrdbf_app_fail("hbc: dbCreateIndex requires a writable exclusive area\n");
 if(!plen||plen>HRDBF_APP_PATH_MAX-5||!klen||klen>(hrdbf_app_cdx?23u:10u))hrdbf_app_fail("hbc: dbCreateIndex expects an index path and a single field name\n");
 for(i=0;i<plen;i++){
  if(!path[i])hrdbf_app_fail("hbc: dbCreateIndex path contains NUL\n");
  if(path[i]=='/'
#ifdef _WIN32
     ||path[i]=='\\'
#endif
  )start=i+1;
 }
 for(i=start;i<plen;i++)if(path[i]=='.')dot=i;
 if(start==plen||dot==start||(dot!=plen&&(plen-dot!=4||
     cxupper(path[dot+1])!=(hrdbf_app_cdx?'C':'N')||
     cxupper(path[dot+2])!=(hrdbf_app_cdx?'D':'T')||cxupper(path[dot+3])!='X')))
  hrdbf_app_fail(hrdbf_app_cdx?"hbc: dbCreateIndex requires a CDX filename\n":"hbc: dbCreateIndex requires an NTX filename\n");
 for(i=0;!hrdbf_app_cdx&&i<klen;i++){
  unsigned c=cxupper(key[i]);
  if(!(c=='_'||(c>='A'&&c<='Z')||(i&&c>='0'&&c<='9')))
   hrdbf_app_fail("hbc: native dbCreateIndex requires a single field name\n");
 }
 if(hrdbf_app_cdx)hrdbf_app_create_cdx(path,plen,start,dot,key,klen);
 else (void)hrdbf_app_indexon(key,klen,path,plen,0);
}

static uint64_t hrdbf_app_indextag_internal(const unsigned char *field,size_t fl,const unsigned char *tag,size_t tl,int desc,int unique,const unsigned char*filter,size_t filterlen,int custom,int replace){
 const char *path=hrdbf_app_struct_path[hrdbf_wa_cur];
 hrdbf_app_require();
 if(!hrdbf_app_cdx)hrdbf_app_fail("hbc: INDEX ON TAG requires a DBFCDX workarea\n");
 if(!hrdbf_app_state.writable||hrdbf_app_shared||!*path)
  hrdbf_app_fail("hbc: INDEX ON TAG requires a writable exclusive DBFCDX workarea\n");
#ifdef _WIN32
 hrdbf_app_create_cdx_file(path,tag,tl,field,fl,1,1,desc,unique,filter,filterlen,custom,replace);
#else
 /* Preserve the previous explicit-size profile of Linux INDEX ON TAG. */
 hrdbf_app_create_cdx_file(path,tag,tl,field,fl,1,0,desc,unique,filter,filterlen,custom,replace);
#endif
 return 1;
}

uint64_t hrdbf_app_indextag_ex(const unsigned char *field,size_t fl,const unsigned char *tag,size_t tl,uint64_t desc){hrdbf_app_no_callback();
 return hrdbf_app_indextag_internal(field,fl,tag,tl,desc!=0,0,0,0,0,0);
}
/* Internal compiler ABI: first option byte is ASCII 0..3 (DESC/UNIQUE),
 * followed by the optional boolean predicate; lengths are explicit. */
uint64_t hrdbf_app_indextag_opts(const unsigned char *field,size_t fl,const unsigned char *tag,size_t tl,const unsigned char*opts,size_t ol){hrdbf_app_no_callback();
 if(!ol||opts[0]<'0'||opts[0]>'3')hrdbf_app_fail("hbc: invalid CDX tag options\n");
 return hrdbf_app_indextag_internal(field,fl,tag,tl,(opts[0]-'0')&1,(opts[0]-'0')&2,opts+1,ol-1,0,0);
}
uint64_t hrdbf_app_indextag(const unsigned char *field,size_t fl,const unsigned char *tag,size_t tl){hrdbf_app_no_callback();
 return hrdbf_app_indextag_ex(field,fl,tag,tl,0);
}
/* OrdCreate uses the established index codecs and bag ownership.
 * A new NTX never overwrites an existing file; an existing CDX may only
 * receive a different tag when it is already open on this exclusive area. */
uint64_t hrdbf_app_ordcondset(const unsigned char*p,size_t len,uint64_t desc,uint64_t custom){
 hrntx_index check={0};size_t i;
 hrdbf_app_no_callback();
 if(!hrdbf_app_state.area.open)return 0;
 if(len>sizeof hrdbf_app_wa.cond_text||(custom&&(!hrdbf_app_cdx||len))||!hrdbf_app_state.writable||hrdbf_app_shared)return 0;
 for(i=0;i<len;i++)if(!p[i])return 0;
 if(!hrntx_filter_compile(&check,&hrdbf_app_state.area,p,len))return 0;
 for(i=0;i<len;i++)hrdbf_app_wa.cond_text[i]=p[i];
 hrdbf_app_wa.cond_len=len;hrdbf_app_wa.cond_desc=desc!=0;hrdbf_app_wa.cond_custom=custom!=0;return 1;
}
void hrdbf_app_goto(int64_t n);
/* V0060B: replace an explicitly selected, clean, open NTX bag.
 * Build and validate a separate image first. Keep the previous file as
 * .hr-last; refuse collisions. No changes to DBF or other bags. */
static __attribute__((noinline)) void hrdbf_app_replace_ntx(const char*path,const unsigned char*key,size_t kl,int desc,const unsigned char*filter,size_t fl){
 char tmp[HRDBF_APP_PATH_MAX],backup[HRDBF_APP_PATH_MAX];
 const char *ts=".hr-new",*bs=".hr-last";size_t i=0,j;
 int slot=hrdbf_app_find_bag(path);hrntx_index shape={0};hrntx_file *fresh,*old;
 uint64_t rec=hrdbf_app_state.area.recno;
 if(slot<0)hrdbf_app_fail("hbc: NTX replacement requires an open bag\n");
 old=&hrdbf_app_wa.orders[slot];
 if(old->cdx||old->dirty||!old->bytes)hrdbf_app_fail("hbc: NTX replacement requires a clean NTX bag\n");
 if(!nxshape(&shape,&hrdbf_app_state.area,key,kl))hrdbf_app_fail("hbc: NTX replacement invalid key\n");
 for(;path[i]&&i<sizeof(tmp)-1;i++)tmp[i]=backup[i]=path[i];
 if(path[i]||i+9>sizeof(tmp))hrdbf_app_fail("hbc: NTX replacement path too long\n");
 for(j=0;ts[j];j++)tmp[i+j]=ts[j];tmp[i+j]=0;
 for(j=0;bs[j];j++)backup[i+j]=bs[j];backup[i+j]=0;
 if(!hrntx_file_missing(backup)||!hrntx_file_missing(tmp))hrdbf_app_fail("hbc: NTX replacement backup or staging exists\n");
 fresh=allocate(sizeof(*fresh));
 if(!fresh)hrdbf_app_fail("hbc: NTX replacement allocation failed\n");
 for(j=0;j<sizeof(*fresh);j++)((unsigned char*)fresh)[j]=0;
 if(hrntx_file_create(fresh,tmp,&hrdbf_app_state.area,&shape,key,kl,desc,0,filter,fl,1))
 {
#ifdef _WIN32
 (void)hrdbfw_release(fresh);
#else
 (void)syscall3(11,(long)fresh,sizeof(*fresh),0);
#endif
  hrdbf_app_fail("hbc: NTX replacement staging failed\n");
 }
 if(hrntx_file_sync(fresh,tmp)||hrntx_file_sync(old,path))goto failed;
#ifdef _WIN32
 {WCHAR w[260],t[260],b[260];
 if(!hrdbfw_path(path,w)||!hrdbfw_path(tmp,t)||!hrdbfw_path(backup,b))goto failed;
 if(!MoveFileW(w,b))goto failed;
 if(!MoveFileW(t,w)){
  if(!MoveFileW(b,w))hrdbf_app_fail("hbc: NTX replacement rollback failed; backup retained\n");
  goto failed;
 }}
#else
 if(syscall3(86,(long)path,(long)backup,0)<0)goto failed;
 if(syscall3(82,(long)tmp,(long)path,0)<0){
  if(syscall3(87,(long)backup,0,0)<0)hrdbf_app_fail("hbc: NTX replacement cleanup failed; backup retained\n");
  goto failed;
 }
#endif
 if(hrntx_file_close(old))hrdbf_app_fail("hbc: NTX replacement old snapshot close failed\n");
 old->bytes=fresh->bytes;old->size=fresh->size;old->work=fresh->work;old->work_size=fresh->work_size;
 old->cdx=0;old->dirty=0;hrntx_index_move(&old->index,&fresh->index);
#ifdef _WIN32
 (void)hrdbfw_release(fresh);
#else
 (void)syscall3(11,(long)fresh,sizeof(*fresh),0);
#endif
 hrdbf_app_wa.order_slot=(unsigned)slot;hrdbf_app_scope_clear_bag((unsigned)slot);
 hrdbf_app_order_active=1;hrdbf_app_goto((int64_t)rec);return;
failed:
 (void)hrntx_file_close(fresh);
#ifdef _WIN32
 (void)hrdbfw_release(fresh);
#else
 (void)syscall3(11,(long)fresh,sizeof(*fresh),0);
#endif

#ifdef _WIN32
 {WCHAR t[260];if(hrdbfw_path(tmp,t))DeleteFileW(t);}
#else
 (void)syscall3(87,(long)tmp,0,0);
#endif
 hrdbf_app_fail("hbc: NTX replacement failed; original retained\n");
}

static void hrdbf_app_ordcreate_internal(const unsigned char*bag,size_t bl,const unsigned char*tag,size_t tl,const unsigned char*key,size_t kl,int replace){
 char path[HRDBF_APP_PATH_MAX];unsigned char name[10];size_t i,start=0,dot=bl;int structural=0;
 const char*production=hrdbf_app_struct_path[hrdbf_wa_cur];
 size_t fl=hrdbf_app_wa.cond_len;unsigned desc=hrdbf_app_wa.cond_desc,custom=hrdbf_app_wa.cond_custom;
 const unsigned char*filter=hrdbf_app_wa.cond_text;
 hrdbf_app_no_callback();hrdbf_app_require();
 hrdbf_app_wa.cond_len=hrdbf_app_wa.cond_desc=hrdbf_app_wa.cond_custom=0;
 if(!hrdbf_app_state.writable||hrdbf_app_shared)hrdbf_app_fail("hbc: OrdCreate requires a writable exclusive area\n");
 if(bl>sizeof(path)-5||!kl||kl>200||tl>10)hrdbf_app_fail("hbc: OrdCreate invalid bag, tag or key length\n");
 for(i=0;i<kl;i++)if(!key[i])hrdbf_app_fail("hbc: OrdCreate key contains NUL\n");
 for(i=0;i<bl;i++){
  if(!bag[i])hrdbf_app_fail("hbc: OrdCreate bag contains NUL\n");
  path[i]=(char)bag[i];
  if(bag[i]=='/'
#ifdef _WIN32
  ||bag[i]=='\\'
#endif
  )start=i+1;
 }
 for(i=start;i<bl;i++)if(bag[i]=='.')dot=i;
 if(bl&&(start==bl||dot==start||(dot!=bl&&(bl-dot!=4||cxupper(bag[dot+1])!=(hrdbf_app_cdx?'C':'N')||cxupper(bag[dot+2])!=(hrdbf_app_cdx?'D':'T')||cxupper(bag[dot+3])!='X'))))
  hrdbf_app_fail("hbc: OrdCreate bag extension does not match RDD\n");
 if(bl&&dot==bl){path[bl++]='.';path[bl++]=hrdbf_app_cdx?'c':'n';path[bl++]=hrdbf_app_cdx?'d':'t';path[bl++]='x';}
 path[bl]=0;
 for(i=0;i<tl;i++)name[i]=cxupper(tag[i]);
 if(!hrdbf_app_cdx){
  if(custom)hrdbf_app_fail("hbc: OrdCreate CUSTOM requires CDX\n");
  if(!bl)hrdbf_app_fail("hbc: OrdCreate NTX requires a bag filename\n");
  if(tl){if(tl!=dot-start)hrdbf_app_fail("hbc: OrdCreate NTX tag must match bag stem or be empty\n");
   for(i=0;i<tl;i++)if(name[i]!=cxupper((unsigned char)path[start+i]))hrdbf_app_fail("hbc: OrdCreate NTX tag must match bag stem or be empty\n");
  }
  if(replace){hrdbf_app_replace_ntx(path,key,kl,desc,filter,fl);return;}
  (void)hrdbf_app_indexon_internal(key,kl,(const unsigned char*)path,bl,desc,0,filter,fl,1);
  return;
 }
 if(!tl)hrdbf_app_fail("hbc: OrdCreate CDX requires a tag name\n");
 if(!bl)structural=1;
 else if(*production){
  for(i=0;path[i]&&production[i];i++){
#ifdef _WIN32
   if(hrdbf_app_pathc((unsigned char)path[i])!=hrdbf_app_pathc((unsigned char)production[i]))break;
#else
   if(path[i]!=production[i])break;
#endif
  }
  structural=!path[i]&&!production[i];
 }
 if(structural){
  (void)hrdbf_app_indextag_internal(key,kl,name,tl,desc,0,filter,fl,custom,replace);return;
 }
 /* Avoid aliasing the production stem through alternative path spelling. */
 {size_t ds=0,j=0;
  for(i=0;i<hrdbf_app_baselen;i++)if(hrdbf_app_basename[i]=='/'
#ifdef _WIN32
    ||hrdbf_app_basename[i]=='\\'
#endif
  )ds=i+1;
  if(hrdbf_app_baselen-ds==dot-start){
   while(j<dot-start&&cxupper((unsigned char)path[start+j])==cxupper(hrdbf_app_basename[ds+j]))j++;
   if(j==dot-start)hrdbf_app_fail("hbc: OrdCreate independent CDX must differ from DBF stem\n");
  }
 }
 hrdbf_app_create_cdx_file(path,name,tl,key,kl,0,1,desc,0,filter,fl,custom,replace);
}

void hrdbf_app_ordcreate(const unsigned char*b,size_t bl,const unsigned char*t,size_t tl,const unsigned char*k,size_t kl){hrdbf_app_ordcreate_internal(b,bl,t,tl,k,kl,0);}
void hrdbf_app_ordcreate_replace(const unsigned char*b,size_t bl,const unsigned char*t,size_t tl,const unsigned char*k,size_t kl){hrdbf_app_ordcreate_internal(b,bl,t,tl,k,kl,1);}

uint64_t hrdbf_app_order_add(const unsigned char*p,size_t len){hrdbf_app_no_callback();
 if(hrdbf_app_state.mode==HRDBF_VFP_EDIT)hrdbf_app_fail("hbc: HRVFP disallows indexes\n");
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
 if(same&&hrdbf_app_struct==1){hrdbf_app_wa.order_slot=0;hrntx_file_tag_select(&hrdbf_app_order,0);hrdbf_app_order_active=1;hrdbf_app_top();return 1;}
 if(same)hrdbf_app_struct_check();
 if(hrdbf_app_shared)hrdbf_app_fail("hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\n");
 if(!dot){path[len++]='.';path[len++]=hrdbf_app_cdx?'c':'n';path[len++]=hrdbf_app_cdx?'d':'t';path[len++]='x';}path[len]=0;
  {int k=hrdbf_app_find_bag(path);if(k>=0){hrdbf_app_wa.order_slot=(unsigned)k;hrdbf_app_order_active=1;hrdbf_app_top();return 1;}}
  hrdbf_app_new_order();
  err=hrntx_file_open(&hrdbf_app_order,path,&hrdbf_app_state.area,hrdbf_app_cdx);
  if(err)hrdbf_app_fail(hrdbf_app_cdx&&err==HRDBF_TYPE?"hbc: CDX direct character key field width must be <=240\n":"hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\n");
  if(hrntx_file_has_custom(&hrdbf_app_order))hrdbf_app_fail("hbc: custom tags require structural CDX\n");
  {size_t k;for(k=0;k<=len&&k<sizeof hrdbf_app_ntxpath;k++)hrdbf_app_ntxpath[k]=path[k];}
  hrdbf_app_order_active=1;hrdbf_app_top();return 1;
}
void hrdbf_app_order_clear(void){hrdbf_app_no_callback();
 hrdbf_app_require();
 /* Keep the production bag attached for write maintenance. */
 hrdbf_app_close_orders(hrdbf_app_struct==1?1:0);
}
/* D7: LOCATE sets the found flag of the selected area. */
void hrdbf_app_set_found(int64_t v){hrdbf_app_no_callback();hrdbf_app_require();hrdbf_app_found_flag=v!=0;}
uint64_t hrdbf_app_found(void){hrdbf_app_require();return hrdbf_app_found_flag;}
static uint64_t hrdbf_app_seek_encoded(const unsigned char*p,size_t n,uint64_t soft,uint64_t last){
 int found;hrntx_index*x=&hrdbf_app_order.index;hrdbf_app_require();
 /* Harbour DBFNTX/1201: a seek without the controlling order is a
  * run-time error, not a natural-order scan; the bag may still be open
  * after dbSetOrder(0), so the active flag is what decides here. */
 if(!(x->bytes&&hrdbf_app_order_active))hrdbf_app_fail("hbc: DBF index seek requires an open index\n");
 hrdbf_app_pos=hrntx_seek(x,p,n,soft!=0,last!=0,&found);
 if(hrdbf_app_view_active()){
  uint64_t pos=hrdbf_app_pos;size_t len=n>x->width?x->width:n;
  while(pos<x->count){
   int equal=!nxcmp(x->bytes+x->entries[pos].key_offset,p,len);
   if(!equal&&!soft){pos=x->count;break;}
   if(hrdbf_app_view_visible(pos))break;
   if(last){if(!pos){pos=x->count;break;}pos--;}else pos++;
  }
  hrdbf_app_pos=pos;found=pos<x->count&&!nxcmp(x->bytes+x->entries[pos].key_offset,p,len);
 }
 hrdbf_app_found_flag=found;hrdbf_app_order_sync();hrdbf_app_state.area.bof=!hrdbf_app_cdx&&!x->count;
 hrdbf_app_sync_relation();return found;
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
 hrdbf_app_sync_relation();
}
uint64_t hrdbf_app_seek(const unsigned char*p,size_t n,uint64_t soft,uint64_t last){hrdbf_app_no_callback();
 hrntx_index*x=&hrdbf_app_order.index;
 if(x->bytes&&hrdbf_app_order_active&&x->key_kind==7){hrdbf_app_seek_miss_end(x);return 0;}
 /* Public character queries arrive in application encoding; physical keys
  * and internal relation queries remain in disk encoding. */
 if(x->bytes && hrdbf_app_order_active && (hrdbf_app_wa.app_codepage || hrntx_es1_id(x)) &&
    (x->key_kind==8 || (x->key_kind==0 && x->field<hrdbf_app_state.area.nfields && hrdbf_app_state.area.fields[x->field].type=='C'))){
  unsigned char key[256];
  if(n>x->width)n=x->width;
  if(hrdbf_app_wa.app_codepage){
   if(!hrdbf_cp_convert(p,key,n,hrdbf_app_wa.app_codepage,hrdbf_area_codepage(&hrdbf_app_state.area)))
    hrdbf_app_fail("hbc: DBF codepage seek failed\n");
   p=key;
  }
  if(!hrntx_es1_id(x))return hrdbf_app_seek_encoded(p,n,soft,last);
  if(!hrdbf_es1_apply(hrntx_es1_id(x),p,key,n))
   hrdbf_app_fail("hbc: DBF codepage seek failed\n");
  return hrdbf_app_seek_encoded(key,n,soft,last);
 }
 return hrdbf_app_seek_encoded(p,n,soft,last);
}
static size_t hrdbf_app_pad_ll(long long r,unsigned width,char *buf){
 unsigned char tmp[24];size_t n=0,i,len,zeros;int neg=r<0;unsigned long long m=neg?(unsigned long long)(-(r+1))+1:(unsigned long long)r;
 if(!m)tmp[n++]='0';
 while(m){tmp[n++]=(unsigned char)('0'+(m%10));m/=10;}
 len=0;
 if(neg)buf[len++]='-';
 zeros=width>n+len?(size_t)width-n-len:0;
 for(i=0;i<zeros;i++)buf[len++]='0';
 for(i=n;i>0;i--)buf[len++]=tmp[i-1];
 return len;
}
uint64_t hrdbf_app_seek_dyn(uint64_t tag,uint64_t pay,uint64_t soft,uint64_t last){hrdbf_app_no_callback();
 unsigned k=(unsigned)(tag&255u);hrntx_index*x=&hrdbf_app_order.index;hrdbf_app_require();
 if(!(x->bytes&&hrdbf_app_order_active))hrdbf_app_fail("hbc: DBF index seek requires an open index\n");
 if(x->key_kind==7){
  hrdbf_field f=hrdbf_app_state.area.fields[x->field];unsigned char raw[16],key[16];hrdbf_error e;int neg=0;unsigned i;
  f.offset=0;
  if(k==HRV_I64||k==HRV_I64_LITERAL){neg=(int64_t)pay<0;e=hrdbf_write_number_scaled(raw,&f,(int64_t)pay,0);}
  else if(k==HRV_FIELD_NUMERIC){neg=(int64_t)pay<0;e=hrdbf_write_number_scaled(raw,&f,(int64_t)pay,hrv_decimals((hrv_cell){tag,pay}));}
  else if(k==HRV_DOUBLE){union{uint64_t u;double d;}z;z.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;neg=z.d<0;e=hrdbf_write_number_double(raw,&f,z.d);}
  else {hrdbf_app_seek_miss_end(x);return 0;}
  if(e){hrdbf_app_seek_miss_end(x);return 0;}
  if(!nxnum_record(&f,raw,key)){
   /* Out-of-width finite numeric query sorts outside the admitted range. */
   for(i=0;i<x->width;i++)key[i]=neg?0:255;
  }
  return hrdbf_app_seek_encoded(key,x->width,soft,last);
 }
 if(x->key_kind==2||x->key_kind==3){
  unsigned char buf[8];double v=0.0;
  if(x->key_kind==3){if(k!=HRV_DATE){hrdbf_app_seek_miss_end(x);return 0;}v=(double)cxjulian((uint32_t)pay);}
  else if(k==HRV_I64||k==HRV_I64_LITERAL)v=(double)(int64_t)pay;
  else if(k==HRV_FIELD_NUMERIC){unsigned dec=hrv_decimals((hrv_cell){tag,pay});v=(double)(int64_t)pay;while(dec--)v/=10.0;}
  else if(k==HRV_DOUBLE){union{uint64_t u;double d;}z;z.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;v=z.d;}
  else {hrdbf_app_seek_miss_end(x);return 0;}
  cxordered(v,buf);return hrdbf_app_seek(buf,8,soft,last);
 }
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
 hrdbf_app_wa.order_gap=0;
 for(i=0;i<x->count;i++)if(x->entries[i].recno==rec){hrdbf_app_pos=i;return;}
 hrdbf_app_pos=x->count;
 if((x->filter||x->unique||x->custom)&&rec&&rec<=hrdbf_app_state.area.count){
  unsigned char key[255];uint32_t lo=0,hi=x->count;
  if(hrdbf_app_order.cdx)cxencode(x,&hrdbf_app_state.area,(uint32_t)rec,key);
  else if(!nxrecord_key(x,&hrdbf_app_state.area,(uint32_t)rec,key))return;
  while(lo<hi){uint32_t mid=lo+(hi-lo)/2;int c=cxcmp(x->bytes+x->entries[mid].key_offset,key,x->width);
   if(hrdbf_app_order.cdx){if(!c)c=x->entries[mid].recno<rec?-1:1;if(x->desc)c=-c;}
   else {if(x->desc)c=-c;if(!c)c=x->entries[mid].recno<rec?-1:1;}
   if(c<0)lo=mid+1;else hi=mid;
  }
  hrdbf_app_pos=lo;hrdbf_app_wa.order_gap=1;
 }
}
void hrdbf_app_goto(int64_t n){hrdbf_app_no_callback();
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 hrdbf_app_require();hrdbf_app_found_flag=0;
 if(n<1||(uint64_t)n>d->count){d->recno=(uint64_t)d->count+1;d->eof=1;d->bof=1;}
 else{d->recno=(uint64_t)n;d->eof=0;d->bof=0;}
 if(x->bytes&&hrdbf_app_order_active)hrdbf_app_cursor_replant(d->recno);
 hrdbf_app_sync_relation();
}
static int hrdbf_app_relation_shape(const hrdbf_wa*parent,unsigned field,const hrdbf_wa*child){
 const hrdbf_field*f;const hrntx_index*x=&child->orders[child->order_slot].index;
 if(!field||field>parent->state.area.nfields)return 0;
 f=&parent->state.area.fields[field-1];
 if(!child->order_active||!x->bytes)return f->type=='N'&&!f->decimals&&f->width<=16;
 if(x->field>=child->state.area.nfields)return 0;
 return (f->type=='C'&&child->state.area.fields[x->field].type=='C'&&x->width==f->width&&x->key_kind==0)||
  (f->type=='N'&&f->width<=16&&child->state.area.fields[x->field].type=='N'&&child->state.area.fields[x->field].decimals==f->decimals&&(x->key_kind==2||x->key_kind==7));
}
static void hrdbf_app_sync_relation(void){
 unsigned parent=hrdbf_wa_cur,child,field;
 const hrdbf_area*d=&hrdbf_app_state.area;
 if(hrdbf_callback_mode)return; /* action edits sync after callback */
 for(child=0;child<HRDBF_NAREAS;child++){
  const hrdbf_field*f;const unsigned char*raw;int64_t rec=0;
  field=hrdbf_wa_tab[parent].relation_field[child];if(!field)continue;
  if(!hrdbf_wa_tab[child].state.area.open||!hrdbf_app_relation_shape(&hrdbf_wa_tab[parent],field,&hrdbf_wa_tab[child]))
   hrdbf_app_fail("hbc: DBF relation child order changed or unsupported\n");
  f=&d->fields[field-1];raw=d->recno&&d->recno<=d->count&&!d->eof?d->bytes+d->header+(size_t)(d->recno-1)*d->record+f->offset:0;
  if(raw&&f->type=='N'&&hrdbf_number(raw,f,&rec))hrdbf_app_fail("hbc: invalid numeric relation key\n");
  hrdbf_wa_cur=child;
  if(!raw)hrdbf_app_goto(0);
  else if(f->type=='N'){
   if(hrdbf_app_ordered())(void)hrdbf_app_seek_dyn(HRV_FIELD_NUMERIC|((uint64_t)f->decimals<<8),(uint64_t)rec,0,0);
   else hrdbf_app_goto(rec);
  }else (void)hrdbf_app_seek_encoded(raw,f->width,0,0);
  hrdbf_wa_cur=parent;
 }
}
static int hrdbf_app_relation_reaches(unsigned from,unsigned to,unsigned seen){
 unsigned i;if(from==to)return 1;
 if(seen&(1u<<from))return 0;seen|=1u<<from;
 for(i=0;i<HRDBF_NAREAS;i++)if(hrdbf_wa_tab[from].relation_field[i]&&hrdbf_app_relation_reaches(i,to,seen))return 1;
 return 0;
}
static uint64_t hrdbf_app_relation_set(const unsigned char*key,size_t keylen,const unsigned char*alias,size_t aliaslen,int add){
 unsigned i,f;int64_t a;
 hrdbf_app_no_callback();hrdbf_app_require();
 if(!keylen&&!aliaslen&&!add){hrdbf_app_relation_clear(&hrdbf_app_wa);return 1;}
 a=hrdbf_app_alias_area(alias,aliaslen);f=hrntx_find_field(&hrdbf_app_state.area,key,keylen);
 if(!a||a==hrdbf_wa_cur+1||f>=hrdbf_app_state.area.nfields||
    !hrdbf_app_relation_shape(&hrdbf_app_wa,f+1,&hrdbf_wa_tab[a-1]))
  hrdbf_app_fail("hbc: DBF relation requires a direct matching C/N index or integer N record number\n");
 for(i=0;i<HRDBF_NAREAS;i++)if(i!=hrdbf_wa_cur&&hrdbf_wa_tab[i].relation_field[a-1])
  hrdbf_app_fail("hbc: DBF child already has another parent\n");
 if(hrdbf_app_relation_reaches((unsigned)a-1,hrdbf_wa_cur,0))
  hrdbf_app_fail("hbc: cyclic DBF relation\n");
 if(!add)hrdbf_app_relation_clear(&hrdbf_app_wa);
 if(!hrdbf_app_wa.relation_rank[a-1]){
  unsigned n=0;for(i=0;i<HRDBF_NAREAS;i++)if(hrdbf_app_wa.relation_rank[i])n++;
  hrdbf_app_wa.relation_rank[a-1]=n+1;
 }
 /* hrntx_find_field validated a nonempty key of at most eleven bytes. */
 hrdbf_app_wa.relation_len[a-1]=(unsigned char)keylen;
 for(i=0;i<keylen;i++)((volatile unsigned char*)hrdbf_app_wa.relation_text[a-1])[i]=key[i];
 hrdbf_app_wa.relation_field[a-1]=f+1;hrdbf_app_sync_relation();return 1;
}
uint64_t hrdbf_app_relation(const unsigned char*key,size_t keylen,const unsigned char*alias,size_t aliaslen){
 return hrdbf_app_relation_set(key,keylen,alias,aliaslen,0);
}
uint64_t hrdbf_app_relation_add(const unsigned char*key,size_t keylen,const unsigned char*alias,size_t aliaslen){
 return hrdbf_app_relation_set(key,keylen,alias,aliaslen,1);
}
/* Scope: -1 absent. NEXT/RECORD are deliberately mutually exclusive.
 * WHILE and REST start from the current record; RECORD is physical. */
void hrdbf_app_eval(uint64_t action,uint64_t pred,uint64_t wh,int64_t next,int64_t record,uint64_t rest){
 hrdbf_app_no_callback();hrdbf_app_require();
 if(!action||next<-1||record<-1||(next>=0&&record>=0)||record==0)
  hrdbf_app_fail("hbc: invalid DBEval scope\n");
 if(next==0)return;
 if(record>=0)hrdbf_app_goto(record);
 else if(next<0&&!rest&&!wh)hrdbf_app_top();
 while(!hrdbf_app_state.area.eof){
  if(wh&&!hrdbf_app_call_block((uintptr_t)wh,1))break;
  if(!pred||hrdbf_app_call_block((uintptr_t)pred,1)){
   (void)hrdbf_app_call_block((uintptr_t)action,2);hrdbf_app_sync_relation();
  }
  if(record>=0)break;
  if(next>0&&!--next)break;
  hrdbf_app_skip(1);
 }
}
/* x4: dbSetOrder(n) with a one-entry bag (measured o2/o4/o5): n==1 selects
 * the open order and re-plants the index cursor on the current record's
 * entry; n==0 and any other number deselect (natural order, bag open,
 * record pointer, Eof/Bof and Found() all untouched). Re-selection needs
 * no movement, so dbSetOrder itself never moves or resets anything. */
void hrdbf_app_ordselect(int64_t n){hrdbf_app_no_callback();
 hrdbf_area*d=&hrdbf_app_state.area;hrntx_index*x=&hrdbf_app_order.index;
 hrdbf_app_require();
 if(n>=1&&!x->bytes)hrdbf_app_struct_check();
 if(n>0){unsigned j;for(j=0;j<hrdbf_app_wa.order_count;j++){
  unsigned count=hrntx_file_tags(&hrdbf_app_wa.orders[j]);
  if((uint64_t)n<=count){hrdbf_app_wa.order_slot=j;hrntx_file_tag_select(&hrdbf_app_order,(unsigned)n-1);break;}
  n-=count;
 }if(j==hrdbf_app_wa.order_count)n=0;}
 if(n<=0){hrdbf_app_order_active=0;return;}
 hrdbf_app_order_active=1;hrdbf_app_cursor_replant(d->recno);
}
/* Harbour ordSetFocus returns the previous name, without moving the record. */
static size_t hrdbf_app_order_name(unsigned bag,unsigned tag,unsigned char*out){
 hrntx_file*f=&hrdbf_app_wa.orders[bag];size_t n=0,i,start=0,end=0;const char*p=hrdbf_app_wa.ntxpaths[bag];
 if(f->cdx){hrcdx_tag tags[HRCDX_MAX_TAGS];
  unsigned count=hrcdx_directory(f->bytes,f->size,tags);if(tag>=count)return 0;
  while(n<10&&tags[tag].name[n]!=' '){out[n]=tags[tag].name[n];n++;}return n;}
 for(i=0;p[i];i++){if(p[i]=='/'||p[i]=='\\'){start=i+1;end=0;}else if(p[i]=='.')end=i;}
 if(!end)end=i;
 for(i=start;i<end;i++)out[n++]=cxupper(p[i]);return n;
}
/* Explicit last-tag retirement: only the sole structural bag, clean and
 * exclusive. Retain a non-overwriting backup of the complete CDX. */
static int hrdbf_app_sync_struct_header(void){
#ifdef _WIN32
 return FlushFileBuffers(hrdbf_app_state.handle)!=0;
#else
 long r;do r=syscall3(74,hrdbf_app_state.fd,0,0);while(r==-4);return r==0;
#endif
}
static uint64_t hrdbf_app_retire_structural(hrntx_file*f){
 const char*path=hrdbf_app_wa.ntxpaths[0];char backup[HRDBF_APP_PATH_MAX];
 const char*suffix=".hr-last";size_t i=0,j;unsigned char flag=hrdbf_app_state.owned[28],newflag=(unsigned char)(flag&~1u);
#ifdef _WIN32
 WCHAR wide[260],saved[260];
#endif
 if(hrdbf_app_wa.order_count!=1||hrdbf_app_struct!=1||!(flag&1)||f->dirty)return 0;
 for(;path[i]&&i<sizeof(backup)-1;i++)backup[i]=path[i];
 if(path[i]||i+9>sizeof backup)return 0;
 for(j=0;suffix[j];j++)backup[i+j]=suffix[j];backup[i+j]=0;
#ifdef _WIN32
 if(!hrdbfw_path(path,wide)||!hrdbfw_path(backup,saved))return 0;
#endif
 if(hrntx_file_sync(f,path))return 0;
#ifdef _WIN32
 if(!MoveFileW(wide,saved))return 0; /* fails if backup already exists */
#else
 if(syscall3(86,(long)path,(long)backup,0)<0)return 0;
 if(syscall3(87,(long)path,0,0)<0){
  if(syscall3(87,(long)backup,0,0)<0)hrdbf_app_fail("hbc: CDX retirement cleanup failed; backup retained\n");
  return 0;
 }
#endif
 if(!hrdbf_app_write_struct_flag(newflag)||!hrdbf_app_sync_struct_header()){
  /* Restore the production path first; do not overwrite another file. */
#ifdef _WIN32
  if(!MoveFileW(saved,wide))hrdbf_app_fail("hbc: CDX retirement rollback failed; backup retained\n");
#else
  if(syscall3(86,(long)backup,(long)path,0)<0)hrdbf_app_fail("hbc: CDX retirement rollback failed; backup retained\n");
  if(syscall3(87,(long)backup,0,0)<0)hrdbf_app_fail("hbc: CDX retirement rollback cleanup failed\n");
#endif
  if(!hrdbf_app_write_struct_flag(flag)||!hrdbf_app_sync_struct_header())
   hrdbf_app_fail("hbc: CDX retirement header rollback failed; index restored\n");
  return 0;
 }
 hrdbf_app_state.owned[28]=newflag;
 if(hrntx_file_close(f))hrdbf_app_fail("hbc: retired CDX snapshot close failed\n");
 hrdbf_app_scope_clear_bag(0);hrdbf_app_wa.ntxpaths[0][0]=0;
 hrdbf_app_wa.order_count=0;hrdbf_app_wa.order_slot=0;
 hrdbf_app_struct=0;hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_wa.order_gap=0;
 return 1;
}
/* V0060A: explicit retirement of a sole independent bag. Never overwrite
 * an existing backup or alter the DBF structural flag. */
static uint64_t hrdbf_app_retire_independent(hrntx_file*f){
 const char*path=hrdbf_app_wa.ntxpaths[0];char backup[HRDBF_APP_PATH_MAX];
 const char*suffix=".hr-last";size_t i=0,j;
 if(hrdbf_app_wa.order_count!=1||hrdbf_app_struct||f->dirty||!f->bytes)return 0;
 for(;path[i]&&i<sizeof(backup)-1;i++)backup[i]=path[i];
 if(path[i]||i+9>sizeof backup)return 0;
 for(j=0;suffix[j];j++)backup[i+j]=suffix[j];backup[i+j]=0;
 if(hrntx_file_sync(f,path))return 0;
#ifdef _WIN32
 {WCHAR wide[260],saved[260];
 if(!hrdbfw_path(path,wide)||!hrdbfw_path(backup,saved)||!MoveFileW(wide,saved))return 0;}
#else
 if(syscall3(86,(long)path,(long)backup,0)<0)return 0;
 if(syscall3(87,(long)path,0,0)<0){
  if(syscall3(87,(long)backup,0,0)<0)hrdbf_app_fail("hbc: index retirement cleanup failed; backup retained\n");
  return 0;
 }
#endif
 if(hrntx_file_close(f))hrdbf_app_fail("hbc: retired index snapshot close failed\n");
 hrdbf_app_scope_clear_bag(0);hrdbf_app_wa.ntxpaths[0][0]=0;
 hrdbf_app_wa.order_count=0;hrdbf_app_wa.order_slot=0;
 hrdbf_app_order_active=0;hrdbf_app_pos=0;hrdbf_app_wa.order_gap=0;
 return 1;
}
/* OrdDestroy: exclusive, already-open CDX. An omitted bag must resolve
 * to one tag; last structural retirement requires explicit opt-in. */
static uint64_t hrdbf_app_orddestroy_internal(const unsigned char*name,size_t len,const unsigned char*file,size_t fl,int last){
 unsigned bag,tag,hitbag=0,hittag=0,hits=0,i;size_t k;
 unsigned char candidate[HRDBF_APP_PATH_MAX];char path[HRDBF_APP_PATH_MAX];
 hrntx_file*f;hrdbf_area*d=&hrdbf_app_state.area;
 hrdbf_app_no_callback();
 if(!d->open||!hrdbf_app_state.writable||hrdbf_app_shared||(!hrdbf_app_cdx&&!last)||!len||len>=sizeof(candidate)||(hrdbf_app_cdx&&len>10)||fl>sizeof(path)-5)return 0;
 for(k=0;k<len;k++)if(!name[k])return 0;
 for(k=0;k<fl;k++){if(!file[k])return 0;path[k]=(char)file[k];}
 if(fl){
  size_t start=0,dot=fl;
  for(k=0;k<fl;k++){if(path[k]=='/'||path[k]=='\\'){start=k+1;dot=fl;}else if(path[k]=='.')dot=k;}
  if(start==fl||dot==start)return 0;
  if(dot==fl){path[fl++]='.';path[fl++]=hrdbf_app_cdx?'c':'n';path[fl++]=hrdbf_app_cdx?'d':'t';path[fl++]='x';}
 }
 path[fl]=0;
 for(bag=0;bag<hrdbf_app_wa.order_count;bag++){
  if(fl&&hrdbf_app_find_bag(path)!=(int)bag)continue;
  f=&hrdbf_app_wa.orders[bag];if(!f->cdx&&!last)continue;
  for(tag=0;tag<hrntx_file_tags(f);tag++){
   size_t n=hrdbf_app_order_name(bag,tag,candidate);
   if(n!=len)continue;
   for(k=0;k<len&&cxupper(name[k])==candidate[k];k++);
   if(k==len){hits++;hitbag=bag;hittag=tag;}
  }
 }
 if(hits!=1)return 0;
 f=&hrdbf_app_wa.orders[hitbag];
 if(last){
  if(hrntx_file_tags(f)!=1||hitbag!=0)return 0;
  return hrdbf_app_struct?hrdbf_app_retire_structural(f):hrdbf_app_retire_independent(f);
 }
 if(f->tag_count<2)return 0;
 /* Deleting the controlling tag selects natural order, without moving a record. */
 i=hrdbf_app_wa.order_slot==hitbag&&hrdbf_app_order_active&&f->tag_slot==hittag;
 if(hrntx_file_cdx_remove_tag(f,d,hittag))return 0;
 for(tag=hittag;tag<f->tag_count;tag++){
  volatile unsigned char*dst=(volatile unsigned char*)&hrdbf_app_wa.scopes[hitbag][tag];
  const volatile unsigned char*src=(const volatile unsigned char*)&hrdbf_app_wa.scopes[hitbag][tag+1];
  for(k=0;k<sizeof(hrdbf_scope);k++)dst[k]=src[k];
 }
 hrdbf_app_wa.scopes[hitbag][f->tag_count].edge[0].active=0;
 hrdbf_app_wa.scopes[hitbag][f->tag_count].edge[1].active=0;
 if(i){hrdbf_app_order_active=0;hrdbf_app_wa.order_gap=0;}
 else if(hrdbf_app_wa.order_slot==hitbag&&hrdbf_app_order_active)hrdbf_app_cursor_replant(d->recno);
 return 1;
}
uint64_t hrdbf_app_orddestroy(const unsigned char*n,size_t l,const unsigned char*b,size_t bl){return hrdbf_app_orddestroy_internal(n,l,b,bl,0);}
uint64_t hrdbf_app_orddestroy_last(const unsigned char*n,size_t l,const unsigned char*b,size_t bl){return hrdbf_app_orddestroy_internal(n,l,b,bl,1);}
/* V0060C: exclusive CDX or NTX direction; logical changes
 * never alter the stored direction.
 * Active scopes are rejected rather than silently reinterpret their bounds. */
uint64_t hrdbf_app_orddescend_set(uint64_t desc){
 hrntx_file*f=&hrdbf_app_order;hrntx_index*x=&f->index;
 hrdbf_app_no_callback();
 if(!hrdbf_app_state.area.open||!hrdbf_app_ordered())return 0;
 if(hrdbf_app_shared||hrdbf_app_scope_active())
  return x->desc!=0;
 if((x->desc!=0)!=(desc!=0)){
  hrntx_reverse_view(x,f->cdx);
  if(f->tag_count>1)hrntx_index_move(&f->views[f->tag_slot],x);
  hrdbf_app_cursor_replant(hrdbf_app_state.area.recno);
 }
 return x->desc!=0;
}
hrv_cell hrdbf_app_ordsetfocus(const unsigned char*name,size_t len,void*(*copy)(const void*,size_t)){hrdbf_app_no_callback();
 unsigned char prev[HRDBF_APP_PATH_MAX],candidate[HRDBF_APP_PATH_MAX];size_t old=0,n,i;unsigned bag,tag,number=0;hrv_cell c;
 hrdbf_app_require();
 if(hrdbf_app_order_active)old=hrdbf_app_order_name(hrdbf_app_wa.order_slot,hrdbf_app_order.tag_slot,prev);
 c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy(prev,old);
 if(!c.payload)hrdbf_app_fail("hbc: DBF order name allocation failed\n");
 if(!len){hrdbf_app_ordselect(0);return c;}
 for(bag=0;bag<hrdbf_app_wa.order_count;bag++)for(tag=0;tag<hrntx_file_tags(&hrdbf_app_wa.orders[bag]);tag++){
  number++;n=hrdbf_app_order_name(bag,tag,candidate);
  if(n!=len)continue;for(i=0;i<n;i++)if(cxupper(name[i])!=candidate[i])break;
  if(i==n){hrdbf_app_ordselect(number);return c;}
 }
 return c;
}
/* B12A: boundaries are cursor-neutral and use existing key codecs. */
static void hrdbf_app_scope_encode(hrdbf_scope_bound*b,uint64_t tag,uint64_t pay){
 hrntx_index*x=&hrdbf_app_order.index;const hrdbf_field*f=&hrdbf_app_state.area.fields[x->field];
 unsigned k=tag&255u,i;double v=0.0;
 b->tag=tag;b->payload=pay;b->keylen=x->width;b->len=0;
 if(k==HRV_STR_BORROW||k==HRV_STR_OWN){
  const unsigned char*p=(const unsigned char*)pay;size_t n=pay?((const uint64_t*)pay)[-1]:0;
  if((x->key_kind!=8&&(x->key_kind!=0||f->type!='C'))||n>255)
   hrdbf_app_fail("hbc: OrdScope character bound requires character key and at most 255 bytes\n");
  b->len=(unsigned)n;b->keylen=n<x->width?(unsigned)n:x->width;
  for(i=0;i<n;i++)b->text[i]=p[i];
  if(hrdbf_app_wa.app_codepage){
   if(!hrdbf_cp_convert(p,b->key,b->keylen,hrdbf_app_wa.app_codepage,hrdbf_area_codepage(&hrdbf_app_state.area)))
    hrdbf_app_fail("hbc: OrdScope codepage conversion failed\n");
  }else for(i=0;i<b->keylen;i++)b->key[i]=p[i];
  if(hrntx_es1_id(x)&&!hrdbf_es1_apply(hrntx_es1_id(x),b->key,b->key,b->keylen))
   hrdbf_app_fail("hbc: invalid Spanish scope key\n");
  b->tag=HRV_STR_OWN;b->payload=0;
 }else if(x->key_kind==7||x->key_kind==2){
  if(k==HRV_I64||k==HRV_I64_LITERAL)v=(double)(int64_t)pay;
  else if(k==HRV_FIELD_NUMERIC){unsigned d=hrv_decimals((hrv_cell){tag,pay});v=(double)(int64_t)pay;while(d--)v/=10.0;}
  else if(k==HRV_DOUBLE){union{uint64_t u;double d;}z;z.u=(tag&HR_DYN_FLOAT_HEAP)?((const uint64_t*)pay)[0]:pay;v=z.d;b->tag=tag&~HR_DYN_FLOAT_HEAP;b->payload=z.u;}
  else hrdbf_app_fail("hbc: OrdScope numeric index requires numeric bound\n");
  if(!(v<=1.7976931348623157e308&&v>=-1.7976931348623157e308))hrdbf_app_fail("hbc: OrdScope nonfinite numeric bound\n");
  if(x->key_kind==2)cxordered(v,b->key);
  else{
   hrdbf_field nf=*f;unsigned char raw[16];hrdbf_error e;nf.offset=0;
   if(k==HRV_I64||k==HRV_I64_LITERAL)e=hrdbf_write_number_scaled(raw,&nf,(int64_t)pay,0);
   else if(k==HRV_FIELD_NUMERIC)e=hrdbf_write_number_scaled(raw,&nf,(int64_t)pay,hrv_decimals((hrv_cell){tag,pay}));
   else e=hrdbf_write_number_double(raw,&nf,v);
   if(e||!nxnum_record(&nf,raw,b->key))hrdbf_app_fail("hbc: OrdScope numeric bound outside NTX width\n");
  }
 }else if(k==HRV_DATE&&(x->key_kind==3||(x->key_kind==0&&f->type=='D'))){
  if(x->key_kind==3)cxordered((double)cxjulian((uint32_t)pay),b->key);
  else if(!pay)for(i=0;i<8;i++)b->key[i]=' ';
  else{unsigned v=(unsigned)pay;for(i=8;i>0;i--){b->key[i-1]=(unsigned char)('0'+v%10);v/=10;}}
 }else hrdbf_app_fail("hbc: OrdScope bound type incompatible with current index\n");
 b->active=1;
}
hrv_cell hrdbf_app_ordscope(int64_t which,uint64_t set,uint64_t tag,uint64_t payload,void*(*copy)(const void*,size_t)){
 hrv_cell old={HRV_NIL,0};hrdbf_scope_bound*b;
 if(which<0||which>2||set>1||(which==2&&!set))
  hrdbf_app_fail("hbc: OrdScope expects 0 (top), 1 (bottom), or 2 with bound/NIL (both)\n");
 hrdbf_app_no_callback();
 if(!hrdbf_app_ordered())return old;
 if(which==2){
  hrdbf_scope*s=hrdbf_app_scope_current();
  if((tag&255u)==HRV_NIL){s->edge[0].active=0;s->edge[1].active=0;}
  else{
   /* Encode/validate once before changing either edge. Bounds own their
    * text inline, so neither retains the caller's temporary value. */
   hrdbf_scope_bound next={0};size_t i;
   volatile unsigned char*d0=(volatile unsigned char*)&s->edge[0];
   volatile unsigned char*d1=(volatile unsigned char*)&s->edge[1];
   const volatile unsigned char*p=(const volatile unsigned char*)&next;
   hrdbf_app_scope_encode(&next,tag,payload);
   /* Same freestanding copy technique as scope_insert_tag; this must
    * not introduce a CRT memcpy dependency in the Windows runtime. */
   for(i=0;i<sizeof(next);i++){unsigned char v=p[i];d0[i]=v;d1[i]=v;}
  }
  return old; /* there is no single previous value for both edges */
 }
 b=&hrdbf_app_scope_current()->edge[which];
 if(b->active){
  old.tag=b->tag;old.payload=b->payload;
  if(old.tag==HRV_STR_OWN){old.payload=(uint64_t)copy(b->text,b->len);if(!old.payload)hrdbf_app_fail("hbc: OrdScope allocation failed\n");}
 }
 if(set){
  if((tag&255u)==HRV_NIL)b->active=0;
  else hrdbf_app_scope_encode(b,tag,payload);
 }
 return old;
}
uint64_t hrdbf_app_ordkeycount(void){
 uint64_t i,n=0,count;
 hrdbf_app_no_callback();if(!hrdbf_app_state.area.open)return 0;
 count=hrdbf_app_view_count();
 if(!hrdbf_app_view_active()&&!hrdbf_app_set_del)return count;
 for(i=0;i<count;i++)if(hrdbf_app_view_visible(i))n++;
 return n;
}
uint64_t hrdbf_app_ordkeyno(void){
 uint64_t i,n=0,count,rec;
 hrdbf_app_no_callback();if(!hrdbf_app_state.area.open||hrdbf_app_state.area.eof)return 0;
 count=hrdbf_app_view_count();rec=hrdbf_app_state.area.recno;
 if(!hrdbf_app_view_active()&&!hrdbf_app_set_del){
  if(!hrdbf_app_ordered())return rec;
  if(!hrdbf_app_wa.order_gap&&hrdbf_app_pos<count&&hrdbf_app_view_rec(hrdbf_app_pos)==rec)return hrdbf_app_pos+1;
  return 0;
 }
 for(i=0;i<count;i++)if(hrdbf_app_view_visible(i)){n++;if(hrdbf_app_view_rec(i)==rec)return n;}
 return 0;
}
uint64_t hrdbf_app_ordkeygoto(int64_t n){
 uint64_t i,count,left;
 hrdbf_app_no_callback();
 if(!hrdbf_app_state.area.open||n<=0)return 0;
 count=hrdbf_app_view_count();left=(uint64_t)n;
 if(!hrdbf_app_view_active()&&!hrdbf_app_set_del){
  if(left>count)return 0;i=left-1;
 }else{
  for(i=0;i<count;i++)if(hrdbf_app_view_visible(i)&&!--left)break;
  if(i==count)return 0;
 }
 hrdbf_app_view_place(i,0);hrdbf_app_found_flag=0;hrdbf_app_sync_relation();return 1;
}
uint64_t hrdbf_app_ordnumber(const unsigned char*name,size_t len){
 unsigned bag,tag;uint64_t number=0;
 if(!hrdbf_app_state.area.open)return 0;
 for(bag=0;bag<hrdbf_app_wa.order_count;bag++)for(tag=0;tag<hrntx_file_tags(&hrdbf_app_wa.orders[bag]);tag++){
  number++;
  if(!len){if(hrdbf_app_ordered()&&bag==hrdbf_app_wa.order_slot&&tag==(hrdbf_app_order.cdx?hrdbf_app_order.tag_slot:0))return number;}
  else{
   unsigned char candidate[HRDBF_APP_PATH_MAX];size_t n=hrdbf_app_order_name(bag,tag,candidate),i;
   if(n!=len)continue;for(i=0;i<n&&candidate[i]==cxupper(name[i]);i++);if(i==n)return number;
  }
 }
 return 0;
}
hrv_cell hrdbf_app_ordname(int64_t order,void*(*copy)(const void*,size_t)){
 unsigned char name[HRDBF_APP_PATH_MAX];size_t len=0;unsigned bag,tag;
 hrv_cell c;
 if(hrdbf_app_state.area.open){
  if(!order){if(hrdbf_app_ordered())len=hrdbf_app_order_name(hrdbf_app_wa.order_slot,hrdbf_app_order.cdx?hrdbf_app_order.tag_slot:0,name);}
  else if(order>0){
   for(bag=0;bag<hrdbf_app_wa.order_count;bag++){
    unsigned n=hrntx_file_tags(&hrdbf_app_wa.orders[bag]);
    if((uint64_t)order<=n){tag=(unsigned)order-1;len=hrdbf_app_order_name(bag,tag,name);break;}order-=n;
   }
  }
 }
 c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy(name,len);
 if(!c.payload)hrdbf_app_fail("hbc: OrdName allocation failed\n");
 return c;
}
/* B12B1: inspect the selected or named snapshot without switching orders,
 * touching the cursor, or transferring ownership of the bag's storage. */
static hrv_cell hrdbf_app_meta_text(const void*p,size_t len,void*(*copy)(const void*,size_t)){
 hrv_cell c={HRV_STR_OWN,(uint64_t)copy(p,len)};
 if(!c.payload)hrdbf_app_fail("hbc: order metadata allocation failed\n");
 return c;
}
static int hrdbf_app_meta_eq(const unsigned char*a,size_t an,const unsigned char*b,size_t bn){
 size_t i;if(an!=bn)return 0;
 for(i=0;i<an;i++)if(hrdbf_app_pathc(a[i])!=hrdbf_app_pathc(b[i]))return 0;
 return 1;
}
static void hrdbf_app_bag_parts(unsigned bag,size_t*start,size_t*end,size_t*length){
 const char*p=hrdbf_app_wa.ntxpaths[bag];size_t i;
 *start=*end=0;
 for(i=0;p[i];i++){
  if(p[i]=='/'||p[i]=='\\'){*start=i+1;*end=0;}
  else if(p[i]=='.')*end=i;
 }
 if(!*end)*end=i;
 *length=i;
}
static int hrdbf_app_meta_order(hrv_cell selector,unsigned*bag,unsigned*tag){
 int64_t n=0;unsigned j;
 switch(hrv_kind(selector)){
 case HRV_NIL: break;
 case HRV_I64:case HRV_I64_LITERAL:n=(int64_t)selector.payload;break;
 case HRV_STR_BORROW:case HRV_STR_OWN:{
  const unsigned char*p=(const unsigned char*)selector.payload;
  n=(int64_t)hrdbf_app_ordnumber(p,((const uint64_t*)p)[-1]);
  if(!n)return 0;
  break;
 }
 default:hrdbf_app_fail("hbc: order selector must be integer or string\n");
 }
 if(!n){
  if(!hrdbf_app_ordered())return 0;
  *bag=hrdbf_app_wa.order_slot;*tag=hrdbf_app_order.cdx?hrdbf_app_order.tag_slot:0;return 1;
 }
 if(n<0)return 0;
 for(j=0;j<hrdbf_app_wa.order_count;j++){
  unsigned count=hrntx_file_tags(&hrdbf_app_wa.orders[j]);
  if((uint64_t)n<=count){*bag=j;*tag=(unsigned)n-1;return 1;}n-=count;
 }
 return 0;
}
uint64_t hrdbf_app_ordkeychange(uint64_t tag,uint64_t pay,uint64_t add){
 hrv_cell selector={tag,pay};unsigned bag,slot;hrdbf_area*d=&hrdbf_app_state.area;
 hrdbf_app_no_callback();
 if(!d->open||!hrdbf_app_state.writable||hrdbf_app_shared||hrdbf_app_struct!=1||d->eof||!d->recno||d->recno>d->count)return 0;
 if(!hrdbf_app_meta_order(selector,&bag,&slot)||bag!=0)return 0;
 if(!hrntx_file_cdx_membership(&hrdbf_app_wa.orders[bag],d,slot,(uint32_t)d->recno,add!=0))return 0;
 if(hrdbf_app_ordered()&&hrdbf_app_wa.order_slot==bag)hrdbf_app_cursor_replant(d->recno);
 return 1;
}
static uint64_t hrdbf_app_meta_keypos(int64_t op,hrv_cell selector);
uint64_t hrdbf_app_ordkeycount_raw(uint64_t tag,uint64_t pay,uint64_t raw){
 hrv_cell selector={tag,pay};unsigned bag,slot;const hrntx_file*f;
 if(!raw)return hrdbf_app_meta_keypos(-10,selector);
 hrdbf_app_no_callback();
 if(!hrdbf_app_state.area.open)return 0;
 if(hrv_kind(selector)==HRV_NIL||((hrv_kind(selector)==HRV_I64||hrv_kind(selector)==HRV_I64_LITERAL)&&!pay)){
  if(!hrdbf_app_ordered())return hrdbf_app_state.area.count;
 }
 if(!hrdbf_app_meta_order(selector,&bag,&slot))return 0;
 f=&hrdbf_app_wa.orders[bag];
 return f->cdx&&f->tag_count>1?f->views[slot].count:f->index.count;
}
/* Count logical entries, or locate the current physical record, in a selected
 * snapshot. Never switch the controlling order: scope is per bag/tag, and
 * existing visibility predicates restore their temporary record state. */
static uint64_t hrdbf_app_meta_keypos(int64_t op,hrv_cell selector){
 unsigned bag,slot;const hrntx_file*f;const hrntx_index*x;const hrdbf_scope*s;
 uint64_t i,n=0,rec;
 hrdbf_app_no_callback();
 if(!hrdbf_app_state.area.open)return 0;
 if(hrv_kind(selector)==HRV_NIL||
    ((hrv_kind(selector)==HRV_I64||hrv_kind(selector)==HRV_I64_LITERAL)&&!selector.payload))
  return op==HRORD_KEYCOUNT?hrdbf_app_ordkeycount():hrdbf_app_ordkeyno();
 if(!hrdbf_app_meta_order(selector,&bag,&slot))return 0;
 if(hrdbf_app_ordered()&&bag==hrdbf_app_wa.order_slot&&slot==(hrdbf_app_order.cdx?hrdbf_app_order.tag_slot:0))
  return op==HRORD_KEYCOUNT?hrdbf_app_ordkeycount():hrdbf_app_ordkeyno();
 if(op==HRORD_KEYNO&&hrdbf_app_state.area.eof)return 0;
 f=&hrdbf_app_wa.orders[bag];x=f->cdx&&f->tag_count>1?&f->views[slot]:&f->index;
 s=&hrdbf_app_wa.scopes[bag][slot];rec=hrdbf_app_state.area.recno;
 if(op==HRORD_KEYCOUNT&&!s->edge[0].active&&!s->edge[1].active&&!hrdbf_app_set_del&&
    !hrdbf_app_wa.filter_block&&!hrdbf_app_wa.view_filter.filter)return x->count;
 for(i=0;i<x->count;i++)if(hrdbf_app_scope_match(x,s,i)&&hrdbf_app_visible(x->entries[i].recno)){
  n++;if(op==HRORD_KEYNO&&x->entries[i].recno==rec)return n;
 }
 return op==HRORD_KEYCOUNT?n:0;
}
/* Forward declaration: key value uses the same typed decoder as FieldGet. */
static hrv_cell hrdbf_app_get_ord(int64_t n,void *(*copy)(const void*,size_t));
hrv_cell hrdbf_app_ordmeta(int64_t op,uint64_t tag,uint64_t pay,void*(*copy)(const void*,size_t)){
 hrv_cell arg={tag,pay},nil={HRV_NIL,0};unsigned bag=0,slot=0,j;
 const hrntx_file*f;const hrntx_index*x;const unsigned char*p;size_t len=0,start,end,total;
 int typed=op<0;
 if(!hrord_query(op)&&!(op>=HRORD_KEYNO&&op<=HRORD_BAGNAME))
  hrdbf_app_fail("hbc: DbOrderInfo unsupported read-only selector\n");
 if(op==HRORD_KEYCOUNT||op==HRORD_KEYNO)return (hrv_cell){HRV_I64,hrdbf_app_meta_keypos(op,arg)};
 if(!hrdbf_app_state.area.open){
  if(op==HRORD_INDEXKEY)hrdbf_app_fail("hbc: DBCMD/2001 ORDKEY: Workarea not in use\n");
  if(op==HRORD_COUNT)return (hrv_cell){HRV_I64,0};
  if(op==HRORD_KEYVAL)return nil;
  if(op==HRORD_UNIQUE||op==HRORD_DESCEND)return (hrv_cell){HRV_LOGICAL,0};
  if(typed)return hrdbf_app_meta_text("",0,copy);
  return nil;
 }
 if(op==HRORD_BAGEXT||op==8)
  return hrdbf_app_meta_text(hrdbf_app_cdx?".cdx":".ntx",4,copy);
 if(op==HRORD_COUNT||op==9){
  uint64_t count=0;const unsigned char*name=0;size_t n=0;
  if(hrv_kind(arg)==HRV_STR_BORROW||hrv_kind(arg)==HRV_STR_OWN){name=(const unsigned char*)pay;n=((const uint64_t*)name)[-1];}
  else if(hrv_kind(arg)!=HRV_NIL)hrdbf_app_fail("hbc: OrdCount expects bag name\n");
  for(j=0;j<hrdbf_app_wa.order_count;j++){
   hrdbf_app_bag_parts(j,&start,&end,&total);p=(const unsigned char*)hrdbf_app_wa.ntxpaths[j];
   if(!n||hrdbf_app_meta_eq(name,n,p,total)||hrdbf_app_meta_eq(name,n,p+start,total-start)||hrdbf_app_meta_eq(name,n,p+start,end-start)){
    count+=hrntx_file_tags(&hrdbf_app_wa.orders[j]);if(n)break;
   }
  }
  return (hrv_cell){HRV_I64,count};
 }
 if(op==111)return (hrv_cell){HRV_I64,hrdbf_app_wa.order_count};
 if(op==3)return (hrv_cell){HRV_I64,hrdbf_app_ordkeyno()};
 if(op==26)return (hrv_cell){HRV_I64,hrdbf_app_ordkeycount()};
 if(op==39||op==40)return hrdbf_app_ordscope(op-39,0,HRV_NIL,0,copy);
 if(op==52)return (hrv_cell){HRV_I64,hrdbf_app_view_count()};
 if(!hrdbf_app_meta_order(arg,&bag,&slot)){
  if(op==HRORD_KEYVAL)return nil;
  if(op==HRORD_UNIQUE||op==HRORD_DESCEND)return (hrv_cell){HRV_LOGICAL,0};
  if(typed||op==1||op==2||op==5||op==7||op==24)return hrdbf_app_meta_text("",0,copy);
  if(op==11||op==12||op==13)return (hrv_cell){HRV_LOGICAL,0};
  return (hrv_cell){HRV_I64,0};
 }
 f=&hrdbf_app_wa.orders[bag];x=f->cdx&&f->tag_count>1?&f->views[slot]:&f->index;
 switch(op){
 case HRORD_BAGNAME:case 7:
  hrdbf_app_bag_parts(bag,&start,&end,&total);
  return hrdbf_app_meta_text(hrdbf_app_wa.ntxpaths[bag]+start,end-start,copy);
 case HRORD_KEY:case HRORD_INDEXKEY:case 2:
  if(f->cdx){
   hrcdx_tag tags[HRCDX_MAX_TAGS];unsigned n=hrcdx_directory(f->bytes,f->size,tags);
   if(slot>=n)hrdbf_app_fail("hbc: invalid CDX metadata directory\n");
   p=f->bytes+tags[slot].header+512;len=cx16(f->bytes+tags[slot].header+510)-1;
  }else{
   p=f->bytes+22;while(len<256&&p[len])len++;
   if(len==256)hrdbf_app_fail("hbc: invalid NTX key expression\n");
  }
  return hrdbf_app_meta_text(p,len,copy);
 case HRORD_FOR:case 1:return hrdbf_app_meta_text(x->filter?x->filter_text:(const unsigned char*)"",x->filter?x->filter_len:0,copy);
 case 5:{unsigned char name[HRDBF_APP_PATH_MAX];len=hrdbf_app_order_name(bag,slot,name);return hrdbf_app_meta_text(name,len,copy);}
 case 6:return (hrv_cell){HRV_I64,hrdbf_app_ordnumber(0,0)};
 case 11:return (hrv_cell){HRV_LOGICAL,x->filter!=0};
 case HRORD_DESCEND:case 12:return (hrv_cell){HRV_LOGICAL,x->desc!=0};
 case HRORD_UNIQUE:case 13:return (hrv_cell){HRV_LOGICAL,x->unique!=0};
 case HRORD_KEYVAL:{
  const hrdbf_area*d=&hrdbf_app_state.area;
  if(d->eof||!d->recno||d->recno>d->count)return nil;
  if(x->key_kind==8&&!hrntx_es1_id(x)){unsigned char key[255];
   hrntx_key_encode(x,d,(uint32_t)d->recno,key);
   return hrdbf_app_meta_text(key,x->width,copy);
  }
  return hrdbf_app_get_ord((int64_t)x->field+1,copy);
 }
 case 24:{unsigned char type=x->key_kind==8?'C':hrdbf_app_state.area.fields[x->field].type;return hrdbf_app_meta_text(&type,1,copy);}
 case 25:return (hrv_cell){HRV_I64,x->width};
 default:return nil;
 }
}
/* B12B2: fresh, compiler-owned metadata, independent of workarea lifetime. */
uint64_t*hrdbf_app_dbstruct(hrmeta_alloc alloc,hrmeta_copy copy){
 const hrdbf_area*a=&hrdbf_app_state.area;unsigned i,n=a->open?a->nfields:0;
 uint64_t*rows=hrmeta_array(alloc,n);
 if(!rows)hrdbf_app_fail("hbc: DbStruct allocation failed\n");
 for(i=0;i<n;i++){
  const hrdbf_field*f=&a->fields[i];size_t len=0;
  while(len<sizeof f->name&&f->name[len])len++;
  if(!hrmeta_row(rows+2*i,alloc,copy,f->name,len,&f->type,1,f->width,f->decimals))
   hrdbf_app_fail("hbc: DbStruct row allocation failed\n");
 }
 return rows;
}
uint64_t*hrdbf_app_rddlist(int64_t type,hrmeta_alloc alloc,hrmeta_copy copy){
 uint64_t*p;unsigned n;
 if(type < -1||type>2)hrdbf_app_fail("hbc: RddList expects RDT_FULL or RDT_TRANSFER\n");
 n=type==2?0:2;p=hrmeta_array(alloc,n);
 if(!p||(n&&(!hrmeta_string(p,2,copy,"DBFNTX",6)||!hrmeta_string(p+2,2,copy,"DBFCDX",6))))
  hrdbf_app_fail("hbc: RddList allocation failed\n");
 return p;
}
/* B16C: read-only relation metadata; insertion ordinal, not child slot.
 * A missing relation returns empty text/zero. Never sync a child or move
 * a cursor during inspection; text is a compiler-owned independent copy. */
hrv_cell hrdbf_app_relmeta(int64_t op,int64_t ordinal,void*(*copy)(const void*,size_t)){
 unsigned i;
 if(op!=0&&op!=1)hrdbf_app_fail("hbc: invalid relation metadata operation\n");
 if(ordinal>0&&ordinal<=HRDBF_NAREAS&&hrdbf_app_state.area.open){
  for(i=0;i<HRDBF_NAREAS;i++)if(hrdbf_app_wa.relation_rank[i]==(unsigned)ordinal&&hrdbf_app_wa.relation_field[i]){
   if(op==1)return (hrv_cell){HRV_I64,i+1};
   return hrdbf_app_meta_text(hrdbf_app_wa.relation_text[i],hrdbf_app_wa.relation_len[i],copy);
  }
 }
 if(op==1)return (hrv_cell){HRV_I64,0};
 return hrdbf_app_meta_text("",0,copy);
}
/* V0054A: driver-level read-only metadata, independent of workarea.
 * Only advertise the native profile's implemented capabilities. */
hrv_cell hrdbf_app_rddinfo(int64_t op,uint64_t mode,void*(*copy)(const void*,size_t)){
 if(mode>2)hrdbf_app_fail("hbc: invalid RddInfo driver mode\n");
 if(mode==2)mode=hrdbf_default_cdx;
 switch(op){
 case 1:case 10:return (hrv_cell){HRV_LOGICAL,1};
 case 5:return hrdbf_app_meta_text(".dbf",4,copy);
 case 7:return hrdbf_app_meta_text(mode?".cdx":".ntx",4,copy);
 case 11:case 15:return (hrv_cell){HRV_LOGICAL,0};
 default:hrdbf_app_fail("hbc: RddInfo unsupported read-only selector\n");
 }
 return (hrv_cell){HRV_NIL,0};
}
typedef struct {uint64_t value,len;} hrdbf_metadata_pair;
static hrdbf_metadata_pair hrdbf_app_fieldmeta(uint64_t ordinal,unsigned operation){
 const hrdbf_area*a=&hrdbf_app_state.area;
 const hrdbf_field*f;static const unsigned char hrdbf_metadata_empty[1]={0};
 hrdbf_metadata_pair r={operation<2?(uint64_t)(uintptr_t)hrdbf_metadata_empty:0,0};
 if(!a->open||!ordinal||ordinal>a->nfields)return r;
 f=&a->fields[ordinal-1];
 switch(operation){
 case 0:r.value=(uint64_t)(uintptr_t)f->name;while(r.len<sizeof f->name&&f->name[r.len])r.len++;break;
 case 1:r.value=(uint64_t)(uintptr_t)&f->type;r.len=1;break;
 case 2:r.value=f->width;break;
 case 3:r.value=f->decimals;break;
 }
 return r;
}

/* V0054B: same metadata seam used by FieldName/Type/Len/Dec on both OSes. */
hrv_cell hrdbf_app_fieldinfo(int64_t op,int64_t ordinal,void*(*copy)(const void*,size_t)){
 hrdbf_metadata_pair r;
 if(op<1||op>4)hrdbf_app_fail("hbc: DbFieldInfo unsupported read-only selector\n");
 if(!hrdbf_app_state.area.open||ordinal<1||ordinal>hrdbf_app_state.area.nfields)
  return (hrv_cell){HRV_NIL,0};
 r=hrdbf_app_fieldmeta((uint64_t)ordinal,(unsigned)op-1);
 if(op<=2)return hrdbf_app_meta_text((const void*)(uintptr_t)r.value,r.len,copy);
 return (hrv_cell){HRV_I64,r.value};
}
/* No navigation or relation synchronization: observe the validated snapshot.
 * DBRI_LOCKED matches the Clipper/Harbour convention: exclusive open or
 * own RLock, not FLock and not a probe for other processes' locks. */
hrv_cell hrdbf_app_recordinfo(int64_t op,int64_t ordinal,void*(*copy)(const void*,size_t)){
 const hrdbf_file*f=&hrdbf_app_state;const hrdbf_area*a=&f->area;
 uint64_t rec;
 if(op<1||op>7)hrdbf_app_fail("hbc: DbRecordInfo unsupported read-only selector\n");
 if(!a->open||ordinal<0)return (hrv_cell){HRV_NIL,0};
 rec=ordinal?(uint64_t)ordinal:a->recno;
 if(op==3)return (hrv_cell){HRV_I64,a->record};
 if(op==4)return (hrv_cell){HRV_I64,rec};
 if(rec<1||rec>a->count){
  if(rec==a->recno&&op==1)return (hrv_cell){HRV_LOGICAL,0};
  return (hrv_cell){HRV_NIL,0};
 }
 switch(op){
 case 1:return (hrv_cell){HRV_LOGICAL,hrdbf_app_dl(a,rec)};
 case 2:return (hrv_cell){HRV_LOGICAL,!hrdbf_app_shared||hrdbf_file_has_record_lock(f,rec)};
 case 5:case 6:return (hrv_cell){HRV_LOGICAL,0}; /* immediate writes; no encrypted tables admitted */
 case 7:return hrdbf_app_meta_text(a->bytes+a->header+(size_t)(rec-1)*a->record,a->record,copy);
 default:return (hrv_cell){HRV_NIL,0};
 }
}
/* Negative operations are compiler-internal typed string queries. */
hrv_cell hrdbf_app_dbinfo(int64_t op,void*(*copy)(const void*,size_t)){
 const hrdbf_file*f=&hrdbf_app_state;const hrdbf_area*a=&f->area;
 if(op==-1)return hrdbf_app_meta_text(hrdbf_app_wa.filter_text,a->open?hrdbf_app_wa.filter_len:0,copy);
 if(op==-2)return hrdbf_app_meta_text(a->open?(hrdbf_app_cdx?"DBFCDX":"DBFNTX"):"",a->open?6:0,copy);
 if(!hrmeta_query(op))hrdbf_app_fail("hbc: DbInfo unsupported read-only selector\n");
 if(!a->open)return (hrv_cell){HRV_NIL,0};
 switch(op){
 case 1:return (hrv_cell){HRV_LOGICAL,1};
 case 3:return (hrv_cell){HRV_I64,a->header};
 case 4:{
  hrv_cell d=hrv_date((1900u+f->owned[1])*10000u+f->owned[2]*100u+f->owned[3]);
  return hrv_validate(d)==HRV_OK?d:hrv_date(0);
 }
 case 7:return (hrv_cell){HRV_I64,a->record};
 case 9:return hrdbf_app_meta_text(".dbf",4,copy);
 case 20:return (hrv_cell){HRV_LOGICAL,f->locked!=0};
 case 22:{unsigned j,n=0;for(j=0;j<HRDBF_NAREAS;j++)if(hrdbf_app_wa.relation_field[j])n++;return (hrv_cell){HRV_I64,n};}
 case 26:return (hrv_cell){HRV_LOGICAL,a->bof!=0};
 case 27:return (hrv_cell){HRV_LOGICAL,a->eof!=0};
 case 28:return hrdbf_app_meta_text(hrdbf_app_wa.filter_text,hrdbf_app_wa.filter_len,copy);
 case 29:return (hrv_cell){HRV_LOGICAL,hrdbf_app_found_flag!=0};
 case 30:return (hrv_cell){HRV_I64,a->nfields};
 case 31:return (hrv_cell){HRV_I64,f->locked_count};
 case 33:return hrdbf_app_meta_text(hrdbf_app_wa.alias,hrdbf_app_wa.alias_len,copy);
 case 36:return (hrv_cell){HRV_LOGICAL,hrdbf_app_shared!=0};
 case 129:return (hrv_cell){HRV_LOGICAL,!f->writable&&f->mode!=HRDBF_VFP_EDIT};
 default:return (hrv_cell){HRV_NIL,0};
 }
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
/* Convert only text memos. A binary descriptor must stay byte-exact.
 * Reads use a private string copy; writes use a scratch buffer until the
 * entire value has passed conversion, before allocating any memo block. */
static unsigned hrdbf_memo_cp(unsigned n){
 const hrdbf_area *a=&hrdbf_app_state.area;
 return hrdbf_callback_mode==1||(a->bytes[32+(n-1)*32+18]&4)?0:hrdbf_app_wa.app_codepage;
}
static void hrdbf_transfer_release(unsigned char*,size_t);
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
  c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy(v.text?v.text:none,v.len);if(!c.payload)hrdbf_app_fail("hbc: DBF memo string allocation failed\n");
  unsigned cp=hrdbf_memo_cp((unsigned)n);
  if(cp&&v.len&&!hrdbf_cp_convert(v.text,(unsigned char*)c.payload,v.len,hrdbf_area_codepage(&hrdbf_app_state.area),cp))
   hrdbf_app_fail("hbc: DBF memo codepage read failed\n");
  return c;
 }
 if(v.type=='B'&&v.dbl_valid){union{double d;uint64_t u;}b;b.d=v.dbl;{hrv_cell c={HRV_DOUBLE|((uint64_t)v.decimals<<8),b.u};return c;}}
 if(v.type=='N'||v.type=='F'||v.type=='I'||v.type=='Y'||v.type=='B')return hrv_number(v.scaled,v.width,v.decimals);
 if(v.type=='D')return hrv_date(v.date);
 /* TYPES-5: a timestamp field reads as a tag-17 Dyn timestamp cell, the
  * same packing hbc_ts_* uses, so '?', ValType and Empty behave exactly
  * like a hb_DateTime value (fixture: identical to the oracle capture). */
 if(v.type=='@'||v.type=='T'||v.type=='='){hrv_cell t={17,v.ts};return t;}
 c.tag=HRV_LOGICAL;c.payload=v.logical;return c;
}
/* Native extension: zero disables conversion, -1 queries disk LDID,
 * -2 queries application codepage. Invalid settings return -1 unchanged. */
int64_t hrdbf_app_codepage(int64_t cp){
 unsigned disk=hrdbf_area_codepage(&hrdbf_app_state.area),bag,t,e;
 if(!hrdbf_app_state.area.open)return -1;
 if(cp==-1)return disk;
 if(cp==-2)return hrdbf_app_wa.app_codepage;
 hrdbf_app_no_callback();
 if(cp!=0 && ((cp!=437&&cp!=850&&cp!=1252)||!disk))return -1;
 /* Existing character bounds own text in the encoding used at set time.
  * Require clearing them before changing that encoding, including inactive tags. */
 if((unsigned)cp!=hrdbf_app_wa.app_codepage)
  for(bag=0;bag<HRDBF_MAX_ORDERS;bag++)for(t=0;t<HRCDX_MAX_TAGS;t++)for(e=0;e<2;e++){
   hrdbf_scope_bound*b=&hrdbf_app_wa.scopes[bag][t].edge[e];
   if(b->active && b->tag==HRV_STR_OWN)return -1;
  }
 hrdbf_app_wa.app_codepage=(unsigned)cp;return cp;
}
hrv_cell hrdbf_app_get(int64_t n,void *(*copy)(const void*,size_t)){
 unsigned char converted[255];hrv_cell c;
 if(hrdbf_app_wa.app_codepage && hrdbf_callback_mode!=1 && n>0 && n<=hrdbf_app_state.area.nfields && hrdbf_app_state.area.fields[n-1].type=='C' && hrdbf_app_state.area.recno<=hrdbf_app_state.area.count && !hrdbf_app_state.area.eof){
  if(hrdbf_area_get_char_cp(&hrdbf_app_state.area,(unsigned)n,hrdbf_app_wa.app_codepage,converted,sizeof converted))hrdbf_app_fail("hbc: DBF codepage read failed\n");
  c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy(converted,hrdbf_app_state.area.fields[n-1].width);
  if(!c.payload)hrdbf_app_fail("hbc: DBF field string allocation failed\n");return c;
 }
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
  if(j==len)return hrdbf_app_get((int64_t)i+1,copy);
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
 for(i=0;i<a->nfields;i++)if(a->fields[i].type=='M'&&a->fields[i].width==4&&a->bytes[0]!=0xf5)
  hrdbf_app_fail("hbc: DBF record mutation on a table with a four-byte memo pointer is outside this increment\n");
} /* end of record-layout write guard */
/* Reload the production bag only while the DBF guard is held. The old
 * view may borrow the replaced DBF bytes; close it without dereferencing. */
static void hrdbf_app_reload_production(void){
 unsigned tag=hrdbf_app_order.tag_slot,count=hrdbf_app_order.tag_count;
 if(hrdbf_app_struct!=1)return;
 if(hrdbf_app_order.dirty)hrdbf_app_fail("hbc: shared CDX reload with unpublished changes\n");
 if(hrntx_file_open(&hrdbf_app_order,hrdbf_app_ntxpath,&hrdbf_app_state.area,1)||hrdbf_app_order.tag_count!=count||tag>=count)
  hrdbf_app_fail("hbc: shared production CDX reload failed\n");
#ifdef _WIN32
 if(hrdbf_app_order.handle){if(!CloseHandle(hrdbf_app_order.handle))hrdbf_app_fail("hbc: shared CDX snapshot close failed\n");hrdbf_app_order.handle=0;}
#endif
 hrntx_file_tag_select(&hrdbf_app_order,tag);
 if(hrdbf_app_order_active)hrdbf_app_cursor_replant(hrdbf_app_state.area.recno);
}
/* Nonblocking explicit refresh; a busy cooperating writer leaves the last
 * coherent snapshot intact. A corrupt index is a fatal validation error. */
uint64_t hrdbf_app_refresh(void){hrdbf_app_no_callback();
 hrdbf_file*f=&hrdbf_app_state;hrdbf_error e;
 if(!f->area.open)return 0;
 if(f->mode<2||f->locked)return 1;
 if(hrdbf_app_struct==4)return 0;
 if(!hrdbf_guard_take(f,0,0))return 0;
 e=hrdbf_file_refresh_locked(f);
 if(!e)hrdbf_app_reload_production();
 if(!hrdbf_guard_drop(f))hrdbf_app_fail("hbc: DBF refresh unlock failed\n");
 if(!e)hrdbf_app_sync_relation();
 return e==HRDBF_OK;
}
/* Native record and file locking use the common OS adapter. */
uint64_t hrdbf_app_flock(void){hrdbf_app_no_callback();
 hrdbf_app_require();
 {int already=hrdbf_app_state.locked;
  if(!hrdbf_file_lock(&hrdbf_app_state))return 0;
  if(hrdbf_app_state.mode==3&&!already)hrdbf_app_reload_production();
 }
 return 1;
}
uint64_t hrdbf_app_rlock(void){hrdbf_app_no_callback();
 hrdbf_app_require();
 if(hrdbf_app_state.mode==3&&hrdbf_app_struct==1&&!hrdbf_app_state.locked)return 0;
 return hrdbf_file_rlock(&hrdbf_app_state);
}
uint64_t hrdbf_app_rlock_at(int64_t rec){hrdbf_app_no_callback();
 hrdbf_app_require();
 if(hrdbf_app_state.mode==3&&hrdbf_app_struct==1&&!hrdbf_app_state.locked)return 0;
 if(rec<=0)return 0;
 return hrdbf_file_rlock_at(&hrdbf_app_state,(uint64_t)rec);
}
void hrdbf_app_runlock_at(int64_t rec){hrdbf_app_no_callback();
 hrdbf_app_require();
 if(rec>0&&hrdbf_file_runlock_at(&hrdbf_app_state,(uint64_t)rec))
  hrdbf_app_fail("hbc: DBF record unlock failed\n");
}
/* Fresh compiler-owned flat numeric array (capacity header, tag/value cells).
 * Allocator has hbc's SysV ABI even when the adapter is compiled by MinGW. */
typedef void*(__attribute__((sysv_abi)) *hrdbf_array_alloc)(size_t);
uint64_t*hrdbf_app_rlock_list(hrdbf_array_alloc alloc){
 unsigned i,n=hrdbf_app_state.locked_count;
 uint64_t*p=alloc(8+(size_t)n*16);
 if(!p)hrdbf_app_fail("hbc: DBF lock list allocation failed\n");
 p[0]=n;
 for(i=0;i<n;i++){p[1+2*i]=9;p[2+2*i]=hrdbf_app_state.locked_records[i];}
 return p+1;
}
void hrdbf_app_unlock(void){hrdbf_app_no_callback();
 hrdbf_app_require();if(hrdbf_file_unlock(&hrdbf_app_state))hrdbf_app_fail("hbc: DBF unlock failed\n");
}
void hrdbf_app_unlock_all(void){hrdbf_app_no_callback();
 unsigned j;for(j=0;j<HRDBF_NAREAS;j++)if(hrdbf_file_unlock(&hrdbf_wa_tab[j].state))hrdbf_app_fail("hbc: DBF unlock failed\n");
}
static void hrdbf_app_guard_custom_write(void){
 unsigned j;for(j=0;j<hrdbf_app_wa.order_count;j++)if(hrntx_file_has_custom(&hrdbf_app_wa.orders[j]))
  hrdbf_app_fail("hbc: DBF record mutation/maintenance with custom tags is not yet supported\n");
}
static void hrdbf_app_require_writable(void){hrdbf_app_no_predicate_write();
 hrdbf_app_require();
 if(!hrdbf_app_state.writable)hrdbf_app_fail("hbc: DBF field write requires a readonly=.F. open\n");
 hrdbf_app_struct_check();
 hrdbf_app_guard_custom_write();
 if((hrdbf_app_state.owned[28]&1)&&hrdbf_app_struct!=1)hrdbf_app_fail("hbc: DBF production index missing\n");
 if(hrdbf_app_state.mode==3&&hrdbf_app_struct==1&&!hrdbf_app_state.locked)hrdbf_app_fail("hbc: shared production CDX writes require FLock\n");
 if(hrdbf_app_state.mode==3&&!hrdbf_app_state.locked&&!hrdbf_file_has_record_lock(&hrdbf_app_state,hrdbf_app_state.area.recno))hrdbf_app_fail("hbc: shared DBF write requires RLock/FLock\n");
 hrdbf_app_guard_record_layout();
 /* D7: an open NTX or CDX index is maintained on writes (rebuild at the
  * key write, flush at close; D7b extends the rebuild to the CDX codec). */
}
/* A field change or DELETE/RECALL only affects FOR membership if a
 * compiled predicate refers to that field or to DELETED(), respectively. */
static int hrdbf_app_deleted_filter(void){
 unsigned j,k;
 for(j=0;j<hrdbf_app_wa.order_count;j++){
  const hrntx_file *o=&hrdbf_app_wa.orders[j];
  if(o->tag_count>1){for(k=0;k<o->tag_count;k++)if(hrntx_filter_uses(&o->views[k],HRP_DELETED))return 1;}
  else if(hrntx_filter_uses(&o->index,HRP_DELETED))return 1;
 }
 return 0;
}
/* D7: rebuild the live NTX index from the current table snapshot after a
 * key change (oracle-measured: the new key is visible to dbSeek
 * immediately, the old key is gone, and the change persists over
 * close/reopen). The cursor re-parks on the current record's entry, or
 * past the last one at EOF. */
static void hrdbf_app_rebuild_index(void){
 unsigned j;
 for(j=0;j<hrdbf_app_wa.order_count;j++){
  if(hrntx_file_rebuild(&hrdbf_app_wa.orders[j],&hrdbf_app_state.area))
   hrdbf_app_fail("hbc: DBF index rebuild failed\n");
  if(hrdbf_app_state.mode==3&&hrntx_file_flush(&hrdbf_app_wa.orders[j],hrdbf_app_wa.ntxpaths[j]))
   hrdbf_app_fail("hbc: shared DBF index flush failed\n");
 }
 if(hrdbf_app_order_active)hrdbf_app_cursor_replant(hrdbf_app_state.area.recno);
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
 if(f->mode==HRDBF_VFP_EDIT){
  hrdbf_app_no_callback();hrdbf_app_require();
  if(hrdbf_app_wa.order_count)hrdbf_app_fail("hbc: HRVFP disallows indexes\n");
 }else hrdbf_app_require_writable();
 if(f->area.eof||!f->area.recno||f->area.recno>f->area.count)hrdbf_app_fail("hbc: DBF field write requires a positioned record\n");
 if(n<1||n>f->area.nfields)hrdbf_app_fail("hbc: DBF field ordinal outside the open area\n");
 fd=&f->area.fields[n-1];
 if(f->mode==HRDBF_VFP_EDIT&&fd->type!='C'&&fd->type!='I'&&fd->type!='N'&&fd->type!='L'&&fd->type!='D')
  hrdbf_app_fail("hbc: HRVFP field is read-only\n");
 rec=f->owned+f->area.header+(size_t)(f->area.recno-1)*f->area.record;
 k=hrv_kind(c);
 switch(fd->type){
 case 'C':
  if(k==HRV_STR_OWN||k==HRV_STR_BORROW){
   size_t len=((const uint64_t*)pay)[-1];
   if(hrdbf_app_wa.app_codepage){
    unsigned char converted[255];
    e=hrdbf_area_encode_char_cp(&f->area,(unsigned)n,hrdbf_app_wa.app_codepage,(const unsigned char*)pay,len,converted,sizeof converted);
    if(!e)e=hrdbf_write_char(rec,fd,converted,len);
   }else e=hrdbf_write_char(rec,fd,(const unsigned char*)pay,len);
  }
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
    uint32_t blk;unsigned cp=hrdbf_memo_cp((unsigned)n);
    const unsigned char *src=(const unsigned char*)pay;
    unsigned char *tmp=0;
    if(cp){
     if(vl>HRDBF_MAX_BYTES||!(tmp=allocate(vl)))hrdbf_app_fail("hbc: DBF memo conversion allocation failed\n");
     if(!hrdbf_cp_convert(src,tmp,vl,cp,hrdbf_area_codepage(&f->area))){
      hrdbf_transfer_release(tmp,vl);
      hrdbf_app_fail("hbc: DBF memo codepage write failed\n");
     }
     src=tmp;
    }
    hrdbf_error we=hrdbf_file_write_memo(f,src,vl,&blk);
    if(tmp)hrdbf_transfer_release(tmp,vl);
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
 if(!e&&(fd->type=='N'||fd->type=='F')&&(f->mode==3||hrdbf_app_wa.order_count)){
  int64_t value;
  if(hrdbf_number(rec+fd->offset,fd,&value))hrdbf_app_fail("hbc: indexed or shared numeric field update exceeds stored precision\n");
 }
 if(!e&&fd->type=='C'&&f->area.bytes[29]==3){
  for(unsigned j=0;j<hrdbf_app_wa.order_count;j++){
   hrntx_file *bag=&hrdbf_app_wa.orders[j];
   for(unsigned t=0;t<(bag->tag_count>1?bag->tag_count:1);t++){
    const hrntx_index *ix=bag->tag_count>1?&bag->views[t]:&bag->index;
    if(hrntx_es1_id(ix)==3&&ix->field==(unsigned)n-1&&!hrdbf_es1_apply(3,rec+fd->offset,0,fd->width))
     hrdbf_app_fail("hbc: undefined CP1252 byte in Spanish key\n");
   }
  }
 }
 if(!e&&fd->type=='N'){
  unsigned j;unsigned char key[16];
  for(j=0;j<hrdbf_app_wa.order_count;j++)if(hrdbf_app_wa.orders[j].index.key_kind==7&&hrdbf_app_wa.orders[j].index.field==(unsigned)(n-1)&&!nxnum_record(fd,rec+fd->offset,key))
   hrdbf_app_fail("hbc: DBF numeric NTX key cannot represent field update\n");
 }
 if(e==HRDBF_TYPE)hrdbf_app_fail("hbc: DBF field write type mismatch\n");
 if(e)hrdbf_app_fail("hbc: DBF field write encoding rejected\n");
 if(hrdbf_file_write_record(f,f->area.recno))hrdbf_app_fail("hbc: DBF field write commit failed\n");
 {unsigned j;for(j=0;j<hrdbf_app_wa.order_count;j++)if(hrdbf_app_wa.orders[j].tag_count>1||hrntx_filter_uses(&hrdbf_app_wa.orders[j].index,(unsigned)n)||hrntx_key_uses(&hrdbf_app_wa.orders[j].index,(unsigned)n-1)){hrdbf_app_rebuild_index();break;}}
 {unsigned i;for(i=0;i<HRDBF_NAREAS;i++)if(hrdbf_app_wa.relation_field[i]==(unsigned)n){hrdbf_app_sync_relation();break;}}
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
static void hrdbf_app_require_flag_writable(void){hrdbf_app_no_predicate_write();
 hrdbf_app_require();
 if(!hrdbf_app_state.writable)hrdbf_app_fail("hbc: DBF delete/recall requires a readonly=.F. open\n");
 hrdbf_app_struct_check();
 hrdbf_app_guard_custom_write();
 if((hrdbf_app_state.owned[28]&1)&&hrdbf_app_struct!=1)hrdbf_app_fail("hbc: DBF production index missing\n");
 if(hrdbf_app_state.mode==3&&hrdbf_app_struct==1&&!hrdbf_app_state.locked)hrdbf_app_fail("hbc: shared production CDX writes require FLock\n");
 if(hrdbf_app_state.mode==3&&!hrdbf_app_state.locked&&!hrdbf_file_has_record_lock(&hrdbf_app_state,hrdbf_app_state.area.recno))hrdbf_app_fail("hbc: shared DBF write requires RLock/FLock\n");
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
 if(hrdbf_app_deleted_filter())hrdbf_app_rebuild_index();
}
void hrdbf_app_recall(void){
 unsigned char *rec;
 hrdbf_app_require_flag_writable();
 if(hrdbf_app_state.area.recno>hrdbf_app_state.area.count)return;
 hrdbf_app_guard_record_layout();
 rec=hrdbf_app_state.owned+hrdbf_app_state.area.header+(size_t)(hrdbf_app_state.area.recno-1)*hrdbf_app_state.area.record;
 hrdbf_write_deleted(rec,0);
 if(hrdbf_file_write_record(&hrdbf_app_state,hrdbf_app_state.area.recno))hrdbf_app_fail("hbc: DBF recall commit failed\n");
 if(hrdbf_app_deleted_filter())hrdbf_app_rebuild_index();
}
/* Explicit Commit requests OS persistence, with the native snapshot guard
 * held across all files. This is NOT an atomic transaction or WAL. */
static void hrdbf_app_commit_current(int wait){
 hrdbf_file*f=&hrdbf_app_state;unsigned j;int guard,ok=1;
 if(!f->area.open||(!f->writable&&f->mode!=HRDBF_VFP_EDIT))return;
 guard=f->mode==3&&!f->locked;
 if(guard&&!hrdbf_guard_take(f,1,wait))hrdbf_app_fail("hbc: DBF commit guard failed\n");
 for(j=0;j<hrdbf_app_wa.order_count;j++)
  if(hrntx_file_flush(&hrdbf_app_wa.orders[j],hrdbf_app_wa.ntxpaths[j]))ok=0;
#ifdef _WIN32
 if(f->memo_handle&&!FlushFileBuffers(f->memo_handle))ok=0;
 if(!FlushFileBuffers(f->handle))ok=0;
#else
 {long r;
 if(f->memo_fd_open){do r=syscall3(74,f->memo_fd,0,0);while(r==-4);if(r<0)ok=0;}
 do r=syscall3(74,f->fd,0,0);while(r==-4);if(r<0)ok=0;}
#endif
 for(j=0;j<hrdbf_app_wa.order_count;j++)
  if(hrntx_file_sync(&hrdbf_app_wa.orders[j],hrdbf_app_wa.ntxpaths[j]))ok=0;
 if(guard&&!hrdbf_guard_drop(f))ok=0;
 if(!ok)hrdbf_app_fail("hbc: DBF commit flush failed\n");
}

void hrdbf_app_commit(void){
 hrdbf_app_no_callback();
 hrdbf_app_commit_current(1);
}
/* One area at a time, never release a caller's FLock or RLock.
 * A nonblocking guard prevents deadlock when another area/process owns
 * an incompatible lock. Prior areas may already be persisted on error. */
void hrdbf_app_commit_all(void){
 unsigned saved=hrdbf_wa_cur,k;
 hrdbf_app_no_callback();
 for(k=0;k<HRDBF_NAREAS;k++){
  hrdbf_wa_cur=k;
  hrdbf_app_commit_current(0);
 }
 hrdbf_wa_cur=saved;
}

/* B11C: operate only under lifetime exclusive open. Unknown external
 * bags cannot be discovered; callers must attach every standalone bag.
 * Known closed bags and same-stem siblings are explicit rejection cases. */
static int hrdbf_app_has_unopened_sibling(void){
 size_t n=hrdbf_app_baselen,i;unsigned e,mask;char path[HRDBF_APP_PATH_MAX];
 if(n+4>=sizeof path)return 1;
 for(i=0;i<n;i++)path[i]=hrdbf_app_data_stem[hrdbf_wa_cur][i];
 path[n]='.';path[n+4]=0;
 for(e=0;e<2;e++)for(mask=0;mask<8;mask++){
  const char*ext=e?"cdx":"ntx";
  for(i=0;i<3;i++)path[n+1+i]=(char)(mask&(1u<<i)?cxupper((unsigned char)ext[i]):ext[i]);
  if(hrdbf_app_find_bag(path)<0&&!hrntx_file_missing(path))return 1;
 }
 return 0;
}
static void hrdbf_app_maintenance_guard(void){
 unsigned k;
 hrdbf_app_no_callback();hrdbf_app_require();
 if(!hrdbf_app_state.writable||hrdbf_app_state.mode!=1)
  hrdbf_app_fail("hbc: DBF maintenance requires exclusive writable open\n");
 hrdbf_app_require_writable();
 if(hrdbf_app_wa.maintenance_closed_bags)
  hrdbf_app_fail("hbc: DBF maintenance cannot use previously closed index bags; reopen and attach all indexes\n");
 for(k=0;k<HRDBF_NAREAS;k++)
  if(hrdbf_app_wa.relation_field[k]||hrdbf_wa_tab[k].relation_field[hrdbf_wa_cur])
   hrdbf_app_fail("hbc: DBF maintenance requires clearing active relations first\n");
 if(hrdbf_app_baselen+4>=HRDBF_APP_PATH_MAX)hrdbf_app_fail("hbc: DBF maintenance index sibling path too long\n");
 if(hrdbf_app_has_unopened_sibling())hrdbf_app_fail("hbc: DBF maintenance found unopened sibling index\n");
}
/* Rebuild in memory and verify write access before the first destructive
 * DBF write. Retain the previous DBF snapshot until all bags are rebuilt.
 * Publishing across files is not atomic; an OS failure can require restore. */
static void hrdbf_app_maintenance_rebuild(const hrdbf_area*d){
 unsigned j;
 for(j=0;j<hrdbf_app_wa.order_count;j++)
  if(hrntx_file_rebuild(&hrdbf_app_wa.orders[j],d))
   hrdbf_app_fail("hbc: DBF maintenance index rebuild failed before DBF write\n");
 for(j=0;j<hrdbf_app_wa.order_count;j++){
  const char*path=hrdbf_app_wa.ntxpaths[j];
#ifdef _WIN32
  WCHAR wide[260];HANDLE h;
  if(!hrdbfw_path(path,wide))hrdbf_app_fail("hbc: DBF maintenance index path rejected\n");
  h=CreateFileW(wide,GENERIC_WRITE,0,0,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0);
  if(h==INVALID_HANDLE_VALUE||!CloseHandle(h))hrdbf_app_fail("hbc: DBF maintenance index not writable\n");
#else
  long fd=open_dbf(path,1);
  if(fd<0||syscall3(3,fd,0,0)<0)hrdbf_app_fail("hbc: DBF maintenance index not writable\n");
#endif
 }
}
static void hrdbf_app_maintenance_publish(void){
 unsigned j;
 for(j=0;j<hrdbf_app_wa.order_count;j++)
  if(hrntx_file_flush(&hrdbf_app_wa.orders[j],hrdbf_app_wa.ntxpaths[j]))
   hrdbf_app_fail("hbc: DBF maintenance index publication failed; restore backup\n");
 hrdbf_app_commit_current(0);
 hrdbf_app_wa.order_gap=0;
 hrdbf_app_raw_top();
}
static hrdbf_area hrdbf_maintenance_view;
#include "hrdbf_transfer.h"
#include "hrdbf_sort_total.h"
/* Preserve record bytes and memo pointers, not orphan memo reclamation.
 * Both PACK and ZAP decline unsupported formats through the existing guard. */
static void hrdbf_app_compact(int zap){
 hrdbf_file*f=&hrdbf_app_state;hrdbf_area*d=&f->area;
 unsigned char*image;size_t n,at,src,i;uint32_t r,keep=0;
 hrdbf_app_maintenance_guard();
 if(!zap)for(r=0;r<d->count;r++)if(f->owned[d->header+(size_t)r*d->record]==' ')keep++;
 n=d->header+(size_t)keep*d->record+1;
 if(n>HRDBF_MAX_BYTES)hrdbf_app_fail("hbc: DBF maintenance image too large\n");
 image=allocate(n);if(!image)hrdbf_app_fail("hbc: DBF maintenance allocation failed\n");
 for(i=0;i<d->header;i++)image[i]=f->owned[i];
 at=d->header;
 if(!zap)for(r=0;r<d->count;r++){
  src=d->header+(size_t)r*d->record;
  if(f->owned[src]=='*')continue;
  for(i=0;i<d->record;i++)image[at+i]=f->owned[src+i];
  at+=d->record;
 }
 image[at]=26;
 if(at+1!=n||hrdbf_file_stamp(image,keep)||
    hrdbf_open_memo(&hrdbf_maintenance_view,image,n,f->memo_owned,f->memo_size))
  hrdbf_app_fail("hbc: DBF maintenance prospective image invalid\n");
 hrdbf_app_maintenance_rebuild(&hrdbf_maintenance_view);
 if(hrdbf_file_replace_image(f,image,n))
  hrdbf_app_fail("hbc: DBF maintenance write failed; restore backup\n");
#ifdef _WIN32
 if(!hrdbfw_release(f->owned))hrdbf_app_fail("hbc: DBF maintenance snapshot release failed\n");
#else
 if(syscall3(11,(long)f->owned,f->size,0)<0)hrdbf_app_fail("hbc: DBF maintenance snapshot release failed\n");
#endif
 f->owned=image;f->size=n;
 d->bytes=image;d->size=n;d->count=keep;d->recno=1;d->bof=d->eof=!keep;
 hrdbf_close(&hrdbf_maintenance_view);
 hrdbf_app_maintenance_publish();
}
void hrdbf_app_pack(void){hrdbf_app_compact(0);}
void hrdbf_app_zap(void){hrdbf_app_compact(1);}
void hrdbf_app_reindex(void){
 hrdbf_app_maintenance_guard();
 hrdbf_app_maintenance_rebuild(&hrdbf_app_state.area);
 hrdbf_app_maintenance_publish();
}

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
static void hrdbf_app_check_growth(void){
 unsigned i,j;size_t count=(size_t)hrdbf_app_state.area.count+1;
 for(i=0;i<hrdbf_app_wa.order_count;i++){
  hrntx_file*f=&hrdbf_app_wa.orders[i];
  if(!f->cdx){unsigned max=nx16(f->bytes+18);if(!hrntx_tree_capacity(count,max))hrdbf_app_fail("hbc: NTX append exceeds capacity\n");}
  else{
   size_t cap=1536+1024*f->tag_count;
   for(j=0;j<f->tag_count;j++){
    unsigned width=f->tag_count==1?f->index.width:f->views[j].width;
    size_t tree=hrcdx_tree_capacity(count,width);
    if(!tree||cap>HRNTX_MAX_BYTES-tree)hrdbf_app_fail("hbc: CDX append exceeds capacity\n");
    cap+=tree;
   }
  }
 }
}
static uint64_t hrdbf_app_append_impl(int recover){hrdbf_app_no_callback();hrdbf_neterr=0;
 uint32_t recno;unsigned i;unsigned char *rec;
 /* A recoverable append must check its FLock precondition before the generic write guard. */
 hrdbf_app_no_predicate_write();
 if(recover&&hrdbf_app_state.area.open&&hrdbf_app_state.writable&&hrdbf_app_state.mode==3&&!hrdbf_app_state.locked){hrdbf_neterr=1;return 0;}
 hrdbf_app_require_writable();
 if(hrdbf_app_state.mode==3&&!hrdbf_app_state.locked)hrdbf_app_fail("hbc: shared DBF append requires FLock\n");
 hrdbf_app_check_growth();
 if(hrdbf_file_append_ex(&hrdbf_app_state,&recno,hrdbf_app_struct==1&&hrdbf_app_wa.order_count!=0))hrdbf_app_fail("hbc: DBF append failed\n");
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
 hrdbf_app_sync_relation();
 return recno;
}
uint64_t hrdbf_app_append(void){return hrdbf_app_append_impl(0);}
uint64_t hrdbf_app_try_append(void){return hrdbf_app_append_impl(1)!=0;}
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
