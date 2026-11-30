function main()
  local a := {}
  local x
  aadd( a, 10 )
  aadd( a, 20 )
  aadd( a, 30 )
  for each x in a
    x:__enumvalue( x:__enumindex() * 100 )
  next
  ? a[1], a[2], a[3]
  return nil
