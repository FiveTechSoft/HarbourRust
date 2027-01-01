#include "hrdbf_transfer_memo.h"
/* Own native DBF export: included by hrdbf_app.c after the platform helpers.
 * Export a plain DBF's physical snapshot or just its structure. No new
 * workarea, cursor movement, field encoding, or source writes. The target
 * is created exclusively via the existing single-file creation primitive. */
uint64_t hrdbf_app_copy_snapshot(const unsigned char *name,size_t len,unsigned structure_only){
 const hrdbf_file *f=&hrdbf_app_state;
 const hrdbf_area *a=&f->area;
 char path[HRDBF_APP_PATH_MAX];
 unsigned char *img;
 size_t size,i,used;
 int result;
#ifdef _WIN32
 WCHAR wide[HRDBF_APP_PATH_MAX];
#endif
 if(hrdbf_callback_mode||!a->open||!f->owned||hrdbf_app_shared)return 0;
 /* Only the independently readable, non-memo DBF format. Do not make
  * broken memo references, copy database-container metadata, or invent
  * semantics for untested header flags. */
 if((f->owned[0]!=3||(f->owned[28]&~1u)||a->memo)&&!hrdbf_transfer_memo_profile(f))return 0;
 if(len<5||len>=sizeof(path)||name[len-4]!='.'||
    cxupper(name[len-3])!='D'||cxupper(name[len-2])!='B'||cxupper(name[len-1])!='F')return 0;
 for(i=0;i<len;i++){if(!name[i])return 0;path[i]=(char)name[i];}
 path[len]=0;
#ifdef _WIN32
 if(!hrdbfw_path(path,wide))return 0;
#endif
 used=a->header+(uint64_t)a->count*a->record;
 if(used>f->size||a->header<33||used>=HRDBF_MAX_BYTES)return 0;
 size=(structure_only?a->header:used)+1;
 img=allocate(size);
 if(!img)return 0;
 for(i=0;i<size-1;i++)img[i]=f->owned[i];
 if(structure_only){for(i=4;i<8;i++)img[i]=0;}
 img[28]=0; /* indexes/production flag are never exported */
 img[size-1]=0x1a;
if(a->memo)result=hrdbf_transfer_copy_pair(path,len,img,size,f,structure_only);
 else{
#ifdef _WIN32
 result=hrdbfw_create_new(wide,img,(DWORD)size);
#else
 result=hrdbf_app_create_new(path,img,size);
#endif
 }
#ifdef _WIN32
 hrdbfw_release(img);
#else
 syscall3(11,(long)img,size,0);
#endif
 if(result<0)hrdbf_app_write("hbc: DBF export failed and the incomplete new path could not be removed\n");
 return result==1;
}


/* V0053: one physical, non-memo DBF into a compatible exclusive, unindexed
 * destination. Never consumes a workarea. Stage & validate before writing.
 * The source is opened via the existing exclusive read-only adapter. */
static hrdbf_file hrdbf_import_source;
static int hrdbf_transfer_plain_profile(const hrdbf_file*f,unsigned flags){
 const hrdbf_area*a=&f->area;unsigned j;
 if(!a->open||!f->owned||f->owned[0]!=3||f->owned[14]||f->owned[15]||
    (f->owned[28]&~flags)||a->memo)return 0;
 for(j=0;j<a->nfields;j++){
  unsigned char t=a->fields[j].type;
  if((t!='C'&&t!='N'&&t!='F'&&t!='D'&&t!='L')||f->owned[32+32*j+18])return 0;
 }
 return 1;
}
static int hrdbf_transfer_plain(const hrdbf_file*f){return hrdbf_transfer_plain_profile(f,0);}
static int hrdbf_transfer_schema(const hrdbf_file*f,const hrdbf_file*g){
 const hrdbf_area*a=&f->area,*b=&g->area;unsigned j,k;
 if((!hrdbf_transfer_plain_profile(g,1)&&!hrdbf_transfer_memo_profile(g))||
    f->owned[0]!=g->owned[0]||a->record!=b->record||a->nfields!=b->nfields||
    f->owned[29]!=g->owned[29])return 0;
 for(j=0;j<a->nfields;j++){
  const hrdbf_field*x=&a->fields[j],*y=&b->fields[j];
  if(x->type!=y->type||x->width!=y->width||x->decimals!=y->decimals||x->offset!=y->offset)return 0;
  for(k=0;k<11;k++)if(x->name[k]!=y->name[k])return 0;
 }
 return 1;
}
static void hrdbf_transfer_release(unsigned char*img,size_t n){
#ifdef _WIN32
 (void)n;
 if(!hrdbfw_release(img))hrdbf_app_fail("hbc: DBF import snapshot release failed\n");
#else
 if(syscall3(11,(long)img,n,0)<0)hrdbf_app_fail("hbc: DBF import snapshot release failed\n");
#endif
}
/* V0055A: a single staged CSV buffer. Traverse the existing RDD view
 * once (including callback filters); never navigate or write the table.
 * Reuse exclusive file creation, scalar decoding, numeric rendering,
 * and transfer buffer release. */
typedef struct {unsigned char *data;size_t used,cap;} hrdbf_csv_buffer;
static int hrdbf_csv_reserve(hrdbf_csv_buffer*b,size_t extra){
 size_t need,cap,i;unsigned char*p;
 if(extra>HRDBF_MAX_BYTES-b->used)return 0;
 need=b->used+extra;
 if(need<=b->cap)return 1;
 cap=b->cap?b->cap:4096;
 while(cap<need)cap*=2;
 p=allocate(cap);if(!p)return 0;
 for(i=0;i<b->used;i++)p[i]=b->data[i];
 if(b->data)hrdbf_transfer_release(b->data,b->cap);
 b->data=p;b->cap=cap;return 1;
}
static int hrdbf_csv_add(hrdbf_csv_buffer*b,const unsigned char*p,size_t n){
 size_t i;if(!hrdbf_csv_reserve(b,n))return 0;
 for(i=0;i<n;i++)b->data[b->used++]=p[i];
 return 1;
}
static int hrdbf_csv_char_ok(unsigned c){return (c>=32||c==9||c==13||c==10)&&c!=127;}
static int hrdbf_csv_field(hrdbf_csv_buffer*b,const hrdbf_area*a,unsigned field){
 hrdbf_value v;unsigned char buf[32];size_t i,n,quotes=0;
 if(hrdbf_get(a,field,&v))return 0;
 if(v.type=='C'){
  n=v.width;while(n&&v.text[n-1]==' ')n--;
  for(i=0;i<n;i++){
   unsigned c=v.text[i];
   if(!hrdbf_csv_char_ok(c))return 0;
   if(c=='"')quotes++;
  }
  if(!hrdbf_csv_reserve(b,n+quotes+2))return 0;
  b->data[b->used++]='"';
  for(i=0;i<n;i++){b->data[b->used++]=v.text[i];if(v.text[i]=='"')b->data[b->used++]='"';}
  b->data[b->used++]='"';return 1;
 }
 if(v.type=='N'||v.type=='F'){
  /* 32 columns are sufficient for any admitted signed scaled int64.
   * Strip leading padding only; preserve field decimal precision. */
  if(hrv_render(hrv_number(v.scaled,32,v.decimals),buf,sizeof buf,&n))return 0;
  i=0;while(i<n&&buf[i]==' ')i++;
  if(i==n||buf[i]=='*')return 0;
  return hrdbf_csv_add(b,buf+i,n-i);
 }
 if(v.type=='D'){
  if(!v.date)return 1;
  return hrdbf_csv_add(b,a->bytes+a->header+(size_t)(a->recno-1)*a->record+a->fields[field-1].offset,8);
 }
 if(v.type=='L'){buf[0]=v.logical?'T':'F';return hrdbf_csv_add(b,buf,1);}
 return 0;
}
/* SDF uses descriptor widths, with no delimiters or deletion flag.
 * Normalize scalar values using the existing DBF encoders. */
static int hrdbf_sdf_field(hrdbf_csv_buffer*b,const hrdbf_area*a,unsigned field){
 hrdbf_value v;hrdbf_field f=a->fields[field-1];unsigned char buf[255];unsigned i;
 f.offset=0;
 if(hrdbf_get(a,field,&v))return 0;
 if(v.type=='C'){
  for(i=0;i<v.width;i++)if(!hrdbf_csv_char_ok(v.text[i])||v.text[i]==13||v.text[i]==10)return 0;
  return hrdbf_csv_add(b,v.text,v.width);
 }
 if(v.type=='N'||v.type=='F'){
  if(hrdbf_write_number_scaled(buf,&f,v.scaled,v.decimals)||buf[0]=='*')return 0;
 }else if(v.type=='D'){
  if(hrdbf_write_date(buf,&f,v.date))return 0;
 }else if(v.type=='L'){
  if(hrdbf_write_logical(buf,&f,v.logical))return 0;
 }else return 0;
 return hrdbf_csv_add(b,buf,f.width);
}
/* V0057 shared scoped text transfer options, seven 64-bit slots.
 * Explicit projection limited to 256 fields; default remains all. */
typedef struct {const unsigned char *fields;size_t fieldlen;uint64_t pred,wh,scope;int64_t limit;uint64_t sdf;} hrdbf_transfer_options;
typedef struct {uint16_t field[256];unsigned n;} hrdbf_transfer_projection;
static unsigned hrdbf_transfer_field(const hrdbf_transfer_projection *p,unsigned j){return p->n?p->field[j-1]:j;}
static unsigned hrdbf_transfer_columns(const hrdbf_transfer_projection *p,const hrdbf_area*a){return p->n?p->n:a->nfields;}
static int hrdbf_transfer_project(const hrdbf_transfer_options*o,const hrdbf_area*a,hrdbf_transfer_projection*p){
 size_t pos=0,j,start;unsigned i,k; p->n=0;
 if(!o||!o->fieldlen)return 1;
 if(!o->fields||o->fieldlen>256u*12u)return 0;
 while(pos<o->fieldlen){
  start=pos;while(pos<o->fieldlen&&o->fields[pos]!=',')pos++;
  if(pos==start||pos-start>11||p->n>=256)return 0;
  for(i=0;i<a->nfields;i++){
   const unsigned char*name=a->fields[i].name;size_t len=0;
   while(len<sizeof a->fields[i].name&&name[len])len++;
   if(len!=pos-start)continue;
   for(j=0;j<len;j++)if(cxupper(name[j])!=cxupper(o->fields[start+j]))break;
   if(j==len)break;
  }
  if(i==a->nfields)return 0;
  for(k=0;k<p->n;k++)if(p->field[k]==i+1)return 0;
  p->field[p->n++]=(uint16_t)(i+1);
  if(pos==o->fieldlen)break;
  if(++pos==o->fieldlen)return 0;
 }
 return 1;
}
static int hrdbf_transfer_options_ok(const hrdbf_transfer_options*o){
 return !o||(o->sdf<=1&&o->scope<=3&&o->limit>=0&&
  (o->scope==2?o->limit>0&&!o->wh:o->scope==1||!o->limit));
}
/* Preserve cursor flags around the existing read-only callback ABI. */
static int hrdbf_transfer_pred(uint64_t fn,hrdbf_area*a,uint64_t rec){
 uint64_t old=a->recno,result;unsigned bof=a->bof,eof=a->eof;
 if(!fn)return 1;
 a->recno=rec;a->bof=a->eof=0;
 result=hrdbf_app_call_block((uintptr_t)fn,1);
 a->recno=old;a->bof=bof;a->eof=eof;
 return result!=0;
}
static int hrdbf_text_row(hrdbf_csv_buffer*b,hrdbf_area*a,uint64_t rec,int sdf,const hrdbf_transfer_projection*p){
 uint64_t previous=a->recno;unsigned j;int ok=1;
 if(!rec||rec>a->count)return 0;
 a->recno=rec;
 for(j=1;j<=hrdbf_transfer_columns(p,a);j++){
  unsigned field=hrdbf_transfer_field(p,j);
  if(sdf?!hrdbf_sdf_field(b,a,field):((j>1&&!hrdbf_csv_add(b,(const unsigned char*)",",1))||!hrdbf_csv_field(b,a,field))){ok=0;break;}
 }
 a->recno=previous;
 return ok&&hrdbf_csv_add(b,(const unsigned char*)"\r\n",2);
}
static int hrdbf_text_path(const unsigned char*name,size_t len,unsigned strict,char*path,int sdf){
 size_t i,dot=len;
 if(!len||len>=HRDBF_APP_PATH_MAX)return 0;
 for(i=0;i<len;i++){
  unsigned char c=name[i];if(!c)return 0;path[i]=(char)c;
  if(c=='/'||c=='\\')dot=len;else if(c=='.')dot=i;
 }
 if(name[len-1]=='/'||name[len-1]=='\\')return 0;
 if(dot==len){
  const char *suffix=strict?".txt":(sdf?".sdf":".csv");
  if(len+4>=HRDBF_APP_PATH_MAX)return 0;
  for(i=0;i<4;i++)path[len++]=suffix[i];
 }else if(len-dot!=4||!((sdf?(cxupper(name[dot+1])=='S'&&cxupper(name[dot+2])=='D'&&cxupper(name[dot+3])=='F'):(cxupper(name[dot+1])=='C'&&cxupper(name[dot+2])=='S'&&cxupper(name[dot+3])=='V'))||
                        (cxupper(name[dot+1])=='T'&&cxupper(name[dot+2])=='X'&&cxupper(name[dot+3])=='T')))return 0;
 path[len]=0;
 return 1;
}
static uint64_t hrdbf_app_export_text_impl(const unsigned char*name,size_t len,unsigned strict,int sdf,const hrdbf_transfer_options*o){
 hrdbf_file*f=&hrdbf_app_state;hrdbf_area*a=&f->area;
 char path[HRDBF_APP_PATH_MAX];size_t i;uint64_t pos,count,first=0,seen=0;
 hrdbf_transfer_projection projection;hrdbf_csv_buffer b={0};int result=0;
#ifdef _WIN32
 WCHAR wide[HRDBF_APP_PATH_MAX];
#endif
 if(hrdbf_callback_mode||hrdbf_app_shared||!hrdbf_transfer_plain_profile(f,1)||hrdbf_app_struct>1)return 0;
 /* A related child's state would need per-record synchronization. Do
  * not silently export a stale predicate or move another workarea. */
 for(i=0;i<HRDBF_NAREAS;i++)
  if(hrdbf_app_wa.relation_field[i]||hrdbf_wa_tab[i].relation_field[hrdbf_wa_cur])return 0;
 if(!hrdbf_transfer_options_ok(o)||!hrdbf_transfer_project(o,a,&projection)||!hrdbf_text_path(name,len,strict,path,sdf))return 0;
#ifdef _WIN32
 if(!hrdbfw_path(path,wide))return 0;
#endif
 /* Even an empty view creates an empty file with a valid buffer. */
 if(!hrdbf_csv_reserve(&b,1))return 0;
 count=hrdbf_app_view_count();
 if(o&&(o->scope==1||o->scope==3||(o->wh&&!o->scope))){
  if(a->eof)first=count;
  else if(hrdbf_app_ordered()){
   if(hrdbf_app_wa.order_gap||hrdbf_app_pos>=count||hrdbf_app_view_rec(hrdbf_app_pos)!=a->recno)goto done;
   first=hrdbf_app_pos;
  }else first=a->recno?a->recno-1:count;
 }
 for(pos=first;pos<count;pos++){
  uint64_t rec=hrdbf_app_view_rec(pos);
  if(o&&o->scope==1&&seen>=(uint64_t)o->limit)break;
  if(o&&o->scope==2&&rec!=(uint64_t)o->limit)continue;
  if(!hrdbf_app_view_visible(pos))continue;
  if(o&&!hrdbf_transfer_pred(o->wh,a,rec))break;
  seen++;
  if((!o||hrdbf_transfer_pred(o->pred,a,rec))&&!hrdbf_text_row(&b,a,rec,sdf,&projection))goto done;
  if(o&&o->scope==2)break;
 }
#ifdef _WIN32
 result=hrdbfw_create_new(wide,b.data,(DWORD)b.used);
#else
 result=hrdbf_app_create_new(path,b.data,b.used);
#endif
done:
 hrdbf_transfer_release(b.data,b.cap);
 if(result<0)hrdbf_app_write("hbc: text export failed and the incomplete new path could not be removed\n");
 return result==1;
}
uint64_t hrdbf_app_export_csv(const unsigned char*name,size_t len,unsigned strict){
 uint64_t ok=hrdbf_app_export_text_impl(name,len,strict,0,0);
 if(!ok&&strict)hrdbf_app_fail("hbc: COPY TO DELIMITED rejected (requires supported exclusive DBF view and new CSV/TXT path)\n");
 return ok;
}

uint64_t hrdbf_app_export_sdf(const unsigned char*name,size_t len,unsigned strict){
 uint64_t ok=hrdbf_app_export_text_impl(name,len,strict,1,0);
 if(!ok&&strict)hrdbf_app_fail("hbc: COPY TO SDF rejected (requires supported exclusive DBF view and new SDF/TXT path)\n");
 return ok;
}

uint64_t hrdbf_app_export_text_scope(const unsigned char*name,size_t len,const hrdbf_transfer_options*o){
 uint64_t ok=o&&hrdbf_app_export_text_impl(name,len,1,(int)o->sdf,o);
 if(!ok)hrdbf_app_fail("hbc: scoped COPY TO rejected (invalid fields, scope, path or view)\n");
 return ok;
}

static int hrdbf_transfer_import_allowed(const hrdbf_file*f){
 size_t i;
 if(hrdbf_callback_mode||!hrdbf_transfer_plain(f)||!f->writable||f->mode!=1||
    hrdbf_app_struct||hrdbf_app_wa.order_count||hrdbf_app_wa.maintenance_closed_bags||
    hrdbf_app_wa.filter_block||hrdbf_app_wa.view_filter.filter||hrdbf_app_has_unopened_sibling())return 0;
 for(i=0;i<HRDBF_NAREAS;i++)
  if(hrdbf_app_wa.relation_field[i]||hrdbf_wa_tab[i].relation_field[hrdbf_wa_cur])return 0;
 return 1;
}
/* Physical import allows compatible memo profiles and maintained index
 * bags. Text import retains its independent, narrower profile. */
static int hrdbf_transfer_dbf_import_allowed(const hrdbf_file*f){
 size_t i;
 if(hrdbf_callback_mode||(!hrdbf_transfer_plain_profile(f,1)&&!hrdbf_transfer_memo_profile(f))||
    !f->writable||f->mode!=1||hrdbf_app_struct>1||
    ((f->owned[28]&1)&&hrdbf_app_struct!=1)||hrdbf_app_wa.maintenance_closed_bags||
    hrdbf_app_wa.filter_block||hrdbf_app_wa.view_filter.filter||hrdbf_app_has_unopened_sibling())return 0;
 for(i=0;i<HRDBF_NAREAS;i++)
  if(hrdbf_app_wa.relation_field[i]||hrdbf_wa_tab[i].relation_field[hrdbf_wa_cur])return 0;
 for(i=0;i<hrdbf_app_wa.order_count;i++)
  if(hrntx_file_has_custom(&hrdbf_app_wa.orders[i]))return 0;
 return 1;
}
static uint64_t hrdbf_transfer_publish(hrdbf_file*f,unsigned char*image,size_t n,uint32_t total){
 hrdbf_area*d=&f->area;
 /* The existing exclusive replacement path is not a journal. If it
  * fails after writing, do not report a recoverable rejection. */
 if(hrdbf_file_replace_image(f,image,n)){
  hrdbf_transfer_release(image,n);
  hrdbf_app_fail("hbc: DBF import write failed; restore backup\n");
 }
 hrdbf_transfer_release(f->owned,f->size);
 f->owned=image;f->size=n;d->bytes=image;d->size=n;d->count=total;
 d->recno=total;d->bof=d->eof=0;hrdbf_app_found_flag=0;
 return 1;
}
/* Stage newly allocated memo blocks in the existing bounded buffer. */
static int hrdbf_transfer_memo_stage(hrdbf_csv_buffer*b,const hrdbf_file*f,
                                     const hrdbf_value*v,uint32_t*block){
 uint32_t next,nn;size_t off,end,i;
 *block=0;
 if(!v->len)return 1;
 if(f->owned[0]==0xf5){
  if(fpt_plan(b->data,b->used,v->len,&next,&nn,&off,&end))return 0;
 }else{
  next=(uint32_t)b->data[0]|((uint32_t)b->data[1]<<8)|((uint32_t)b->data[2]<<16)|((uint32_t)b->data[3]<<24);
  if(!next||next>HRDBF_MAX_BYTES/512)return 0;
  off=(size_t)next*512;
  if(off<b->used||off>HRDBF_MAX_BYTES-2||v->len>HRDBF_MAX_BYTES-off-2)return 0;
  end=off+v->len+2;nn=next+(uint32_t)((v->len+513)/512);
 }
 if(!hrdbf_csv_reserve(b,end-b->used))return 0;
 for(i=b->used;i<end;i++)b->data[i]=0;
 if(f->owned[0]==0xf5)fpt_fill(b->data,off,v->len,v->text,nn);
 else{
  for(i=0;i<v->len;i++)b->data[off+i]=v->text[i];
  b->data[end-2]=26;b->data[end-1]=26;
  for(i=0;i<4;i++)b->data[i]=(unsigned char)(nn>>(8*i));
 }
 b->used=end;*block=next;return 1;
}
/* Publish tail before updating the allocator pointer. No existing memo
 * payload is overwritten; failure after first write is fatal. */
static void hrdbf_transfer_memo_publish(hrdbf_file*f,unsigned char*img,size_t n){
 size_t pos=f->memo_size;
#ifdef _WIN32
 if(!f->memo_handle||write_handle(f->memo_handle,pos,img+pos,n-pos)||
    write_handle(f->memo_handle,0,img,4))hrdbf_app_fail("hbc: DBF import memo publication failed; restore backup\n");
#else
 long w;unsigned pass;size_t end=n;
 if(!f->memo_fd_open)hrdbf_app_fail("hbc: DBF import memo file handle invalid\n");
 for(pass=0;pass<2;pass++){
  while(pos<end){
   w=syscall4(18,f->memo_fd,(long)(img+pos),end-pos,(long)pos);
   if(w==-4)continue;
   if(w<=0||(size_t)w>end-pos)hrdbf_app_fail("hbc: DBF import memo publication failed; restore backup\n");
   pos+=(size_t)w;
  }
  pos=0;end=4;
 }
#endif
 hrdbf_transfer_release(f->memo_owned,f->memo_size);
 f->memo_owned=img;f->memo_size=n;f->area.memo=img;f->area.msize=n;
}
#ifndef _WIN32
/* Read-only memo snapshots close the companion descriptor. Compare the
 * source and destination auxiliary inode to reject aliases. */
static int hrdbf_transfer_distinct_memo(const hrdbf_file*f,const char*src,size_t len){
 char path[HRDBF_APP_PATH_MAX];size_t i;long fd;uint64_t a[18],b[18];int ok;
 for(i=0;i<len-4;i++)path[i]=src[i];
 path[i++]='.';path[i++]=f->owned[0]==0xf5?'f':'d';path[i++]=f->owned[0]==0xf5?'p':'b';path[i++]='t';path[i]=0;
 if(!f->memo_fd_open)return 0;
 fd=open_dbf(path,0);if(fd<0)return 0;
 ok=syscall3(5,fd,(long)a,0)>=0&&syscall3(5,f->memo_fd,(long)b,0)>=0&&(a[0]!=b[0]||a[1]!=b[1]);
 if(syscall3(3,fd,0,0)<0)ok=0;
 return ok;
}
#endif
static uint64_t hrdbf_app_append_from_impl(const unsigned char*name,size_t len){
 hrdbf_file*f=&hrdbf_app_state,*g=&hrdbf_import_source;hrdbf_area*d=&f->area,*a=&g->area;
 char path[HRDBF_APP_PATH_MAX];size_t i,j,dot=len,n=0,at,used;uint32_t r,added=0,total=0;
 unsigned char*image=0,*memo=0;hrdbf_csv_buffer mb={0};size_t mn=0;int ok=0;
 if(!hrdbf_transfer_dbf_import_allowed(f))return 0;
 if(!len||len>=sizeof path)return 0;
 for(i=0;i<len;i++){
  unsigned char c=name[i];if(!c)return 0;path[i]=(char)c;
  if(c=='/'||c=='\\')dot=len;else if(c=='.')dot=i;
 }
 if(name[len-1]=='/'||name[len-1]=='\\')return 0;
 if(dot==len){
  if(len+4>=sizeof path)return 0;
  path[len++]='.';path[len++]='d';path[len++]='b';path[len++]='f';
 }else if(len-dot!=4||cxupper(name[dot+1])!='D'||cxupper(name[dot+2])!='B'||cxupper(name[dot+3])!='F')return 0;
 path[len]=0;
 if(hrdbf_file_open(g,path,0))goto done;
 if(!hrdbf_transfer_schema(f,g))goto done;
 if(a->memo){
#ifdef _WIN32
  if(!f->memo_handle)goto done;
#else
  if(!hrdbf_transfer_distinct_memo(f,path,len))goto done;
#endif
  if(!hrdbf_csv_add(&mb,f->memo_owned,f->memo_size))goto done;
 }
 for(r=0;r<a->count;r++)if(!hrdbf_app_set_del||g->owned[a->header+(size_t)r*a->record]==' ')added++;
 if(!added){ok=1;goto done;}
 if(added>UINT32_MAX-d->count)goto done;
 total=d->count+added;
 if((uint64_t)d->header+(uint64_t)total*d->record+1>HRDBF_MAX_BYTES)goto done;
 n=d->header+(size_t)total*d->record+1;used=d->header+(size_t)d->count*d->record;
 if(used>f->size)goto done;
 image=allocate(n);if(!image)goto done;
 for(i=0;i<used;i++)image[i]=f->owned[i];
 at=used;
 for(r=0;r<a->count;r++){
  const unsigned char*row=g->owned+a->header+(size_t)r*a->record;
  if(hrdbf_app_set_del&&row[0]=='*')continue;
  for(j=0;j<d->record;j++)image[at+j]=row[j];
  if(a->memo){
   a->recno=(uint64_t)r+1;
   for(j=0;j<d->nfields;j++)if(d->fields[j].type=='M'){
    hrdbf_value v;uint32_t block;
    if(hrdbf_get(a,(unsigned)j+1,&v)||!hrdbf_transfer_memo_stage(&mb,f,&v,&block)||
       hrdbf_write_memo_ptr(image+at,&d->fields[j],block))goto done;
   }
  }
  at+=d->record;
 }
 image[at]=26;
 if(mb.used>f->memo_size){
  mn=mb.used;memo=allocate(mn);if(!memo)goto done;
  for(i=0;i<mn;i++)memo[i]=mb.data[i];
 }
 if(at+1!=n||hrdbf_file_stamp(image,total)||
    hrdbf_open_memo(&hrdbf_maintenance_view,image,n,memo?memo:f->memo_owned,memo?mn:f->memo_size))goto done;
 ok=1;
done:
 if(hrdbf_file_close(g))ok=0;
 if(mb.data)hrdbf_transfer_release(mb.data,mb.cap);
 if(!ok||!added){
  hrdbf_close(&hrdbf_maintenance_view);
  if(image)hrdbf_transfer_release(image,n);
  if(memo)hrdbf_transfer_release(memo,mn);
  return ok;
 }
 if(hrdbf_app_wa.order_count)hrdbf_app_maintenance_rebuild(&hrdbf_maintenance_view);
 hrdbf_close(&hrdbf_maintenance_view);
 if(memo)hrdbf_transfer_memo_publish(f,memo,mn);
 hrdbf_transfer_publish(f,image,n,total);
 if(hrdbf_app_wa.order_count){
  hrdbf_app_maintenance_publish();
  d->recno=total;d->bof=d->eof=0;hrdbf_app_found_flag=0;
  if(hrdbf_app_order_active)hrdbf_app_cursor_replant(total);
 }
 return 1;
}
uint64_t hrdbf_app_append_from(const unsigned char*name,size_t len,unsigned strict){
 uint64_t ok=hrdbf_app_append_from_impl(name,len);
 if(!ok&&strict)hrdbf_app_fail("hbc: APPEND FROM rejected (requires compatible DBF with exclusive destination and maintained indexes)\n");
 return ok;
}

/* V0055B: bounded immutable snapshot of a regular CSV/TXT input.
 * Windows uses the existing raw snapshot helper; Linux uses its existing
 * syscall/allocator/lock primitives without introducing a public File I/O ABI. */
static int hrdbf_csv_source(const char*path,unsigned char**data,size_t*size){
#ifdef _WIN32
 void*h=0;hrdbf_error e=hrdbfw_snapshot(path,data,size,&h,0,0,0);
 if(h&&!CloseHandle(h))e=HRDBF_IO;
 if(e){if(*data)hrdbf_transfer_release(*data,*size);*data=0;*size=0;return 0;}
 return 1;
#else
 long fd,n,r;size_t pos=0;unsigned char extra;uint64_t st[18];int ok=0;
 /* CLOEXEC | NONBLOCK; fstat checks regular file before reading. */
 do{fd=syscall3(2,(long)path,0x80800,0);}while(fd==-4);
 if(fd<0)return 0;
 if(syscall3(5,fd,(long)st,0)<0||(st[3]&0170000)!=0100000)goto done;
 if(syscall3(73,fd,2|4,0)<0)goto done;
 n=syscall3(8,fd,0,2);
 if(n<0||n>HRDBF_MAX_BYTES||syscall3(8,fd,0,0)<0)goto done;
 if(n){
  *data=allocate((size_t)n);if(!*data)goto done;
  *size=(size_t)n;
  while(pos<*size){
   r=syscall3(0,fd,(long)(*data+pos),*size-pos);
   if(r==-4)continue;if(r<=0||(size_t)r>*size-pos)goto done;
   pos+=(size_t)r;
  }
 }
 do{r=syscall3(0,fd,(long)&extra,1);}while(r==-4);
 ok=r==0&&syscall3(8,fd,0,2)==n;
done:
 if(syscall3(3,fd,0,0)<0)ok=0;
 if(!ok){if(*data)hrdbf_transfer_release(*data,*size);*data=0;*size=0;}
 return ok;
#endif
}
/* Each supported DBF descriptor has width <=255. Decode one CSV field
 * without allocating, enforcing a delimiter immediately after quotes.
 * Return 1 for comma, 2 for end of record, 0 for invalid input. */
static int hrdbf_csv_read_field(const unsigned char*p,size_t size,size_t*pos,unsigned char*out,size_t*len){
 size_t at=*pos,n=0;unsigned c;
 if(at<size&&p[at]=='"'){
  int closed=0;at++;
  while(at<size){
   c=p[at++];
   if(c=='"'){
    if(at<size&&p[at]=='"')at++;
    else{closed=1;break;}
   }
   if(n==255||!hrdbf_csv_char_ok(c))return 0;
   out[n++]=(unsigned char)c;
  }
  if(!closed)return 0;
 }else{
  while(at<size&&p[at]!=','&&p[at]!=13&&p[at]!=10){
   c=p[at++];
   if(c=='"'||n==255||!hrdbf_csv_char_ok(c))return 0;
   out[n++]=(unsigned char)c;
  }
 }
 *len=n;
 if(at==size){*pos=at;return 2;}
 c=p[at++];
 if(c==','){*pos=at;return 1;}
 if(c==13){if(at==size||p[at++]!=10)return 0;}
 else if(c!=10)return 0;
 *pos=at;return 2;
}
static int hrdbf_csv_encode(unsigned char*rec,const hrdbf_field*f,unsigned char*field,size_t n){
 size_t i,begin=0;int64_t scaled;uint32_t date=0;unsigned char raw[255];
 if(f->type=='C')return n<=f->width&&hrdbf_write_char(rec,f,field,n)==HRDBF_OK;
 /* Trim literal spaces on scalar fields, preserving C data as supplied. */
 while(begin<n&&field[begin]==' ')begin++;
 while(n>begin&&field[n-1]==' ')n--;
 field+=begin;n-=begin;
 if(f->type=='N'||f->type=='F'){
  if(n>f->width)return 0;
  for(i=0;i<f->width;i++)raw[i]=i<n?field[i]:' ';
  if(hrdbf_number(raw,f,&scaled)||hrdbf_write_number_scaled(rec,f,scaled,f->decimals))return 0;
  /* Existing encoder writes stars on overflow. Reject it, never publish. */
  return rec[f->offset]!='*';
 }
 if(f->type=='D'){
  if(n&&n!=8)return 0;
  for(i=0;i<n;i++){if(field[i]<'0'||field[i]>'9')return 0;date=date*10+field[i]-'0';}
  if(n&&!date)return 0;
  return hrdbf_write_date(rec,f,date)==HRDBF_OK;
 }
 if(f->type=='L'){
  unsigned c=n?cxupper(field[0]):'F';
  if(n>1||(c!='T'&&c!='F'&&c!='?'))return 0;
  return hrdbf_write_logical(rec,f,c=='T')==HRDBF_OK;
 }
 return 0;
}
/* Fixed-width SDF fields have no escape syntax. Do not let embedded
 * newlines shift the next descriptor or consume a partial record. */
static int hrdbf_sdf_read_field(const unsigned char*p,size_t end,size_t*pos,unsigned char*out,size_t width){
 size_t i;
 if(width>end-*pos)return 0;
 for(i=0;i<width;i++){
  unsigned c=p[*pos+i];
  if(!hrdbf_csv_char_ok(c)||c==13||c==10)return 0;
  out[i]=(unsigned char)c;
 }
 *pos+=width;return 1;
}
static int hrdbf_sdf_end_row(const unsigned char*p,size_t end,size_t*pos){
 if(*pos==end)return 1;
 if(p[*pos]==13)(*pos)++;
 if(*pos==end||p[*pos]!=10)return 0;
 (*pos)++;return 1;
}
static uint64_t hrdbf_app_import_text_impl(const unsigned char*name,size_t len,unsigned strict,int sdf,const hrdbf_transfer_options*o){
 hrdbf_file*f=&hrdbf_app_state;hrdbf_area*d=&f->area;
 char path[HRDBF_APP_PATH_MAX];unsigned char*input=0,*image=0;
 size_t size=0,end,pos=0,used,n=0,i,fieldlen;
 uint32_t added=0,total=0;hrdbf_csv_buffer b={0};
 hrdbf_transfer_projection projection;uint64_t source_row=0;
 int ok=0,stop=0;unsigned j,columns;unsigned char field[255];
 if(!hrdbf_transfer_import_allowed(f)||!hrdbf_transfer_options_ok(o)||!hrdbf_transfer_project(o,d,&projection)||!hrdbf_text_path(name,len,strict,path,sdf))return 0;
 columns=hrdbf_transfer_columns(&projection,d);
 if(!hrdbf_csv_source(path,&input,&size))return 0;
 end=size;
 /* No transcoding: reject a leading UTF-8 BOM rather than silently
  * importing it into a character field. Optional DOS EOF is terminal. */
 if(size>=3&&input[0]==0xef&&input[1]==0xbb&&input[2]==0xbf)goto done;
 if(end&&input[end-1]==26)end--;
 if(!end){ok=1;goto done;}
 used=d->header+(size_t)d->count*d->record;
 if(used>f->size||!hrdbf_csv_add(&b,f->owned,used))goto done;
 while(pos<end){
  unsigned char*rec;
  if(added==UINT32_MAX-d->count||!hrdbf_csv_reserve(&b,d->record+1))goto done;
  rec=b.data+b.used;
  for(i=0;i<d->record;i++)rec[i]=' ';
  for(j=0;j<columns;j++){
   const hrdbf_field *fd=&d->fields[hrdbf_transfer_field(&projection,j+1)-1];
   if(sdf){
    fieldlen=fd->width;
    if(!hrdbf_sdf_read_field(input,end,&pos,field,fieldlen))goto done;
   }else{
    int sep=hrdbf_csv_read_field(input,end,&pos,field,&fieldlen);
    if(sep!=(j+1==columns?2:1))goto done;
   }
   if(!hrdbf_csv_encode(rec,fd,field,fieldlen))goto done;
  }
  if(sdf&&!hrdbf_sdf_end_row(input,end,&pos))goto done;
  source_row++;
  /* Validate even unselected rows before publishing. */
  if(o){
   const unsigned char *old_bytes=d->bytes;size_t old_size=d->size;
   uint32_t old_count=d->count;uint64_t old_rec=d->recno;unsigned old_bof=d->bof,old_eof=d->eof;
   int include=!stop;
   if(o->scope==1&&source_row>(uint64_t)o->limit)include=0;
   if(o->scope==2&&source_row!=(uint64_t)o->limit)include=0;
   if(include&&(o->wh||o->pred)){
    /* Predicate can read tentative appended fields from staged bytes.
     * RecNo denotes the candidate destination position. */
    d->bytes=b.data;d->size=b.used+d->record;d->count=old_count+added+1;d->recno=d->count;d->bof=d->eof=0;
    if(!hrdbf_transfer_pred(o->wh,d,d->recno)){stop=1;include=0;}
    if(include&&!hrdbf_transfer_pred(o->pred,d,d->recno))include=0;
    d->bytes=old_bytes;d->size=old_size;d->count=old_count;d->recno=old_rec;d->bof=old_bof;d->eof=old_eof;
   }
   if(!include)continue;
  }
  b.used+=d->record;added++;
 }
 total=d->count+added;
 b.data[b.used++]=26;n=b.used;
 /* Exact-sized image keeps the same ownership contract as DBF import. */
 image=allocate(n);if(!image)goto done;
 for(i=0;i<n;i++)image[i]=b.data[i];
 if(hrdbf_file_stamp(image,total)||hrdbf_open(&hrdbf_maintenance_view,image,n))goto done;
 ok=1;
done:
 hrdbf_close(&hrdbf_maintenance_view);
 if(input)hrdbf_transfer_release(input,size);
 if(b.data)hrdbf_transfer_release(b.data,b.cap);
 if(!ok||!added){if(image)hrdbf_transfer_release(image,n);return ok;}
 return hrdbf_transfer_publish(f,image,n,total);
}
uint64_t hrdbf_app_import_csv(const unsigned char*name,size_t len,unsigned strict){
 uint64_t ok=hrdbf_app_import_text_impl(name,len,strict,0,0);
 if(!ok&&strict)hrdbf_app_fail("hbc: APPEND FROM DELIMITED rejected (requires valid CSV/TXT and supported exclusive unindexed DBF)\n");
 return ok;
}

uint64_t hrdbf_app_import_sdf(const unsigned char*name,size_t len,unsigned strict){
 uint64_t ok=hrdbf_app_import_text_impl(name,len,strict,1,0);
 if(!ok&&strict)hrdbf_app_fail("hbc: APPEND FROM SDF rejected (requires valid SDF/TXT and supported exclusive unindexed DBF)\n");
 return ok;
}

uint64_t hrdbf_app_import_text_scope(const unsigned char*name,size_t len,const hrdbf_transfer_options*o){
 uint64_t ok=o&&hrdbf_app_import_text_impl(name,len,1,(int)o->sdf,o);
 if(!ok)hrdbf_app_fail("hbc: scoped APPEND FROM rejected (invalid fields, scope, input or destination)\n");
 return ok;
}
