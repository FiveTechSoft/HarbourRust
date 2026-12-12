procedure MAIN ( )
 local slot := "before"
 ? SetAtLike( , @slot ), slot
 return
function SetAtLike( ignored, slot )
 HB_SYMBOL_UNUSED( ignored )
 slot := "my implementation"
 return 73
