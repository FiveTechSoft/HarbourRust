/* V0059 native SORT/TOTAL: produce a new DBF from the current RDD view;
 * the source and its cursor, filters, orders and locks are never modified.
 * Included after hrdbf_transfer.h so the existing profile and transfer
 * allocation helpers are available. */
#define HRDBF_SORT_KEYS 64
typedef struct {unsigned short fld;unsigned char desc,fold;} hrdbf_sort_key;
static int hrdbf_sort_path(const unsigned char *name,size_t len,char *path){
 size_t i,dot=len;
 if(!len||len>=HRDBF_APP_PATH_MAX)return 0;
 for(i=0;i<len;i++){
  unsigned c=name[i];if(!c)return 0;path[i]=(char)c;
  if(c=='/'||c=='\\')dot=len;else if(c=='.')dot=i;
 }
 if(name[len-1]=='/'||name[len-1]=='\\')return 0;
 if(dot==len){if(len+4>=HRDBF_APP_PATH_MAX)return 0;path[len++]='.';path[len++]='d';path[len++]='b';path[len++]='f';}
 else if(len-dot!=4||cxupper(name[dot+1])!='D'||cxupper(name[dot+2])!='B'||cxupper(name[dot+3])!='F')return 0;
 path[len]=0;return 1;
}
static void hrdbf_sort_spaces(const unsigned char *s,size_t n,size_t *p){while(*p<n&&(s[*p]==' '||s[*p]==9))(*p)++;}
static unsigned hrdbf_sort_field(const hrdbf_area *a,const unsigned char *s,size_t n,size_t*p){
 size_t start,end,j,k;
 hrdbf_sort_spaces(s,n,p);start=*p;
 while(*p<n&&((cxupper(s[*p])>='A'&&cxupper(s[*p])<='Z')||(s[*p]>='0'&&s[*p]<='9')||s[*p]=='_'))(*p)++;
 end=*p;if(end==start||end-start>10)return 0;
 for(j=0;j<a->nfields;j++){
  for(k=0;k<end-start;k++)if(cxupper(a->fields[j].name[k])!=cxupper(s[start+k]))break;
  if(k==end-start&&a->fields[j].name[k]==0)return (unsigned)j+1;
 }
 return 0;
}
static int hrdbf_sort_specs(const hrdbf_area*a,const unsigned char*s,size_t n,int total,
 hrdbf_sort_key*keys,unsigned*nk,unsigned short*sums,unsigned*ns){
 size_t p=0;unsigned fld,i;
 *nk=*ns=0;
 for(;;){
  hrdbf_sort_key key;
  fld=hrdbf_sort_field(a,s,n,&p);if(!fld||*nk==HRDBF_SORT_KEYS)return 0;
  for(i=0;i<*nk;i++)if(keys[i].fld==fld)return 0;
  key.fld=(unsigned short)fld;key.desc=key.fold=0;
  hrdbf_sort_spaces(s,n,&p);
  if(!total){
   int have_dir=0;
   while(p<n&&s[p]=='/'){
    unsigned c;p++;if(p==n)return 0;c=cxupper(s[p++]);
    if(c=='A'||c=='D'){if(have_dir)return 0;have_dir=1;key.desc=c=='D';}
    else if(c=='C'){if(key.fold||a->fields[fld-1].type!='C')return 0;key.fold=1;}
    else return 0;
    hrdbf_sort_spaces(s,n,&p);
   }
  }
  keys[(*nk)++]=key;
  if(total){
   /* TOTAL admits a single literal field key with explicit numeric FIELDS. */
   if(p==n||s[p++]!='|')return 0;
   break;
  }
  if(p==n)return 1;
  if(s[p++]!=',')return 0;
 }
 for(;;){
  fld=hrdbf_sort_field(a,s,n,&p);
  if(!fld||*ns==HRDBF_SORT_KEYS||fld==keys[0].fld)return 0;
  if(a->fields[fld-1].type!='N'&&a->fields[fld-1].type!='F')return 0;
  for(i=0;i<*ns;i++)if(sums[i]==fld)return 0;
  sums[(*ns)++]=(unsigned short)fld;
  hrdbf_sort_spaces(s,n,&p);
  if(p==n)return 1;
  if(s[p++]!=',')return 0;
 }
}
static int hrdbf_sort_get(hrdbf_area*a,uint32_t r,unsigned fld,hrdbf_value*v){
 uint64_t saved=a->recno;hrdbf_error e;
 a->recno=r;e=hrdbf_get(a,fld,v);a->recno=saved;return !e;
}
/* Values, not physical bytes, determine the order of numeric, date and
 * logical keys. Strings compare fixed-width bytes, optionally ASCII /C. */
static int hrdbf_sort_compare(hrdbf_area*a,uint32_t x,uint32_t y,const hrdbf_sort_key*keys,unsigned nk,int*ok){
 unsigned j,k;
 for(j=0;j<nk;j++){
  hrdbf_value q,r;int c=0;
  if(!hrdbf_sort_get(a,x,keys[j].fld,&q)||!hrdbf_sort_get(a,y,keys[j].fld,&r)){*ok=0;return 0;}
  if(q.type=='C'){
   for(k=0;k<q.width;k++){
    unsigned u=q.text[k],v=r.text[k];if(keys[j].fold){u=cxupper(u);v=cxupper(v);}
    if(u!=v){c=u<v?-1:1;break;}
   }
  }else if(q.type=='N'||q.type=='F')c=q.scaled<r.scaled?-1:q.scaled>r.scaled;
  else if(q.type=='D')c=q.date<r.date?-1:q.date>r.date;
  else if(q.type=='L')c=q.logical<r.logical?-1:q.logical>r.logical;
  else {*ok=0;return 0;}
  if(c)return keys[j].desc?-c:c;
 }
 return 0;
}
static void hrdbf_sort_copy_row(unsigned char*out,const hrdbf_area*a,uint32_t r){
 const unsigned char*src=a->bytes+a->header+(size_t)(r-1)*a->record;unsigned j;
 /* New transfer records are active; SET DELETED controls inclusion. */
 out[0]=' ';for(j=1;j<a->record;j++)out[j]=src[j];
}
static int hrdbf_total_add(hrdbf_area*a,uint32_t rec,const unsigned short*fields,unsigned ns,int64_t*values){
 unsigned i;
 for(i=0;i<ns;i++){
  hrdbf_value v;int64_t x;
  if(!hrdbf_sort_get(a,rec,fields[i],&v))return 0;
  x=v.scaled;
  if((x>0&&values[i]>INT64_MAX-x)||(x<0&&values[i]<INT64_MIN-x))return 0;
  values[i]+=x;
 }
 return 1;
}
static int hrdbf_total_store(unsigned char*row,const hrdbf_area*a,const unsigned short*fields,unsigned ns,const int64_t*values){
 unsigned i;
 for(i=0;i<ns;i++){
  const hrdbf_field*f=&a->fields[fields[i]-1];
  if(hrdbf_write_number_scaled(row,f,values[i],f->decimals)||row[f->offset]=='*')return 0;
 }
 return 1;
}
static uint64_t hrdbf_sort_total_impl(const unsigned char*name,size_t len,const unsigned char*spec,size_t slen,int total){
 hrdbf_file*f=&hrdbf_app_state;hrdbf_area*a=&f->area;hrdbf_sort_key keys[HRDBF_SORT_KEYS];
 unsigned short sums[HRDBF_SORT_KEYS];unsigned nk,ns,i;size_t pos,visible=0,count,bytes,size,used=0,width;
 uint32_t *rows=0,*scratch=0,*v,*w,groups=0;unsigned char*image=0;
 char path[HRDBF_APP_PATH_MAX];int result=0,ok=1;
#ifdef _WIN32
 WCHAR wide[HRDBF_APP_PATH_MAX];
#endif
 if(hrdbf_callback_mode||hrdbf_app_shared||!hrdbf_transfer_plain_profile(f,1)||hrdbf_app_struct>1)return 0;
 for(i=0;i<HRDBF_NAREAS;i++)if(hrdbf_app_wa.relation_field[i]||hrdbf_wa_tab[i].relation_field[hrdbf_wa_cur])return 0;
 if(!hrdbf_sort_path(name,len,path)||!slen||slen>4096||!hrdbf_sort_specs(a,spec,slen,total,keys,&nk,sums,&ns))return 0;
#ifdef _WIN32
 if(!hrdbfw_path(path,wide))return 0;
#endif
 count=hrdbf_app_view_count();
 if(count>HRDBF_MAX_BYTES/sizeof(uint32_t))return 0;
 bytes=count?count*sizeof(uint32_t):sizeof(uint32_t);
 rows=(uint32_t*)allocate(bytes);if(!rows)return 0;
 for(pos=0;pos<count;pos++)if(hrdbf_app_view_visible(pos))rows[visible++]=(uint32_t)hrdbf_app_view_rec(pos);
 if(visible>(HRDBF_MAX_BYTES-a->header-1)/(size_t)a->record)goto done;
 size=a->header+visible*a->record+1;
 image=allocate(size);if(!image)goto done;
 for(pos=0;pos<a->header;pos++)image[pos]=f->owned[pos];
 image[28]=0;used=a->header;
 if(total){
  uint32_t first=0;int64_t values[HRDBF_SORT_KEYS];
  for(pos=0;pos<visible;pos++){
   uint32_t rec=rows[pos];
   if(!first||hrdbf_sort_compare(a,first,rec,keys,nk,&ok)){
    if(!ok)goto done;
    if(first){
     if(!hrdbf_total_store(image+used,a,sums,ns,values))goto done;
     used+=a->record;groups++;
    }
    first=rec;hrdbf_sort_copy_row(image+used,a,rec);
    for(i=0;i<ns;i++)values[i]=0;
   }
   if(!ok||!hrdbf_total_add(a,rec,sums,ns,values))goto done;
  }
  if(first){
   if(!hrdbf_total_store(image+used,a,sums,ns,values))goto done;
   used+=a->record;groups++;
  }
 }else{
  /* Stable iterative merge sort preserves the current view order at ties,
   * O(n log n) comparisons and two arrays of 32-bit record numbers. */
  if(visible>1){
   scratch=(uint32_t*)allocate(bytes);if(!scratch)goto done;
  }
  v=rows;w=scratch;
  for(width=1;width<visible;width*=2){
   size_t b;
   for(b=0;b<visible;b+=2*width){
    size_t l=b,r=b+width,end=b+2*width,k=b,mid=r;
    if(r>visible)r=mid=visible;if(end>visible)end=visible;
    while(k<end){
     if(r==end||(l<mid&&hrdbf_sort_compare(a,v[l],v[r],keys,nk,&ok)<=0))w[k++]=v[l++];
     else w[k++]=v[r++];
     if(!ok)goto done;
    }
   }
   {uint32_t*t=v;v=w;w=t;}
  }
  for(pos=0;pos<visible;pos++){
   hrdbf_sort_copy_row(image+used,a,v[pos]);used+=a->record;
  }
  groups=(uint32_t)visible;
 }
 image[used++]=26;
 if(hrdbf_file_stamp(image,groups)||hrdbf_open(&hrdbf_maintenance_view,image,used))goto done;
 hrdbf_close(&hrdbf_maintenance_view);
#ifdef _WIN32
 result=hrdbfw_create_new(wide,image,(DWORD)used);
#else
 result=hrdbf_app_create_new(path,image,used);
#endif
done:
 if(image)hrdbf_transfer_release(image,size);
 if(scratch)hrdbf_transfer_release((unsigned char*)scratch,bytes);
 hrdbf_transfer_release((unsigned char*)rows,bytes);
 if(result<0)hrdbf_app_write("hbc: SORT/TOTAL failed; incomplete new path could not be removed\n");
 return result==1;
}
uint64_t hrdbf_app_sort_to(const unsigned char*name,size_t len,const unsigned char*spec,size_t slen,unsigned strict){
 uint64_t ok=hrdbf_sort_total_impl(name,len,spec,slen,0);
 if(!ok&&strict)hrdbf_app_fail("hbc: SORT TO rejected (supported exclusive DBF view, field keys and new DBF path required)\n");
 return ok;
}
uint64_t hrdbf_app_total_to(const unsigned char*name,size_t len,const unsigned char*spec,size_t slen,unsigned strict){
 uint64_t ok=hrdbf_sort_total_impl(name,len,spec,slen,1);
 if(!ok&&strict)hrdbf_app_fail("hbc: TOTAL TO rejected (supported exclusive DBF view, key and numeric FIELDS, non-overflowing sum and new DBF path required)\n");
 return ok;
}
