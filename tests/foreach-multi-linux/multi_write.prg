function main()
  local a := {}
  local b := {}
  local x, y
  aadd( a, 1 )
  aadd( a, 2 )
  aadd( b, 10 )
  aadd( b, 20 )
  for each x, y in a, b
    x:__enumvalue( x * 100 )
    y:__enumvalue( y + 1 )
  next
  ? a[1], a[2], b[1], b[2]
  return nil
