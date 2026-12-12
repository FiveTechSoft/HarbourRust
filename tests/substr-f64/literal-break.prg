procedure Main()
 local s := Replicate("AB",7)
 local caught
 begin sequence
  ? SubStr("readonly", Maybe(.T.), 1)
 recover using caught
  ? caught
 end sequence
 ? s
 return
function Maybe(fail)
 if fail
   Break("stopped")
 endif
 return 1.9
