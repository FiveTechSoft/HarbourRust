function main()
  local a := {"one", "two"}
  local x
  for each x in a
    x:__enumvalue()
  next
  ? a[1], a[2]
  return nil
