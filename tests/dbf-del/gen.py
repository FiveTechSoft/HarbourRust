#!/usr/bin/env python3
"""Writes small dBASE III tables with chosen delete flags from scratch into the current directory (own generator)."""
import struct,sys
def mk(name,flags):
    fields=[(b"ID",b"N",3,0),(b"TAG",b"C",2,0)]
    rec=1+sum(f[2] for f in fields); hdr=32+32*len(fields)+1
    d=bytearray(struct.pack("<BBBBIHH",3,126,12,7,len(flags),hdr,rec))+bytes(20)
    for n,t,w,dec in fields: d+=n.ljust(11,b"\0")+t+bytes(4)+bytes([w,dec])+bytes(14)
    d+=b"\x0d"
    for i,dl in enumerate(flags): d+=(b"*" if dl else b" ")+str(i+1).rjust(3).encode()+b"x "
    d+=b"\x1a"; open(name+".dbf","wb").write(d)
mk("dd",[0,1,1,0,1,0]); mk("de",[1,1,0,1,1]); mk("da",[1,1,1]); mk("d1",[0]); mk("dz",[1])
