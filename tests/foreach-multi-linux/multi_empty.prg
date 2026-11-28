function main()
  local a := {}
  local b := {1, 2}
  local x, y, t := 0
  for each x, y in a, b
    t += 1
  next
  ? t
  return nil
