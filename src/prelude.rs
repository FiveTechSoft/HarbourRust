// PRG prelude: clean-room library functions written in the language hbc
// already compiles. A function is appended to the program only when the
// program calls it and does not define it, so every other program is
// unchanged. Behavior comes from probing the oracle with own fixtures (see
// tests/prelude1), never from Harbour or contrib source.
use super::{tokenize, Tok};

pub(super) const TABLE: &[(&str, &str)] = &[
("addascii", r#"
FUNCTION AddAscii(cStr, nVal, nPos, lCarry)
   LOCAL nLen := Len(cStr)
   LOCAL nV := 0
   LOCAL nP := nLen
   LOCAL lC := .F.
   LOCAL nCarry, nLow, nC
   IF ValType(nVal) == "N"
      nV := Int(nVal)
   ENDIF
   IF ValType(nPos) == "N"
      nP := Int(nPos)
   ENDIF
   IF ValType(lCarry) == "L" .AND. lCarry
      lC := .T.
   ENDIF
   IF nLen == 0 .OR. nP < 1 .OR. nP > nLen
      nP := 0
   ENDIF
   DO WHILE nP >= 1
      nCarry := Int(nV / 256)
      nLow := nV - nCarry * 256
      nC := Asc(SubStr(cStr, nP, 1)) + nLow
      IF nC < 0
         nC := nC + 256
         nCarry := nCarry - 1
      ENDIF
      IF nC > 255
         nC := nC - 256
      ENDIF
      cStr := Left(cStr, nP - 1) + Chr(Int(nC)) + SubStr(cStr, nP + 1)
      IF ! lC .OR. nCarry == 0
         EXIT
      ENDIF
      nV := nCarry
      nP := nP - 1
   ENDDO
   RETURN cStr
"#),
("csetref", r#"
FUNCTION CSetRef(lNew)
   STATIC lCur := .F.
   LOCAL lOld := lCur
   IF ValType(lNew) == "L"
      IF lNew
         lCur := .T.
      ELSE
         lCur := .F.
      ENDIF
   ENDIF
   RETURN lOld
"#),
("csetatmupa", r#"
FUNCTION CSetAtMupa(lNew)
   STATIC lCur := .F.
   LOCAL lOld := lCur
   IF ValType(lNew) == "L"
      IF lNew
         lCur := .T.
      ELSE
         lCur := .F.
      ENDIF
   ENDIF
   RETURN lOld
"#),
("setatlike", r#"
FUNCTION SetAtLike(nMode, cChar)
   STATIC nCur := 0
   LOCAL nOld := nCur
   IF ValType(nMode) == "N"
      IF nMode == 0
         nCur := 0
      ENDIF
      IF nMode == 1
         nCur := 1
      ENDIF
   ENDIF
   RETURN nOld
"#),
("exponent", r#"
FUNCTION Exponent(nVal)
   LOCAL nE := 0
   LOCAL nA
   IF ValType(nVal) == "N"
      nA := Abs(nVal)
      IF nA > 0
         nE := Int(Log(nA) / Log(2))
         DO WHILE 2 ^ nE > nA
            nE := nE - 1
         ENDDO
         DO WHILE 2 ^ (nE + 1) <= nA
            nE := nE + 1
         ENDDO
      ENDIF
   ENDIF
   RETURN nE
"#),
("mantissa", r#"
FUNCTION Mantissa(nVal)
   LOCAL nRes := 0.00
   IF ValType(nVal) == "N"
      IF nVal != 0
         nRes := nVal / (2 ^ Exponent(nVal))
      ENDIF
   ENDIF
   RETURN nRes
"#),
("numline", r#"
FUNCTION NumLine(cStr, nWidth)
   LOCAL nW := 80
   LOCAL nCount := 0
   LOCAL nPos := 0
   LOCAL lWrap := .F.
   LOCAL i := 1
   LOCAL nLen := 0
   LOCAL nCh := 0
   IF ValType(nWidth) == "N"
      IF nWidth >= 1
         nW := Int(nWidth)
      ENDIF
   ENDIF
   IF ValType(cStr) == "C"
      nLen := Len(cStr)
      IF nLen > 0
         nCount := 1
         DO WHILE i <= nLen
            nCh := Asc(SubStr(cStr, i, 1))
            IF nCh == 10
               IF lWrap
                  lWrap := .F.
               ELSE
                  nCount := nCount + 1
                  nPos := 0
               ENDIF
            ELSE
               lWrap := .F.
               nPos := nPos + 1
               IF nPos == nW
                  nCount := nCount + 1
                  nPos := 0
                  lWrap := .T.
               ENDIF
            ENDIF
            i := i + 1
         ENDDO
      ENDIF
   ENDIF
   RETURN nCount
"#),
("rangerem", r#"
FUNCTION RangeRem(cFrom, cTo, cStr)
   LOCAL nA := -1
   LOCAL nB := -1
   LOCAL nR := 0
   LOCAL nLen := 0
   LOCAL i := 1
   LOCAL nCh := 0
   LOCAL cOut := ""
   LOCAL lIn := .F.
   IF ValType(cFrom) == "C"
      IF Len(cFrom) > 0
         nA := Asc(cFrom)
      ENDIF
   ENDIF
   IF ValType(cTo) == "C"
      IF Len(cTo) > 0
         nB := Asc(cTo)
      ENDIF
   ENDIF
   IF ValType(cStr) == "C"
      nLen := Len(cStr)
   ENDIF
   IF nA < 0 .OR. nB < 0
      nA := -1
   ENDIF
   DO WHILE i <= nLen
      nCh := Asc(SubStr(cStr, i, 1))
      lIn := .F.
      IF nA >= 0
         IF nA <= nB
            IF nCh >= nA .AND. nCh <= nB
               lIn := .T.
            ENDIF
         ELSE
            IF nCh >= nA .OR. nCh <= nB
               lIn := .T.
            ENDIF
         ENDIF
      ENDIF
      IF ! lIn
         cOut := cOut + Chr(nCh)
      ENDIF
      i := i + 1
   ENDDO
   RETURN cOut
"#),
("rangerepl", r#"
FUNCTION RangeRepl(cFrom, cTo, cStr, cRep)
   LOCAL nA := -1
   LOCAL nB := -1
   LOCAL nR := 0
   LOCAL nLen := 0
   LOCAL i := 1
   LOCAL nCh := 0
   LOCAL cOut := ""
   LOCAL lIn := .F.
   IF ValType(cFrom) == "C"
      IF Len(cFrom) > 0
         nA := Asc(cFrom)
      ENDIF
   ENDIF
   IF ValType(cTo) == "C"
      IF Len(cTo) > 0
         nB := Asc(cTo)
      ENDIF
   ENDIF
   IF ValType(cRep) == "C"
      IF Len(cRep) > 0
         nR := Asc(cRep)
      ENDIF
   ENDIF
   IF ValType(cRep) != "C" .AND. ValType(cRep) != "N"
      nA := -1
   ENDIF
   IF ValType(cRep) == "C"
      IF Len(cRep) == 0
         nA := -1
      ENDIF
   ENDIF
   IF ValType(cStr) == "C"
      nLen := Len(cStr)
   ENDIF
   IF nA < 0 .OR. nB < 0
      nA := -1
   ENDIF
   DO WHILE i <= nLen
      nCh := Asc(SubStr(cStr, i, 1))
      lIn := .F.
      IF nA >= 0
         IF nA <= nB
            IF nCh >= nA .AND. nCh <= nB
               lIn := .T.
            ENDIF
         ELSE
            IF nCh >= nA .OR. nCh <= nB
               lIn := .T.
            ENDIF
         ENDIF
      ENDIF
      IF lIn
         cOut := cOut + Chr(nR)
      ELSE
         cOut := cOut + Chr(nCh)
      ENDIF
      i := i + 1
   ENDDO
   RETURN cOut
"#),
("infinity", r#"
FUNCTION Infinity(lInf)
   LOCAL nRes := 93786976294838206464.00
   RETURN nRes
"#),
("wordrepl", r#"
FUNCTION WordRepl(cSearch, cStr, cRep, lMode)
   LOCAL nLen := 0
   LOCAL i := 1
   LOCAL c1 := ""
   LOCAL c2 := ""
   LOCAL lAny := .F.
   LOCAL lMulti := .F.
   LOCAL nStep := 2
   LOCAL lOk := .F.
   IF ValType(lMode) == "L" .AND. lMode
      lAny := .T.
   ENDIF
   IF ValType(cSearch) == "C" .AND. ValType(cRep) == "C"
      IF Len(cSearch) > 0 .AND. Len(cRep) > 1
         lOk := .T.
      ENDIF
   ENDIF
   IF ValType(cStr) == "C"
      nLen := Len(cStr)
   ENDIF
   IF lOk
      IF Len(cSearch) > 1
         c1 := Left(cSearch, 2)
      ENDIF
      IF Len(cSearch) < 2
         lOk := .F.
      ENDIF
      c2 := Left(cRep, 2)
   ENDIF
   lMulti := CSetAtMupa()
   DO WHILE i < nLen
      nStep := 2
      IF lAny
         nStep := 1
      ENDIF
      IF lOk
         IF SubStr(cStr, i, 2) == c1
            cStr := Left(cStr, i - 1) + c2 + SubStr(cStr, i + 2)
            IF ! (lAny .AND. lMulti)
               nStep := 2
            ENDIF
         ENDIF
      ENDIF
      i := i + nStep
   ENDDO
   RETURN cStr
"#),
];

// True when `src` calls `name(` (not as a method send) and has no
// FUNCTION/PROCEDURE definition of it.
fn calls_undefined(src: &str, name: &str) -> bool {
    let mut called = false;
    for (idx, raw) in src.lines().enumerate() {
        let low = raw.to_ascii_lowercase();
        if !low.contains(name) { continue; }
        let words: Vec<&str> = low.split(|c: char| !(c.is_ascii_alphanumeric() || c == '_')).filter(|w| !w.is_empty()).collect();
        if words.iter().take(2).any(|w| *w == "method") { continue; }
        if let Some(k) = words.iter().position(|w| *w == "function" || *w == "procedure") {
            if k <= 1 && words.get(k + 1) == Some(&name) { return false; }
        }
        let toks = match tokenize(raw, idx + 1) { Ok(t) => t, Err(_) => continue };
        for (i, t) in toks.iter().enumerate() {
            if let Tok::Ident(id) = t {
                if id.eq_ignore_ascii_case(name) && matches!(toks.get(i + 1), Some(Tok::LParen))
                    && !(i > 0 && toks[i - 1] == Tok::Colon) { called = true; }
            }
        }
    }
    called
}

fn defines(src: &str, name: &str) -> bool {
    src.lines().any(|raw| {
        let low = raw.to_ascii_lowercase();
        let words: Vec<&str> = low.split(|c: char| !(c.is_ascii_alphanumeric() || c == '_')).filter(|w| !w.is_empty()).collect();
        words.iter().position(|w| *w == "function" || *w == "procedure").map_or(false, |k| k <= 1 && words.get(k + 1) == Some(&name))
    })
}

pub(super) fn source(src: &str) -> String {
    let mut extra = String::new();
    for (name, body) in TABLE {
        let dep = (*name == "exponent" && calls_undefined(src, "mantissa") && !defines(src, "exponent"))
            || (*name == "csetatmupa" && calls_undefined(src, "wordrepl") && !defines(src, "csetatmupa"));
        if dep || calls_undefined(src, name) { extra.push_str(body); }
    }
    extra
}
