function Main()
local h:={=>}
hb_HCaseMatch(h,.F.)
h[65]:=1
h[97]:=2
? Len(h),h[65],h[97]
return nil
