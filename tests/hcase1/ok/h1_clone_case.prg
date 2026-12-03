function Main()
local h:={=>},k:={=>}
hb_HCaseMatch(h,.F.)
h["Host"]:=1
k:=hb_HClone(h)
? k["HOST"],hb_HCaseMatch(k)
return nil
