/* Own MIT read-only NTX character-field codec. Written from format docs and
 * generated fixtures, not from Harbour implementation code. Experimental. */
#ifndef HRNTX_H
#define HRNTX_H
#include "hrdbf.h"
#define HRNTX_MAX_BYTES (64u*1024u*1024u)
typedef enum {HRNTX_OK,HRNTX_FORMAT,HRNTX_SUBSET,HRNTX_SPACE,HRNTX_MISMATCH,HRNTX_KEYWIDTH} hrntx_error;
typedef struct {uint32_t recno,key_offset;} hrntx_entry;
typedef struct {
 const unsigned char *bytes;size_t size;
 hrntx_entry *entries;uint32_t count;
 uint16_t width,field;
 int desc; /* TYPES-9: entries walk in descending key order (an oracle
            * descending NTX stores plain keys in reverse and its header
            * flags stay zero, so the reader detects the direction from
            * the entry order) */
} hrntx_index;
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
 dst->count=src->count;dst->width=src->width;dst->field=src->field;dst->desc=src->desc;
}
/* Prefix semantics; a query longer than key width is truncated as in oracle.
 * Result is [0,count]; count denotes no match/end. found is always set. */
uint32_t hrntx_seek(const hrntx_index*,const unsigned char*,size_t,int,int,int*);
/* D7: emit a fresh two-level NTX image from the table snapshot. img gets a
 * copy of in's 1024-byte header page (root pointer rewritten) and new pages;
 * shape supplies width/field of the admitted single-key character index.
 * sort is scratch needing 16 bytes per record (recno + pointer items).
 * TYPES-8: when the key field is a timestamp ('@'/'T'), tskeys must supply
 * 17 scratch bytes per record for the encoded ASCII keys; it is ignored
 * otherwise. Returns the image size in bytes, 0 on any failure or when the
 * leaf count exceeds one interior page (bounded subset: count <= max*max).
 * Insertion sort: bounded counts only. */
size_t hrntx_build(unsigned char*img,const unsigned char*in,const hrntx_index*shape,
                   const hrdbf_area*d,void*sort,size_t sortbytes,unsigned char*tskeys);
#endif
