function Main()
#ifdef HB_COMPAT_C53
   QOut( "HB_COMPAT_C53 defined" )
#else
   QOut( "HB_COMPAT_C53 not defined" )
#endif
#ifdef HB_LEGACY_LEVEL4
   QOut( "HB_LEGACY_LEVEL4 defined" )
#else
   QOut( "HB_LEGACY_LEVEL4 not defined" )
#endif
#ifdef HB_LEGACY_LEVEL5
   QOut( "HB_LEGACY_LEVEL5 defined" )
#else
   QOut( "HB_LEGACY_LEVEL5 not defined" )
#endif
#ifdef HB_CLP_UNDOC
   QOut( "HB_CLP_UNDOC defined" )
#else
   QOut( "HB_CLP_UNDOC not defined" )
#endif
#ifdef HB_VER_REVID
   QOut( "HB_VER_REVID defined" )
#else
   QOut( "HB_VER_REVID not defined" )
#endif
   QOut( "rev", HB_VER_REVID )
return nil
