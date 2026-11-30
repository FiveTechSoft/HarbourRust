function main()
  local a := {1, 2}
  local b := {10, 20}
  local x, y
  for each x, y in a, b descend
    ? x, y, x:__enumindex(), x:__enumisfirst(), x:__enumislast()
  next
  return nil
