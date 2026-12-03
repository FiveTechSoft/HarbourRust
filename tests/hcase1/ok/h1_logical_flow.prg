function Main()
local h:={=>}
if hb_HCaseMatch(h)
? "true"
endif
if !hb_HCaseMatch(h,.F.)
? "wrong"
endif
if !hb_HCaseMatch(h)
? "false"
endif
return nil
