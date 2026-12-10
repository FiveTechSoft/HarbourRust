#!/usr/bin/env python3
# Generador propio TYPES-8: cuatro pares tiN.dbf + tiN.ntx (mismo contenido), tabla 0x03 con un campo
# timestamp '@' ancho 8 y 5 registros desordenados: 12-10 07:30:00.123, blanco, 12-09 23:59:59.999,
# 12-10 07:30:00.122, 12-11 00:00:00.000. El .ntx reproduce el layout medido en un indice escrito por
# el oraculo: version 6, raiz 1024, item 25, clave ASCII 17 "YYYYMMDDhhmmssfff" (blanco = 17 '0'),
# max 36, max/2 18, una hoja con las 5 entradas ordenadas y su slot centinela a cero.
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
rows=[(jd(2026,12,10),ms(7,30,0,123)),None,(jd(2026,12,9),ms(23,59,59,999)),(jd(2026,12,10),ms(7,30,0,122)),(jd(2026,12,11),0)]
h=bytearray(65); h[0]=3; h[1],h[2],h[3]=26,12,10
struct.pack_into('<I',h,4,len(rows)); struct.pack_into('<HH',h,8,65,9)
f=bytearray(32); f[0:2]=b"TF"; f[11]=0x40; f[16]=8
h[32:64]=f; h[64]=0x0D
dbf=bytearray(bytes(h))
for r in rows:
    dbf += b" " + (struct.pack("<ii",*r) if r else b"\0"*8)
dbf += b"\x1a"
order=sorted(range(1,len(rows)+1), key=lambda i:(key(*(rows[i-1] or (0,0))), i))
ntx=bytearray(2048)
struct.pack_into('<H',ntx,0,6); struct.pack_into('<H',ntx,2,1)
struct.pack_into('<I',ntx,4,1024); struct.pack_into('<H',ntx,12,25)
struct.pack_into('<H',ntx,14,17); struct.pack_into('<H',ntx,18,36); struct.pack_into('<H',ntx,20,18)
ntx[22:24]=b"TF"
struct.pack_into('<H',ntx,1024,len(order))
for slot,rec in enumerate(order):
    off=76+25*slot
    struct.pack_into('<H',ntx,1024+2+2*slot,off)
    struct.pack_into('<II',ntx,1024+off,0,rec)
    ntx[1024+off+8:1024+off+25]=key(*(rows[rec-1] or (0,0)))
struct.pack_into('<H',ntx,1024+2+2*len(order),76+25*len(order))
for n in ("ti1","ti2","ti3","ti4","ti5"):
    open(os.path.join(out,n+".dbf"),"wb").write(bytes(dbf))
    open(os.path.join(out,n+".ntx"),"wb").write(bytes(ntx))
print("gen ok", len(rows))
