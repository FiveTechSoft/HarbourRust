procedure Main()
   ? ProcName()
   ? ProcLine()
   Relay(0)
   Relay(1)
   Relay(2)
   Relay(3)
return

procedure Relay(depth)
   ? ProcName()
   ? ProcLine()
   Observe(depth)
return

procedure Observe(depth)
   ? ProcName(depth)
   ? ProcLine(depth)
return
