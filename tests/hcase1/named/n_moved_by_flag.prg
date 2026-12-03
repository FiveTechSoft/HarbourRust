function Flag(h)
h["x"]:=1
return .F.
function Main()
local h:={=>}
? hb_HCaseMatch(h,Flag(h))
return nil
