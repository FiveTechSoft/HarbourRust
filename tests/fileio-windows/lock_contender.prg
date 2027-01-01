FUNCTION Main()
   LOCAL nMode := 66
   LOCAL h := FOpen("hr_b07b.bin",nMode)
   ? h >= 0
   IF h >= 0
      IF hb_FLock(h,0,5)
         ? "ACQUIRED"
         ? hb_FUnlock(h,0,5)
      ELSE
         ? "BLOCKED"
      ENDIF
      ? hb_FLock(h,5,5)
      ? hb_FUnlock(h,5,5)
      ? FClose(h)
   ENDIF
   nMode := 99
   h := FOpen("hr_b07b.bin",nMode)
   ? h < 0
RETURN NIL
