procedure MAIN ( )
 local shown := "", seed := "untouched", result := 77
 ? SetAtLike( 1, "#x" )
 ? SetAtLike( , @shown ), shown
 result := SetAtLike( NIL, @seed )
 ? result, seed, SetAtLike()
 SetAtLike( , "!" )
 ? SetAtLike( , @seed ), seed, SetAtLike()
 return
