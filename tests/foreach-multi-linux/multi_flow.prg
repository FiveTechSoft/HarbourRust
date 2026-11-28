function main()
  local a := {1, 2, 3, 4}
  local b := {10, 20, 30, 40}
  local x, y, t := 0
  for each x, y in a, b
    if x == 1
      loop
    endif
    if x == 4
      exit
    endif
    t += x + y
  next
  ? t
  return nil
