function main()
  local a := {1, 2}
  local b := {10, 20, 30}
  local c := {"x"}
  local x, y, z
  for each x, y, z in a, b, c
    ? x, y, z, x:__enumindex(), y:__enumindex(), z:__enumindex()
  next
  ? "end"
  return nil
