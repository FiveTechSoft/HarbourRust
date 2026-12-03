function Main()
local h:={=>}
hb_HCaseMatch(h,.F.)
h["a"]:=1
hb_HClear(h)
? hb_HCaseMatch(h)
h["a"]:=2
? hb_HHasKey(h,"A")
return nil
