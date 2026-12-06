PROCEDURE Main()
? "[" + RangeRem("a", "z", "abc123xyz") + "]", "[" + RangeRem("0", "9", "abc123xyz") + "]", "[" + RangeRem("z", "a", "abc123xyz") + "]", "[" + RangeRem("a", "a", "banana") + "]"
? "[" + RangeRem(Chr(0), Chr(255), "abc") + "]", "[" + RangeRem("a", "z", "") + "]", "[" + RangeRem("a", "c", "abcdef") + "]", "[" + RangeRem("", "z", "abc") + "]", "[" + RangeRem("ab", "cd", "abcdef") + "]", "[" + RangeRem("a", "", "abc") + "]"
? "[" + RangeRem("c", "b", "abcd") + "]", "[" + RangeRem(Chr(200), Chr(10), Chr(5) + "a" + Chr(150) + Chr(250)) + "]"
? "[" + RangeRepl("a", "z", "abc123xyz", "*") + "]", "[" + RangeRepl("0", "9", "abc123xyz", "#") + "]", "[" + RangeRepl("z", "a", "abc123xyz", "-") + "]", "[" + RangeRepl("a", "a", "banana", "AB") + "]"
? "[" + RangeRepl("a", "z", "", "x") + "]", "[" + RangeRepl("a", "z", "abc", "") + "]", "[" + RangeRepl("", "z", "abc", "-") + "]", "[" + RangeRepl("a", "z", "abc", "-") + "]", "[" + RangeRepl("a", "c", "abcabc", "-") + "]"
RETURN
