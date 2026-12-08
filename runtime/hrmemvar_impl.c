/* Own MIT memvar storage inside the macro evaluator runtime (M0): a fixed
 * open-addressing hash maps memvar names to Dyn cells. The compiler stores
 * PRIVATE/PUBLIC values through hrmacro_set (SysV ABI, 6 args); the
 * evaluator's identifier resolution calls hrmacro_get before raising
 * BASE/1003. The Dyn cell convention: tag 0/9 int, 1 NIL, 3 logical,
 * 4 owned string (hbc_stralloc data pointer owned by hbc), 5 heap float
 * (hbc_float_new pointer, also owned by hbc's epilogue).
 * No libc: the table is a fixed static array, zero-initialized. */
#include <stdint.h>
#include <stddef.h>

#define HRMV_TABLE 256
#define HRMV_NAME_MAX 63

typedef struct {
  char name[HRMV_NAME_MAX + 1];
  uint64_t tag;
  uint64_t payload;    /* int value / string ptr / float ptr / date */
  unsigned used;
} hrmv_slot;

static hrmv_slot hrmv_table[HRMV_TABLE];

static unsigned hrmv_hash(const unsigned char *name, unsigned len){
  unsigned h = 5381u;
  for (unsigned i = 0; i < len; i++) h = h * 33u + (unsigned char)name[i];
  return h;
}

void hrmacro_set(unsigned long long tag, unsigned long long payload,
                 const unsigned char *name, unsigned long long name_len){
  if (name_len == 0 || name_len > 63) return;
  unsigned h = 5381u;
  for (unsigned long long i = 0; i < name_len; i++) h = h * 33u + (unsigned char)name[i];
  unsigned idx = h % HRMV_TABLE;
  hrmv_slot *free_slot = 0;
  for (unsigned probe = 0; probe < HRMV_TABLE; probe++) {
    hrmv_slot *k = &hrmv_table[(idx + probe) % HRMV_TABLE];
    if (!k->used) { if (!free_slot) free_slot = k; break; }
    if (k->name[0] == name[0] && 0 == __builtin_memcmp(k->name, name, name_len)) {
      k->tag = tag; k->payload = payload;
      return;
    }
  }
  if (!free_slot) return; /* table full: the named limit */
  for (unsigned long long i = 0; i < name_len; i++) free_slot->name[i] = (char)name[i];
  free_slot->name[name_len] = 0;
  free_slot->tag = tag;
  free_slot->payload = payload;
  free_slot->used = 1;
}

unsigned hrmacro_get(const unsigned char *name, unsigned long long name_len,
                     unsigned long long *tag, unsigned long long *payload){
  if (name_len == 0 || name_len > 63) return 0;
  unsigned h = 5381u;
  for (unsigned long long i = 0; i < name_len; i++) h = h * 33u + (unsigned char)name[i];
  unsigned idx = h % HRMV_TABLE;
  for (unsigned probe = 0; probe < HRMV_TABLE; probe++) {
    hrmv_slot *k = &hrmv_table[(idx + probe) % HRMV_TABLE];
    if (!k->used) return 0;
    if (k->name[0] == name[0] && 0 == __builtin_memcmp(k->name, name, name_len)) {
      *tag = k->tag; *payload = k->payload;
      return 1;
    }
  }
  return 0;
}
