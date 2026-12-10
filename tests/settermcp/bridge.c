#ifdef TERMCP_ORACLE
void __wrap_HB_FUN_HB_SETTERMCP(void) { hb_retni(492); }
#else
#include "hbhbr.h"
HB_FUNC(HB_SETTERMCP) { hb_retni(492); }
#endif
