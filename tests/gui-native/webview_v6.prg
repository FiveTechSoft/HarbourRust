// Native Win64 WebView2. Requires official x64 WebView2Loader.dll beside EXE
// and installed Microsoft Edge WebView2 Runtime. No internet needed for demos.
STATIC nWeb := 0

FUNCTION WebHome()
   ? "HTML:", UI_WebViewLoadHTML(nWeb, "<html><body style='font:20px Segoe UI;padding:30px'><h1>HarbourRust V0006</h1><p>HTML nativo en WebView2.</p><button onclick='this.textContent=42'>JavaScript</button></body></html>", "")
RETURN 0
FUNCTION WebMap()
   ? "Mapa:", HrGuiWebViewDemo(nWeb, 1)
RETURN 0
FUNCTION WebEarth()
   ? "Globo:", HrGuiWebViewDemo(nWeb, 2)
RETURN 0
FUNCTION WebScene()
   ? "Escena:", HrGuiWebViewDemo(nWeb, 3)
RETURN 0
FUNCTION WebState()
   ? "Estado WebView:", HrGuiWebViewStatus(nWeb), "HRESULT:", HrGuiWebViewError(nWeb)
   IF HrGuiWebViewStatus(nWeb) == 2
      ? "URL:", UI_WebViewGetUrl(nWeb)
   ENDIF
RETURN 0
FUNCTION WebJS()
   IF HrGuiWebViewStatus(nWeb) == 2
      ? "Evaluar JS:", UI_WebViewEvaluateJS(nWeb, "document.title || 'HarbourRust'")
   ENDIF
RETURN 0
FUNCTION WebResult()
   ? "Estado JS:", HrGuiWebScriptStatus(nWeb)
   IF HrGuiWebScriptStatus(nWeb) == 2
      ? "Resultado JSON:", HrGuiWebScriptResult(nWeb)
   ENDIF
RETURN 0
FUNCTION WebNavigate()
   ? "Navegar:", UI_WebViewLoad(nWeb, "https://example.com")
RETURN 0

FUNCTION Main()
   LOCAL f, w, b
   f := UI_FormNew("HarbourRust GUI V0006 - WebView2", 920, 680)
   IF f == NIL
      ? "Error GUI:", HrGuiError()
      RETURN NIL
   ENDIF
   w := UI_WebViewNew(f, 12, 65, 870, 530)
   IF w == NIL
      ? "WebView no disponible; HRESULT:", HrGuiWebLastError()
      ? "Coloca WebView2Loader.dll x64 junto al ejecutable."
      UI_FormClose(f)
      RETURN NIL
   ENDIF
   nWeb := Int(w)
   b := UI_ButtonNew(f, "HTML", 12, 15, 90, 32)
   UI_OnEvent(b, "OnClick", { || WebHome() })
   b := UI_ButtonNew(f, "Mapa", 110, 15, 90, 32)
   UI_OnEvent(b, "OnClick", { || WebMap() })
   b := UI_ButtonNew(f, "Globo", 208, 15, 90, 32)
   UI_OnEvent(b, "OnClick", { || WebEarth() })
   b := UI_ButtonNew(f, "Escena 3D", 306, 15, 100, 32)
   UI_OnEvent(b, "OnClick", { || WebScene() })
   b := UI_ButtonNew(f, "Estado", 414, 15, 100, 32)
   UI_OnEvent(b, "OnClick", { || WebState() })
   b := UI_ButtonNew(f, "Evaluar JS", 522, 15, 100, 32)
   UI_OnEvent(b, "OnClick", { || WebJS() })
   b := UI_ButtonNew(f, "Resultado", 630, 15, 100, 32)
   UI_OnEvent(b, "OnClick", { || WebResult() })
   b := UI_ButtonNew(f, "Internet", 738, 15, 125, 32)
   UI_OnEvent(b, "OnClick", { || WebNavigate() })
   ? "Estado inicial:", HrGuiWebViewStatus(w)
   HrGuiWebViewDemo(w, 1)
   UI_FormRun(f)
RETURN NIL
