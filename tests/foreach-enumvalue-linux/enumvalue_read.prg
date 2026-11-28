function main()
  local a := {}
  local x
  aadd( a, 10 )
  aadd( a, 20 )
  aadd( a, 30 )
  for each x in a
    ? x:__enumindex(), x:__enumvalue()
  next
  return nil
