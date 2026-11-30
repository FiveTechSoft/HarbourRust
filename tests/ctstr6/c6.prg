PROCEDURE Main()
   LOCAL a := "", b := "", r := 0, d := 0, i := 0, k := 0
   ? StrDiff("abc", "abd"), StrDiff("abc", "ab"), StrDiff("ab", "abc"), StrDiff("kitten", "sitting")
   ? StrDiff("abc", "abd", NIL, NIL, NIL), StrDiff("abc", "abd", 2), StrDiff("abc", "abd", 2, 4), StrDiff("ab", "abcd", 1, 2, 4)
   a := "ccbb"
   b := "cccc"
   r := 7
   d := 3
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "sitting"
   b := "aacc"
   r := 1
   d := 7
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cca"
   b := "bac"
   r := 0
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaab"
   b := "aa"
   r := 1
   d := 0
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abaa"
   b := "acbb"
   r := 0
   d := 7
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccab"
   b := "abac"
   r := 3
   d := 4
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "b"
   b := "baa"
   r := 7
   d := 4
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baa"
   b := "accc"
   r := 5
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bb"
   b := "abc"
   r := 1
   d := 6
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bacc"
   b := "cabc"
   r := 1
   d := 0
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abca"
   b := "abbc"
   r := 0
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cacc"
   b := "cbbc"
   r := 1
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcac"
   b := "bab"
   r := 4
   d := 5
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbac"
   b := "caa"
   r := 2
   d := 3
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "c"
   b := "aba"
   r := 7
   d := 7
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abaa"
   b := "ccba"
   r := 3
   d := 2
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cabc"
   b := "bcc"
   r := 6
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "a"
   b := "baba"
   r := 4
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacc"
   b := "cacb"
   r := 1
   d := 0
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abca"
   b := "ccac"
   r := 4
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbaa"
   b := "cabc"
   r := 1
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abbc"
   b := "acbc"
   r := 0
   d := 5
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccbc"
   b := "cac"
   r := 7
   d := 2
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacb"
   b := "aaaa"
   r := 4
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abaa"
   b := "aaab"
   r := 3
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acc"
   b := "cbbc"
   r := 0
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ca"
   b := "accc"
   r := 3
   d := 6
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbbc"
   b := "abcdefghij"
   r := 4
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cac"
   b := "acab"
   r := 7
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abca"
   b := "abbb"
   r := 0
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbba"
   b := "ccba"
   r := 3
   d := 0
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaca"
   b := "baca"
   r := 5
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bccc"
   b := "cbc"
   r := 7
   d := 5
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bc"
   b := "ab"
   r := 7
   d := 5
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bc"
   b := "ac"
   r := 1
   d := 7
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbb"
   b := "bbca"
   r := 2
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccbb"
   b := "caab"
   r := 0
   d := 2
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcca"
   b := "baa"
   r := 7
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bb"
   b := "aaaaaaaaaaaa"
   r := 0
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aa"
   b := "aca"
   r := 1
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accc"
   b := "cbbb"
   r := 5
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccab"
   b := "cccb"
   r := 1
   d := 0
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bab"
   b := "yellow"
   r := 0
   d := 3
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "Hello"
   r := 4
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbac"
   b := "cca"
   r := 3
   d := 2
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccac"
   b := "aaaaaaaaaaaa"
   r := 3
   d := 5
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "abac"
   r := 6
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cabc"
   b := "abcc"
   r := 5
   d := 3
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbb"
   b := "aaaaaaaaaaaa"
   r := 5
   d := 0
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babb"
   b := "aabb"
   r := 1
   d := 7
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babb"
   b := "abca"
   r := 6
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbc"
   b := "ccbb"
   r := 5
   d := 1
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babc"
   b := "cb"
   r := 4
   d := 5
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ab"
   b := "cbb"
   r := 6
   d := 7
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ba"
   b := "baac"
   r := 3
   d := 2
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcc"
   b := "ccba"
   r := 1
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abac"
   b := "abba"
   r := 7
   d := 4
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "c"
   b := "kitten"
   r := 0
   d := 2
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baba"
   b := "bcbb"
   r := 2
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bab"
   b := "cbba"
   r := 6
   d := 2
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccbc"
   b := "abac"
   r := 0
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cccb"
   b := "bbcc"
   r := 3
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abca"
   b := "acbc"
   r := 6
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbcb"
   b := "baab"
   r := 0
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ca"
   b := "ccab"
   r := 5
   d := 6
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "Hello"
   b := "bb"
   r := 3
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bc"
   b := "aabc"
   r := 5
   d := 2
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccc"
   b := "ccab"
   r := 7
   d := 1
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccab"
   b := "bacc"
   r := 2
   d := 4
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cabb"
   b := "abbc"
   r := 4
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "abba"
   r := 6
   d := 1
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caba"
   b := "bb"
   r := 0
   d := 6
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcdefghij"
   b := "bac"
   r := 2
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbba"
   b := "cbab"
   r := 4
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "jihgfedcba"
   b := "cac"
   r := 5
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbca"
   b := "bca"
   r := 3
   d := 6
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baaa"
   b := "cba"
   r := 0
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaa"
   b := "acab"
   r := 0
   d := 4
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcca"
   b := "acbc"
   r := 7
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cab"
   b := "accb"
   r := 3
   d := 6
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caba"
   b := "cbba"
   r := 2
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcb"
   b := "cbb"
   r := 3
   d := 5
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbc"
   b := "bbbc"
   r := 3
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bba"
   b := "cbb"
   r := 3
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baaa"
   b := "caca"
   r := 1
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cac"
   b := "abba"
   r := 6
   d := 0
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abba"
   b := "bccb"
   r := 5
   d := 1
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "x"
   b := "abaa"
   r := 1
   d := 7
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ba"
   b := "ca"
   r := 7
   d := 2
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacc"
   b := "bcc"
   r := 3
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baca"
   b := "bba"
   r := 0
   d := 2
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acb"
   b := "bba"
   r := 5
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcb"
   b := "bcca"
   r := 6
   d := 3
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aa"
   b := "cb"
   r := 3
   d := 2
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccbc"
   b := "bccc"
   r := 5
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaba"
   b := "bba"
   r := 0
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbab"
   b := "abaa"
   r := 5
   d := 4
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcc"
   b := "aaab"
   r := 6
   d := 2
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caab"
   b := "cbcc"
   r := 2
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacc"
   b := "aca"
   r := 5
   d := 4
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbb"
   b := "c"
   r := 5
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baba"
   b := "bbab"
   r := 5
   d := 3
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacb"
   b := "acb"
   r := 6
   d := 7
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caa"
   b := "cacc"
   r := 0
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acba"
   b := "accc"
   r := 7
   d := 6
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abac"
   b := "caba"
   r := 0
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "babb"
   r := 5
   d := 6
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccac"
   b := "acb"
   r := 0
   d := 6
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cabc"
   b := "kitten"
   r := 2
   d := 7
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcb"
   b := "jihgfedcba"
   r := 6
   d := 4
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbb"
   b := "caaa"
   r := 4
   d := 7
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baca"
   b := "bbaa"
   r := 0
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cb"
   b := "aaab"
   r := 6
   d := 6
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbc"
   b := "cacc"
   r := 0
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acaa"
   b := "cbcb"
   r := 7
   d := 4
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cc"
   b := "bbb"
   r := 7
   d := 2
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcc"
   b := "aaa"
   r := 6
   d := 7
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abbb"
   b := "aab"
   r := 5
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caaa"
   b := "ccac"
   r := 2
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baab"
   b := "cbbc"
   r := 5
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cac"
   b := "acbb"
   r := 7
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bccb"
   b := "babb"
   r := 4
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acbb"
   b := "abaa"
   r := 3
   d := 3
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aba"
   b := "c"
   r := 4
   d := 4
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ba"
   b := "ca"
   r := 1
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aca"
   b := "bab"
   r := 2
   d := 3
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "yellow"
   b := "hello"
   r := 5
   d := 3
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcba"
   b := "jihgfedcba"
   r := 2
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccba"
   b := "abca"
   r := 7
   d := 6
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caca"
   b := "ccc"
   r := 5
   d := 2
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bacc"
   b := "aacc"
   r := 6
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cccb"
   b := "bbcb"
   r := 1
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "Hello"
   b := "cccb"
   r := 4
   d := 0
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbb"
   b := "abca"
   r := 1
   d := 4
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbcc"
   b := "baca"
   r := 2
   d := 3
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbcc"
   b := "caaa"
   r := 1
   d := 5
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babc"
   b := "ccab"
   r := 4
   d := 7
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcc"
   b := "cbaa"
   r := 3
   d := 1
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caaa"
   b := "ba"
   r := 5
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abab"
   b := "caab"
   r := 6
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaca"
   b := "bab"
   r := 7
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcc"
   b := "aac"
   r := 2
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbca"
   b := "abb"
   r := 4
   d := 1
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acc"
   b := "babb"
   r := 1
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ba"
   b := "cca"
   r := 1
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcc"
   b := "abcdefghij"
   r := 5
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcbc"
   b := "bcac"
   r := 5
   d := 2
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "Hello"
   b := "aca"
   r := 0
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "a"
   b := "caba"
   r := 1
   d := 7
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bccc"
   b := "c"
   r := 1
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccb"
   b := "acbc"
   r := 2
   d := 6
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbcb"
   b := "abbb"
   r := 6
   d := 6
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babb"
   b := "aba"
   r := 7
   d := 4
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbac"
   b := "aaaa"
   r := 2
   d := 0
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ab"
   b := "yellow"
   r := 0
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abac"
   b := "aacc"
   r := 5
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "kitten"
   b := "acaa"
   r := 7
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbab"
   b := "aabc"
   r := 4
   d := 7
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "Hello"
   b := "cbab"
   r := 5
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcc"
   b := "cbaa"
   r := 0
   d := 3
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cabc"
   b := "babb"
   r := 0
   d := 3
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "kitten"
   b := "caac"
   r := 7
   d := 3
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaab"
   b := "cbbb"
   r := 2
   d := 5
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baaa"
   b := "cba"
   r := 4
   d := 0
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaca"
   b := "a"
   r := 3
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baa"
   b := "bcca"
   r := 4
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cccc"
   b := "baa"
   r := 4
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbbb"
   b := "abab"
   r := 1
   d := 7
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ca"
   b := "cbba"
   r := 7
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbc"
   b := "bbbb"
   r := 6
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cccc"
   b := "abc"
   r := 5
   d := 1
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bca"
   b := "cacb"
   r := 7
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aa"
   b := "caba"
   r := 7
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcc"
   b := "ccca"
   r := 0
   d := 3
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bacc"
   b := "caba"
   r := 4
   d := 5
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bab"
   b := "accc"
   r := 3
   d := 3
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcb"
   b := "bcaa"
   r := 4
   d := 4
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcaa"
   b := "ccba"
   r := 6
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cca"
   b := "bba"
   r := 2
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abab"
   b := "cbaa"
   r := 0
   d := 7
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbb"
   b := "acab"
   r := 0
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccaa"
   b := "cbac"
   r := 1
   d := 5
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbc"
   b := "abbb"
   r := 2
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcaa"
   b := "cbba"
   r := 0
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acbc"
   b := "ab"
   r := 4
   d := 5
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcba"
   b := "bbba"
   r := 7
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abbb"
   b := "bcab"
   r := 4
   d := 1
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "bbab"
   r := 3
   d := 5
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abac"
   b := "abac"
   r := 0
   d := 3
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbb"
   b := "acbc"
   r := 7
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcaa"
   b := "bac"
   r := 5
   d := 4
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cab"
   b := "ccbb"
   r := 2
   d := 3
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baab"
   b := "aabb"
   r := 5
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "a"
   b := "bacb"
   r := 5
   d := 3
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaba"
   b := "aacc"
   r := 1
   d := 7
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbab"
   b := "aacb"
   r := 2
   d := 4
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ab"
   b := "aaab"
   r := 3
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bc"
   b := "cca"
   r := 6
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aabc"
   b := "bcac"
   r := 2
   d := 4
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcab"
   b := "aab"
   r := 0
   d := 2
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "bbc"
   r := 7
   d := 5
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbac"
   b := "baca"
   r := 7
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccaa"
   b := "caa"
   r := 1
   d := 5
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbbc"
   b := "ba"
   r := 5
   d := 0
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcc"
   b := "caba"
   r := 5
   d := 4
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acbc"
   b := "cab"
   r := 7
   d := 3
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aab"
   b := "sitting"
   r := 1
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cacc"
   b := "acba"
   r := 1
   d := 5
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaba"
   b := "abcc"
   r := 6
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbb"
   b := "cba"
   r := 1
   d := 7
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbaa"
   b := "acbc"
   r := 4
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aabc"
   b := "abb"
   r := 7
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cca"
   b := "bccb"
   r := 3
   d := 0
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bb"
   b := "ccbc"
   r := 5
   d := 4
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "cca"
   r := 7
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbaa"
   b := "aba"
   r := 3
   d := 5
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "kitten"
   b := "ab"
   r := 2
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abab"
   b := "aaa"
   r := 1
   d := 4
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babb"
   b := "cbbc"
   r := 2
   d := 5
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbbb"
   b := "acc"
   r := 2
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caa"
   b := "abac"
   r := 4
   d := 2
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "x"
   b := "bbaa"
   r := 4
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acab"
   b := "bbac"
   r := 2
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cba"
   b := "bac"
   r := 7
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aca"
   b := "cc"
   r := 0
   d := 4
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbca"
   b := "bab"
   r := 2
   d := 4
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acbc"
   b := "aaca"
   r := 4
   d := 0
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccc"
   b := "bc"
   r := 7
   d := 6
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "aba"
   r := 2
   d := 1
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbcb"
   b := "yellow"
   r := 0
   d := 4
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaba"
   b := "bcb"
   r := 6
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accc"
   b := "acba"
   r := 4
   d := 7
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "baaa"
   r := 0
   d := 3
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccba"
   b := "aacb"
   r := 5
   d := 2
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "ccaa"
   r := 7
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aca"
   b := "bcc"
   r := 2
   d := 3
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aab"
   b := "bbbb"
   r := 6
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baab"
   b := "aaaaaaaaaaaa"
   r := 1
   d := 2
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accc"
   b := "acca"
   r := 2
   d := 7
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aba"
   b := "bbbc"
   r := 6
   d := 7
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcb"
   b := "cb"
   r := 2
   d := 7
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccb"
   b := "ccbc"
   r := 0
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbac"
   b := "cca"
   r := 1
   d := 6
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "kitten"
   b := "cbca"
   r := 1
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbaa"
   b := "accb"
   r := 1
   d := 3
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cccb"
   b := "bab"
   r := 3
   d := 5
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcac"
   b := "abcb"
   r := 0
   d := 2
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aac"
   b := "bcba"
   r := 2
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abca"
   b := "cabb"
   r := 6
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbbc"
   b := "bcbb"
   r := 3
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "hello"
   b := "abbb"
   r := 6
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbba"
   b := "kitten"
   r := 7
   d := 7
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "Hello"
   b := "abbb"
   r := 6
   d := 6
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaa"
   b := "babb"
   r := 5
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacb"
   b := "baab"
   r := 6
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbc"
   b := "bccc"
   r := 0
   d := 2
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbc"
   b := "acbb"
   r := 1
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cabc"
   b := "ccbb"
   r := 1
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accc"
   b := "aac"
   r := 4
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcdefghij"
   b := "cb"
   r := 3
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bc"
   b := "abbc"
   r := 4
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "hello"
   b := "cbb"
   r := 4
   d := 5
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caba"
   b := "ccb"
   r := 3
   d := 4
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbab"
   b := "cbb"
   r := 6
   d := 5
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbc"
   b := "bacc"
   r := 5
   d := 5
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbc"
   b := "cb"
   r := 0
   d := 7
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbab"
   b := "abc"
   r := 3
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caac"
   b := "acba"
   r := 4
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caa"
   b := "cacb"
   r := 7
   d := 0
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cabc"
   b := "bcaa"
   r := 4
   d := 7
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcc"
   b := "aaab"
   r := 6
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaba"
   b := "bcbc"
   r := 3
   d := 1
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbca"
   b := "ccc"
   r := 7
   d := 4
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ac"
   b := "cacb"
   r := 1
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbab"
   b := "baba"
   r := 0
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbab"
   b := "kitten"
   r := 5
   d := 4
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ba"
   b := "ca"
   r := 5
   d := 5
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbab"
   b := "baab"
   r := 2
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcba"
   b := "bccc"
   r := 0
   d := 3
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaa"
   b := "cbba"
   r := 6
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abc"
   b := "cccb"
   r := 7
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ca"
   b := "cbb"
   r := 4
   d := 4
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bccc"
   b := "sitting"
   r := 0
   d := 2
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baba"
   b := "acab"
   r := 4
   d := 3
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "a"
   b := "cacb"
   r := 0
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acc"
   b := "bcab"
   r := 4
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ab"
   b := "bbbc"
   r := 3
   d := 6
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abab"
   b := "aaac"
   r := 2
   d := 5
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbaa"
   b := "caab"
   r := 6
   d := 4
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaaaaaaaaaa"
   b := "acba"
   r := 3
   d := 5
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaca"
   b := "cac"
   r := 1
   d := 1
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbb"
   b := "bcb"
   r := 7
   d := 7
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaac"
   b := "cbba"
   r := 7
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "cacc"
   r := 6
   d := 4
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caab"
   b := "bbcc"
   r := 2
   d := 5
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cba"
   b := "cbbc"
   r := 2
   d := 4
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cac"
   b := "abba"
   r := 6
   d := 4
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacc"
   b := "aa"
   r := 7
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baba"
   b := "cbbc"
   r := 4
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbc"
   b := "aaa"
   r := 2
   d := 1
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abab"
   b := "bacb"
   r := 5
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcaa"
   b := "ba"
   r := 7
   d := 2
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abc"
   b := "bbbb"
   r := 7
   d := 4
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cacb"
   b := "cbac"
   r := 2
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baca"
   b := "ccb"
   r := 7
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "Hello"
   r := 6
   d := 1
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbcb"
   b := "ab"
   r := 4
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbaa"
   b := "babb"
   r := 5
   d := 3
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "yellow"
   b := "abba"
   r := 5
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccc"
   b := "abb"
   r := 0
   d := 4
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "b"
   b := "aacb"
   r := 5
   d := 7
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abba"
   b := "cbac"
   r := 7
   d := 0
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcbc"
   b := "cacc"
   r := 0
   d := 3
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babb"
   b := "abaa"
   r := 4
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaa"
   b := "aaca"
   r := 0
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acb"
   b := "baba"
   r := 5
   d := 0
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abb"
   b := "cccc"
   r := 0
   d := 3
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caaa"
   b := "c"
   r := 4
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbaa"
   b := "bbba"
   r := 1
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbac"
   b := "accb"
   r := 0
   d := 0
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acab"
   b := "bbcb"
   r := 6
   d := 5
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caaa"
   b := "ccbb"
   r := 5
   d := 4
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abc"
   b := "bbcb"
   r := 1
   d := 4
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abca"
   b := "aacb"
   r := 3
   d := 0
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbac"
   b := "abbb"
   r := 2
   d := 5
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaa"
   b := "cca"
   r := 5
   d := 5
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcc"
   b := "ac"
   r := 0
   d := 6
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbab"
   b := "bba"
   r := 5
   d := 3
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aabc"
   b := "bbcb"
   r := 1
   d := 1
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcc"
   b := "sitting"
   r := 3
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaca"
   b := "baba"
   r := 1
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacb"
   b := "bccb"
   r := 0
   d := 2
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aac"
   b := "abca"
   r := 5
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcc"
   b := "cab"
   r := 7
   d := 6
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbbc"
   b := "cabc"
   r := 3
   d := 6
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bc"
   b := "ccbb"
   r := 7
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aab"
   b := "bbcc"
   r := 2
   d := 7
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accc"
   b := "bbbc"
   r := 3
   d := 7
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aab"
   b := "cac"
   r := 7
   d := 1
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacc"
   b := "cca"
   r := 1
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baaa"
   b := "abb"
   r := 2
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "bcbc"
   r := 7
   d := 3
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcb"
   b := "abac"
   r := 7
   d := 4
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aca"
   b := "bca"
   r := 7
   d := 7
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aca"
   b := "aaaaaaaaaaaa"
   r := 0
   d := 1
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caaa"
   b := "aaca"
   r := 1
   d := 5
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcbb"
   b := "abcc"
   r := 4
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aacb"
   b := "caca"
   r := 0
   d := 7
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aca"
   b := "bab"
   r := 3
   d := 5
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcc"
   b := "caba"
   r := 0
   d := 5
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "babc"
   b := "abbc"
   r := 3
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aabb"
   b := "cccc"
   r := 0
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcc"
   b := "baaa"
   r := 5
   d := 5
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abac"
   b := "c"
   r := 1
   d := 3
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbb"
   b := "cbac"
   r := 3
   d := 2
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baac"
   b := "cbca"
   r := 5
   d := 6
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccbc"
   b := "cbb"
   r := 1
   d := 1
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbbb"
   b := "acba"
   r := 7
   d := 1
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cab"
   b := "bacb"
   r := 1
   d := 7
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "hello"
   b := "caca"
   r := 3
   d := 6
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccba"
   b := "abb"
   r := 5
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baca"
   b := "ccab"
   r := 4
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acbc"
   b := "aa"
   r := 6
   d := 5
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "caca"
   r := 6
   d := 4
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbc"
   b := "bbc"
   r := 1
   d := 7
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bab"
   b := "caaa"
   r := 0
   d := 5
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bcbb"
   b := "ac"
   r := 2
   d := 7
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bccc"
   b := "aabb"
   r := 7
   d := 5
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aba"
   b := "abcc"
   r := 0
   d := 6
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acab"
   b := "bcb"
   r := 0
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbaa"
   b := "abcb"
   r := 3
   d := 7
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cca"
   b := "cacc"
   r := 1
   d := 1
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaba"
   b := "accb"
   r := 7
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cccc"
   b := "aaaa"
   r := 0
   d := 5
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ba"
   b := "bca"
   r := 5
   d := 6
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bba"
   b := "bbac"
   r := 1
   d := 1
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cba"
   b := "bab"
   r := 4
   d := 4
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acbc"
   b := "acca"
   r := 6
   d := 7
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcb"
   b := "ccbb"
   r := 2
   d := 1
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbc"
   b := "bbc"
   r := 2
   d := 2
   i := 2
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbac"
   b := "caa"
   r := 6
   d := 0
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "aaaa"
   b := "bcb"
   r := 6
   d := 2
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bb"
   b := "cbab"
   r := 1
   d := 7
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cc"
   b := "caca"
   r := 6
   d := 4
   i := 1
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abca"
   b := "baaa"
   r := 1
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abcdefghij"
   b := "abbb"
   r := 2
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbab"
   b := "baac"
   r := 4
   d := 3
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "baa"
   b := "cbcb"
   r := 7
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbcc"
   b := "bcab"
   r := 7
   d := 1
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbb"
   b := "aba"
   r := 2
   d := 6
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "cbaa"
   b := "acaa"
   r := 1
   d := 5
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bbbc"
   b := "bccc"
   r := 7
   d := 3
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "c"
   b := "caac"
   r := 6
   d := 1
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bccb"
   b := "acca"
   r := 5
   d := 5
   i := 4
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "abbc"
   b := "aac"
   r := 5
   d := 2
   i := 7
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "caa"
   b := "bcbb"
   r := 0
   d := 1
   i := 3
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "accb"
   b := "baba"
   r := 6
   d := 5
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "bab"
   b := "bacb"
   r := 1
   d := 1
   i := 6
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "acaa"
   b := "accb"
   r := 5
   d := 0
   i := 5
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
   a := "ccc"
   b := "aaaa"
   r := 4
   d := 4
   i := 0
   ? StrDiff(a, b, r, d, i), StrDiff(a, b), StrDiff(a, b, r)
RETURN
