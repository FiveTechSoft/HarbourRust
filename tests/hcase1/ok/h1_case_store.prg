function Main()
local h:={=>}
hb_HCaseMatch(h,.F.)
h["Host"]:=1
h["HOST"]:=2
? Len(h),h["host"],hb_HHasKey(h,"hOsT")
return nil
