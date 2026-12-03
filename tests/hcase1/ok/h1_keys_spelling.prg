function Main()
local h:={=>},keys:=hb_HKeys(h)
hb_HCaseMatch(h,.F.)
h["Host"]:=1
h["HOST"]:=2
keys:=hb_HKeys(h)
? keys[1],hb_HKeyAt(h,1),Len(h)
return nil
