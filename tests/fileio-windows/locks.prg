FUNCTION Main()
   LOCAL h := FCreate("hr_b07.bin")
   LOCAL k := 0
   ? h >= 0
   ? FWrite(h,"1234567890")
   ? FClose(h)
   h := FOpen("hr_b07.bin",18)
   ? h >= 0
   k := FOpen("hr_b07.bin",66)
   ? k < 0
   ? FClose(h)
   h := FOpen("hr_b07.bin",66)
   k := FOpen("hr_b07.bin",66)
   ? h >= 0
   ? k >= 0
   ? hb_FLock(h,0,5)
   ? hb_FLock(k,0,5)
   ? hb_FLock(k,5,5)
   ? hb_FUnlock(k,5,5)
   ? hb_FUnlock(h,0,5)
   ? hb_FLock(k,0,5)
   ? hb_FUnlock(k,0,5)
   ? hb_FLock(h,4294967296,5)
   ? hb_FUnlock(h,4294967296,5)
   ? FClose(k)
   ? FClose(h)
RETURN NIL
