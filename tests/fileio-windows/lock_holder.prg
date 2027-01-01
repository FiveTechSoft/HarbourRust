FUNCTION Main()
   LOCAL h := FOpen("hr_b07b.bin",66)
   LOCAL k := 0
   IF h >= 0
      IF hb_FLock(h,0,5)
         k := FCreate("hr_b07b.ready")
         IF k >= 0
            FClose(k)
            DO WHILE ! File("hr_b07b.stop")
            ENDDO
         ENDIF
         ? hb_FUnlock(h,0,5)
      ENDIF
      ? FClose(h)
   ENDIF
RETURN NIL
