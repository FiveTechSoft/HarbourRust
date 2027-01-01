/* Own MIT NTX bounded character/date/timestamp/numeric codec. Written from format docs and
 * generated fixtures, not from Harbour implementation code. Experimental. */
#ifndef HRNTX_H
#define HRNTX_H
#include "hrdbf.h"
#define HRNTX_MAX_BYTES (64u*1024u*1024u)
typedef enum {HRNTX_OK,HRNTX_FORMAT,HRNTX_SUBSET,HRNTX_SPACE,HRNTX_MISMATCH,HRNTX_KEYWIDTH} hrntx_error;
typedef struct {uint32_t recno,key_offset;} hrntx_entry;
typedef struct {uint16_t field;unsigned char start,len,fold;} hrntx_keypart;
#define HRNTX_KEY_PARTS 8
typedef struct {
 const unsigned char *bytes;size_t size;
 hrntx_entry *entries;uint32_t count;
 uint16_t width,field,field2;
 unsigned unique, custom, filter; /* nonzero when a FOR predicate exists */
 const unsigned char *filter_text; /* borrowed from index header or creation argument */
 unsigned filter_len, filter_ops;
 unsigned char filter_code[64]; /* validated postfix bytecode, no external callbacks */
 unsigned key_kind; /* 0 direct, 2 CDX numeric, 3 CDX date, 7 NTX fixed numeric, 8 computed character key */
 const unsigned char*key_text;
 unsigned key_len,key_parts;
 hrntx_keypart key_part[HRNTX_KEY_PARTS];
 unsigned direction_override; /* transient CDX view; never stored on disk */
 int desc; /* TYPES-9: entries walk in descending key order (an oracle
            * descending NTX stores plain keys in reverse and its header
            * flags stay zero, so the reader detects the direction from
            * the entry order) */
} hrntx_index;
enum { HRP_NOT=128,HRP_AND,HRP_OR,HRP_TRUE,HRP_FALSE,HRP_DELETED,HRP_NUM,HRP_NUMFIELD,HRP_STREQ };
unsigned hrntx_find_field(const hrdbf_area*,const unsigned char*,size_t);
int hrntx_filter_compile(hrntx_index*,const hrdbf_area*,const unsigned char*,size_t);
int hrntx_filter_match(const hrntx_index*,const hrdbf_area*,uint32_t); /* -1 invalid field value */
int hrntx_filter_uses(const hrntx_index*,unsigned);
int hrntx_key_compile(hrntx_index*,const hrdbf_area*,const unsigned char*,size_t,unsigned);
static inline unsigned hrntx_es1_id(const hrntx_index*x){
 return x->key_kind==8&&x->key_parts==1&&x->key_part[0].fold>=3?x->key_part[0].fold-2:0;
}
void hrntx_key_encode(const hrntx_index*,const hrdbf_area*,uint32_t,unsigned char*);
int hrntx_key_uses(const hrntx_index*,unsigned);
/* Caller provides at least dbf->count entries and scratch bytes equal to
 * ceil(file_size/1024/8) + ceil(dbf->count/8). All storage remains caller owned.
 * Output is empty on failure; workspace contents unspecified. */
hrntx_error hrntx_open(hrntx_index*,const unsigned char*,size_t,const hrdbf_area*,
                     hrntx_entry*,size_t,unsigned char*,size_t);
void hrntx_close(hrntx_index*);
/* Field-wise move: a whole-struct copy compiles to `rep movsl`, which the
 * internal assembler does not cover. */
static inline void hrntx_index_move(hrntx_index*dst,const hrntx_index*src){
 dst->bytes=src->bytes;dst->size=src->size;dst->entries=src->entries;
 dst->count=src->count;dst->width=src->width;dst->field=src->field;dst->field2=src->field2;dst->desc=src->desc;dst->direction_override=src->direction_override;dst->key_kind=src->key_kind;dst->unique=src->unique;dst->custom=src->custom;dst->filter=src->filter;
 dst->filter_text=src->filter_text;dst->filter_len=src->filter_len;dst->filter_ops=src->filter_ops;
 for(unsigned j=0;j<src->filter_ops;j++)dst->filter_code[j]=src->filter_code[j];
 dst->key_text=src->key_text;dst->key_len=src->key_len;dst->key_parts=src->key_parts;
 for(unsigned j=0;j<src->key_parts;j++){
  dst->key_part[j].field=src->key_part[j].field;dst->key_part[j].start=src->key_part[j].start;
  dst->key_part[j].len=src->key_part[j].len;dst->key_part[j].fold=src->key_part[j].fold;
 }
}
/* Prefix semantics; a query longer than key width is truncated as in oracle.
 * Result is [0,count]; count denotes no match/end. found is always set. */
uint32_t hrntx_seek(const hrntx_index*,const unsigned char*,size_t,int,int,int*);
/* D7: emit a fresh balanced NTX image from the table snapshot. img gets a
 * copy of in's 1024-byte header page (root pointer rewritten) and new pages;
 * shape supplies width/field of the admitted single-key character index.
 * sort is scratch needing 16 bytes per record (recno + pointer items).
 * TYPES-8: when the key field is a timestamp ('@'/'T'), tskeys must supply
 * 17 scratch bytes per record for the encoded ASCII keys; N fields
 * need width bytes per record for their numeric key. Otherwise ignored. Returns image size in bytes, 0 on failure or if the 64 MiB page
 * limit is exceeded. Heapsort and a balanced multi-level bulk build. */
size_t hrntx_build(unsigned char*img,const unsigned char*in,const hrntx_index*shape,
                   const hrdbf_area*d,void*sort,size_t sortbytes,unsigned char*tskeys);
#endif
