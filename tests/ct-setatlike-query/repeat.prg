procedure MAIN ( )
 local marker := "start", copy := "copy", tick := 0
 local check := 0
 for tick := 1 to 4096
  SetAtLike( , Chr( 32 + tick % 48 ) )
  SetAtLike( , @marker )
  SetAtLike( NIL, @copy )
  if marker == copy
   check += 1
  endif
 next
 ? check, marker, copy
 return
