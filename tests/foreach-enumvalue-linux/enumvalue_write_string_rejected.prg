function main()
  local a := {}
  local x
  aadd( a, 10 )
  for each x in a
    x:__enumvalue( "text" )
  next
  return nil
