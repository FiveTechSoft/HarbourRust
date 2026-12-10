#!/usr/bin/env python3
# Generador propio TYPES-9: tablas ts.dbf (timestamp) y tc.dbf (caracter C(8)) con sus indices NTX
# DESCENDENTES tdN.ntx / tcd.ntx, en el layout medido del oraculo: cabecera igual al ascendente pero
# con el flag de descenso (palabra 280 = 1), claves en claro y entradas en orden descendente
# (empates por recno ascendente). ts.dbf: 12-10 .123, blanco, 12-09 23:59:59.999, 12-10 .122,
# 12-11 .000, 12-10 .123 (rec6 duplica la clave de rec1). tc.dbf: MANGO, blanco, APPLE, MANGO, ZEBRA.
import os, struct, sys
out = sys.argv[1] if len(sys.argv) > 1 else "."; os.makedirs(out, exist_ok=True)
def jd(y,m,d):
    a=(14-m)//12; y2=y+4800-a; m2=m+12*a-3
    return d+(153*m2+2)//5+365*y2+y2//4-y2//100+y2//400-32045
def ms(h,mi,s,mil): return h*3600000+mi*60000+s*1000+mil
def key(j,m):
    if not j and not m: return b"0"*17
    z=j-2440588+719468; era=z//146097; doe=z-era*146097
    yoe=(doe-doe//1460+doe//36524-doe//146096)//365
    y=yoe+era*400; doy=doe-(365*yoe+yoe//4-yoe//100)
    mp=(5*doy+2)//153; d=doy-(153*mp+2)//5+1; mo=mp+3 if mp<10 else mp-9
    if mo<=2: y+=1
    hh=m//3600000; m%=3600000; mi=m//60000; m%=60000; ss=m//1000; ff=m%1000
    return ("%04d%02d%02d%02d%02d%02d%03d" % (y,mo,d,hh,mi,ss,ff)).encode()
def dbf(name,ftype,fwidth,rows,pack):
    h=bytearray(65); h[0]=3; h[1],h[2],h[3]=26,12,10
    struct.pack_into('<I',h,4,len(rows)); struct.pack_into('<HH',h,8,65,1+fwidth)
    f=bytearray(32); f[0:2]=name; f[11]=ftype; f[16]=fwidth
    h[32:64]=f; h[64]=0x0D
    d=bytearray(bytes(h))
    for r in rows: d += b" " + pack(r)
    d += b"\x1a"
    return bytes(d)
def ntx(keyexpr,fwidth,entries):
    # entries: lista (recno, clave bytes) YA en orden descendente
    item=fwidth+8; mx=36 if fwidth==17 else 54
    b=bytearray(2048)
    struct.pack_into('<H',b,0,6); struct.pack_into('<H',b,2,1)
    struct.pack_into('<I',b,4,1024); struct.pack_into('<H',b,12,item)
    struct.pack_into('<H',b,14,fwidth); struct.pack_into('<H',b,18,mx); struct.pack_into('<H',b,20,mx//2)
    b[22:22+len(keyexpr)]=keyexpr
    struct.pack_into('<H',b,280,1)  # flag de descenso medido en el oraculo
    struct.pack_into('<H',b,1024,len(entries))
    base=2+2*(mx+1)
    for slot,(rec,k) in enumerate(entries):
        off=base+item*slot
        struct.pack_into('<H',b,1024+2+2*slot,off)
        struct.pack_into('<II',b,1024+off,0,rec)
        b[1024+off+8:1024+off+8+len(k)]=k
    struct.pack_into('<H',b,1024+2+2*len(entries),base+item*len(entries))
    return bytes(b)
tsrows=[(jd(2026,12,10),ms(7,30,0,123)),None,(jd(2026,12,9),ms(23,59,59,999)),(jd(2026,12,10),ms(7,30,0,122)),(jd(2026,12,11),0),(jd(2026,12,10),ms(7,30,0,123))]
tsent=sorted(range(1,7), key=lambda i:(key(*(tsrows[i-1] or (0,0))), i), reverse=True)
# empate por recno ascendente: sorted estable con clave invertida no basta; orden explicito:
tsent=sorted(range(1,7), key=lambda i:(key(*(tsrows[i-1] or (0,0))), -i), reverse=True)
tsdbf=dbf(b"TF",0x40,8,tsrows,lambda r: struct.pack("<ii",*r) if r else b"\0"*8)
tsntx=ntx(b"TF",17,[(i,key(*(tsrows[i-1] or (0,0)))) for i in tsent])
tcrows=[b"MANGO   ",b"        ",b"APPLE   ",b"MANGO   ",b"ZEBRA   "]
tcent=sorted(range(1,6), key=lambda i:(tcrows[i-1], -i), reverse=True)
tcdbf=dbf(b"FC",ord('C'),8,tcrows,lambda r: r)
tcntx=ntx(b"FC",8,[(i,tcrows[i-1]) for i in tcent])
open(os.path.join(out,"ts.dbf"),"wb").write(tsdbf)
open(os.path.join(out,"tc.dbf"),"wb").write(tcdbf)
for n in ("td1","td2","td3"):
    open(os.path.join(out,n+".ntx"),"wb").write(tsntx)
open(os.path.join(out,"tcd.ntx"),"wb").write(tcntx)
print("gen ok")
