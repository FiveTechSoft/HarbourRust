/* HarbourRust own MIT dBASE III read-only codec prototype. No Harbour code. */
#ifndef HRDBF_H
#define HRDBF_H
#include <stddef.h>
#include <stdint.h>
/* 2046 descriptors fill the 16-bit header length (32 + 2046*32 + 1 bytes);
 * real Harbour 3.2 creates and opens 2046 fields and refuses 2047
 * (measured). */
#define HRDBF_MAX_FIELDS 2046
#define HRDBF_VFP(v) ((v)==0x30||(v)==0x31||(v)==0x32)
#define HRDBF_FPT(v) ((v)==0xf5||HRDBF_VFP(v))
#define HRDBF_HAS_MEMO(b) ((b)[0]==0x83||(b)[0]==0xf5||(HRDBF_VFP((b)[0])&&((b)[28]&2)))
/* All byte slices borrow the input buffer. The caller keeps it alive and
 * immutable until close. No allocation, file I/O, locale or libc dependency. */
typedef enum { HRDBF_OK,HRDBF_FORMAT,HRDBF_VERSION,HRDBF_TYPE,HRDBF_LIMIT,
               HRDBF_DATA,HRDBF_CLOSED,HRDBF_IO,HRDBF_MEMORY } hrdbf_error;
typedef struct { unsigned char name[11],type,width,decimals; uint16_t offset; } hrdbf_field;
typedef struct {
 const unsigned char *bytes; size_t size;
 uint32_t count; uint64_t recno;
 uint16_t header,record,nfields;
 unsigned char bof,eof,open;
 /* MEMO-1: borrowed .dbt snapshot (DBT, 512-byte blocks) or NULL. Memo tables (version 0x83) open only with it. */
 const unsigned char *memo; size_t msize;
 hrdbf_field fields[HRDBF_MAX_FIELDS];
 /* D1.1: exact rejection reason, filled by hrdbf_open on failure. Empty on
  * success. Diagnostic only; never part of the accepted-format contract. */
 char diag[160];
} hrdbf_area;
typedef struct {
 unsigned char type,width,decimals; /* U (NIL) for invalid field ordinal */
 const unsigned char *text; /* C: exact width including trailing spaces */
 int64_t scaled; /* N: exact signed coefficient, divide by 10^decimals */
 /* TYPES-4: B (IEEE double) reads as a scaled numeric like N. A value whose
  * magnitude times 10^decimals does not fit int64 cannot ride in scaled;
  * then dbl_valid is 1 and dbl carries the raw value (declared gap: it
  * displays as a plain double, not the oracle's width-20 digits/stars). */
 unsigned char dbl_valid; double dbl;
 uint32_t date; /* D: YYYYMMDD, 0 for blank */
 /* TYPES-5: '@'/'T' timestamp, packed as the hbc timestamp cell: Julian
  * day in the high 32 bits, milliseconds since midnight in the low 32.
  * On disk it is two little-endian int32 in that same order. */
 uint64_t ts;
 unsigned char logical;
 size_t len; /* M: byte length of text (the text ends at the first 0x1A or the end of the .dbt) */
} hrdbf_value;
hrdbf_error hrdbf_number(const unsigned char *,const hrdbf_field *,int64_t *);
hrdbf_error hrdbf_open(hrdbf_area *,const unsigned char *,size_t);
hrdbf_error hrdbf_open_memo(hrdbf_area *,const unsigned char *,size_t,const unsigned char *,size_t);
void hrdbf_close(hrdbf_area *);
hrdbf_error hrdbf_top(hrdbf_area *);
hrdbf_error hrdbf_skip(hrdbf_area *,int64_t);
hrdbf_error hrdbf_get(const hrdbf_area *,unsigned,hrdbf_value *);
hrdbf_error hrdbf_deleted(const hrdbf_area *,unsigned char *);
#endif
