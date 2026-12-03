function Main()
#if defined( HB_COMPAT_C53 ) .and. defined( HB_LEGACY_LEVEL4 )
   QOut( "both" )
#endif
#if _SET_COUNT == 47
   QOut( "count 47" )
#endif
#if _SET_HBOUTLOGINFO > _SET_HBOUTLOG
   QOut( "outloginfo above outlog" )
#endif
return nil
