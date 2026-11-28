function main()
  local a := {}
  local x
  aadd( a, 10 )
  aadd( a, 20 )
  aadd( a, 30 )
  aadd( a, 40 )
  for each x in a descend
    if x == 30
      loop
    endif
    if x == 10
      exit
    endif
    ? x
  next
  ? "done"
  return nil
