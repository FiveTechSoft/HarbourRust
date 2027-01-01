/* Own MIT file adapter. Linux/Windows x86-64 snapshot adapters. */
#ifndef HRDBF_FILE_H
#define HRDBF_FILE_H
#include "hrdbf.h"
/* The whole table is snapshotted in memory: 1 GiB bounds that allocation. */
#define HRDBF_MAX_BYTES (1024u*1024u*1024u)
/* Exclusive handle, Record updates only. Keep the general writable flag
 * clear so append, table rewrites and order maintenance remain disabled. */
#define HRDBF_VFP_EDIT 4
#define HRDBF_MAX_RECORD_LOCKS 256u
typedef struct { hrdbf_area area; unsigned char *owned; size_t size;
 unsigned char *memo_owned; size_t memo_size; /* MEMO-1 (Linux): .dbt snapshot of a version 0x83 table */
 uint32_t locked_count,locked_records[HRDBF_MAX_RECORD_LOCKS];
 int mode,locked; /* 0/1 exclusive, 2 shared read, 3 shared write */
 int writable; /* readonly=.F. open: field writes and appends admitted */
#ifdef _WIN32
 void *memo_handle; /* retained sibling DBT handle */
 void *handle; /* retained exclusive OS handle; no RDD lock protocol */
#else
 long fd; /* retained O_RDWR descriptor in writable opens (fd_open set) */
 unsigned char fd_open;
 /* MEMO-2: retained O_RDWR descriptor on the sibling .dbt in writable
  * memo opens (memo_fd_open set); appends land there. */
 long memo_fd; unsigned char memo_fd_open;
#endif
 /* D1.1: OS-layer rejection reason (path, size, I/O). Empty on success.
  * Survives hrdbf_file_close so the caller can report after cleanup. */
 char diag[160];
} hrdbf_file;
/* Native cooperating peers only: snapshot consistency is guarded by the DBF
 * lock range; never mix with an external RDD or older runtime.
 * Decoder never keeps a live mapping of file pages.
 * writable=0 opens read-only. writable=1 requests an OS read-write open
 * (exclusive on Windows, O_RDWR on Linux), matching Harbour's exclusive
 * shared=.F./readonly=.F. open contract: it fails on read-only storage.
 * Writable opens retain the OS descriptor/handle and write field mutations
 * back immediately (pwrite/WriteFile, no implicit fsync); explicit
 * dbCommit requests OS persistence, so peers see committed records
 * through the OS cache. */
hrdbf_error hrdbf_file_open(hrdbf_file *,const char *,int writable);
hrdbf_error hrdbf_file_close(hrdbf_file *);
/* Native cooperating process locks: DBF-only, outside the file image.
 * FLock excludes the complete record lock range. The application adapter
 * also uses it for marked structural CDX with immediate bag publication. RLock reserves records individually.
 * A separate snapshot guard serializes reads and physical writes. Memo
 * tables without indexes support record locks; memo block allocation
 * is serialized by the guard. Append still requires FLock. */
#define HRDBF_RECORD_LOCK_BASE UINT64_C(0x7ffffffe00000000)
#define HRDBF_RECORD_LOCK_LEN UINT64_C(0x100000000)
int hrdbf_file_lock(hrdbf_file *);
int hrdbf_file_rlock(hrdbf_file *);
int hrdbf_file_rlock_at(hrdbf_file *,uint64_t rec);
hrdbf_error hrdbf_file_runlock_at(hrdbf_file *,uint64_t rec);
static inline int hrdbf_file_has_record_lock(const hrdbf_file*f,uint64_t rec){
 unsigned i;for(i=0;i<f->locked_count;i++)if(f->locked_records[i]==rec)return 1;return 0;
}
hrdbf_error hrdbf_file_unlock(hrdbf_file *);

/* D2 (write path; OpenADS cdx_driver.cpp write/append semantics, MIT):
 * writes the owned snapshot of record recno (1-based) back to the file at
 * header + (recno-1)*record. Exact-length write; short write or I/O failure
 * is HRDBF_IO. Rejected with HRDBF_CLOSED when the open was not writable. */
hrdbf_error hrdbf_file_write_record(hrdbf_file *,uint64_t recno);

/* D2: appends one blank record (all spaces, delete flag ' '), rewrites the
 * header record count (bytes 4-7 LE) and the UTC header date (bytes 1-3,
 * year-1900), terminates the file with 0x1A, and grows the owned snapshot.
 * On success *recno receives the new 1-based record number and the area
 * count/cursor move to it. Rejected with HRDBF_CLOSED when not writable,
 * HRDBF_LIMIT past HRDBF_MAX_BYTES, HRDBF_MEMORY on allocation failure. */
hrdbf_error hrdbf_file_append(hrdbf_file *,uint32_t *recno);
/* App layer preserves byte 28 only when the production order is maintained. */
hrdbf_error hrdbf_file_append_ex(hrdbf_file *,uint32_t *recno,int preserve_structural);

/* MEMO-2: appends one memo value (len bytes) plus the 0x1A 0x1A
 * terminators to the .dbt at the header next-block pointer, oracle-measured:
 * the value always goes at the end (freed blocks are never reused), the file
 * is truncated right after the last terminator written (not block-aligned),
 * and the header next pointer (bytes 0-3 LE) advances by the blocks used.
 * The owned snapshot grows with the same bytes so reads in the same session
 * see the new value. On success *block receives the block the value went to.
 * Rejected with HRDBF_CLOSED when not a writable memo open, HRDBF_LIMIT past
 * HRDBF_MAX_BYTES, HRDBF_MEMORY on allocation failure, HRDBF_IO on OS
 * failure. */
hrdbf_error hrdbf_file_write_memo(hrdbf_file *,const unsigned char *,size_t,uint32_t *block);

#endif
