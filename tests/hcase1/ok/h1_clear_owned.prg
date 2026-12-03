function Main()
local h:={=>}
hb_HCaseMatch(h,.F.)
h["Host"]:="value"
hb_HClear(h)
h["Host"]:="new"
? h["HOST"],hb_HCaseMatch(h)
return nil
