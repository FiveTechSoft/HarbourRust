# V0060D — conditional/CUSTOM audit gate

This increment adds a test gate only; no compiler/runtime change. It runs the existing V0052 CUSTOM suite and adds conditional replacement/reopen tests for NTX and CDX, non-CUSTOM membership rejection, unchanged DBF bytes and NTX backup verification. Each probe has a unique name.

Current subset: FOR text, descending and structural CDX CUSTOM membership. NTX CUSTOM, arbitrary explicit keys, FOR+CUSTOM, record mutations with CUSTOM tags and external RDD parity remain unsupported or unverified. No claim of complete Harbour compatibility. Windows and Linux execution pending; Python syntax checked.
