// V0005 optional object adapter; original lightweight PRG interface.
// The native API is tested separately; class compilation is experimental.
#include "hbclass.ch"

CLASS TPrinter
   METHOD New() CONSTRUCTOR
   METHOD PrintText(cTitle, cText, nLines) INLINE HrGuiPrintReport(cTitle, cText, nLines)
   METHOD PrintBrowse(hBrowse, cTitle, nRows) INLINE HrGuiPrintBrowse(hBrowse, cTitle, nRows)
ENDCLASS

METHOD New() CLASS TPrinter
RETURN Self

CLASS TReport
   DATA cTitle
   DATA hSource
   DATA nRows
   METHOD New(cTitle, hBrowse, nRows) CONSTRUCTOR
   METHOD Print() INLINE HrGuiPrintBrowse(::hSource, ::cTitle, ::nRows)
ENDCLASS

METHOD New(cTitle, hBrowse, nRows) CLASS TReport
   ::cTitle := cTitle
   ::hSource := hBrowse
   ::nRows := nRows
RETURN Self
