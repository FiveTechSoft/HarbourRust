// Optional original class adapter. Requires gui/classes.prg.
// Experimental: native API is exercised independently.
#include "hbclass.ch"
CLASS TWebView INHERIT TControl
   METHOD New(oParent,nLeft,nTop,nWidth,nHeight) CONSTRUCTOR
   METHOD Navigate(cUrl) INLINE UI_WebViewLoad(::hCpp,cUrl)
   METHOD LoadHTML(cHTML,cBaseUrl) INLINE UI_WebViewLoadHTML(::hCpp,cHTML,cBaseUrl)
   METHOD GoBack() INLINE UI_WebViewGoBack(::hCpp)
   METHOD GoForward() INLINE UI_WebViewGoForward(::hCpp)
   METHOD Reload() INLINE UI_WebViewReload(::hCpp)
   METHOD Stop() INLINE UI_WebViewStop(::hCpp)
   METHOD EvaluateJS(cScript) INLINE UI_WebViewEvaluateJS(::hCpp,cScript)
   METHOD GetUrl() INLINE UI_WebViewGetUrl(::hCpp)
   METHOD CanGoBack() INLINE UI_WebViewCanGoBack(::hCpp)
   METHOD CanGoForward() INLINE UI_WebViewCanGoForward(::hCpp)
   METHOD Status() INLINE HrGuiWebViewStatus(::hCpp)
   METHOD ScriptStatus() INLINE HrGuiWebScriptStatus(::hCpp)
   METHOD ScriptResult() INLINE HrGuiWebScriptResult(::hCpp)
   METHOD ShowMap() INLINE HrGuiWebViewDemo(::hCpp,1)
   METHOD ShowGlobe() INLINE HrGuiWebViewDemo(::hCpp,2)
   METHOD ShowScene() INLINE HrGuiWebViewDemo(::hCpp,3)
ENDCLASS
METHOD New(oParent,nLeft,nTop,nWidth,nHeight) CLASS TWebView
   ::hCpp := UI_WebViewNew(oParent:hCpp,nLeft,nTop,nWidth,nHeight)
RETURN Self
