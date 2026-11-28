function main()
  local a := {1, 2}
  local x, y
  for each x, y in a, a
    ? x, y
  next
  return nil
