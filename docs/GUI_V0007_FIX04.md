# V0007 FIX04 — owner-drawn buttons
Apply after FIX03. CLASSIC and SYSTEM retain native push-button style; KMANAGER, MODERN and DARK use BS_OWNERDRAW and WM_DRAWITEM with native GDI RoundRect, stock objects and SaveDC/RestoreDC. Existing button HWNDs and WM_COMMAND routing remain intact. Checkboxes and radio buttons are not changed. Theme changes send BM_SETSTYLE and invalidate the button. No new PRG API.

Validation: Python syntax, generator execution and Win64 COFF assembly succeeded. Cargo and native Windows execution were not available. The header, form background, other controls and full theme fidelity remain pending. Button corners, keyboard focus, click dispatch and repeated theme switching require native visual/regression testing. SYSTEM is not automatic yet.
