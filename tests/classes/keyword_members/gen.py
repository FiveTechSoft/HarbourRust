#!/usr/bin/env python3
"""Generates the per-word member-name probes (DATA and METHOD, one program per word and
kind) and the implicit-effect probes (a method with the name, never called explicitly).
Usage: gen.py OUTDIR. Programs are synthetic."""
import sys
from pathlib import Path
WORDS = "loop exit end next if else elseif endif do while enddo case otherwise endcase for to step in return local static function procedure class method data var self begin sequence recover with break nil and or not field memvar private public parameters init create inherit from export hidden protected endclass func proc each switch endswitch constructor".split()
IMPLICIT = "init destroy new exit error onerror msgnotfound classname classh class copy deepcopy clone isderivedfrom send dispatch super free release hash tostring asstring new2 construct".split()
DATA = '''#include "hbclass.ch"
CREATE CLASS C
   VAR %(w)s INIT 5
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS C
   ::%(w)s := ::%(w)s + 1
   RETURN Self
FUNCTION Main()
   LOCAL o := C():New()
   o:Bump()
   o:%(w)s := o:%(w)s + 10
   ? o:%(w)s
RETURN NIL
'''
METH = '''#include "hbclass.ch"
CREATE CLASS C
   METHOD %(w)s()
   METHOD Twice()
ENDCLASS
METHOD %(w)s() CLASS C
   RETURN 7
METHOD Twice() CLASS C
   RETURN ::%(w)s() * 2
FUNCTION Main()
   LOCAL o := C():New()
   ? o:%(w)s(), o:Twice()
RETURN NIL
'''
IMPL = '''#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD %(w)s()
ENDCLASS
METHOD %(w)s() CLASS P
   ? "called %(w)s"
   RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   ? "made", o:n
   o := NIL
   ? "end"
RETURN NIL
'''
out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
for w in WORDS:
    (out / ("d_%s.prg" % w)).write_text(DATA % {"w": w})
    (out / ("m_%s.prg" % w)).write_text(METH % {"w": w})
for w in IMPLICIT:
    (out / ("i_%s.prg" % w)).write_text(IMPL % {"w": w})
