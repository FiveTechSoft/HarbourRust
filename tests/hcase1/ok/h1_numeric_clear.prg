function Main()
local h:={=>}
hb_HCaseMatch(h,.F.)
h[65]:=1
h[97]:=2
hb_HClear(h)
h[65]:=3
h[97]:=4
? Len(h),h[65],h[97],hb_HCaseMatch(h)
return nil
