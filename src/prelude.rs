// PRG prelude: clean-room library functions written in the language hbc
// already compiles. A function is appended to the program only when the
// program calls it and does not define it, so every other program is
// unchanged. Behavior comes from probing the oracle with own fixtures (see
// tests/prelude1), never from Harbour or contrib source.
use super::{tokenizer, Tok};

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
   STATIC nCh := 63
   LOCAL nOld := nCur
   IF ValType(nMode) == "N"
      IF nMode == -7777
         RETURN nCh
      ENDIF
   ENDIF
   IF ValType(cChar) == "C"
      IF Len(cChar) > 0
         nCh := Asc(cChar)
      ENDIF
   ENDIF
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
("atnum", r#"
FUNCTION AtNum(cSearch, cStr, nCounter, nIgnore)
   LOCAL nPos := 0
   LOCAL nLenS, nLen, nCnt, nIgn, nI, nJ, nFound, nStep, nEnd
   LOCAL lWild, lMupa, lOk
   LOCAL cWild
   IF ValType(cSearch) == "C" .AND. ValType(cStr) == "C"
      nLenS := Len(cSearch)
      nLen := Len(cStr)
      nCnt := 0
      nIgn := 0
      IF ValType(nCounter) == "N"
         nCnt := Int(nCounter)
      ENDIF
      IF ValType(nIgnore) == "N"
         nIgn := Int(nIgnore)
      ENDIF
      lWild := SetAtLike() == 1
      cWild := Chr(SetAtLike(-7777))
      lMupa := CSetAtMupa()
      nStep := nLenS
      IF lMupa
         nStep := 1
      ENDIF
      IF nLenS > 0 .AND. nCnt >= 0 .AND. nIgn >= 0 .AND. nIgn < nLen
         nEnd := nLen
         IF lWild .AND. nCnt > 0
            nEnd := nLen - 1
         ENDIF
         nI := nIgn + 1
         nFound := 0
         DO WHILE nI + nLenS - 1 <= nEnd .AND. nPos == 0
            lOk := .T.
            nJ := 1
            DO WHILE nJ <= nLenS .AND. lOk
               IF SubStr(cSearch, nJ, 1) == SubStr(cStr, nI + nJ - 1, 1)
                  nJ := nJ + 1
               ELSE
                  IF lWild .AND. SubStr(cSearch, nJ, 1) == cWild
                     nJ := nJ + 1
                  ELSE
                     lOk := .F.
                  ENDIF
               ENDIF
            ENDDO
            IF lOk
               IF nCnt == 0
                  nFound := nI
                  nI := nI + 1
               ELSE
                  nFound := nFound + 1
                  IF nFound == nCnt
                     nPos := nI
                  ELSE
                     nI := nI + nStep
                  ENDIF
               ENDIF
            ELSE
               nI := nI + 1
            ENDIF
         ENDDO
         IF nCnt == 0
            nPos := nFound
         ENDIF
      ENDIF
   ENDIF
   RETURN nPos
"#),
("afteratnum", r#"
FUNCTION AfterAtNum(cSearch, cStr, nCounter, nIgnore)
   LOCAL nPos := 0
   LOCAL cOut := ""
   LOCAL nLenS, nLen, nCnt, nIgn, nI, nJ, nFound, nStep, nEnd
   LOCAL lWild, lMupa, lOk
   LOCAL cWild
   IF ValType(cSearch) == "C" .AND. ValType(cStr) == "C"
      nLenS := Len(cSearch)
      nLen := Len(cStr)
      nCnt := 0
      nIgn := 0
      IF ValType(nCounter) == "N"
         nCnt := Int(nCounter)
      ENDIF
      IF ValType(nIgnore) == "N"
         nIgn := Int(nIgnore)
      ENDIF
      lWild := SetAtLike() == 1
      cWild := Chr(SetAtLike(-7777))
      lMupa := CSetAtMupa()
      nStep := nLenS
      IF lMupa
         nStep := 1
      ENDIF
      IF nLenS > 0 .AND. nCnt >= 0 .AND. nIgn >= 0 .AND. nIgn < nLen
         nEnd := nLen
         IF lWild .AND. nCnt > 0
            nEnd := nLen - 1
         ENDIF
         nI := nIgn + 1
         nFound := 0
         DO WHILE nI + nLenS - 1 <= nEnd .AND. nPos == 0
            lOk := .T.
            nJ := 1
            DO WHILE nJ <= nLenS .AND. lOk
               IF SubStr(cSearch, nJ, 1) == SubStr(cStr, nI + nJ - 1, 1)
                  nJ := nJ + 1
               ELSE
                  IF lWild .AND. SubStr(cSearch, nJ, 1) == cWild
                     nJ := nJ + 1
                  ELSE
                     lOk := .F.
                  ENDIF
               ENDIF
            ENDDO
            IF lOk
               IF nCnt == 0
                  nFound := nI
                  nI := nI + 1
               ELSE
                  nFound := nFound + 1
                  IF nFound == nCnt
                     nPos := nI
                  ELSE
                     nI := nI + nStep
                  ENDIF
               ENDIF
            ELSE
               nI := nI + 1
            ENDIF
         ENDDO
         IF nCnt == 0
            nPos := nFound
         ENDIF
      ENDIF
   ENDIF
   IF nPos > 0
      cOut := SubStr(cStr, nPos + Len(cSearch))
   ENDIF
   RETURN cOut
"#),
("beforatnum", r#"
FUNCTION BeforAtNum(cSearch, cStr, nCounter, nIgnore)
   LOCAL nPos := 0
   LOCAL cOut := ""
   LOCAL nLenS, nLen, nCnt, nIgn, nI, nJ, nFound, nStep, nEnd
   LOCAL lWild, lMupa, lOk
   LOCAL cWild
   IF ValType(cSearch) == "C" .AND. ValType(cStr) == "C"
      nLenS := Len(cSearch)
      nLen := Len(cStr)
      nCnt := 0
      nIgn := 0
      IF ValType(nCounter) == "N"
         nCnt := Int(nCounter)
      ENDIF
      IF ValType(nIgnore) == "N"
         nIgn := Int(nIgnore)
      ENDIF
      lWild := SetAtLike() == 1
      cWild := Chr(SetAtLike(-7777))
      lMupa := CSetAtMupa()
      nStep := nLenS
      IF lMupa
         nStep := 1
      ENDIF
      IF nLenS > 0 .AND. nCnt >= 0 .AND. nIgn >= 0 .AND. nIgn < nLen
         nEnd := nLen
         IF lWild .AND. nCnt > 0
            nEnd := nLen - 1
         ENDIF
         nI := nIgn + 1
         nFound := 0
         DO WHILE nI + nLenS - 1 <= nEnd .AND. nPos == 0
            lOk := .T.
            nJ := 1
            DO WHILE nJ <= nLenS .AND. lOk
               IF SubStr(cSearch, nJ, 1) == SubStr(cStr, nI + nJ - 1, 1)
                  nJ := nJ + 1
               ELSE
                  IF lWild .AND. SubStr(cSearch, nJ, 1) == cWild
                     nJ := nJ + 1
                  ELSE
                     lOk := .F.
                  ENDIF
               ENDIF
            ENDDO
            IF lOk
               IF nCnt == 0
                  nFound := nI
                  nI := nI + 1
               ELSE
                  nFound := nFound + 1
                  IF nFound == nCnt
                     nPos := nI
                  ELSE
                     nI := nI + nStep
                  ENDIF
               ENDIF
            ELSE
               nI := nI + 1
            ENDIF
         ENDDO
         IF nCnt == 0
            nPos := nFound
         ENDIF
      ENDIF
   ENDIF
   IF nPos > 0
      cOut := SubStr(cStr, 1, nPos - 1)
   ENDIF
   RETURN cOut
"#),
("atadjust", r#"
FUNCTION AtAdjust(cSearch, cStr, nPos, nCount, nIgnore, xFill)
   LOCAL cOut := ""
   LOCAL cWork := ""
   LOCAL nLenS, nLen, nCnt, nIgn, nTo, nI, nJ, nFound, nStep, nEnd, nHit, nAt
   LOCAL lWild, lMupa, lOk
   LOCAL cWild
   LOCAL cFill := Chr(32)
   IF ValType(cStr) == "C"
      cOut := SubStr(cStr, 1)
      IF ValType(nPos) == "N" .AND. ValType(cSearch) == "C"
         nLenS := Len(cSearch)
         nLen := Len(cStr)
         nCnt := 0
         nIgn := 0
         nTo := Int(nPos)
         IF ValType(nCount) == "N"
            nCnt := Int(nCount)
         ENDIF
         IF ValType(nIgnore) == "N"
            nIgn := Int(nIgnore)
         ENDIF
         IF ValType(xFill) == "C"
            IF Len(xFill) > 0
               cFill := SubStr(xFill, 1, 1)
            ENDIF
         ENDIF
         IF nIgn >= 0 .AND. nIgn < nLen
            cWork := SubStr(cStr, nIgn + 1)
            cOut := SubStr(cStr, nIgn + 1)
            nLen := Len(cWork)
            lWild := SetAtLike() == 1
            cWild := Chr(SetAtLike(-7777))
            lMupa := CSetAtMupa()
            nStep := nLenS
            IF lMupa
               nStep := 1
            ENDIF
            nHit := 0
            IF nLenS > 0 .AND. nCnt >= 0
               nEnd := nLen
               IF lWild .AND. nCnt > 0
                  nEnd := nLen - 1
               ENDIF
               nI := 1
               nFound := 0
               DO WHILE nI + nLenS - 1 <= nEnd .AND. nHit == 0
                  lOk := .T.
                  nJ := 1
                  DO WHILE nJ <= nLenS .AND. lOk
                     IF SubStr(cSearch, nJ, 1) == SubStr(cWork, nI + nJ - 1, 1)
                        nJ := nJ + 1
                     ELSE
                        IF lWild .AND. SubStr(cSearch, nJ, 1) == cWild
                           nJ := nJ + 1
                        ELSE
                           lOk := .F.
                        ENDIF
                     ENDIF
                  ENDDO
                  IF lOk
                     IF nCnt == 0
                        nFound := nI
                        nI := nI + 1
                     ELSE
                        nFound := nFound + 1
                        IF nFound == nCnt
                           nHit := nI
                        ELSE
                           nI := nI + nStep
                        ENDIF
                     ENDIF
                  ELSE
                     nI := nI + 1
                  ENDIF
               ENDDO
               IF nCnt == 0
                  nHit := nFound
               ENDIF
            ENDIF
            nAt := nHit
            IF nAt > 0 .AND. nTo > nAt
               cOut := SubStr(cWork, 1, nAt - 1) + Replicate(cFill, nTo - nAt) + SubStr(cWork, nAt)
            ENDIF
         ENDIF
      ENDIF
   ENDIF
   RETURN cOut
"#),
("tokensep", r#"
FUNCTION TokenSep(lMode)
   LOCAL cR := ""
   IF ValType(lMode) == "L" .AND. lMode
      cR := TkState(3, "", "")
   ELSE
      cR := TkState(2, "", "")
   ENDIF
   RETURN cR
FUNCTION TkState(nMode, cB, cA)
   STATIC sB := ""
   STATIC sA := ""
   LOCAL cR := ""
   IF nMode == 1
      sB := SubStr(cB, 1)
      sA := SubStr(cA, 1)
   ENDIF
   IF nMode == 2
      cR := SubStr(sB, 1)
   ENDIF
   IF nMode == 3
      cR := SubStr(sA, 1)
   ENDIF
   RETURN cR
"#),


("token", r#"
FUNCTION Token(cString, cDelim, nTokNum, nSkip)
   LOCAL cOut := ""
   LOCAL cD := ""
   LOCAL nWant := 0
   LOCAL nW := 0
   LOCAL n := 0
   LOCAL nL := 0
   LOCAL nIdx := 0
   LOCAL nPos := 1
   LOCAL nSt := 1
   LOCAL nRs := 1
   LOCAL nR := 0
   LOCAL nC := 0
   LOCAL nQ := 0
   LOCAL nChunk := 0
   LOCAL lTrail := .F.
   LOCAL nFnd := 0
   LOCAL nBS := 0
   LOCAL nBL := 0
   LOCAL nBR := 0
   LOCAL nLS := 0
   LOCAL nLL := 0
   LOCAL nLR := 0
   LOCAL tS := 0
   LOCAL tL := 0
   LOCAL tR := 0
   LOCAL cB := ""
   LOCAL cA := ""
   LOCAL nRes := 0
   LOCAL cHd := ""
   IF ValType(cString) == "C"
      n := Len(cString)
      cOut := SubStr(cString, 1)
      IF ValType(nTokNum) == "N"
         nWant := Int(nTokNum)
      ENDIF
      IF nWant < 0
         nWant := 0
      ENDIF

      IF ValType(cDelim) == "C"
         IF Len(cDelim) > 0
            cD := SubStr(cDelim, 1)
         ENDIF
      ENDIF
      IF Len(cD) == 0
         cD := Chr(0) + Chr(9) + Chr(10) + Chr(12) + Chr(26) + " !#%&()*+,-./:;<>?" + Chr(92) + Chr(138) + Chr(140)
      ENDIF
      IF ValType(nSkip) == "N"
         nW := Int(nSkip)
      ENDIF
      IF nW < 0
         nW := 0
      ENDIF
      nL := 0
      DO WHILE nL < n .AND. SubStr(cString, nL + 1, 1) $ cD
         nL := nL + 1
      ENDDO
      nQ := 1
      DO WHILE nW > 0 .AND. nQ <= Int(nL / nW)
         tS := nQ * nW
         tL := 0
         tR := nQ * nW
         nIdx := nIdx + 1
         IF nIdx == nWant .AND. nFnd == 0
            nFnd := 1
            nBS := tS
            nBL := tL
            nBR := tR
         ENDIF
         nLS := tS
         nLL := tL
         nLR := tR

         nQ := nQ + 1
      ENDDO
      nPos := nL + 1
      nChunk := 0
      lTrail := .F.
      nR := 0
      DO WHILE nPos <= n
         nSt := nPos
         DO WHILE nPos <= n .AND. ! (SubStr(cString, nPos, 1) $ cD)
            nPos := nPos + 1
         ENDDO
         tS := nSt
         tL := nPos - nSt
         tR := nSt
         nIdx := nIdx + 1
         IF nIdx == nWant .AND. nFnd == 0
            nFnd := 1
            nBS := tS
            nBL := tL
            nBR := tR
         ENDIF
         nLS := tS
         nLL := tL
         nLR := tR

         nRs := nPos
         nR := 0
         DO WHILE nPos <= n .AND. SubStr(cString, nPos, 1) $ cD
            nPos := nPos + 1
            nR := nR + 1
         ENDDO
         IF nR == 0
            EXIT
         ENDIF
         nC := 1
         IF nW > 0
            nC := Int((nR + nW - 1) / nW)
         ENDIF
         nQ := 1
         DO WHILE nQ < nC
            tS := nRs + nQ * nW
            tL := 0
            tR := nRs + nQ * nW
            nIdx := nIdx + 1
         IF nIdx == nWant .AND. nFnd == 0
            nFnd := 1
            nBS := tS
            nBL := tL
            nBR := tR
         ENDIF
         nLS := tS
         nLL := tL
         nLR := tR

            nQ := nQ + 1
         ENDDO
         lTrail := nPos > n
         nChunk := nR - (nC - 1) * nW
      ENDDO
      nRes := 0
      IF nIdx > 0
         nRes := 1
         IF nW > 0 .AND. nL == n .AND. n > 0
            IF nL - Int(nL / nW) * nW != 0
               nRes := 0
            ENDIF
         ELSE
            IF nW >= 1 .AND. lTrail .AND. nChunk >= 2
               nRes := 0
            ENDIF
         ENDIF
      ENDIF
      IF nFnd == 1
         cHd := SubStr(cString, nBS, nBL)
      ELSE
         IF nRes == 1 .AND. nWant == 0
            cHd := SubStr(cString, nLS, nLL)
         ENDIF
      ENDIF
      IF nIdx > 0
         IF nFnd == 1
            nLS := nBS
            nLL := nBL
         ENDIF
         IF nLS > 1
            cB := SubStr(cString, nLS - 1, 1)
         ENDIF
         IF nLS + nLL <= n
            cA := SubStr(cString, nLS + nLL, 1)
         ENDIF
      ENDIF
      TkState(1, cB, cA)

   ENDIF
   RETURN cHd
"#),
("attoken", r#"
FUNCTION AtToken(cString, cDelim, nTokNum, nSkip)
   LOCAL cOut := ""
   LOCAL cD := ""
   LOCAL nWant := 0
   LOCAL nW := 0
   LOCAL n := 0
   LOCAL nL := 0
   LOCAL nIdx := 0
   LOCAL nPos := 1
   LOCAL nSt := 1
   LOCAL nRs := 1
   LOCAL nR := 0
   LOCAL nC := 0
   LOCAL nQ := 0
   LOCAL nChunk := 0
   LOCAL lTrail := .F.
   LOCAL nFnd := 0
   LOCAL nBS := 0
   LOCAL nBL := 0
   LOCAL nBR := 0
   LOCAL nLS := 0
   LOCAL nLL := 0
   LOCAL nLR := 0
   LOCAL tS := 0
   LOCAL tL := 0
   LOCAL tR := 0
   LOCAL cB := ""
   LOCAL cA := ""
   LOCAL nRes := 0
   LOCAL cHd := ""
   IF ValType(cString) == "C"
      n := Len(cString)
      cOut := SubStr(cString, 1)
      IF ValType(nTokNum) == "N"
         nWant := Int(nTokNum)
      ENDIF
      IF nWant < 0
         nWant := 0
      ENDIF

      IF ValType(cDelim) == "C"
         IF Len(cDelim) > 0
            cD := SubStr(cDelim, 1)
         ENDIF
      ENDIF
      IF Len(cD) == 0
         cD := Chr(0) + Chr(9) + Chr(10) + Chr(12) + Chr(26) + " !#%&()*+,-./:;<>?" + Chr(92) + Chr(138) + Chr(140)
      ENDIF
      IF ValType(nSkip) == "N"
         nW := Int(nSkip)
      ENDIF
      IF nW < 0
         nW := 0
      ENDIF
      nL := 0
      DO WHILE nL < n .AND. SubStr(cString, nL + 1, 1) $ cD
         nL := nL + 1
      ENDDO
      nQ := 1
      DO WHILE nW > 0 .AND. nQ <= Int(nL / nW)
         tS := (nQ - 1) * nW + 1
         tL := 0
         tR := nQ * nW
         nIdx := nIdx + 1
         IF nIdx == nWant .AND. nFnd == 0
            nFnd := 1
            nBS := tS
            nBL := tL
            nBR := tR
         ENDIF
         nLS := tS
         nLL := tL
         nLR := tR

         nQ := nQ + 1
      ENDDO
      nPos := nL + 1
      nChunk := 0
      lTrail := .F.
      nR := 0
      DO WHILE nPos <= n
         nSt := nPos
         DO WHILE nPos <= n .AND. ! (SubStr(cString, nPos, 1) $ cD)
            nPos := nPos + 1
         ENDDO
         tS := nSt
         tL := nPos - nSt
         tR := nSt
         nIdx := nIdx + 1
         IF nIdx == nWant .AND. nFnd == 0
            nFnd := 1
            nBS := tS
            nBL := tL
            nBR := tR
         ENDIF
         nLS := tS
         nLL := tL
         nLR := tR

         nRs := nPos
         nR := 0
         DO WHILE nPos <= n .AND. SubStr(cString, nPos, 1) $ cD
            nPos := nPos + 1
            nR := nR + 1
         ENDDO
         IF nR == 0
            EXIT
         ENDIF
         nC := 1
         IF nW > 0
            nC := Int((nR + nW - 1) / nW)
         ENDIF
         nQ := 1
         DO WHILE nQ < nC
            tS := nRs + nQ * nW
            tL := 0
            tR := nRs + nQ * nW
            nIdx := nIdx + 1
         IF nIdx == nWant .AND. nFnd == 0
            nFnd := 1
            nBS := tS
            nBL := tL
            nBR := tR
         ENDIF
         nLS := tS
         nLL := tL
         nLR := tR

            nQ := nQ + 1
         ENDDO
         lTrail := nPos > n
         nChunk := nR - (nC - 1) * nW
      ENDDO
      nRes := 0
      IF nIdx > 0
         nRes := 1
         IF nW > 0 .AND. nL == n .AND. n > 0
            IF nL - Int(nL / nW) * nW != 0
               nRes := 0
            ENDIF
         ELSE
            IF nW >= 1 .AND. lTrail .AND. nChunk >= 2
               nRes := 0
            ENDIF
         ENDIF
      ENDIF
      IF nFnd == 1
         nBL := nBR
      ELSE
         nBL := 0
         IF nRes == 1 .AND. nWant == 0
            nBL := nLR
         ENDIF
      ENDIF
      cHd := ""

   ENDIF
   RETURN nBL
"#),
("tokenlower", r#"
FUNCTION TokenLower(cString, cDelim, nTokNum, nSkip)
   LOCAL cOut := ""
   LOCAL cD := ""
   LOCAL nWant := 0
   LOCAL nW := 0
   LOCAL n := 0
   LOCAL nL := 0
   LOCAL nIdx := 0
   LOCAL nPos := 1
   LOCAL nSt := 1
   LOCAL nRs := 1
   LOCAL nR := 0
   LOCAL nC := 0
   LOCAL nQ := 0
   LOCAL nChunk := 0
   LOCAL lTrail := .F.
   LOCAL nFnd := 0
   LOCAL nBS := 0
   LOCAL nBL := 0
   LOCAL nBR := 0
   LOCAL nLS := 0
   LOCAL nLL := 0
   LOCAL nLR := 0
   LOCAL tS := 0
   LOCAL tL := 0
   LOCAL tR := 0
   LOCAL cB := ""
   LOCAL cA := ""
   LOCAL nRes := 0
   LOCAL cHd := ""
   IF ValType(cString) == "C"
      n := Len(cString)
      cOut := SubStr(cString, 1)
      IF ValType(nTokNum) == "N"
         nWant := Int(nTokNum)
      ENDIF
      IF nWant < 0
         nWant := 0
      ENDIF

      IF ValType(cDelim) == "C"
         IF Len(cDelim) > 0
            cD := SubStr(cDelim, 1)
         ENDIF
      ENDIF
      IF Len(cD) == 0
         cD := Chr(0) + Chr(9) + Chr(10) + Chr(12) + Chr(26) + " !#%&()*+,-./:;<>?" + Chr(92) + Chr(138) + Chr(140)
      ENDIF
      IF ValType(nSkip) == "N"
         nW := Int(nSkip)
      ENDIF
      IF nW < 0
         nW := 0
      ENDIF
      nL := 0
      DO WHILE nL < n .AND. SubStr(cString, nL + 1, 1) $ cD
         nL := nL + 1
      ENDDO
      nQ := 1
      DO WHILE nW > 0 .AND. nQ <= Int(nL / nW)
         tS := (nQ - 1) * nW + 1
         tL := 0
         tR := nQ * nW
         nIdx := nIdx + 1
         IF (nWant == 0 .OR. nIdx <= nWant) .AND. tL > 0
            cOut := SubStr(cOut, 1, tS - 1) + Lower(SubStr(cOut, tS, 1)) + SubStr(cOut, tS + 1)
         ENDIF

         nQ := nQ + 1
      ENDDO
      nPos := nL + 1
      nChunk := 0
      lTrail := .F.
      nR := 0
      DO WHILE nPos <= n
         nSt := nPos
         DO WHILE nPos <= n .AND. ! (SubStr(cString, nPos, 1) $ cD)
            nPos := nPos + 1
         ENDDO
         tS := nSt
         tL := nPos - nSt
         tR := nSt
         nIdx := nIdx + 1
         IF (nWant == 0 .OR. nIdx <= nWant) .AND. tL > 0
            cOut := SubStr(cOut, 1, tS - 1) + Lower(SubStr(cOut, tS, 1)) + SubStr(cOut, tS + 1)
         ENDIF

         nRs := nPos
         nR := 0
         DO WHILE nPos <= n .AND. SubStr(cString, nPos, 1) $ cD
            nPos := nPos + 1
            nR := nR + 1
         ENDDO
         IF nR == 0
            EXIT
         ENDIF
         nC := 1
         IF nW > 0
            nC := Int((nR + nW - 1) / nW)
         ENDIF
         nQ := 1
         DO WHILE nQ < nC
            tS := nRs + nQ * nW
            tL := 0
            tR := nRs + nQ * nW
            nIdx := nIdx + 1
         IF (nWant == 0 .OR. nIdx <= nWant) .AND. tL > 0
            cOut := SubStr(cOut, 1, tS - 1) + Lower(SubStr(cOut, tS, 1)) + SubStr(cOut, tS + 1)
         ENDIF

            nQ := nQ + 1
         ENDDO
         lTrail := nPos > n
         nChunk := nR - (nC - 1) * nW
      ENDDO

   ENDIF
   RETURN cOut
"#),
("tokenupper", r#"
FUNCTION TokenUpper(cString, cDelim, nTokNum, nSkip)
   LOCAL cOut := ""
   LOCAL cD := ""
   LOCAL nWant := 0
   LOCAL nW := 0
   LOCAL n := 0
   LOCAL nL := 0
   LOCAL nIdx := 0
   LOCAL nPos := 1
   LOCAL nSt := 1
   LOCAL nRs := 1
   LOCAL nR := 0
   LOCAL nC := 0
   LOCAL nQ := 0
   LOCAL nChunk := 0
   LOCAL lTrail := .F.
   LOCAL nFnd := 0
   LOCAL nBS := 0
   LOCAL nBL := 0
   LOCAL nBR := 0
   LOCAL nLS := 0
   LOCAL nLL := 0
   LOCAL nLR := 0
   LOCAL tS := 0
   LOCAL tL := 0
   LOCAL tR := 0
   LOCAL cB := ""
   LOCAL cA := ""
   LOCAL nRes := 0
   LOCAL cHd := ""
   IF ValType(cString) == "C"
      n := Len(cString)
      cOut := SubStr(cString, 1)
      IF ValType(nTokNum) == "N"
         nWant := Int(nTokNum)
      ENDIF
      IF nWant < 0
         nWant := 0
      ENDIF

      IF ValType(cDelim) == "C"
         IF Len(cDelim) > 0
            cD := SubStr(cDelim, 1)
         ENDIF
      ENDIF
      IF Len(cD) == 0
         cD := Chr(0) + Chr(9) + Chr(10) + Chr(12) + Chr(26) + " !#%&()*+,-./:;<>?" + Chr(92) + Chr(138) + Chr(140)
      ENDIF
      IF ValType(nSkip) == "N"
         nW := Int(nSkip)
      ENDIF
      IF nW < 0
         nW := 0
      ENDIF
      nL := 0
      DO WHILE nL < n .AND. SubStr(cString, nL + 1, 1) $ cD
         nL := nL + 1
      ENDDO
      nQ := 1
      DO WHILE nW > 0 .AND. nQ <= Int(nL / nW)
         tS := (nQ - 1) * nW + 1
         tL := 0
         tR := nQ * nW
         nIdx := nIdx + 1
         IF (nWant == 0 .OR. nIdx <= nWant) .AND. tL > 0
            cOut := SubStr(cOut, 1, tS - 1) + Upper(SubStr(cOut, tS, 1)) + SubStr(cOut, tS + 1)
         ENDIF

         nQ := nQ + 1
      ENDDO
      nPos := nL + 1
      nChunk := 0
      lTrail := .F.
      nR := 0
      DO WHILE nPos <= n
         nSt := nPos
         DO WHILE nPos <= n .AND. ! (SubStr(cString, nPos, 1) $ cD)
            nPos := nPos + 1
         ENDDO
         tS := nSt
         tL := nPos - nSt
         tR := nSt
         nIdx := nIdx + 1
         IF (nWant == 0 .OR. nIdx <= nWant) .AND. tL > 0
            cOut := SubStr(cOut, 1, tS - 1) + Upper(SubStr(cOut, tS, 1)) + SubStr(cOut, tS + 1)
         ENDIF

         nRs := nPos
         nR := 0
         DO WHILE nPos <= n .AND. SubStr(cString, nPos, 1) $ cD
            nPos := nPos + 1
            nR := nR + 1
         ENDDO
         IF nR == 0
            EXIT
         ENDIF
         nC := 1
         IF nW > 0
            nC := Int((nR + nW - 1) / nW)
         ENDIF
         nQ := 1
         DO WHILE nQ < nC
            tS := nRs + nQ * nW
            tL := 0
            tR := nRs + nQ * nW
            nIdx := nIdx + 1
         IF (nWant == 0 .OR. nIdx <= nWant) .AND. tL > 0
            cOut := SubStr(cOut, 1, tS - 1) + Upper(SubStr(cOut, tS, 1)) + SubStr(cOut, tS + 1)
         ENDIF

            nQ := nQ + 1
         ENDDO
         lTrail := nPos > n
         nChunk := nR - (nC - 1) * nW
      ENDDO

   ENDIF
   RETURN cOut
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
("charsort", r#"
FUNCTION CharSort(cStr, nElem, nCmp, nIgn, nShift, nSort, lDesc)
   LOCAL nLen := 0
   LOCAL nE := 1
   LOCAL nC := 0
   LOCAL nI := 0
   LOCAL nS := 0
   LOCAL nM := 0
   LOCAL lM := .F.
   LOCAL lD := .F.
   LOCAL lOk := .F.
   LOCAL nCnt := 0
   LOCAL j := 2
   LOCAL q := 0
   LOCAL nA := 0
   LOCAL nB := 0
   LOCAL cA := ""
   LOCAL cB := ""
   LOCAL cK1 := ""
   LOCAL cK2 := ""
   LOCAL lSwap := .F.
   IF ValType(cStr) == "C"
      nLen := Len(cStr)
      lOk := .T.
   ENDIF
   IF ValType(nElem) == "N"
      nE := Int(nElem)
   ENDIF
   nC := nE
   IF ValType(nCmp) == "N"
      nC := Int(nCmp)
   ENDIF
   IF ValType(nIgn) == "N"
      nI := Int(nIgn)
   ENDIF
   IF ValType(nShift) == "N"
      nS := Int(nShift)
   ENDIF
   IF ValType(nSort) == "N"
      nM := Int(nSort)
      lM := .T.
   ENDIF
   lD := ValType(lDesc) == "L" .AND. lDesc
   IF nLen < 1 .OR. nE < 1 .OR. nC < 0 .OR. nC > nE .OR. nI < 0 .OR. nI >= nLen
      lOk := .F.
   ENDIF
   IF lOk
      IF lM
         IF nM < 0 .OR. nI + nM > nLen
            lOk := .F.
         ENDIF
      ELSE
         nM := nLen - nI
         IF nE > nM
            lOk := .F.
         ENDIF
      ENDIF
   ENDIF
   IF lOk .AND. nS >= 0 .AND. nS + nC > nE
      lOk := .F.
   ENDIF
   IF lOk
      nCnt := Int(nM / nE)
      IF nS < 0
         nCnt := 0
      ENDIF
      DO WHILE j <= nCnt
         q := j
         DO WHILE q > 1
            nA := nI + (q - 2) * nE + 1
            nB := nI + (q - 1) * nE + 1
            IF nA + nS < 1
               cK1 := ""
            ELSE
               cK1 := SubStr(cStr, nA + nS, nC)
            ENDIF
            cK2 := SubStr(cStr, nB + nS, nC)
            IF lD
               lSwap := cK1 < cK2
            ELSE
               lSwap := cK1 > cK2
            ENDIF
            IF lSwap
               cA := SubStr(cStr, nA, nE)
               cB := SubStr(cStr, nB, nE)
               cStr := Left(cStr, nA - 1) + cB + cA + SubStr(cStr, nB + nE)
               q := q - 1
            ELSE
               q := 1
            ENDIF
         ENDDO
         j := j + 1
      ENDDO
   ELSE
      cStr := ""
   ENDIF
   RETURN cStr
"#),

("ft_hex2dec", r#"
FUNCTION FT_Hex2Dec(cHex)
   LOCAL nRes := 0
   LOCAL i := 1
   LOCAL nLen := Len(cHex)
   LOCAL nCh := 0
   LOCAL nDig := 0
   LOCAL lBad := .F.
   LOCAL lLead := .T.
   DO WHILE i <= nLen
      nCh := Asc(SubStr(cHex, i, 1))
      nDig := -1
      IF nCh >= 48 .AND. nCh <= 57
         nDig := nCh - 48
      ENDIF
      IF nCh >= 65 .AND. nCh <= 70
         nDig := nCh - 55
      ENDIF
      IF nCh >= 97 .AND. nCh <= 102
         nDig := nCh - 87
      ENDIF
      IF nDig >= 0
         nRes := nRes * 16 + nDig
         lLead := .F.
      ELSE
         IF nCh == 32 .AND. lLead
            nDig := 0
         ELSE
            lBad := .T.
         ENDIF
      ENDIF
      i := i + 1
   ENDDO
   IF lBad
      nRes := 0
   ENDIF
   RETURN nRes
"#),
("ft_dec2bin", r#"
FUNCTION FT_Dec2Bin(nNum)
   LOCAL nV := Int(nNum)
   LOCAL cOut := ""
   LOCAL i := 1
   IF nV < 0
      nV := 0
   ENDIF
   IF nV > 255
      nV := 255
   ENDIF
   DO WHILE i <= 8
      IF nV - Int(nV / 2) * 2 == 1
         cOut := "1" + cOut
      ELSE
         cOut := "0" + cOut
      ENDIF
      nV := Int(nV / 2)
      i := i + 1
   ENDDO
   RETURN cOut
"#),
("ft_at2", r#"
FUNCTION FT_At2(cSearch, cStr, nOcc, lCase)
   LOCAL nN := 1
   LOCAL lSens := .T.
   LOCAL nPos := 0
   LOCAL nLast := 0
   LOCAL nCount := 0
   LOCAL nLenS := Len(cSearch)
   LOCAL nMax := Len(cStr)
   LOCAL i := 1
   IF ValType(nOcc) == "N"
      nN := Int(nOcc)
   ENDIF
   IF ValType(lCase) == "L" .AND. ! lCase
      lSens := .F.
   ENDIF
   IF ! lSens
      cSearch := Upper(cSearch)
      cStr := Upper(cStr)
   ENDIF
   IF nLenS > 0 .AND. nN >= 1
      DO WHILE i + nLenS - 1 <= nMax .AND. nCount < nN
         IF SubStr(cStr, i, nLenS) == cSearch
            nCount := nCount + 1
            nLast := i
         ENDIF
         i := i + 1
      ENDDO
      nPos := nLast
   ENDIF
   RETURN nPos
"#),
("ft_findith", r#"
FUNCTION FT_FindITH(cSearch, cStr, nOcc, lIgnore)
   LOCAL nN := nOcc - 0
   LOCAL lIc := .T.
   LOCAL nPos := 0
   LOCAL nCount := 0
   LOCAL nLenS := Len(cSearch)
   LOCAL nMax := Len(cStr)
   LOCAL i := 1
   IF ValType(lIgnore) == "L" .AND. ! lIgnore
      lIc := .F.
   ENDIF
   IF lIc
      cSearch := Upper(cSearch)
      cStr := Upper(cStr)
   ENDIF
   IF nLenS > 0 .AND. nN >= 1
      DO WHILE i + nLenS - 1 <= nMax .AND. nPos == 0
         IF SubStr(cStr, i, nLenS) == cSearch
            nCount := nCount + 1
            IF nCount == nN
               nPos := i
            ENDIF
            i := i + nLenS
         ELSE
            i := i + 1
         ENDIF
      ENDDO
   ENDIF
   RETURN nPos
"#),
("ft_esccode", r#"
FUNCTION ft_EscCode(cStr)
   LOCAL cOut := ""
   LOCAL nLen := Len(cStr)
   LOCAL i := 1
   LOCAL c, nV
   DO WHILE i <= nLen
      c := SubStr(cStr, i, 1)
      IF c == Chr(92) .AND. i < nLen
         IF SubStr(cStr, i + 1, 1) == Chr(92)
            cOut := cOut + Chr(92)
            i := i + 2
            LOOP
         ENDIF
         IF i + 3 <= nLen .AND. IsDigit(SubStr(cStr, i + 1, 1)) .AND. IsDigit(SubStr(cStr, i + 2, 1)) .AND. IsDigit(SubStr(cStr, i + 3, 1))
            nV := Val(SubStr(cStr, i + 1, 3))
            cOut := cOut + Chr(Int(nV) % 256)
            i := i + 4
            LOOP
         ENDIF
      ENDIF
      cOut := cOut + c
      i := i + 1
   ENDDO
   RETURN cOut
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
        let toks = match tokenizer::tokenize(raw, idx + 1) { Ok(t) => t, Err(_) => continue };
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

fn fam(src: &str) -> bool {
    ["atnum", "afteratnum", "beforatnum", "atadjust"].iter().any(|n| calls_undefined(src, n))
}

pub(super) fn source(src: &str) -> String {
    let mut extra = String::new();
    for (name, body) in TABLE {
        let dep = (*name == "exponent" && calls_undefined(src, "mantissa") && !defines(src, "exponent"))
            || (*name == "csetatmupa" && (calls_undefined(src, "wordrepl") || fam(src)) && !defines(src, "csetatmupa"))
            || (*name == "setatlike" && fam(src) && !defines(src, "setatlike"))
            || (*name == "atnum" && false)
            || (*name == "tokensep" && calls_undefined(src, "token") && !defines(src, "tokensep"));
        if dep || calls_undefined(src, name) { extra.push_str(body); }
    }
    extra
}
