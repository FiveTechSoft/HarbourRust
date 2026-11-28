function main()
  local a := {}
  local x
  aadd( a, "a" )
  aadd( a, "b" )
  for each x in a
    x:__enumvalue( x + "z" )
  next
  ? a[1], a[2]
  return nil
