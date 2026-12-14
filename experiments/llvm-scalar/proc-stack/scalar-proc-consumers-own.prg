procedure Main()
   Probe()
return

procedure Probe()
   local depth := 0
   do while !Empty(ProcName(depth))
      ? "frame=" + ProcName(depth) + hb_eol()
      ? ProcLine(depth++)
   enddo
   ? depth
   ? Empty(ProcName(-1))
   ? Empty(ProcName(depth))
return
