function main()
  local a := {}
  local x
  aadd( a, 1 )
  aadd( a, 2 )
  aadd( a, 3 )
  for each x in a
    x := x * 10
  next
  ? a[1], a[2], a[3]
  return nil
