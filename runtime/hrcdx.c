/* Own MIT experimental CDX codec. No external implementation source used. */
#include "hrcdx.h"
static uint16_t cx16(const unsigned char*p){return (uint16_t)(p[0]|((uint16_t)p[1]<<8));}
static uint32_t cx32(const unsigned char*p){return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
static uint32_t cxbe(const unsigned char*p){return ((uint32_t)p[0]<<24)|((uint32_t)p[1]<<16)|((uint32_t)p[2]<<8)|p[3];}
static int cxcmp(const unsigned char*a,const unsigned char*b,size_t n){size_t i;for(i=0;i<n;i++)if(a[i]!=b[i])return a[i]<b[i]?-1:1;return 0;}
static unsigned char cxupper(unsigned char c){return c>='a'&&c<='z'?c-32:c;}
static int cxmark(unsigned char*b,uint32_t n){unsigned char m=(unsigned char)(1u<<(n%8));if(b[n/8]&m)return 0;b[n/8]|=m;return 1;}
static int cxpage(uint32_t p,size_t size){return p>=1024&&p%512==0&&p<=size-512;}
typedef struct {uint16_t n,free;unsigned rb,db,tb,bytes;uint32_t mask;unsigned dm,tm;} cxleaf;
static hrntx_error cxleaf_header(const unsigned char*p,unsigned width,cxleaf*l){
 l->n=cx16(p+2);l->free=cx16(p+12);l->mask=cx32(p+14);l->dm=p[18];l->tm=p[19];l->rb=p[20];l->db=p[21];l->tb=p[22];l->bytes=p[23];
 if(!l->rb||l->rb>32||!l->db||l->db>8||!l->tb||l->tb>8||!l->bytes||l->bytes>6||l->rb+l->db+l->tb!=8*l->bytes)return HRNTX_FORMAT;
 if(l->mask!=(uint32_t)((UINT64_C(1)<<l->rb)-1)||l->dm!=((1u<<l->db)-1)||l->tm!=((1u<<l->tb)-1)||l->dm<width||l->tm<width)return HRNTX_FORMAT;
 if(l->n>(512-24)/l->bytes||l->free>488)return HRNTX_FORMAT;return HRNTX_OK;
}
static hrntx_error cxkey(const unsigned char*p,const cxleaf*l,unsigned i,unsigned width,unsigned char*key,size_t*end,uint32_t*rec){
 uint64_t v=0;unsigned j,dup,trail,n;for(j=0;j<l->bytes;j++)v|=(uint64_t)p[24+i*l->bytes+j]<<(8*j);
 *rec=(uint32_t)v&l->mask;dup=(unsigned)(v>>l->rb)&l->dm;trail=(unsigned)(v>>(l->rb+l->db))&l->tm;
 if((!i&&dup)||dup+trail>width)return HRNTX_FORMAT;n=width-dup-trail;
 if(*end<n||*end-n<24+(size_t)l->n*l->bytes)return HRNTX_FORMAT;*end-=n;
 for(j=0;j<n;j++)key[dup+j]=p[*end+j];for(j=width-trail;j<width;j++)key[j]=' ';return HRNTX_OK;
}
/* CDX typed key encoder. Ordered IEEE double: big endian after sign
 * normalization. Character UPPER is restricted to ASCII case folding. */
static void cxordered(double v,unsigned char*out){
 union{double d;uint64_t u;} b;unsigned i;b.d=v==0.0?0.0:v;
 b.u=(b.u>>63)?~b.u:(b.u^UINT64_C(0x8000000000000000));
 for(i=0;i<8;i++)out[i]=(unsigned char)(b.u>>(56-i*8));
}
static uint32_t cxjulian(uint32_t ymd){
 int64_t y=ymd/10000,m=ymd/100%100,d=ymd%100,a;
 if(!ymd)return 0;a=(14-m)/12;y+=4800-a;m+=12*a-3;
 return (uint32_t)(d+(153*m+2)/5+365*y+y/4-y/100+y/400-32045);
}
static void cxencode(const hrntx_index*x,const hrdbf_area*d,uint32_t rec,unsigned char*out){
 const hrdbf_field*f=&d->fields[x->field];const unsigned char*p=d->bytes+d->header+(size_t)(rec-1)*d->record+f->offset;unsigned i;
 if(x->key_kind==8){hrntx_key_encode(x,d,rec,out);return;}
 if(x->key_kind==2){double v=0.0,scale=1.0;int neg=0,frac=0;
  for(i=0;i<f->width;i++){unsigned c=p[i];if(c=='-')neg=1;else if(c=='.')frac=1;else if(c>='0'&&c<='9'){v=v*10.0+(c-'0');if(frac)scale*=10.0;}}
  cxordered((neg?-v:v)/scale,out);return;
 }
 if(x->key_kind==3){uint32_t date=0;for(i=0;i<8;i++)if(p[i]>='0'&&p[i]<='9')date=date*10+p[i]-'0';cxordered((double)cxjulian(date),out);return;}
 for(i=0;i<x->width;i++)out[i]=p[i];
}
static int cxshape(hrntx_index*x,const hrdbf_area*d,const unsigned char*p,size_t len){
 unsigned f=hrntx_find_field(d,p,len);
 x->key_len=x->key_parts=0;x->key_text=0;x->key_kind=0;
 if(f>=d->nfields)return hrntx_key_compile(x,d,p,len,240);
 x->field=(uint16_t)f;
 if(d->fields[f].type=='C'){x->width=d->fields[f].width;return x->width&&x->width<=240;}
 if(d->fields[f].type=='N'&&d->fields[f].width<=16){x->key_kind=2;x->width=8;return 1;}
 if(d->fields[f].type=='D'){x->key_kind=3;x->width=8;return 1;}
 return 0;
}
typedef struct {
 const unsigned char*b;size_t size;const hrdbf_area*d;hrntx_index*x;
 unsigned char*pages,*records,*keys;uint32_t used;
 int leaf_depth;uint32_t prev[64],right[64];
} cxwalk;
static hrntx_error cxvisit(cxwalk*w,uint32_t page,unsigned depth){
 const unsigned char*p;unsigned flags,n,i;uint32_t left,right,rec,offset,before;unsigned char key[255],expected[255];size_t end=512;hrntx_error e;cxleaf l;
 if(depth>=64||!cxpage(page,w->size)||!cxmark(w->pages,page/512))return HRNTX_FORMAT;
 p=w->b+page;flags=cx16(p);n=cx16(p+2);if(flags!=(depth?0u:1u)&&flags!=(depth?2u:3u))return HRNTX_FORMAT;
 left=cx32(p+4);right=cx32(p+8);
 if(left!=(w->prev[depth]?w->prev[depth]:UINT32_MAX)||(w->prev[depth]&&w->right[depth]!=page))return HRNTX_FORMAT;
 if(right!=UINT32_MAX&&!cxpage(right,w->size))return HRNTX_FORMAT;
 w->prev[depth]=page;w->right[depth]=right;
 if(flags&2){
  if(w->leaf_depth<0)w->leaf_depth=(int)depth;else if(w->leaf_depth!=(int)depth)return HRNTX_FORMAT;
  e=cxleaf_header(p,w->x->width,&l);if(e)return e;
  for(i=0;i<n;i++){
   e=cxkey(p,&l,i,w->x->width,key,&end,&rec);if(e)return e;
   if(!rec||rec>w->d->count||w->used>=w->d->count||!cxmark(w->records,rec-1)||hrntx_filter_match(w->x,w->d,rec)!=1)return HRNTX_MISMATCH;
   offset=w->d->header+(rec-1)*(uint32_t)w->d->record+w->d->fields[w->x->field].offset;
   cxencode(w->x,w->d,rec,expected);
   if(cxcmp(key,expected,w->x->width))return HRNTX_MISMATCH;
   if(w->keys){unsigned j;offset=w->used*w->x->width;for(j=0;j<w->x->width;j++)w->keys[offset+j]=key[j];}
   if(w->used){hrntx_entry a=w->x->entries[w->used-1];int c=cxcmp(w->x->bytes+a.key_offset,key,w->x->width);if(c>0||(c==0&&(w->x->unique||a.recno>=rec)))return HRNTX_FORMAT;}
   w->x->entries[w->used].recno=rec;w->x->entries[w->used].key_offset=offset;w->used++;
  }
  if(end-(24+(size_t)n*l.bytes)!=l.free)return HRNTX_FORMAT;
 }else{
  if(!n||n>(512u-12)/(w->x->width+8))return HRNTX_FORMAT;
  for(i=0;i<n;i++){
   unsigned pos=12+i*(w->x->width+8);uint32_t child=cxbe(p+pos+w->x->width+4);before=w->used;
   e=cxvisit(w,child,depth+1);if(e)return e;
   if(w->used==before)return HRNTX_FORMAT;
   {hrntx_entry last=w->x->entries[w->used-1];if(last.recno!=cxbe(p+pos+w->x->width)||cxcmp(p+pos,w->x->bytes+last.key_offset,w->x->width))return HRNTX_FORMAT;}
  }
 }
 return HRNTX_OK;
}
static hrntx_error cxheader(const unsigned char*b,unsigned options,int directory,int legacy){
 unsigned i;if((directory?b[14]:(b[14]&~13u))!=options||b[15]!=1||cx16(b+502)>(directory?0u:1u))return HRNTX_SUBSET;
 /* The Harbour 3.0 fixture uses fixed 1024/512-byte headers/pages with
  * zero size fields and no directory marker. The measured newer format
  * declares those sizes and RCHB in the directory. Require the same
  * profile in both headers; retain all tree/data and reserved-byte checks. */
 if(legacy){
  if(cx16(b+16)||cx16(b+18))return HRNTX_SUBSET;
 }else if(cx16(b+16)!=1024||cx16(b+18)!=512)return HRNTX_SUBSET;
 for(i=20;i<502;i++)if(b[i]&&!(directory&&!legacy&&i<24))return HRNTX_SUBSET;
 if(directory&&!legacy&&(b[20]!='R'||b[21]!='C'||b[22]!='H'||b[23]!='B'))return HRNTX_SUBSET;
 if((!(b[14]&8)&&cx16(b+506)!=1)||cx16(b+504)!=cx16(b+510)||cx16(b+508))return HRNTX_SUBSET;
 return HRNTX_OK;
}
/* The bounded directory fits in one leaf. Reject unknown layouts and
 * duplicate names or overlapping header pages before exposing any order. */
unsigned hrcdx_directory(const unsigned char*b,size_t size,hrcdx_tag*tags){
 uint32_t dir,header;unsigned n,i,j;size_t end=512;cxleaf l;unsigned char key[255];int legacy;
 if(!b||size<2048||size>HRNTX_MAX_BYTES||size%512)return 0;
 legacy=cx16(b+16)==0&&cx16(b+18)==0;
 if(cxheader(b,0xe0,1,legacy)||cx16(b+12)!=10||cx16(b+510)!=1||b[512])return 0;
 dir=cx32(b);if(!cxpage(dir,size)||cx16(b+dir)!=3)return 0;
 n=cx16(b+dir+2);
 if(!n||n>HRCDX_MAX_TAGS||cx32(b+dir+4)!=UINT32_MAX||cx32(b+dir+8)!=UINT32_MAX)return 0;
 if(cxleaf_header(b+dir,10,&l))return 0;
 for(i=0;i<n;i++){
  if(cxkey(b+dir,&l,i,10,key,&end,&header)||!cxpage(header,size)||header>size-1024||header==dir||header+512==dir)return 0;
  if(key[0]==' '||(i&&cxcmp(tags[i-1].name,key,10)>=0))return 0;
  for(j=0;j<10;j++){
   if(key[j]!=' '&&(key[j]<'A'||key[j]>'Z')&&(key[j]<'0'||key[j]>'9')&&key[j]!='_')return 0;
   tags[i].name[j]=key[j];
  }
  for(j=0;j<i;j++)if(tags[j].header==header||tags[j].header+512==header||header+512==tags[j].header)return 0;
  tags[i].header=header;
 }
 if(end-(24+n*l.bytes)!=l.free)return 0;
 return n;
}
hrntx_error hrcdx_open_tag(hrntx_index*x,const unsigned char*b,size_t size,const hrdbf_area*d,hrntx_entry*entries,size_t cap,unsigned char*scratch,size_t scratch_size,unsigned ord){
 uint32_t dir,header;size_t np,nr,len,i;unsigned n;int legacy;hrntx_error e;cxwalk w;hrcdx_tag tags[HRCDX_MAX_TAGS];
 hrntx_close(x);
 if(!d||!d->open)return HRNTX_FORMAT;
 n=hrcdx_directory(b,size,tags);if(!n||ord>=n)return HRNTX_SUBSET;
 legacy=cx16(b+16)==0&&cx16(b+18)==0;
 dir=cx32(b);header=tags[ord].header;
 e=cxheader(b+header,0x60,0,legacy);if(e)return e;
 len=cx16(b+header+510);if(len<2||len>256||b[header+512+len-1])return HRNTX_SUBSET;
 {size_t fl=cx16(b+header+506);x->unique=(b[header+14]&1)!=0; x->custom=(b[header+14]&4)!=0;
  if(x->custom&&(x->unique||(b[header+14]&8)))return HRNTX_SUBSET;
  if(!fl||len+fl>512||b[header+512+len+fl-1])return HRNTX_SUBSET;
  if(b[header+14]&8){if(fl<2||!hrntx_filter_compile(x,d,b+header+512+len,fl-1))return HRNTX_SUBSET;}
  else if(fl!=1)return HRNTX_SUBSET;
 }
 for(i=0;i<len-1;i++)if(!b[header+512+i])return HRNTX_SUBSET;
 if(!cxshape(x,d,b+header+512,len-1)||x->width!=cx16(b+header+12))return HRNTX_SUBSET;
 if(cap<d->count||(!entries&&d->count))return HRNTX_SPACE;
 np=(size/512+7)/8;nr=((size_t)d->count+7)/8;if(!scratch||scratch_size<np+nr||(x->key_kind&&scratch_size-np-nr<(size_t)d->count*x->width))return HRNTX_SPACE;
 for(i=0;i<np+nr;i++)scratch[i]=0;
 cxmark(scratch,0);cxmark(scratch,1);cxmark(scratch,dir/512);for(i=0;i<n;i++){cxmark(scratch,tags[i].header/512);cxmark(scratch,tags[i].header/512+1);}
 x->bytes=x->key_kind?scratch+np+nr:d->bytes;x->size=x->key_kind?(size_t)d->count*x->width:d->size;x->entries=entries;x->count=0;
 w.b=b;w.size=size;w.d=d;w.x=x;w.pages=scratch;w.records=scratch+np;w.keys=x->key_kind?scratch+np+nr:0;w.used=0;w.leaf_depth=-1;
 for(i=0;i<64;i++)w.prev[i]=w.right[i]=0;
 e=cxvisit(&w,cx32(b+header),0);
 /* Every qualifying record must be present, or for UNIQUE its key
  * must have a representative. Never silently accept a missing key. */
 for(i=1;!x->custom&&!e&&i<=d->count;i++){
  int eligible=hrntx_filter_match(x,d,(uint32_t)i);if(eligible<0){e=HRNTX_MISMATCH;break;}
  if(eligible&&!(w.records[(i-1)/8]&(1u<<((i-1)%8)))){
  if(!x->unique)e=HRNTX_MISMATCH;
  else {unsigned char k[255];uint32_t lo=0,hi=w.used;cxencode(x,d,(uint32_t)i,k);
   while(lo<hi){uint32_t mid=lo+(hi-lo)/2;if(cxcmp(x->bytes+entries[mid].key_offset,k,x->width)<0)lo=mid+1;else hi=mid;}
   if(lo==w.used||cxcmp(x->bytes+entries[lo].key_offset,k,x->width))e=HRNTX_MISMATCH;
  }
 }
 }
 for(i=0;!e&&i<64;i++)if(w.prev[i]&&w.right[i]!=UINT32_MAX)e=HRNTX_FORMAT;
 if(e){hrntx_close(x);return e;}x->count=w.used;
 /* CDX trees are physically ascending. A descending TAG is a logical
  * reverse walk, including duplicate recno order, not a different tree. */
 x->desc=cx16(b+header+502)!=0;
 if(x->desc)for(i=0;i<x->count/2;i++){
  hrntx_entry tmp=x->entries[i];x->entries[i]=x->entries[x->count-1-i];x->entries[x->count-1-i]=tmp;
 }
 return HRNTX_OK;
}
hrntx_error hrcdx_open(hrntx_index*x,const unsigned char*b,size_t size,const hrdbf_area*d,hrntx_entry*entries,size_t cap,unsigned char*scratch,size_t scratch_size){
 return hrcdx_open_tag(x,b,size,d,entries,cap,scratch,scratch_size,0);
}
/* D7b: emit a fresh CDX image from the table snapshot, mirroring the
 * landed NTX builder. Ground truth from oracle-written trees (single-leaf
 * 3-record t.cdx and a 200-record two-leaf bigc.cdx, dumped 2026-11-24):
 * page flags are 3=depth-0 leaf, 2=deep leaf, 1=depth-0 interior,
 * 0=deep interior; leaves carry bitfield-packed entries (rec low bits,
 * dup, trail - all LITTLE-endian) with key bytes stored backward from the
 * page end and free == (512 - key bytes) - (24 + n*bytes) exactly; the
 * interior holds ONE entry per leaf ({key, rec, child} big-endian at
 * 12+i*(width+8)) whose (key,rec) DUPLICATE the last entry of that child
 * leaf; the root sits after the leaves. Uncompressed entries (dup=0,
 * trail=0) are legal, so the rebuild stores every key whole; the
 * bit-field allocation mirrors the oracle's exact-sum rule
 * (rb+db+tb == 8*bytes, rb padded). The directory page, tag header page
 * and key-expression page are copied verbatim; only the root pointer in
 * the header page is rewritten. Bounded subset: one interior level
 * (leaves <= (512-12)/(width+8)) and no page-reuse (the original tree
 * pages are simply dropped). sort needs 16 bytes per record. */
typedef struct {uint32_t recno;const unsigned char*key;} cxsortitem;
static int cxentry_lt(const cxsortitem*a,const cxsortitem*b,uint16_t width){
 int c=cxcmp(a->key,b->key,width);
 if(c)return c<0;
 return a->recno<b->recno;
}
static void cxsort_sift(cxsortitem*s,size_t at,size_t n,unsigned width){
 while(at<n/2){
  size_t child=2*at+1;cxsortitem tmp;
  if(child+1<n&&cxentry_lt(&s[child],&s[child+1],width))child++;
  if(!cxentry_lt(&s[at],&s[child],width))break;
  tmp=s[at];s[at]=s[child];s[child]=tmp;at=child;
 }
}
static void cxput16(unsigned char*p,uint16_t v){p[0]=(unsigned char)v;p[1]=(unsigned char)(v>>8);}
static void cxput32(unsigned char*p,uint32_t v){p[0]=(unsigned char)v;p[1]=(unsigned char)(v>>8);p[2]=(unsigned char)(v>>16);p[3]=(unsigned char)(v>>24);}
static void cxputbe(unsigned char*p,uint32_t v){p[0]=(unsigned char)(v>>24);p[1]=(unsigned char)(v>>16);p[2]=(unsigned char)(v>>8);p[3]=(unsigned char)v;}
static unsigned cxbits(unsigned x){unsigned b=1;while(b<32&&((1u<<b)-1)<x)b++;return b;}
static size_t hrcdx_tree_capacity(size_t n,unsigned width){
 size_t nc,ic,pages,level;
 if(!width||width>240)return 0;
 nc=488/(width+6);ic=500/(width+8);
 if(!nc||ic<2)return 0;
 level=n?(n+nc-1)/nc:1;pages=level;
 while(level>1){level=(level+ic-1)/ic;pages+=level;}
 return pages<=HRNTX_MAX_BYTES/512?pages*512:0;
}
static size_t hrcdx_build_tree(unsigned char*img,size_t header,size_t leafbase,const hrntx_index*shape,
 const hrdbf_area*d,void*sort,size_t sortbytes){
 uint16_t width=shape->width,field=shape->field;
 size_t n=d->count,m,i,j,root,ncap,icap,used=0;
 unsigned db,tb,rb,bytes,rbits;cxsortitem*s;
 if(!img||!d->open||!width||!sort||sortbytes<16*n+(shape->key_kind?(size_t)width*n:0))return 0;
 rbits=cxbits((unsigned)(n?n:1));
 if(rbits<16)rbits=16;
 for(bytes=3;bytes<=6;bytes++){
  db=tb=cxbits(width);rb=8*bytes-2*db;
  if(rb<=32&&rb>=rbits&&((UINT64_C(1)<<rb)-1u)>=d->count)break;
  if(bytes==6){db=tb=8;rb=32;} /* wide tables: 32+8+8=48=6*8 */
 }
 if(rb+db+tb!=8*bytes||rb>32)return 0;
 ncap=488/((size_t)width+bytes);
 icap=(512-12)/((size_t)width+8);
 if(!ncap||!icap)return 0;
 if(icap<2)return 0;
 s=(cxsortitem*)sort;
 if(shape->custom&&(shape->count>n||(shape->count&&!shape->entries)))return 0;
 for(i=0;i<(shape->custom?shape->count:n);i++){
  uint32_t rec=shape->custom?shape->entries[i].recno:(uint32_t)i+1;
  int eligible;
  if(!rec||rec>n)return 0;
  eligible=hrntx_filter_match(shape,d,rec);if(eligible<0)return 0;if(!eligible)continue;
  s[used].recno=rec;
  if(shape->key_kind){unsigned char*k=(unsigned char*)sort+16*n+i*width;cxencode(shape,d,rec,k);s[used].key=k;}else s[used].key=d->bytes+d->header+(size_t)(rec-1)*d->record+d->fields[field].offset;
  used++;
 }
 n=used;
 for(i=n/2;i;i--)cxsort_sift(s,i-1,n,width);
 for(i=n;i>1;i--){cxsortitem tmp=s[0];s[0]=s[i-1];s[i-1]=tmp;cxsort_sift(s,0,i-1,width);}

 if(shape->unique){used=0;for(i=0;i<n;i++)if(!used||cxcmp(s[used-1].key,s[i].key,width)){s[used].recno=s[i].recno;s[used].key=s[i].key;used++;}n=used;}
 m=n?(n+ncap-1)/ncap:1;
 for(i=0;i<m;i++){
  unsigned char*p=img+leafbase+512*i;
  size_t a=i*ncap,b=i==m-1?n:a+ncap,k=b-a,end=512;
  for(j=0;j<512;j++)p[j]=0;
  cxput16(p,(uint16_t)(i==0&&m==1?3:2)); /* depth-0 leaf vs deep leaf */
  cxput16(p+2,(uint16_t)k);
  cxput32(p+4,i==0?UINT32_MAX:(uint32_t)(leafbase+512*(i-1)));
  cxput32(p+8,i==m-1?UINT32_MAX:(uint32_t)(leafbase+512*(i+1)));
  cxput16(p+12,(uint16_t)(end-(24+k*bytes)-k*width));
  cxput32(p+14,(uint32_t)((1ULL<<rb)-1));
  p[18]=(unsigned char)((1u<<db)-1);p[19]=(unsigned char)((1u<<tb)-1);
  p[20]=(unsigned char)rb;p[21]=(unsigned char)db;p[22]=(unsigned char)tb;p[23]=(unsigned char)bytes;
  for(j=0;j<k;j++){
   uint64_t v=(uint64_t)s[a+j].recno;unsigned q;
   for(q=0;q<bytes;q++)p[24+j*bytes+q]=(unsigned char)(v>>(8*q));
   end-=width;
   for(q=0;q<width;q++)p[end+q]=s[a+j].key[q];
  }
 }
 root=leafbase;
 /* Build successive interior levels. Each child separator repeats its
  * maximum key/recno. Sibling links are local to each depth. */
 {size_t count=m,level=leafbase,next=leafbase+512*m,span=ncap;
 while(count>1){
  size_t parents=(count+icap-1)/icap;
  for(i=0;i<parents;i++){
   unsigned char*p=img+next+512*i;
   size_t a=i*icap,k=count-a;if(k>icap)k=icap;
   for(j=0;j<512;j++)p[j]=0;
   cxput16(p,parents==1?1:0);cxput16(p+2,(uint16_t)k);
   cxput32(p+4,i? (uint32_t)(next+512*(i-1)):UINT32_MAX);
   cxput32(p+8,i+1<parents?(uint32_t)(next+512*(i+1)):UINT32_MAX);
   for(j=0;j<k;j++){
    size_t child=a+j,pos=12+j*((size_t)width+8),last=(child+1)*span;unsigned q;
    if(last>n)last=n;
    for(q=0;q<width;q++)p[pos+q]=s[last-1].key[q];
    cxputbe(p+pos+width,s[last-1].recno);
    cxputbe(p+pos+width+4,(uint32_t)(level+512*child));
   }
  }
  level=next;next+=512*parents;count=parents;
  if(span>n/icap)span=n;else span*=icap;
 }
 root=level;
 cxput32(img+header,(uint32_t)root);
 return next;
 }


}

size_t hrcdx_build(unsigned char*img,const unsigned char*in,size_t input_size,const hrntx_index*shape,
 const hrdbf_area*d,void*sort,size_t sortbytes){
 hrcdx_tag tags[HRCDX_MAX_TAGS];size_t i,header;
 if(hrcdx_directory(in,input_size,tags)!=1)return 0;
 header=tags[0].header;
 for(i=0;i<header+1024;i++)img[i]=in[i];
 return hrcdx_build_tree(img,header,header+1024,shape,d,sort,sortbytes);
}
/* Seed the directory and tag header from the measured one-tag
 * layout. The normal CDX writer supplies the sorted root leaf. */
static void hrcdx_seed_first(unsigned char*img, const unsigned char*tag,size_t tl,
                             const unsigned char*field,size_t fl,unsigned width,int legacy){
 unsigned char *dir=img+1024,*hdr=img+1536;
 cxput32(img,1024);cxput16(img+12,10);
 img[14]=0xe0;img[15]=1;
 if(!legacy){cxput16(img+16,1024);cxput16(img+18,512);
  img[20]='R';img[21]='C';img[22]='H';img[23]='B';}
 cxput16(img+504,1);cxput16(img+506,1);cxput16(img+510,1);
 cxput16(dir,3);cxput16(dir+2,1);cxput32(dir+4,UINT32_MAX);cxput32(dir+8,UINT32_MAX);
 cxput16(dir+12,(uint16_t)(485-tl));cxput32(dir+14,65535);
 dir[18]=15;dir[19]=15;dir[20]=16;dir[21]=4;dir[22]=4;dir[23]=3;
 cxput16(dir+24,1536);dir[26]=(unsigned char)((10-tl)<<4);
 for(size_t n=0;n<tl;n++)dir[512-tl+n]=tag[n];
 cxput32(hdr,2560);cxput16(hdr+12,(uint16_t)width);
 hdr[14]=0x60;hdr[15]=1;
 if(!legacy){cxput16(hdr+16,1024);cxput16(hdr+18,512);}
 cxput16(hdr+504,(uint16_t)(fl+1));cxput16(hdr+506,1);cxput16(hdr+510,(uint16_t)(fl+1));
 for(size_t n=0;n<fl;n++)hdr[512+n]=field[n];
} /* first CDX layout */

static void hrcdx_options(unsigned char*hdr,const hrntx_index*shape,const hrdbf_area*d,size_t fl){
 size_t j=0;hdr[14]=(unsigned char)(0x60|(shape->unique?1:0)|(shape->custom?4:0)|(shape->filter?8:0));
 (void)d;
 if(shape->filter){
  for(j=0;j<shape->filter_len;j++)hdr[512+fl+1+j]=shape->filter_text[j];
 }
 cxput16(hdr+506,(uint16_t)(j+1));
}
/* Rebuild directory and all trees as one image, one file owner. The
 * directory is sorted by TAG; the bounded tag headers are packed first. */
static size_t hrcdx_bag_build(unsigned char*img,size_t cap,const hrdbf_area*d,
 const hrcdx_tag*tags,const hrntx_index*shapes,unsigned n,int legacy,void*sort,size_t sortbytes){
 size_t i,j,at=1536+1024*n,end=512;unsigned char*dir=img+1024;
 if(!n||n>HRCDX_MAX_TAGS||at>cap)return 0;
 for(i=0;i<at;i++)img[i]=0;
 hrcdx_seed_first(img,tags[0].name,10,d->fields[shapes[0].field].name,1,shapes[0].width,legacy);
 for(i=0;i<512;i++)dir[i]=0;
 cxput16(dir,3);cxput16(dir+2,(uint16_t)n);cxput32(dir+4,UINT32_MAX);cxput32(dir+8,UINT32_MAX);
 cxput32(dir+14,UINT32_MAX);dir[18]=15;dir[19]=15;dir[20]=32;dir[21]=4;dir[22]=4;dir[23]=5;
 for(i=0;i<n;i++){
  size_t header=1536+1024*i,fl=0;unsigned char*hdr=img+header;
  const hrdbf_field*f=&d->fields[shapes[i].field];
  for(j=0;j<1024;j++)hdr[j]=0;
  cxput32(dir+24+5*i,(uint32_t)header);
  end-=10;for(j=0;j<10;j++)dir[end+j]=tags[i].name[j];
  while(fl<11&&f->name[fl])fl++;
  cxput16(hdr+12,shapes[i].width);cxput16(hdr+502,((shapes[i].desc!=0)^(shapes[i].direction_override!=0))?1:0);hdr[14]=0x60;hdr[15]=1;
  if(!legacy){cxput16(hdr+16,1024);cxput16(hdr+18,512);}
  if(shapes[i].key_kind==8){
   fl=shapes[i].key_len;for(j=0;j<fl;j++)hdr[512+j]=shapes[i].key_text[j];
  }else for(j=0;j<fl;j++)hdr[512+j]=f->name[j];
  cxput16(hdr+504,(uint16_t)(fl+1));cxput16(hdr+506,1);cxput16(hdr+510,(uint16_t)(fl+1));
  hrcdx_options(hdr,&shapes[i],d,fl);
  /* Worst-case capacity for this tree, checked before emitting. */
  if(!hrcdx_tree_capacity(d->count,shapes[i].width)||cap-at<hrcdx_tree_capacity(d->count,shapes[i].width))return 0;
  at=hrcdx_build_tree(img,header,at,&shapes[i],d,sort,sortbytes);
  if(!at||at>cap)return 0;
 }
 cxput16(dir+12,(uint16_t)(end-24-5*n));
 return at;
}

static size_t hrcdx_key_space(const unsigned char*b,size_t size,unsigned n,uint32_t records){
 hrcdx_tag tags[HRCDX_MAX_TAGS];size_t total=0;unsigned j;
 if(hrcdx_directory(b,size,tags)!=n)return 0;
 for(j=0;j<n;j++)total+=(size_t)records*cx16(b+tags[j].header+12);
 return total;
}
