function main()
  local a := {}
  local x
  aadd( a, "ab" )
  aadd( a, "cd" )
  for each x in a
    x := upper( x )
    ? x
  next
  ? a[1], a[2]
  return nil
