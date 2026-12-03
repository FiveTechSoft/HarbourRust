function Main()
local h:={=>},k:={=>}
hb_HCaseMatch(h,.F.)
k:=hb_HClone(h)
k["Host"]:=1
? k["HOST"]
return nil
