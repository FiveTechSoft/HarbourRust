function Work()
return 1
function Main()
local h:={=>}, t:=hb_threadStart(@Work())
? hb_HCaseMatch(h,.F.)
? hb_HCaseMatch(h)
return nil
