#!/usr/bin/env python3
# Fixtures TYPES-10 (INDEX ON nativo). Todo sintetico y propio: gen.py escribe las tablas
# y los .ntx de referencia en el layout medido del oraculo (sondas /tmp/pri/t10: c1/c2/e1/k4,
# ts1/td1 de t8/t9; ver 6, palabra 2 = 1, item clave+8, max mayor par con (n+1)*(item+2)<=1022,
# half max/2, expr literal en 22, flag 280, tabla de offsets pre-rellena 0..max, centinela a 0).
import os, struct, sys
out = sys.argv[1] if len(sys.argv) > 1 else "."; os.makedirs(out, exist_ok=True)
def jd(y,m,d):
    a=(14-m)//12; y2=y+4800-a; m2=m+12*a-3
    return d+(153*m2+2)//5+365*y2+y2//4-y2//100+y2//400-32045
def ms(h,mi,s,mil): return h*3600000+mi*60000+s*1000+mil
def wdbf(path, fields, rows):
    hlen = 33 + 32*len(fields); rlen = 1 + sum(f[2] for f in fields)
    h = bytearray(hlen); h[0]=3; h[1],h[2],h[3]=26,12,10
    struct.pack_into('<I', h, 4, len(rows)); struct.pack_into('<HH', h, 8, hlen, rlen)
    for i,(name,ty,w,dec) in enumerate(fields):
        f=bytearray(32); nb=name.encode()[:10]; f[0:len(nb)]=nb; f[11]=ord(ty); f[16]=w; f[17]=dec
        h[32+32*i:64+32*i]=f
    h[32+32*len(fields)]=0x0D
    d=bytearray(bytes(h))
    for r in rows:
        rec=b" "
        for (name,ty,w,dec),v in zip(fields,r):
            if ty=='C': rec+=(v or "").encode().ljust(w)[:w]
            elif ty=='N': rec+=(("" if v is None else ("%"+str(w)+"."+str(dec)+"f")%v).encode().rjust(w))
            elif ty=='D': rec+=(v or "").encode().ljust(w)
            else: rec+=(struct.pack("<ii",*v) if v else b"\0"*8)
        d+=rec
    d+=b"\x1a"
    open(path,"wb").write(bytes(d))
def tskey(jd_ms):
    if not jd_ms: return b"0"*17
    j,m=jd_ms
    # civil desde juliano (propio)
    a=j+32044; b=(4*a+3)//146097; c=a-146097*b//4; dd=(4*c+3)//1461; e=c-1461*dd//4; mm=(5*e+2)//153
    day=e-(153*mm+2)//5+1; mon=mm+3-12*(mm//10); yr=100*b+dd-4800+mm//10
    return ("%04d%02d%02d%02d%02d%02d%03d"%(yr,mon,day,m//3600000,(m//60000)%60,(m//1000)%60,m%1000)).encode()
def ntx(path,expr,width,dec,desc,entries):
    item=width+8; mx=(1022//(item+2)-1)&~1
    b=bytearray(2048)
    struct.pack_into('<HH',b,0,6,1); struct.pack_into('<I',b,4,1024)
    struct.pack_into('<HHHHH',b,12,item,width,dec,mx,mx//2)
    b[22:22+len(expr)]=expr.encode()
    if desc: struct.pack_into('<H',b,280,1)
    base=2+2*(mx+1)
    for s in range(mx+1): struct.pack_into('<H',b,1024+2+2*s,base+item*s)
    struct.pack_into('<H',b,1024,len(entries))
    for slot,(rec,k) in enumerate(entries):
        off=base+item*slot
        struct.pack_into('<II',b,1024+off,0,rec)
        b[1024+off+8:1024+off+8+len(k)]=k
    open(path,"wb").write(bytes(b))
tc=[("MARTA",),("alba",),("MARTA",),("zulema",),("CARLOS",)]
wdbf(os.path.join(out,"tc.dbf"),[("FC","C",20,0)],tc)
wdbf(os.path.join(out,"tempty.dbf"),[("FC","C",20,0)],[])
tdat=[("20261210",),("20260101",),("",),("20251231",)]
wdbf(os.path.join(out,"tdat.dbf"),[("FD","D",8,0)],tdat)
tsrows=[(jd(2026,12,10),ms(7,30,0,123)),None,(jd(2026,12,9),ms(23,59,59,999)),(jd(2026,12,10),ms(7,30,0,122)),(jd(2026,12,11),0),(jd(2026,12,10),ms(7,30,0,123))]
wdbf(os.path.join(out,"ts.dbf"),[("TF","@",8,0)],[(v,) for v in tsrows])
wdbf(os.path.join(out,"tnum.dbf"),[("FN","N",10,2)],[(12.50,),(-3.25,),(0.0,),(1200.0,)])
wdbf(os.path.join(out,"tbig.dbf"),[("FC","C",20,0)],[("K%02d"%(79-i),) for i in range(40)])
# .ntx de referencia (salida esperada de INDEX ON sobre las tablas de arriba)
casc=sorted([(i+1,r[0].encode().ljust(20)) for i,r in enumerate(tc)],key=lambda t:(t[1],t[0]))
ntx(os.path.join(out,"ref_c1.ntx"),"FC",20,0,0,casc)
ntx(os.path.join(out,"ref_c2.ntx"),"FC",20,0,1,sorted(casc,key=lambda t:t[1],reverse=True))
ntx(os.path.join(out,"ref_e1.ntx"),"FC",20,0,0,[])
dasc=sorted([(i+1,(r[0] or "").encode().ljust(8)) for i,r in enumerate(tdat)],key=lambda t:(t[1],t[0]))
ntx(os.path.join(out,"ref_k4.ntx"),"FD",8,0,0,dasc)
tasc=sorted([(i+1,tskey(r)) for i,r in enumerate(tsrows)],key=lambda t:(t[1],t[0]))
ntx(os.path.join(out,"ref_ts.ntx"),"TF",17,0,0,tasc)
ntx(os.path.join(out,"ref_tsd.ntx"),"TF",17,0,1,sorted(tasc,key=lambda t:t[1],reverse=True))
print("gen ok")
