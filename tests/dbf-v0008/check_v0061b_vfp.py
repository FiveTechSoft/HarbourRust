"""Synthetic free VFP tables, fixed fields only, read-only native runtime."""
import argparse, os, pathlib, struct, subprocess, tempfile
from check_b16b3_scopes import lines

def fixture(version, memo=False, flags=0):
    fields=[('NAME','C',5),('NUM','I',4)] + ([('NOTE','M',4)] if memo else [])
    h=33+32*len(fields)+263; r=1+sum(x[2] for x in fields)
    b=bytearray(h); b[0]=version; struct.pack_into('<IHH',b,4,1,h,r); b[28]=2 if memo else 0
    off=1
    for i,(name,typ,width) in enumerate(fields):
        p=32+i*32; b[p:p+len(name)]=name.encode(); b[p+11]=ord(typ); struct.pack_into('<I',b,p+12,off); b[p+16]=width; b[p+18]=flags; off+=width
    b[32+32*len(fields)]=13
    return bytes(b)+b' ALPHA'+struct.pack('<i',42)+(struct.pack('<I',8) if memo else b'')+b'\x1a'

def main():
    p=argparse.ArgumentParser(); p.add_argument('--compiler',type=pathlib.Path,required=True); p.add_argument('--mingw-bin',type=pathlib.Path); a=p.parse_args(); env=os.environ.copy()
    if a.mingw_bin: env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH',''); env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    with tempfile.TemporaryDirectory(prefix='hr-v0061b-') as tmp:
        d=pathlib.Path(tmp); counter=0
        def run(name,ro=True,expected=None,error=None):
            nonlocal counter
            counter+=1; stem='probe_%03d'%counter; prg=d/(stem+'.prg'); exe=d/(stem+('.exe' if os.name=='nt' else ''))
            prg.write_text('FUNCTION Main()\n   dbUseArea(.T.,"DBFCDX","'+name+'.dbf","T",.F.,'+('.T.' if ro else '.F.')+')\n   ? FieldGet(1),FieldGet(2)\n'+('   ? FieldGet(3)\n' if name=='memo' else '')+'   dbCloseAll()\nRETURN NIL\n')
            subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
            if error: assert r.returncode!=0 and error in r.stdout+r.stderr,(r.returncode,r.stdout,r.stderr)
            else: assert r.returncode==0 and lines(r.stdout)==expected,(r.returncode,r.stdout,r.stderr)
        for v in (0x30,0x31,0x32):
            name='v%02x'%v; path=d/(name+'.dbf'); original=fixture(v); path.write_bytes(original); run(name,expected=['ALPHA 42']); run(name,False,error='Visual FoxPro is read-only'); assert path.read_bytes()==original
        original=fixture(0x30,True); (d/'memo.dbf').write_bytes(original); fpt=bytearray(576); struct.pack_into('>I',fpt,0,9); struct.pack_into('>H',fpt,6,64); struct.pack_into('>II',fpt,512,1,5); fpt[520:525]=b'HELLO'; (d/'memo.fpt').write_bytes(fpt); run('memo',expected=['ALPHA 42','HELLO']); assert (d/'memo.dbf').read_bytes()==original and (d/'memo.fpt').read_bytes()==fpt
        (d/'bad.dbf').write_bytes(fixture(0x31,flags=2)); run('bad',error='unsupported VFP field flags')
        (d/'memo.fpt').unlink(); run('memo',error='DBF open rejected')
    print('V0061B PASS')
if __name__=='__main__': main()
