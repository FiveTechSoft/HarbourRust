procedure Main()
   ? ProcName()
   ? ProcLine()
   Relay(0)
   Relay(1)
   Relay(2)
   Relay(3)
   Relay(-1)
   Relay(2147483648)
   Relay(4294967296)
return

procedure Relay(depth)
   ? ProcName()
   ? ProcLine()
   Observe(depth + 0)
return

procedure Observe(depth)
   ? ProcName(depth + 0)
   ? ProcLine(depth + 0)
return
