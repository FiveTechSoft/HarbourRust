/* Own MIT. See hrntx.h. All disk reads are bounded little-endian accesses. */
#include "hrntx.h"
static uint16_t nx16(const unsigned char*p){return (uint16_t)(p[0]|((uint16_t)p[1]<<8));}
static uint32_t nx32(const unsigned char*p){return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
static int nxcmp(const unsigned char*a,const unsigned char*b,size_t n){size_t i;for(i=0;i<n;i++)if(a[i]!=b[i])return a[i]<b[i]?-1:1;return 0;}
static unsigned char nxupper(unsigned char c){return c>='a'&&c<='z'?c-32:c;}
static int nxmark(unsigned char*b,uint32_t n){unsigned char m=(unsigned char)(1u<<(n%8));if(b[n/8]&m)return 0;b[n/8]|=m;return 1;}
typedef struct {
 hrntx_index *out;const hrdbf_area*dbf;
 unsigned char *pages,*records;
 uint16_t max,item;uint32_t used;int leaf_depth;
 int tstype; /* TYPES-8: key field is '@'/'T'; verify compares encoded keys */
 int desc;   /* TYPES-9: -1 undetected (no differing keys yet), 0 asc, 1 desc */
} nxwalk;
/* TYPES-8: timestamp index keys. An oracle-written .ntx over a '@'/'T'
 * field carries the key as 17 ASCII bytes "YYYYMMDDhhmmssfff"; an all-zero
 * field keys as seventeen '0' bytes (byte dump of an oracle index, t8
 * probes). Own civil-from-days conversion: the blob links no hbc date
 * helper, so the days algorithm mirrors the header-flush conversion. */
static void hrntx_ts_key(uint32_t j,uint32_t msec,unsigned char*dst){
 uint64_t z,era,doe,yoe,y,doy,mp,d,m;uint32_t hh,mm,ss,ff,i;
 if(!j&&!msec){for(i=0;i<17;i++)dst[i]='0';return;}
 z=(uint64_t)j-2440588+719468;era=z/146097;doe=z-era*146097;
 yoe=(doe-doe/1460+doe/36524-doe/146096)/365;
 y=yoe+era*400;doy=doe-(365*yoe+yoe/4-yoe/100);
 mp=(5*doy+2)/153;d=doy-(153*mp+2)/5+1;m=mp<10?mp+3:mp-9;if(m<=2)y++;
 ff=msec%1000;msec/=1000;ss=msec%60;msec/=60;mm=msec%60;hh=msec/60;
 dst[0]=(unsigned char)('0'+(unsigned)(y/1000)%10);
 dst[1]=(unsigned char)('0'+(unsigned)(y/100)%10);
 dst[2]=(unsigned char)('0'+(unsigned)(y/10)%10);
 dst[3]=(unsigned char)('0'+(unsigned)y%10);
 dst[4]=(unsigned char)('0'+(unsigned)(m/10));dst[5]=(unsigned char)('0'+(unsigned)(m%10));
 dst[6]=(unsigned char)('0'+(unsigned)(d/10));dst[7]=(unsigned char)('0'+(unsigned)(d%10));
 dst[8]=(unsigned char)('0'+hh/10);dst[9]=(unsigned char)('0'+hh%10);
 dst[10]=(unsigned char)('0'+mm/10);dst[11]=(unsigned char)('0'+mm%10);
 dst[12]=(unsigned char)('0'+ss/10);dst[13]=(unsigned char)('0'+ss%10);
 dst[14]=(unsigned char)('0'+ff/100);dst[15]=(unsigned char)('0'+ff/10%10);dst[16]=(unsigned char)('0'+ff%10);
}
static hrntx_error nxvisit(nxwalk*w,uint32_t page,unsigned depth){
 const unsigned char*b=w->out->bytes,*p;uint16_t n,i,off,j,other;uint32_t child,rec,key;hrntx_error e;
 if(depth>63||!page||page%1024||page>w->out->size-1024||!nxmark(w->pages,page/1024))return HRNTX_FORMAT;
 p=b+page;n=nx16(p);if(n>w->max||(!n&&depth))return HRNTX_FORMAT;
 /* Offset slots cannot point into their table or overlap. Check all n+1
  * full slots, including the sentinel child slot. No in-place assumptions. */
 for(i=0;i<=n;i++){
  off=nx16(p+2+2*i);
  if(off<2+2*(w->max+1)||(size_t)off+w->item>1024)return HRNTX_FORMAT;
  for(j=0;j<i;j++){other=nx16(p+2+2*j);if(off<other+w->item&&other<off+w->item)return HRNTX_FORMAT;}
 }
 child=nx32(p+nx16(p+2));
 if(!child){if(w->leaf_depth<0)w->leaf_depth=(int)depth;else if(w->leaf_depth!=(int)depth)return HRNTX_FORMAT;}
 for(i=0;i<=n;i++){
  off=nx16(p+2+2*i);
  if((nx32(p+off)!=0)!=(child!=0))return HRNTX_FORMAT;
  if(child){e=nxvisit(w,nx32(p+off),depth+1);if(e)return e;}
  if(i==n)break;
  rec=nx32(p+off+4);key=page+off+8;
  if(!rec||rec>w->dbf->count||w->used>=w->dbf->count||!nxmark(w->records,rec-1))return HRNTX_MISMATCH;
  {const unsigned char*fb=w->dbf->bytes+w->dbf->header+(size_t)(rec-1)*w->dbf->record+w->dbf->fields[w->out->field].offset;
   if(w->tstype){unsigned char ek[17];hrntx_ts_key(nx32(fb),nx32(fb+4),ek);
    if(nxcmp(b+key,ek,17))return HRNTX_MISMATCH;}
   else if(nxcmp(b+key,fb,w->out->width))return HRNTX_MISMATCH;}
  if(w->used){hrntx_entry prev=w->out->entries[w->used-1];int c=nxcmp(b+prev.key_offset,b+key,w->out->width);
   /* TYPES-9: the first differing key pair fixes the direction (an oracle
    * descending NTX carries no header flag); every later pair must follow
    * it. Ties keep recno ascending in both directions (oracle dumps). */
   if(w->desc<0&&c)w->desc=c>0;
   if(w->desc>0){if(c<0||(c==0&&prev.recno>=rec))return HRNTX_FORMAT;}
   else if(c>0||(c==0&&prev.recno>=rec))return HRNTX_FORMAT;}
  w->out->entries[w->used].recno=rec;w->out->entries[w->used].key_offset=key;w->used++;
 }
 return HRNTX_OK;
}
void hrntx_close(hrntx_index*x){x->bytes=0;x->size=0;x->entries=0;x->count=0;x->width=0;x->field=0;x->desc=0;}
hrntx_error hrntx_open(hrntx_index*x,const unsigned char*b,size_t size,const hrdbf_area*d,hrntx_entry*entries,size_t cap,unsigned char*scratch,size_t scratch_size){
 uint16_t width,max,field;size_t i,j,len,np,nr;nxwalk w;hrntx_error e;
 hrntx_close(x);
 if(!b||size<2048||size>HRNTX_MAX_BYTES||size%1024||!d||!d->open)return HRNTX_FORMAT;
 /* Only standard ascending, nonunique, unconditional, noncustom NTX.
  * Reject every nonzero extension flag rather than assume its semantics. */
 if(nx16(b)!=6||nx16(b+16)!=0)return HRNTX_SUBSET;
 /* TYPES-9: header word 280 is the written descending flag (oracle dump:
  * 1 in descending files, 0 in ascending ones). The oracle admits both and
  * DETECTS the walk direction from the entry order regardless of the flag
  * (flipped-flag probe t9-fl), so the reader admits both and nxvisit fixes
  * the direction from the first differing key pair. */
 if(nx16(b+280)>1)return HRNTX_SUBSET;
 for(i=278;i<1024;i++)if(i!=280&&i!=281&&(i<538||i>=550)&&b[i])return HRNTX_SUBSET;
 width=nx16(b+14);max=nx16(b+18);
 if(!width||width>255||nx16(b+12)!=width+8||!max||max>510||nx16(b+20)!=max/2||(size_t)2+2*(max+1)+(size_t)(max+1)*(width+8)>1024)return HRNTX_FORMAT;
 for(len=0;len<256&&b[22+len];len++);if(!len||len==256)return HRNTX_SUBSET;
 field=d->nfields;
 for(i=0;i<d->nfields;i++){
  for(j=0;j<len&&j<11&&d->fields[i].name[j]&&nxupper(d->fields[i].name[j])==nxupper(b[22+j]);j++);
  if(j==len&&(j==11||!d->fields[i].name[j])){field=(uint16_t)i;break;}
 }
 if(field==d->nfields)return HRNTX_SUBSET;
 if(d->fields[field].type=='@'||d->fields[field].type=='T'){
  /* TYPES-8: a timestamp field admits a 17-byte key ("YYYYMMDDhhmmssfff",
   * oracle .ntx dump); the verify pass encodes each record before
   * comparing. */
  if(width!=17)return HRNTX_SUBSET;
  w.tstype=1;
 }else if(d->fields[field].type=='D'){
  /* TYPES-10: a date field admits its 8 raw bytes ("YYYYMMDD", a blank
   * field keys as eight spaces, oracle k4 dump) as the index key; the
   * verify pass compares the record bytes like a character field. */
  if(width!=8)return HRNTX_SUBSET;
  w.tstype=0;
 }else{
  if(d->fields[field].type!='C'||d->fields[field].width!=width)return HRNTX_SUBSET;
  w.tstype=0;
 }
 if(cap<d->count||(!entries&&d->count))return HRNTX_SPACE;
 np=(size/1024+7)/8;nr=((size_t)d->count+7)/8;
 if(!scratch||scratch_size<np+nr)return HRNTX_SPACE;
 for(i=0;i<np+nr;i++)scratch[i]=0;
 x->bytes=b;x->size=size;x->entries=entries;x->width=width;x->field=field;
 w.out=x;w.dbf=d;w.pages=scratch;w.records=scratch+np;w.max=max;w.item=width+8;w.used=0;w.leaf_depth=-1;w.desc=-1;
 e=nxvisit(&w,nx32(b+4),0);
 if(!e&&w.used!=d->count)e=HRNTX_MISMATCH;
 if(e){hrntx_close(x);return e;}x->count=w.used;x->desc=w.desc>0;return HRNTX_OK;
}
uint32_t hrntx_seek(const hrntx_index*x,const unsigned char*q,size_t n,int soft,int last,int*found){
 uint32_t lo=0,hi=x->count,first,after;int c;
 *found=0;if(n>x->width)n=x->width;
 if(x->desc>0){
  /* TYPES-9: descending walk. The exact hit is the FIRST of the run in
   * walk order (oracle d2), findLast the last; a soft miss lands on the
   * first entry at or below the key in walk order (d1/d2/d5), and
   * findLast reverses the miss direction (d5: the entry above). */
  while(lo<hi){uint32_t mid=lo+(hi-lo)/2;c=nxcmp(x->bytes+x->entries[mid].key_offset,q,n);if(c>0)lo=mid+1;else hi=mid;}
  first=lo;
  if(first<x->count&&!nxcmp(x->bytes+x->entries[first].key_offset,q,n)){
   *found=1;if(!last)return first;
   hi=x->count;while(lo<hi){uint32_t mid=lo+(hi-lo)/2;c=nxcmp(x->bytes+x->entries[mid].key_offset,q,n);if(c>=0)lo=mid+1;else hi=mid;}return lo-1;
  }
  if(!soft)return x->count;
  if(last)return first?first-1:x->count;
  return first;
 }
 while(lo<hi){uint32_t mid=lo+(hi-lo)/2;c=nxcmp(x->bytes+x->entries[mid].key_offset,q,n);if(c<0)lo=mid+1;else hi=mid;}
 first=lo;
 if(first<x->count&&!nxcmp(x->bytes+x->entries[first].key_offset,q,n)){
  *found=1;if(!last)return first;
  hi=x->count;while(lo<hi){uint32_t mid=lo+(hi-lo)/2;c=nxcmp(x->bytes+x->entries[mid].key_offset,q,n);if(c<=0)lo=mid+1;else hi=mid;}after=lo;return after-1;
 }
 if(!soft)return x->count;
 /* findLast reverses the miss direction in Harbour's NTX oracle. */
 if(last)return first?first-1:x->count;
 return first;
}

/* D7: emit a fresh NTX image. Page shape is the reader's: n at +0, n+1
 * uint16 offset slots at +2, entries of width+8 bytes ({child,rec,key})
 * from 2+2*(max+1). Ground truth from oracle-written trees (single leaf
 * fixture and a 200-record interior tree, dumped 2026-11-24): every
 * (rec,key) entry appears EXACTLY ONCE in the tree - interior slots
 * carry real entries between their child leaves (slot s: child = leaf
 * s, entry = the first entry of leaf s+1), the last slot is the
 * rightmost child with a zero-filled rec/key sentinel, and leaf pages
 * end with a zero-filled sentinel slot too. Layout emitted here: header
 * page (copy of in, root pointer rewritten), then the leaves, then the
 * interior page after them (the oracle also stores the root last).
 * Bounded subset: one interior level, so the leaf count must fit one
 * interior page (count <= max*max); chunking is max-sized leaves with
 * the remainder in the last leaf. */
typedef struct {uint32_t recno;const unsigned char*key;} nxsortitem;
static int nxentry_lt(const nxsortitem*a,const nxsortitem*b,uint16_t width){
 int c=nxcmp(a->key,b->key,width);
 if(c)return c<0;
 return a->recno<b->recno;
}
/* TYPES-9: descending order sorts by key descending; ties keep recno
 * ascending, matching the oracle's descending dumps. */
static int nxentry_lt_desc(const nxsortitem*a,const nxsortitem*b,uint16_t width){
 int c=nxcmp(a->key,b->key,width);
 if(c)return c>0;
 return a->recno<b->recno;
}
static void nxput8(unsigned char*p,uint32_t v){p[0]=(unsigned char)v;p[1]=(unsigned char)(v>>8);p[2]=(unsigned char)(v>>16);p[3]=(unsigned char)(v>>24);}
static void nxput16(unsigned char*p,uint16_t v){p[0]=(unsigned char)v;p[1]=(unsigned char)(v>>8);}
static void nxputslot(unsigned char*page,size_t slot,size_t base,size_t item,
                      uint32_t child,uint32_t rec,const unsigned char*key,uint16_t width){
 size_t off=base+slot*item;unsigned i;
 nxput16(page+2+2*slot,(uint16_t)off);
 nxput8(page+off,child);
 nxput8(page+off+4,rec);
 for(i=0;i<width;i++)page[off+8+i]=key?key[i]:0;
}
size_t hrntx_build(unsigned char*img,const unsigned char*in,const hrntx_index*shape,
                   const hrdbf_area*d,void*sort,size_t sortbytes,unsigned char*tskeys){
 uint16_t max,width=shape->width,field=shape->field;
 size_t base,item=(size_t)width+8,n=d->count,m,i,j,root;
 nxsortitem*s;int ts;
 if(!img||!in||!d->open||!width||!sort||sortbytes<16*n)return 0;
 ts=d->fields[field].type=='@'||d->fields[field].type=='T';
 if(ts&&!tskeys)return 0; /* timestamp keys need count*17 encode bytes */
 max=nx16(in+18);
 base=2+2*(size_t)(max+1);
 if(!max||(size_t)base+(size_t)max*item>1024)return 0;
 if(n>max&&(size_t)max*max<n)return 0; /* bounded two-level subset */
 (void)sort;
 s=(nxsortitem*)sort;
 for(i=0;i<n;i++){
  const unsigned char*fb=d->bytes+d->header+i*(size_t)d->record+d->fields[field].offset;
  s[i].recno=(uint32_t)(i+1);
  if(ts){hrntx_ts_key(nx32(fb),nx32(fb+4),tskeys+i*17);s[i].key=tskeys+i*17;}
  else s[i].key=fb;
 }
 for(i=1;i<n;i++){nxsortitem e=s[i];j=i;
  if(shape->desc)while(j&&nxentry_lt_desc(&e,&s[j-1],width)){s[j]=s[j-1];j--;}
  else while(j&&nxentry_lt(&e,&s[j-1],width)){s[j]=s[j-1];j--;}
  s[j]=e;
 }
 /* Partition measured from the oracle's 200-record tree: leaf i starts at
  * i*(max+1) and holds up to max entries; the entry right after leaf i is
  * the INTERIOR separator of slot i (it lives only in the interior page);
  * the last interior slot is the rightmost child with a zero-filled
  * entry. m = ceil((n+1)/(max+1)). */
 m=n?(size_t)((n+1+max)/(max+1)):1;
 if(m>max)return 0; /* bounded two-level subset */
 if(m>1&&shape->desc)return 0; /* TYPES-9: multi-page descending rebuild unmeasured */
 for(i=0;i<1024;i++)img[i]=in[i];
 for(i=0;i<m;i++){
  unsigned char*p=img+1024*(1+i);
  size_t a=i*(max+1),b=i==m-1?n:a+max,k=b-a;
  if(k>max)return 0;
  nxput16(p,(uint16_t)k);
  for(j=0;j<k;j++)nxputslot(p,j,base,item,0,s[a+j].recno,s[a+j].key,width);
  nxputslot(p,k,base,item,0,0,0,width); /* zero-filled sentinel */
 }
 if(m>1){
  unsigned char*p=img+1024*(1+m); /* interior page after the leaves */
  root=1024*(1+m);
  nxput16(p,(uint16_t)(m-1));
  for(i=0;i<m;i++){
   if(i+1<m){size_t sep=i*(max+1)+max;if(sep>=n)return 0;
    nxputslot(p,i,base,item,(uint32_t)(1024*(1+i)),s[sep].recno,s[sep].key,width);}
   else nxputslot(p,i,base,item,(uint32_t)(1024*(1+i)),0,0,width);
  }
 }else root=1024;
 nxput8(img+4,(uint32_t)root);
 return 1024*(size_t)(m+(m>1?2:1));
}
