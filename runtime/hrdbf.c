/* Own MIT implementation from public file-format descriptions and black-box
 * Harbour fixtures. Freestanding decoder/workarea only, not an RDD driver.
 * Snapshot, one physical-order cursor, SET DELETED OFF. No writes or locks. */
#include "hrdbf.h"
static unsigned u16(const unsigned char *p){return p[0]|((unsigned)p[1]<<8);}
static uint32_t u32(const unsigned char *p){return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
void hrdbf_close(hrdbf_area *a){a->bytes=0;a->size=0;a->count=0;a->recno=0;a->nfields=0;a->open=0;a->memo=0;a->msize=0;a->bof=1;a->eof=1;}
/* D1.1 diagnostics: exact rejection reasons for failed opens. The buffer is
 * owned by the area and survives hrdbf_close so callers can report after
 * cleanup. hrdbf_open clears it on entry. */
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void dset(hrdbf_area *a,const char *s){char *d=a->diag;while(d<a->diag+159&&*s){*d=*s;d++;s++;}*d=0;}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void dcat(hrdbf_area *a,const char *s){char *d=a->diag;while(d<a->diag+159&&*d)d++;while(d<a->diag+159&&*s){*d=*s;d++;s++;}*d=0;}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void ddec(hrdbf_area *a,uint64_t v){char t[20];unsigned n=0;do{t[n]=(char)('0'+v%10);n++;v/=10;}while(v&&n<20);while(n){n--;char c[2]={t[n],0};dcat(a,c);}}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void dhex(hrdbf_area *a,unsigned v){const char *h="0123456789ABCDEF";char c[2];c[1]=0;c[0]=h[(v>>4)&15];dcat(a,c);c[0]=h[v&15];dcat(a,c);}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void dname(hrdbf_area *a,const unsigned char *n){unsigned i;for(i=0;i<11&&n[i];i++){char c[2];c[0]=(char)n[i];c[1]=0;if(n[i]<32||n[i]>126)c[0]='?';dcat(a,c);}}
static int blank(const unsigned char *p,unsigned n){unsigned i;for(i=0;i<n;i++)if(p[i]!=' ')return 0;return 1;}
hrdbf_error hrdbf_number(const unsigned char *p,const hrdbf_field *f,int64_t *out){
 unsigned b=0,e=f->width,i,frac=0,seen=0,point=0;int neg=0;uint64_t v=0,limit;
 while(b<e&&p[b]==' ')b++;while(e>b&&p[e-1]==' ')e--;
 if(b==e){*out=0;return HRDBF_OK;}
 if(p[b]=='-'||p[b]=='+'){neg=p[b]=='-';b++;}
 limit=neg?(uint64_t)INT64_MAX+1:(uint64_t)INT64_MAX;
 for(i=b;i<e;i++){
  unsigned c=p[i];if(c=='.'&&!point){point=1;continue;}
  if(c<'0'||c>'9')return HRDBF_DATA;
  if(v>(limit-(c-'0'))/10)return HRDBF_LIMIT;
  v=v*10+c-'0';seen=1;if(point)frac++;
 }
 if(!seen||frac>f->decimals)return HRDBF_DATA;
 while(frac++<f->decimals){if(v>limit/10)return HRDBF_LIMIT;v*=10;}
 *out=neg?(v==(uint64_t)INT64_MAX+1?INT64_MIN:-(int64_t)v):(int64_t)v;
 return HRDBF_OK;
}
static hrdbf_error hrdbf_parse_date(const unsigned char *p,uint32_t *out){
 static const unsigned char days[]={31,28,31,30,31,30,31,31,30,31,30,31};
 unsigned i,y,m,d,n=0,max;
 if(blank(p,8)){*out=0;return HRDBF_OK;}
 for(i=0;i<8;i++){if(p[i]<'0'||p[i]>'9')return HRDBF_DATA;n=n*10+p[i]-'0';}
 y=n/10000;m=n/100%100;d=n%100;
 if(!y||m<1||m>12||!d)return HRDBF_DATA;
 max=days[m-1];if(m==2&&y%4==0&&(y%100!=0||y%400==0))max++;
 if(d>max)return HRDBF_DATA;*out=n;return HRDBF_OK;
}
hrdbf_error hrdbf_top(hrdbf_area *a){if(!a->open)return HRDBF_CLOSED;a->recno=1;a->bof=a->eof=a->count==0;return HRDBF_OK;}
hrdbf_error hrdbf_skip(hrdbf_area *a,int64_t n){
 uint64_t k;if(!a->open)return HRDBF_CLOSED;
 if(!n)return HRDBF_OK;
 a->bof=0;
 if(n>0){k=(uint64_t)n;if(k>(uint64_t)a->count+1-a->recno)a->recno=(uint64_t)a->count+1;else a->recno+=k;}
 else{k=(uint64_t)(-(n+1))+1;if(k>=a->recno){a->recno=1;a->bof=1;}else a->recno-=k;}
 a->eof=!a->bof&&(a->count==0||a->recno>a->count);return HRDBF_OK;
}
/* MEMO-1: the 10-byte block reference is decimal digits right-aligned with spaces (all spaces or block 0 =
 * empty memo). Block n starts at n*512 of the .dbt; the text ends at the first 0x1A or at the end of the file.
 * A block past the end of the file reads as an empty memo (oracle probe). Any other byte is HRDBF_DATA. */
static hrdbf_error memo_text(const hrdbf_area *a,const unsigned char *p,hrdbf_value *v){
 unsigned i=0;uint64_t n=0;size_t off,e;
 if(v->width==4)n=u32(p);
 else {
  while(i<10&&p[i]==' ')i++;
  for(;i<10;i++){if(p[i]<'0'||p[i]>'9')return HRDBF_DATA;n=n*10+(p[i]-'0');}
 } /* Width 10 retains the existing decimal pointer codec. */
 if(!n)return HRDBF_OK;
 /* FoxPro FPT: big-endian block header, little-endian DBF reference. */
 if(HRDBF_FPT(a->bytes[0])){
  size_t bs,len;const unsigned char *h;
  if(a->msize<512)return HRDBF_FORMAT;
  bs=((size_t)a->memo[6]<<8)|a->memo[7];
  if(!bs||n>a->msize/bs)return HRDBF_DATA;
  off=(size_t)n*bs;
  if(off<512||off>a->msize||a->msize-off<8)return HRDBF_DATA;
  h=a->memo+off;
  if(h[0]||h[1]||h[2]||h[3]!=1)return HRDBF_TYPE;
  len=((size_t)h[4]<<24)|((size_t)h[5]<<16)|((size_t)h[6]<<8)|h[7];
  if(len>a->msize-off-8)return HRDBF_DATA;
  v->text=h+8;v->len=len;return HRDBF_OK;
 }
 if(n>(uint64_t)a->msize/512)return HRDBF_OK;
 off=(size_t)n*512;if(off>=a->msize)return HRDBF_OK;
 for(e=off;e<a->msize&&a->memo[e]!=26;e++);
 v->text=a->memo+off;v->len=e-off;return HRDBF_OK;
}
hrdbf_error hrdbf_get(const hrdbf_area *a,unsigned n,hrdbf_value *v){
 const hrdbf_field *f;const unsigned char *p;unsigned c;
 v->type='U';v->width=v->decimals=v->logical=0;v->text=0;v->scaled=0;v->date=0;v->len=0;v->dbl_valid=0;v->dbl=0.0;v->ts=0;
 if(!a->open)return HRDBF_CLOSED;if(!n||n>a->nfields)return HRDBF_OK;
 f=&a->fields[n-1];v->type=f->type;v->width=f->width;v->decimals=f->decimals;
 if(a->recno>a->count)return HRDBF_OK; /* blank record at EOF; C text=NULL */
 p=a->bytes+a->header+(size_t)(a->recno-1)*a->record+f->offset;
 if(f->type=='C'){v->text=p;return HRDBF_OK;}
 /* TYPES-1: F (Float) stores right-justified decimal text like N (oracle
  * byte dumps), so it reads through the same parser and reports ValType N. */
 if(f->type=='N'||f->type=='F')return hrdbf_number(p,f,&v->scaled);
 if(f->type=='M')return memo_text(a,p,v);
 if(f->type=='D')return hrdbf_parse_date(p,&v->date);
 /* TYPES-2: I is a little-endian int32 scaled by 10^decimals (oracle byte
  * dumps). It displays as a width-10 numeric (oracle: an empty I prints
  * 0 right-justified in 10, int32 min shows the xBase asterisk overflow),
  * so the field width byte (4) is overridden for the numeric item. */
 if(f->type=='I'&&f->width==4){uint32_t u=(uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);v->scaled=(int32_t)u;v->width=f->decimals?10+f->decimals+1:10;return HRDBF_OK;}
 /* TYPES-3: an I field of width 8 is a little-endian int64 scaled by
  * 10^decimals (oracle byte dumps). It is also the on-disk form of a
  * Currency field under DBFNTX: dbCreate writes type 'I', width 8, dec 4
  * for "Y". It displays as a width-20 numeric, 20+decimals+1 with decimals
  * (oracle captures). VFP Y shares the exact scaled decoder only. */
 if(f->type=='I'||f->type=='Y'){uint64_t u=(uint64_t)p[0]|((uint64_t)p[1]<<8)|((uint64_t)p[2]<<16)|((uint64_t)p[3]<<24)|((uint64_t)p[4]<<32)|((uint64_t)p[5]<<40)|((uint64_t)p[6]<<48)|((uint64_t)p[7]<<56);v->scaled=(int64_t)u;v->width=f->decimals?20+f->decimals+1:20;return HRDBF_OK;}
 /* TYPES-4: B is a raw little-endian IEEE double (oracle byte dumps). It
  * displays in a fixed width of 20 whatever the decimals, rounding half
  * away from zero at the field's decimals, with asterisks when the digits
  * do not fit (oracle captures). In range it rides as a scaled numeric of
  * width 20, which renders exactly like the oracle; out of int64 range the
  * raw double is reported instead (declared display gap). */
 if(f->type=='B'){union{uint64_t u;double d;}b;double m;unsigned i;
  b.u=(uint64_t)p[0]|((uint64_t)p[1]<<8)|((uint64_t)p[2]<<16)|((uint64_t)p[3]<<24)|((uint64_t)p[4]<<32)|((uint64_t)p[5]<<40)|((uint64_t)p[6]<<48)|((uint64_t)p[7]<<56);
  m=b.d;for(i=0;i<f->decimals;i++)m*=10.0;
  v->width=20;
  if(m>9.2e18||m< -9.2e18){v->dbl_valid=1;v->dbl=b.d;return HRDBF_OK;}
  v->scaled=m<0?(int64_t)(m-0.5):(int64_t)(m+0.5);return HRDBF_OK;}
 /* TYPES-5: '@' (what DBFNTX dbCreate writes for "T") and an authentic
  * 'T' descriptor both hold a timestamp: width 8, decimals ignored (the
  * oracle opens a dec-2 one). Any other width is DBFNTX/1012 corruption
  * on the oracle; here it is a named format rejection. */
 if(f->type=='@'||f->type=='T'||f->type=='='){
  uint32_t j=(uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);
  uint32_t m=(uint32_t)p[4]|((uint32_t)p[5]<<8)|((uint32_t)p[6]<<16)|((uint32_t)p[7]<<24);
  v->ts=((uint64_t)j<<32)|m;return HRDBF_OK;}
 c=*p;if(c=='T'||c=='t'||c=='Y'||c=='y')v->logical=1;
 else if(c!='F'&&c!='f'&&c!='N'&&c!='n'&&c!='?'&&c!=' ')return HRDBF_DATA;
 return HRDBF_OK;
}
hrdbf_error hrdbf_deleted(const hrdbf_area *a,unsigned char *v){if(!a->open)return HRDBF_CLOSED;*v=a->recno<=a->count&&a->bytes[a->header+(size_t)(a->recno-1)*a->record]=='*';return HRDBF_OK;}
/* The candidate area holds HRDBF_MAX_FIELDS descriptors (about 32 KiB):
 * static storage, so no frame needs a stack probe (__chkstk is not
 * linked). File scope with the hrdbf_ prefix: the blob generators keep
 * that symbol name as is. */
static hrdbf_area hrdbf_open_tmp;
/* No loop distribution: the descriptor copy below must not become a
 * memcpy call (the blobs link no libc). */
__attribute__((optimize("no-tree-loop-distribute-patterns")))
hrdbf_error hrdbf_open(hrdbf_area *a,const unsigned char *b,size_t size){return hrdbf_open_memo(a,b,size,0,0);}
__attribute__((optimize("no-tree-loop-distribute-patterns")))
hrdbf_error hrdbf_open_memo(hrdbf_area *a,const unsigned char *b,size_t size,const unsigned char *memo,size_t msize){
 hrdbf_area *const t=&hrdbf_open_tmp;
 size_t i,end,pos=32;unsigned off=1,j,k,terminated=0;hrdbf_value val;hrdbf_error err;
 a->diag[0]=0;t->diag[0]=0;
 hrdbf_close(a);hrdbf_close(t);
 a->diag[0]=0;
 if(size<33){dset(a,"file has fewer than the 33 header bytes");return HRDBF_FORMAT;}
 if(!HRDBF_VFP(b[0])&&b[0]!=3&&!((b[0]==0x83||b[0]==0xf5)&&memo)){dset(a,"version byte 0x");dhex(a,b[0]);dcat(a," is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)");return HRDBF_VERSION;}
 if(HRDBF_FPT(b[0])&&HRDBF_HAS_MEMO(b)&&(!memo||msize<512||!(memo[6]||memo[7]))){dset(a,"invalid FPT header");return HRDBF_FORMAT;}
 /* D1.1: header flag bytes 14/15/28/29 are accepted and preserved verbatim
  * (Antonio's real M_CLIE.DBF carries byte 28 = 0x01, the production-index
  * flag for its M_CLIE.cdx). Read-only acceptance: no byte of these flags is
  * ever written back, and no structural index or codepage conversion is
  * derived from them. Bytes are preserved as read; no conversion promise. */
 if(HRDBF_VFP(b[0])&&(b[28]&~3u)){dset(a,"unsupported VFP table flags (DBC or other)");return HRDBF_TYPE;}
 t->memo=memo;t->msize=msize;t->header=u16(b+8);t->record=u16(b+10);t->count=u32(b+4);
 if(t->header<33||t->header>size||!t->record){
  dset(a,"implausible header length ");ddec(a,t->header);dcat(a," or record length ");ddec(a,t->record);dcat(a," for file size ");ddec(a,size);return HRDBF_FORMAT;}
 while(pos<t->header){
  hrdbf_field *f;
  if(b[pos]==13){terminated=1;pos++;break;}
  if(t->header-pos<32){dset(a,"field descriptor ");ddec(a,t->nfields+1);dcat(a," truncated before end of header");return HRDBF_FORMAT;}
  if(t->nfields==HRDBF_MAX_FIELDS){dset(a,"more than 2046 field descriptors");return HRDBF_LIMIT;}
  f=&t->fields[t->nfields++];
  for(j=0;j<11;j++)f->name[j]=b[pos+j];
  if(!f->name[0]){dset(a,"field descriptor ");ddec(a,t->nfields);dcat(a," has an empty name");return HRDBF_FORMAT;}
  for(j=0;j+1<t->nfields;j++){for(k=0;k<11&&t->fields[j].name[k]==f->name[k];k++);if(k==11){dset(a,"duplicate field name '");dname(a,f->name);dcat(a,"'");return HRDBF_FORMAT;}}
  f->type=b[pos+11];f->width=b[pos+16];f->decimals=b[pos+17];f->offset=(uint16_t)off;
  if(HRDBF_VFP(b[0])){
   /* Autoincrement is readable only on the versioned VFP layout.
    * Descriptor next-value and step remain untouched. */
   int autoinc=(b[0]==0x31||b[0]==0x32)&&f->type=='I'&&b[pos+18]==0x0c&&b[pos+23]!=0;
   if((b[pos+18]&&!autoinc)||u32(b+pos+12)!=off){dset(a,"unsupported VFP field flags or offset");return HRDBF_TYPE;}
   if(f->type=='M'&&(!(b[28]&2)||f->width!=4)){dset(a,"VFP memo requires FPT and four-byte pointer");return HRDBF_FORMAT;}
   if(f->type=='I'&&(f->width!=4||f->decimals)){dset(a,"unsupported VFP integer layout");return HRDBF_TYPE;}
   if(f->type=='@'||f->type=='='){dset(a,"unsupported VFP field type");return HRDBF_TYPE;}
  }
  if(!f->width){dset(a,"field '");dname(a,f->name);dcat(a,"' has zero width");return HRDBF_FORMAT;}
  if(f->type=='C'){if(f->decimals){dset(a,"C field '");dname(a,f->name);dcat(a,"' declares decimals");return HRDBF_TYPE;}}
  else if(f->type=='N'){if(f->decimals>17||f->decimals>=f->width){dset(a,"N field '");dname(a,f->name);dcat(a,"' width ");ddec(a,f->width);dcat(a," / decimals ");ddec(a,f->decimals);dcat(a," outside supported range");return HRDBF_LIMIT;}}
  else if(f->type=='F'){if(f->decimals>17||f->decimals>=f->width){dset(a,"F field '");dname(a,f->name);dcat(a,"' width ");ddec(a,f->width);dcat(a," / decimals ");ddec(a,f->decimals);dcat(a," outside supported range");return HRDBF_LIMIT;}}
  else if(f->type=='L'){if(f->width!=1||f->decimals){dset(a,"L field '");dname(a,f->name);dcat(a,"' width must be 1 with no decimals");return HRDBF_FORMAT;}}
  else if(f->type=='D'){if(f->width!=8||f->decimals){dset(a,"D field '");dname(a,f->name);dcat(a,"' width must be 8 with no decimals");return HRDBF_FORMAT;}}
  else if(f->type=='M'&&memo){if((f->width!=4&&f->width!=10)||f->decimals){dset(a,"M field '");dname(a,f->name);dcat(a,"' width must be 4 or 10 with no decimals");return HRDBF_FORMAT;}}
  else if(f->type=='Y'&&HRDBF_VFP(b[0])){
   if(f->width!=8||f->decimals!=4){dset(a,"unsupported VFP currency layout");return HRDBF_TYPE;}
  }
  else if(f->type=='I'){if((f->width!=4&&f->width!=8)||f->decimals>17){dset(a,"I field '");dname(a,f->name);dcat(a,"' width must be 4 or 8 with no more than 17 decimals (binary integer)");return HRDBF_FORMAT;}}
  else if(f->type=='B'){if(f->width!=8||f->decimals>17){dset(a,"B field '");dname(a,f->name);dcat(a,"' width must be 8 with no more than 17 decimals (IEEE double)");return HRDBF_FORMAT;}}
  else if(f->type=='@'||f->type=='T'){if(f->width!=8){dset(a,"timestamp field '");dname(a,f->name);dcat(a,"' width must be 8 (Julian day plus milliseconds)");return HRDBF_FORMAT;}}
  else if(f->type=='='){
   if(f->width!=8||f->decimals||b[pos+18]!=4){dset(a,"modification stamp must have width 8, decimals 0 and flag 4");return HRDBF_FORMAT;}
  } /* DBFNTX modification stamp: same payload as a timestamp, different write contract. */
  else{dset(a,"field '");dname(a,f->name);dcat(a,"' has unsupported type '");{char c[2]={(char)f->type,0};if(f->type<32||f->type>126)c[0]='?';dcat(a,c);}dcat(a,"' (only C/N/D/L/F/I/B/@/T/=, no memo)");return HRDBF_TYPE;}
  off+=f->width;if(off>65535){dset(a,"field widths exceed the 65535 record limit");return HRDBF_LIMIT;}pos+=32;
 }
 if(!terminated){dset(a,"field descriptors not terminated by 0x0D");return HRDBF_FORMAT;}
 if(!t->nfields){dset(a,"table declares no fields");return HRDBF_FORMAT;}
 if(off!=t->record){dset(a,"field widths plus delete flag sum to ");ddec(a,off);dcat(a," but header record length is ");ddec(a,t->record);return HRDBF_FORMAT;}
 if(HRDBF_VFP(b[0])&&t->header-pos!=263){dset(a,"VFP requires 263-byte backlink area");return HRDBF_FORMAT;}
 while(pos<t->header)if(b[pos++]){dset(a,"nonzero byte between field descriptors and header end");return HRDBF_FORMAT;}
 if(t->count>(size-t->header)/t->record){dset(a,"header record count ");ddec(a,t->count);dcat(a," exceeds the ");ddec(a,(size-t->header)/t->record);dcat(a," records physically present");return HRDBF_FORMAT;}
 end=t->header+(size_t)t->count*t->record;
 if(end!=size&&(size-end!=1||b[end]!=26)){dset(a,"unexpected trailing bytes after the last record (no 0x1A terminator)");return HRDBF_FORMAT;}
 t->bytes=b;t->size=size;t->open=1;hrdbf_top(t);
 /* Fail closed before exposing a cursor on malformed records. */
 for(i=0;i<t->count;i++){
  unsigned char mark=b[t->header+i*t->record];
  if(mark!=' '&&mark!='*'){dset(a,"record ");ddec(a,i+1);dcat(a," has delete flag 0x");dhex(a,mark);dcat(a," (expected space or '*')");return HRDBF_DATA;}
  t->recno=i+1;for(j=1;j<=t->nfields;j++){err=hrdbf_get(t,j,&val);if(err){
   dset(a,"record ");ddec(a,i+1);dcat(a," field '");dname(a,t->fields[j-1].name);
   dcat(a,err==HRDBF_LIMIT?"' numeric content overflows int64":"' content is not valid for its type");
   if(t->fields[j-1].type=='L')dcat(a," (logical byte must be T/F/Y/N/?/space)");
   if(mark=='*')dcat(a," inside a deleted record");
   return err;}}
 }
 hrdbf_top(t);
 /* Member copy: a whole-struct assignment of about 32 KiB is a memcpy. */
 a->bytes=t->bytes;a->size=t->size;a->count=t->count;a->recno=t->recno;
 a->header=t->header;a->record=t->record;a->nfields=t->nfields;
 a->bof=t->bof;a->eof=t->eof;a->memo=t->memo;a->msize=t->msize;
 for(j=0;j<t->nfields;j++){
  for(k=0;k<11;k++)a->fields[j].name[k]=t->fields[j].name[k];
  a->fields[j].type=t->fields[j].type;a->fields[j].width=t->fields[j].width;
  a->fields[j].decimals=t->fields[j].decimals;a->fields[j].offset=t->fields[j].offset;
 }
 a->diag[0]=0;a->open=1;return HRDBF_OK;
}
