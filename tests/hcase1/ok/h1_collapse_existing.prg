function Main()
local h:={"a"=>1,"A"=>2},keys:=hb_HKeys(h)
? Len(h),hb_HCaseMatch(h,.F.),Len(h),h["a"],h["A"]
keys:=hb_HKeys(h)
? Len(keys),keys[1]
return nil
