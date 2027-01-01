/* Own MIT. See hrntx.h. All disk reads are bounded little-endian accesses. */
#include "hrntx.h"
#include "hrdbf_codepage_area.h"
#include "hrdbf_es1.h"
static uint16_t nx16(const unsigned char*p){return (uint16_t)(p[0]|((uint16_t)p[1]<<8));}
static uint32_t nx32(const unsigned char*p){return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
static int nxcmp(const unsigned char*a,const unsigned char*b,size_t n){size_t i;for(i=0;i<n;i++)if(a[i]!=b[i])return a[i]<b[i]?-1:1;return 0;}
static unsigned char nxupper(unsigned char c){return c>='a'&&c<='z'?c-32:c;}
unsigned hrntx_find_field(const hrdbf_area*d,const unsigned char*p,size_t len){
 unsigned f;size_t j;
 if(!len||len>11)return d->nfields;
 for(f=0;f<d->nfields;f++){
  for(j=0;j<len&&d->fields[f].name[j]&&nxupper(p[j])==nxupper(d->fields[f].name[j]);j++);
  if(j==len&&(j==11||!d->fields[f].name[j]))return f;
 }
 return d->nfields;
}
/* B08: bounded, persisted Harbour-style boolean predicates. Compile once
 * to a simple postfix program; runtime only reads the current DBF row.
 * No general VM, macro evaluation, external functions or side effects. */
typedef struct { const unsigned char*p;size_t len,at;unsigned depth;hrntx_index*x;const hrdbf_area*d; } cxpred;
static void cxws(cxpred*q){while(q->at<q->len&&(q->p[q->at]==' '||q->p[q->at]=='\t'))q->at++;}
static int cxtok(cxpred*q,const char*t){
 size_t i=0;cxws(q);
 while(t[i]){if(q->at+i>=q->len||nxupper(q->p[q->at+i])!=(unsigned char)t[i])return 0;i++;}
 q->at+=i;return 1;
}
static int cxemit(cxpred*q,unsigned v){
 if(q->x->filter_ops>=sizeof q->x->filter_code)return 0;
 q->x->filter_code[q->x->filter_ops++]=(unsigned char)v;return 1;
}
static int cxidentchar(unsigned c){return (c>='A'&&c<='Z')||(c>='a'&&c<='z')||(c>='0'&&c<='9')||c=='_';}
/* Numeric comparisons use exact scaled int64, rejecting literals that
 * cannot be represented at the referenced field scale (no float rounding).
 * String equality uses == only: byte equality including trailing blanks.
 * Variable-width or locale-dependent comparisons are intentionally excluded. */
enum { HRP_EQ,HRP_NE,HRP_LT,HRP_LE,HRP_GT,HRP_GE,HRP_EXACT };
static int cxrelation(cxpred*q){
 if(cxtok(q,"=="))return HRP_EXACT;
 if(cxtok(q,"<>")||cxtok(q,"!="))return HRP_NE;
 if(cxtok(q,"<="))return HRP_LE;if(cxtok(q,">="))return HRP_GE;
 if(cxtok(q,"="))return HRP_EQ;if(cxtok(q,"<"))return HRP_LT;if(cxtok(q,">"))return HRP_GT;
 return -1;
}
static int cxscaled(cxpred*q,unsigned scale,int64_t*out){
 uint64_t mag=0,limit=UINT64_C(9223372036854775807);unsigned frac=0,seen=0,dot=0,neg=0;
 cxws(q);if(q->at<q->len&&(q->p[q->at]=='-'||q->p[q->at]=='+')){neg=q->p[q->at++]=='-';cxws(q);}
 while(q->at<q->len){
  unsigned c=q->p[q->at];
  if(c=='.'&&!dot&&q->at+1<q->len&&q->p[q->at+1]>='0'&&q->p[q->at+1]<='9'){dot=1;q->at++;continue;}
  if(c<'0'||c>'9')break;q->at++;seen=1;
  if(dot&&frac>=scale){if(c!='0')return 0;continue;}
  if(mag>(limit-(c-'0'))/10)return 0;mag=mag*10+(c-'0');if(dot)frac++;
 }
 if(!seen)return 0;
 while(frac<scale){if(mag>limit/10)return 0;mag*=10;frac++;}
 *out=neg?-(int64_t)mag:(int64_t)mag;return 1;
}
static int cxcomparison(cxpred*q,unsigned f,int rel){
 const hrdbf_field*fd=&q->d->fields[f];unsigned i,g;size_t start;
 if(fd->type=='N'&&fd->width<=16&&fd->decimals<=16){
  int64_t val;uint64_t bits;
  cxws(q);start=q->at;
  if(q->at<q->len&&((q->p[q->at]>='A'&&q->p[q->at]<='Z')||(q->p[q->at]>='a'&&q->p[q->at]<='z')||q->p[q->at]=='_')){
   while(q->at<q->len&&cxidentchar(q->p[q->at]))q->at++;
   g=hrntx_find_field(q->d,q->p+start,q->at-start);
   if(g>=q->d->nfields||g>=127||q->d->fields[g].type!='N'||q->d->fields[g].width>16||q->d->fields[g].decimals!=fd->decimals)return 0;
   return cxemit(q,HRP_NUMFIELD)&&cxemit(q,f+1)&&cxemit(q,(unsigned)rel)&&cxemit(q,g+1);
  }
  if(!cxscaled(q,fd->decimals,&val)||!cxemit(q,HRP_NUM)||!cxemit(q,f+1)||!cxemit(q,(unsigned)rel))return 0;
  bits=(uint64_t)val;for(i=0;i<8;i++)if(!cxemit(q,(unsigned)(bits>>(8*i))&255))return 0;return 1;
 }
 if(fd->type=='C'&&rel==HRP_EXACT){
  unsigned quote;cxws(q);if(q->at==q->len||(q->p[q->at]!=39&&q->p[q->at]!=34))return 0;
  quote=q->p[q->at++];start=q->at;
  while(q->at<q->len&&q->p[q->at]!=quote){if(q->p[q->at]<32||q->p[q->at]>126)return 0;q->at++;}
  if(q->at==q->len||q->at-start>63||!cxemit(q,HRP_STREQ)||!cxemit(q,f+1)||!cxemit(q,(unsigned)(q->at-start)))return 0;
  for(i=0;i<q->at-start;i++)if(!cxemit(q,q->p[start+i]))return 0;
  q->at++;return 1;
 }
 return 0;
}
static int cxor(cxpred*q);
static int cxprimary(cxpred*q){
 size_t start;unsigned f;int ok=0;
 if(q->depth>=16)return 0;
 q->depth++;
 if(cxtok(q,".NOT.")||cxtok(q,"!"))ok=cxprimary(q)&&cxemit(q,HRP_NOT);
 else if(cxtok(q,"("))ok=cxor(q)&&cxtok(q,")");
 else if(cxtok(q,".T."))ok=cxemit(q,HRP_TRUE);
 else if(cxtok(q,".F."))ok=cxemit(q,HRP_FALSE);
 else {
  cxws(q);start=q->at;
  while(q->at<q->len&&cxidentchar(q->p[q->at]))q->at++;
  if(q->at-start==7&&nxupper(q->p[start])=='D'&&nxupper(q->p[start+1])=='E'&&nxupper(q->p[start+2])=='L'&&nxupper(q->p[start+3])=='E'&&nxupper(q->p[start+4])=='T'&&nxupper(q->p[start+5])=='E'&&nxupper(q->p[start+6])=='D'){
   size_t saved=q->at;
   if(cxtok(q,"(")){ok=cxtok(q,")")&&cxemit(q,HRP_DELETED);q->depth--;return ok;}
   else q->at=saved;
  }
  if(!ok&&q->at>start){
   f=hrntx_find_field(q->d,q->p+start,q->at-start);
   if(f<q->d->nfields&&f<127){int rel=cxrelation(q);
    if(rel>=0)ok=cxcomparison(q,f,rel);
    else ok=q->d->fields[f].type=='L'&&cxemit(q,f+1);
   }
  }
 }
 q->depth--;return ok;
}
static int cxand(cxpred*q){if(!cxprimary(q))return 0;while(cxtok(q,".AND."))if(!cxprimary(q)||!cxemit(q,HRP_AND))return 0;return 1;}
static int cxor(cxpred*q){if(!cxand(q))return 0;while(cxtok(q,".OR."))if(!cxand(q)||!cxemit(q,HRP_OR))return 0;return 1;}
/* Program is validated on compilation; payload bytes are skipped by the
 * interpreter and dependency scanner, not mistaken for boolean opcodes. */
static int cxnumcompare(int64_t a,int64_t b,unsigned op){
 if(op==HRP_EQ||op==HRP_EXACT)return a==b;if(op==HRP_NE)return a!=b;
 if(op==HRP_LT)return a<b;if(op==HRP_LE)return a<=b;if(op==HRP_GT)return a>b;return a>=b;
}
int hrntx_filter_uses(const hrntx_index*x,unsigned op){
 unsigned i=0;
 while(i<x->filter_ops){
  unsigned v=x->filter_code[i++];
  if(v==HRP_NUM){if(x->filter_code[i]==op)return 1;i+=10;}
  else if(v==HRP_NUMFIELD){if(x->filter_code[i]==op||x->filter_code[i+2]==op)return 1;i+=3;}
  else if(v==HRP_STREQ){if(x->filter_code[i]==op)return 1;i+=2+x->filter_code[i+1];}
  else if(v==op)return 1;
 }
 return 0;
}
int hrntx_filter_match(const hrntx_index*x,const hrdbf_area*d,uint32_t rec){
 unsigned char stack[64];unsigned i=0,n=0,c;
 const unsigned char*row=d->bytes+d->header+(size_t)(rec-1)*d->record;
 if(!x->filter)return 1;
 while(i<x->filter_ops){
  unsigned op=x->filter_code[i++];
  if(op<HRP_NOT){c=row[d->fields[op-1].offset];stack[n++]=(c=='T'||c=='t'||c=='Y'||c=='y');}
  else if(op==HRP_TRUE||op==HRP_FALSE)stack[n++]=op==HRP_TRUE;
  else if(op==HRP_DELETED)stack[n++]=row[0]=='*';
  else if(op==HRP_NOT)stack[n-1]=!stack[n-1];
  else if(op==HRP_NUM||op==HRP_NUMFIELD){
   const hrdbf_field*f=&d->fields[x->filter_code[i++]-1];unsigned rel=x->filter_code[i++],j;
   int64_t a,b;uint64_t bits=0;
   if(hrdbf_number(row+f->offset,f,&a))return -1;
   if(op==HRP_NUMFIELD){f=&d->fields[x->filter_code[i++]-1];if(hrdbf_number(row+f->offset,f,&b))return -1;}
   else {for(j=0;j<8;j++)bits|=(uint64_t)x->filter_code[i++]<<(8*j);b=(int64_t)bits;}
   stack[n++]=(unsigned char)cxnumcompare(a,b,rel);
  }else if(op==HRP_STREQ){
   const hrdbf_field*f=&d->fields[x->filter_code[i++]-1];unsigned len=x->filter_code[i++];
   stack[n++]=(unsigned char)(len==f->width&&!nxcmp(row+f->offset,x->filter_code+i,len));i+=len;
  }else {c=stack[--n];stack[n-1]=op==HRP_AND?(stack[n-1]&&c):(stack[n-1]||c);}
 }
 return n==1&&stack[0];
}
int hrntx_filter_compile(hrntx_index*x,const hrdbf_area*d,const unsigned char*p,size_t len){
 cxpred q;
 x->filter=x->filter_ops=x->filter_len=0;x->filter_text=0;
 if(!len)return 1;
 if(len>200||!p)return 0;
 q.p=p;q.len=len;q.at=0;q.depth=0;q.x=x;q.d=d;
 if(!cxor(&q))return 0;
 cxws(&q);if(q.at!=len)return 0;
 x->filter=1;x->filter_text=p;x->filter_len=(unsigned)len;return 1;
}
/* Common fixed-width character-key program. The expression is persisted in
 * the existing NTX/CDX header, while the bounded component plan is transient.
 * Components: C fields, DTOS(D), UPPER/LOWER(C), LEFT/RIGHT/SUBSTR(C,...).
 * Each component has known width and offset; no variable-result functions. */
typedef struct {const unsigned char*p;size_t len,at;const hrdbf_area*d;hrntx_index*x;unsigned max;} nxkeyparse;
static void nxkws(nxkeyparse*q){while(q->at<q->len&&(q->p[q->at]==' '||q->p[q->at]=='\t'))q->at++;}
static int nxkchar(nxkeyparse*q,unsigned c){nxkws(q);if(q->at<q->len&&q->p[q->at]==c){q->at++;return 1;}return 0;}
static int nxkword(const unsigned char*p,size_t n,const char*w){
 size_t i=0;while(w[i]){if(i>=n||nxupper(p[i])!=(unsigned char)w[i])return 0;i++;}return i==n;
}
static unsigned nxkid(nxkeyparse*q,size_t*start){
 nxkws(q);*start=q->at;while(q->at<q->len&&cxidentchar(q->p[q->at]))q->at++;
 return (unsigned)(q->at-*start);
}
static int nxknum(nxkeyparse*q,unsigned*v){
 size_t start;unsigned n=0;nxkws(q);start=q->at;
 while(q->at<q->len&&q->p[q->at]>='0'&&q->p[q->at]<='9'){
  n=n*10+(q->p[q->at++]-'0');if(n>255)return 0;
 }
 if(q->at==start||!n)return 0;*v=n;return 1;
}
static int nxkcomponent(nxkeyparse*q){
 size_t at;unsigned len=nxkid(q,&at),fn=0,f,w,start=0,take,fold=0,a;
 hrntx_keypart*part;
 if(!len||q->x->key_parts>=HRNTX_KEY_PARTS)return 0;
 if(nxkchar(q,'(')){
  if(nxkword(q->p+at,len,"UPPER"))fn=1;
  else if(nxkword(q->p+at,len,"LOWER"))fn=2;
  else if(nxkword(q->p+at,len,"DTOS"))fn=3;
  else if(nxkword(q->p+at,len,"LEFT"))fn=4;
  else if(nxkword(q->p+at,len,"RIGHT"))fn=5;
  else if(nxkword(q->p+at,len,"SUBSTR"))fn=6;
  else if(nxkword(q->p+at,len,"HRES1_437"))fn=7;
  else if(nxkword(q->p+at,len,"HRES1_850"))fn=8;
  else if(nxkword(q->p+at,len,"HRES1_1252"))fn=9;
  else return 0;
  len=nxkid(q,&at);
 }
 f=hrntx_find_field(q->d,q->p+at,len);if(f>=q->d->nfields)return 0;
 w=q->d->fields[f].width;if(!w)return 0;
 if(fn==3){if(q->d->fields[f].type!='D'||w!=8)return 0;}
 else if(q->d->fields[f].type!='C')return 0;
 take=w;
 if(fn==1||fn==2)fold=fn;
 /* The persisted expression binds both the weight version and disk LDID.
  * Only a whole character field can use this transformation. */
 if(fn>=7){
  unsigned id=fn-6;
  if(!hrdbf_area_codepage(q->d)||q->d->bytes[29]!=id||q->x->key_parts)return 0;
  fold=id+2;
  if(id==3){
   const unsigned char *row=q->d->bytes+q->d->header;
   for(size_t r=0;r<q->d->count;r++,row+=q->d->record)
    if(!hrdbf_es1_apply(id,row+q->d->fields[f].offset,0,w))return 0;
  }
 }
 if(fn>=4&&fn<=6){
  if(!nxkchar(q,',')||!nxknum(q,&a))return 0;
  if(fn==6){
   if(a>w||!nxkchar(q,',')||!nxknum(q,&take))return 0;
   start=a-1;if(take>w-start)take=w-start;
  }else{
   take=a<w?a:w;if(fn==5)start=w-take;
  }
 }
 if(fn&&!nxkchar(q,')'))return 0;
 if(q->x->width+take>q->max)return 0;
 part=&q->x->key_part[q->x->key_parts++];part->field=(uint16_t)f;part->start=(unsigned char)start;part->len=(unsigned char)take;part->fold=(unsigned char)fold;
 if(q->x->key_parts==1)q->x->field=(uint16_t)f;
 q->x->width=(uint16_t)(q->x->width+take);return 1;
}
int hrntx_key_compile(hrntx_index*x,const hrdbf_area*d,const unsigned char*p,size_t len,unsigned max){
 nxkeyparse q;
 x->key_parts=x->key_len=0;x->key_text=0;x->width=0;
 if(!p||!len||len>200)return 0;
 q.p=p;q.len=len;q.at=0;q.x=x;q.d=d;q.max=max;
 if(!nxkcomponent(&q))return 0;
 while(nxkchar(&q,'+'))if(x->key_part[0].fold>=3||!nxkcomponent(&q))return 0;
 nxkws(&q);if(q.at!=len||!x->width)return 0;
 x->key_text=p;x->key_len=(unsigned)len;x->key_kind=8;return 1;
}
void hrntx_key_encode(const hrntx_index*x,const hrdbf_area*d,uint32_t rec,unsigned char*out){
 const unsigned char*row=d->bytes+d->header+(size_t)(rec-1)*d->record;unsigned i,j,k=0;
 for(i=0;i<x->key_parts;i++){
  const hrntx_keypart*t=&x->key_part[i];const unsigned char*p=row+d->fields[t->field].offset+t->start;
  if(t->fold>=3){(void)hrdbf_es1_apply(t->fold-2,p,out,t->len);return;}
  for(j=0;j<t->len;j++){unsigned c=p[j];if(t->fold==1)c=nxupper((unsigned char)c);if(t->fold==2&&c>='A'&&c<='Z')c+=32;out[k++]=(unsigned char)c;}
 }
}
int hrntx_key_uses(const hrntx_index*x,unsigned field){
 unsigned i;if(x->key_kind!=8)return x->field==field;
 for(i=0;i<x->key_parts;i++)if(x->key_part[i].field==field)return 1;
 return 0;
}
static int nxshape(hrntx_index*x,const hrdbf_area*d,const unsigned char*p,size_t len){
 unsigned field=hrntx_find_field(d,p,len),ty,w;
 x->key_parts=x->key_len=0;x->key_text=0;x->key_kind=0;
 if(field>=d->nfields)return hrntx_key_compile(x,d,p,len,255);
 ty=d->fields[field].type;w=d->fields[field].width;
 if(ty=='N'){
  if(w>16||(d->fields[field].decimals&&(unsigned)d->fields[field].decimals+2>w))return 0;
  x->key_kind=7;
 }else if(ty=='@'||ty=='T')w=17;
 else if(ty=='D'){if(w!=8)return 0;}
 else if(ty!='C')return 0;
 x->field=(uint16_t)field;x->width=(uint16_t)w;return w!=0;
}
static int nxmark(unsigned char*b,uint32_t n){unsigned char m=(unsigned char)(1u<<(n%8));if(b[n/8]&m)return 0;b[n/8]|=m;return 1;}
typedef struct {
 hrntx_index *out;const hrdbf_area*dbf;
 unsigned char *pages,*records;
 uint16_t max,item;uint32_t used;int leaf_depth;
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
/* Clipper NTX numeric keys: fixed-width zero-filled magnitude and decimal
 * separator; negative digits occupy the byte range 0x23..0x2c in reverse.
 * See B08_B09_V0013.md for the independent format reference. */
static int nxnum_key(const hrdbf_field*f,int64_t scaled,unsigned char*out){
 unsigned i,dec=f->decimals,w=f->width;uint64_t mag;
 if(!w||w>16||(dec&&dec+2>w))return 0;
 mag=scaled<0?(uint64_t)(-(scaled+1))+1:(uint64_t)scaled;
 for(i=w;i;i--){
  if(dec&&i==w-dec){out[i-1]='.';continue;}
  out[i-1]=(unsigned char)('0'+mag%10);mag/=10;
 }
 if(mag)return 0;
 if(scaled<0)for(i=0;i<w;i++)if(out[i]!='.')out[i]=(unsigned char)(0x5c-out[i]);
 return 1;
}
static int nxnum_record(const hrdbf_field*f,const unsigned char*p,unsigned char*out){
 int64_t v;return !hrdbf_number(p,f,&v)&&nxnum_key(f,v,out);
}
/* Same native NTX key representation for verification and cursor gaps. */
static int nxrecord_key(const hrntx_index*x,const hrdbf_area*d,uint32_t rec,unsigned char*out){
 const hrdbf_field*f=&d->fields[x->field];const unsigned char*p=d->bytes+d->header+(size_t)(rec-1)*d->record+f->offset;unsigned i;
 if(x->key_kind==8){hrntx_key_encode(x,d,rec,out);return 1;}
 if(f->type=='N')return nxnum_record(f,p,out);
 if(f->type=='@'||f->type=='T'){hrntx_ts_key(nx32(p),nx32(p+4),out);return 1;}
 for(i=0;i<x->width;i++)out[i]=p[i];return 1;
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
  if(!rec||rec>w->dbf->count||w->used>=w->dbf->count||!nxmark(w->records,rec-1)||hrntx_filter_match(w->out,w->dbf,rec)!=1)return HRNTX_MISMATCH;
  {unsigned char ek[255];if(!nxrecord_key(w->out,w->dbf,rec,ek)||nxcmp(b+key,ek,w->out->width))return HRNTX_MISMATCH;}
  if(w->used){hrntx_entry prev=w->out->entries[w->used-1];int c=nxcmp(b+prev.key_offset,b+key,w->out->width);
   /* TYPES-9: the first differing key pair fixes the direction (an oracle
    * descending NTX carries no header flag); every later pair must follow
    * it. Ties keep recno ascending in both directions (oracle dumps). */
   if(!c&&w->out->unique)return HRNTX_MISMATCH;
   if(w->desc<0&&c)w->desc=c>0;
   if(w->desc>0){if(c<0||(c==0&&prev.recno>=rec))return HRNTX_FORMAT;}
   else if(c>0||(c==0&&prev.recno>=rec))return HRNTX_FORMAT;}
  w->out->entries[w->used].recno=rec;w->out->entries[w->used].key_offset=key;w->used++;
 }
 return HRNTX_OK;
}
void hrntx_close(hrntx_index*x){x->bytes=0;x->size=0;x->entries=0;x->count=0;x->width=0;x->field=x->field2=0;x->desc=0;x->direction_override=0;x->key_kind=0;x->unique=x->custom=x->filter=0;x->filter_text=0;x->filter_len=x->filter_ops=0;x->key_parts=x->key_len=0;x->key_text=0;}
hrntx_error hrntx_open(hrntx_index*x,const unsigned char*b,size_t size,const hrdbf_area*d,hrntx_entry*entries,size_t cap,unsigned char*scratch,size_t scratch_size){
 uint16_t width,max,field;size_t i,len,np,nr;nxwalk w;hrntx_error e;
 hrntx_close(x);
 if(!b||size<2048||size>HRNTX_MAX_BYTES||size%1024||!d||!d->open)return HRNTX_FORMAT;
 /* NTX signature 6: standard; 7: persistent FOR. Unique word at 278,
  * descending word at 280; FOR text in the next 256-byte slot.
  * Reject unknown extension flags, nonzero reserved bytes and invalid text. */
 if(nx16(b)!=6&&nx16(b)!=7)return HRNTX_SUBSET;
 if(nx16(b+278)>1||nx16(b+280)>1)return HRNTX_SUBSET;
 x->unique=nx16(b+278)!=0;
 if(nx16(b)==7){
  size_t fl=0;while(fl<256&&b[282+fl])fl++;
  if(!fl||fl==256||!hrntx_filter_compile(x,d,b+282,fl))return HRNTX_SUBSET;
  for(i=282+fl+1;i<538;i++)if(b[i])return HRNTX_SUBSET;
 }else for(i=282;i<538;i++)if(b[i])return HRNTX_SUBSET;
 for(i=550;i<1024;i++)if(b[i])return HRNTX_SUBSET;
 width=nx16(b+14);max=nx16(b+18);
 if(!width||width>255||nx16(b+12)!=width+8||!max||max>510||nx16(b+20)!=max/2||(size_t)2+2*(max+1)+(size_t)(max+1)*(width+8)>1024)return HRNTX_FORMAT;
 for(len=0;len<256&&b[22+len];len++);if(!len||len==256)return HRNTX_SUBSET;
 if(!nxshape(x,d,b+22,len)||x->width!=width)return HRNTX_SUBSET;
 field=x->field;
 if(nx16(b+16)!=(x->key_kind==7?d->fields[field].decimals:0))return HRNTX_SUBSET;
 if(cap<d->count||(!entries&&d->count))return HRNTX_SPACE;
 np=(size/1024+7)/8;nr=((size_t)d->count+7)/8;
 if(!scratch||scratch_size<np+nr)return HRNTX_SPACE;
 for(i=0;i<np+nr;i++)scratch[i]=0;
 x->bytes=b;x->size=size;x->entries=entries;x->width=width;x->field=field;
 w.out=x;w.dbf=d;w.pages=scratch;w.records=scratch+np;w.max=max;w.item=width+8;w.used=0;w.leaf_depth=-1;w.desc=-1;
 e=nxvisit(&w,nx32(b+4),0);
 x->count=w.used;x->desc=w.desc<0?nx16(b+280)!=0:w.desc>0;
 /* Every qualifying record must appear, or its full key must be
  * represented exactly once for UNIQUE, independently of physical recno. */
 if(!e&&!x->filter&&!x->unique&&w.used!=d->count)e=HRNTX_MISMATCH;
 for(i=1;!e&&(x->filter||x->unique)&&i<=d->count;i++){
  int eligible=hrntx_filter_match(x,d,(uint32_t)i);if(eligible<0){e=HRNTX_MISMATCH;break;}
  if(eligible&&!(w.records[(i-1)/8]&(1u<<((i-1)%8)))){
  if(!x->unique)e=HRNTX_MISMATCH;
  else {unsigned char k[255];uint32_t lo=0,hi=x->count;
   if(!nxrecord_key(x,d,(uint32_t)i,k)){e=HRNTX_MISMATCH;break;}
   while(lo<hi){uint32_t mid=lo+(hi-lo)/2;int c=nxcmp(x->bytes+entries[mid].key_offset,k,x->width);if(x->desc?c>0:c<0)lo=mid+1;else hi=mid;}
   if(lo==x->count||nxcmp(x->bytes+entries[lo].key_offset,k,x->width))e=HRNTX_MISMATCH;
  }
 }
 }
 if(e){hrntx_close(x);return e;}return HRNTX_OK;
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
 * Below, the same entry semantics extend recursively to all tree levels. */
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
/* Balanced B-tree: each separator is a real entry, not duplicated in
 * children. Counting and writing use the identical layout. */
static uint32_t nxlayout(unsigned char*img,const nxsortitem*s,size_t n,
                         unsigned max,unsigned width,size_t*pages){
 size_t base=2+2*(size_t)(max+1),item=width+8,childcap=0,i,children,remain,pos=0;
 uint32_t page,child;unsigned char*p;
 if(*pages>=HRNTX_MAX_BYTES/1024)return 0;
 page=(uint32_t)(1024*(*pages)++);p=img?img+page:0;
 if(p)for(i=0;i<=max;i++)nxput16(p+2+2*i,(uint16_t)(base+i*item));
 if(n<=max){
  if(p){nxput16(p,(uint16_t)n);
   for(i=0;i<n;i++)nxputslot(p,i,base,item,0,s[i].recno,s[i].key,(uint16_t)width);
   nxputslot(p,n,base,item,0,0,0,(uint16_t)width);}
  return page;
 }
 childcap=max;
 while((uint64_t)(childcap+1)*(max+1)<(uint64_t)n+1)childcap=(childcap+1)*(max+1)-1;
 children=(n+childcap+1)/(childcap+1);
 if(children<2||children>max+1)return 0;
 remain=n-(children-1);
 if(p)nxput16(p,(uint16_t)(children-1));
 for(i=0;i<children;i++){
  size_t k=remain/children+(i<remain%children);
  child=nxlayout(img,s?s+pos:0,k,max,width,pages);
  if(!child)return 0;
  pos+=k;
  if(p)nxputslot(p,i,base,item,child,i+1<children?s[pos].recno:0,i+1<children?s[pos].key:0,(uint16_t)width);
  if(i+1<children)pos++;
 }
 return page;
}
static size_t hrntx_tree_capacity(size_t n,unsigned max){
 size_t pages=1;
 if(max<2||n>UINT32_MAX||!nxlayout(0,0,n,max,0,&pages))return 0;
 return pages*1024;
}
static void nxsort_sift(nxsortitem*s,size_t at,size_t count,unsigned width,int desc){
 while(at<count/2){
  size_t child=2*at+1;nxsortitem tmp;
  if(child+1<count&&(desc?nxentry_lt_desc(&s[child],&s[child+1],width):nxentry_lt(&s[child],&s[child+1],width)))child++;
  if(!(desc?nxentry_lt_desc(&s[at],&s[child],width):nxentry_lt(&s[at],&s[child],width)))break;
  tmp=s[at];s[at]=s[child];s[child]=tmp;at=child;
 }
}
size_t hrntx_build(unsigned char*img,const unsigned char*in,const hrntx_index*shape,
                   const hrdbf_area*d,void*sort,size_t sortbytes,unsigned char*tskeys){
 uint16_t max,width=shape->width,field=shape->field;
 size_t n=d->count,i,cap,pages=1,used=0;uint32_t root;
 nxsortitem*s;int ts,num,computed;
 if(!img||!in||!d->open||!width||!sort||sortbytes<16*n)return 0;
 computed=shape->key_kind==8;ts=!computed&&(d->fields[field].type=='@'||d->fields[field].type=='T');
 num=!computed&&d->fields[field].type=='N';
 if((ts||num||computed)&&n&&!tskeys)return 0;
 max=nx16(in+18);
 if((size_t)2+2*(max+1)+(size_t)(max+1)*(width+8)>1024)return 0;
 cap=hrntx_tree_capacity(n,max);if(!cap)return 0;
 s=(nxsortitem*)sort;
 for(i=0;i<n;i++){
  const unsigned char*fb=d->bytes+d->header+i*(size_t)d->record+d->fields[field].offset;
  {int eligible=hrntx_filter_match(shape,d,(uint32_t)i+1);if(eligible<0)return 0;if(!eligible)continue;}
  s[used].recno=(uint32_t)(i+1);
  if(computed){hrntx_key_encode(shape,d,(uint32_t)i+1,tskeys+i*width);s[used].key=tskeys+i*width;}
  else if(ts){hrntx_ts_key(nx32(fb),nx32(fb+4),tskeys+i*17);s[used].key=tskeys+i*17;}
  else if(num){if(!nxnum_record(&d->fields[field],fb,tskeys+i*width))return 0;s[used].key=tskeys+i*width;}
  else s[used].key=fb;
  used++;
 }
 n=used;
 for(i=n/2;i;i--)nxsort_sift(s,i-1,n,width,shape->desc);
 for(i=n;i>1;i--){nxsortitem tmp=s[0];s[0]=s[i-1];s[i-1]=tmp;nxsort_sift(s,0,i-1,width,shape->desc);}
 if(shape->unique){
  used=0;for(i=0;i<n;i++)if(!used||nxcmp(s[used-1].key,s[i].key,width)){
   s[used].recno=s[i].recno;s[used].key=s[i].key;used++;
  }n=used;
 }
 cap=hrntx_tree_capacity(n,max);if(!cap)return 0;
 for(i=0;i<1024;i++)img[i]=in[i];
 nxput8(img+8,0); /* rebuilt image has no free-page chain */
 for(i=1024;i<cap;i++)img[i]=0;
 root=nxlayout(img,s,n,max,width,&pages);
 if(!root||pages*1024!=cap)return 0;
 nxput8(img+4,root);
 return cap;
}
