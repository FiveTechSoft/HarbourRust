procedure MAIN ( )
 local got := "seed"
 SetAtLike( , hb_BChar( 0 ) )
 ? SetAtLike( , @got ), Len( got ), hb_BCode( got )
 SetAtLike( , hb_BChar( 255 ) )
 ? SetAtLike( , @got ), Len( got ), hb_BCode( got )
 return
