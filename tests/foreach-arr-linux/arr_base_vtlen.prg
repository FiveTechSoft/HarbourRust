function main()
  local a := {}
  local x
  aadd( a, 7 )
  aadd( a, 8 )
  for each x in a
    ? valtype( x:__enumbase() ), len( x:__enumbase() )
  next
  return nil
