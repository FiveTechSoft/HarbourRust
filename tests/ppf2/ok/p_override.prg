#undef HB_COMPAT_C53
#define _SET_EXACT 99
#define HB_CLP_UNDOC 7
function Main()
#ifdef HB_COMPAT_C53
   QOut( "c53 still defined" )
#else
   QOut( "c53 undefined by the program" )
#endif
   QOut( "exact", _SET_EXACT )
   QOut( "undoc", HB_CLP_UNDOC )
   QOut( "fixed", _SET_FIXED )
return nil
