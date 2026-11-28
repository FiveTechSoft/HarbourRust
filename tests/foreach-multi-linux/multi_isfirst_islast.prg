function main()
  local a := {1, 2}
  local b := {10, 20, 30}
  local x, y
  for each x, y in a, b
    ? x:__enumindex(), x:__enumisfirst(), x:__enumislast(), y:__enumislast()
  next
  return nil
