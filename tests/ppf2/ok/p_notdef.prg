function Main()
#ifdef HB_COMPAT_FOXPRO
   QOut( "HB_COMPAT_FOXPRO defined" )
#else
   QOut( "HB_COMPAT_FOXPRO not defined" )
#endif
#ifdef HB_COMPAT_XPP
   QOut( "HB_COMPAT_XPP defined" )
#else
   QOut( "HB_COMPAT_XPP not defined" )
#endif
#ifdef HB_COMPAT_CLIPPER
   QOut( "HB_COMPAT_CLIPPER defined" )
#else
   QOut( "HB_COMPAT_CLIPPER not defined" )
#endif
#ifdef HB_CLP_STRICT
   QOut( "HB_CLP_STRICT defined" )
#else
   QOut( "HB_CLP_STRICT not defined" )
#endif
#ifdef __XHARBOUR__
   QOut( "__XHARBOUR__ defined" )
#else
   QOut( "__XHARBOUR__ not defined" )
#endif
#ifdef __CLIPPER__
   QOut( "__CLIPPER__ defined" )
#else
   QOut( "__CLIPPER__ not defined" )
#endif
#ifdef HB_C52_STRICT
   QOut( "HB_C52_STRICT defined" )
#else
   QOut( "HB_C52_STRICT not defined" )
#endif
#ifdef HB_EXTENSION
   QOut( "HB_EXTENSION defined" )
#else
   QOut( "HB_EXTENSION not defined" )
#endif
return nil
