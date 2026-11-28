function main()
  local a := {1, 2}
  local b := {10, 20}
  local c := {100, 200, 300}
  local x, y, z
  for each x, y, z in a, b, c
    ? x, y, z
  next
  return nil
