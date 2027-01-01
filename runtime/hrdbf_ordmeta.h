/* Read-only order metadata profile, shared by native and Harbour adapters.
 * Negative operation numbers identify typed convenience functions. */
#ifndef HRDBF_ORDMETA_H
#define HRDBF_ORDMETA_H
enum { HRORD_BAGNAME=-1, HRORD_BAGEXT=-2, HRORD_COUNT=-3, HRORD_INDEXKEY=-4, HRORD_KEY=-5, HRORD_FOR=-6, HRORD_UNIQUE=-7, HRORD_DESCEND=-8, HRORD_KEYVAL=-9, HRORD_KEYCOUNT=-10, HRORD_KEYNO=-11 };
static int hrord_query(int64_t op){
 switch(op){
 case 1: case 2: case 3: case 5: case 6: case 7: case 8: case 9:
 case 11: case 12: case 13: case 24: case 25: case 26:
 case 39: case 40: case 52: case 111: return 1;
 default: return 0;
 }
}
#endif
