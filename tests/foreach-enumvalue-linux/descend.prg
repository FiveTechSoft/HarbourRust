function main()
  local a := {}
  local x
  aadd( a, 10 )
  aadd( a, 20 )
  aadd( a, 30 )
  for each x in a descend
    ? x:__enumindex(), x, x:__enumisfirst(), x:__enumislast()
  next
  return nil
