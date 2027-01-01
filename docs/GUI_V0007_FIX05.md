# V0007 FIX05

Apply over FIX04. Correct DRAWITEMSTRUCT.CtlID offset (4, not itemID at 8) in owner-drawn button validation. No change to PRG API, events or classic rendering.

Validation: Python generator executed successfully; generated assembly compiled to Windows x64 COFF with clang. Native Windows visual execution and Cargo build not tested. Header styling and other controls remain pending.
