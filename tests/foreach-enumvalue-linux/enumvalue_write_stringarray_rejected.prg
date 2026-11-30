function main()
  local a := {"one", "two"}
  local x
  for each x in a
    x:__enumvalue( 1 )
  next
  return nil
