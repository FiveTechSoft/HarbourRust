"""PRG integration on temporary DBFs. No external user data."""
import argparse, os, struct, subprocess, tempfile
from pathlib import Path
from check_v0061b_vfp import fixture

here = Path(__file__).resolve().parent
p = argparse.ArgumentParser()
p.add_argument('--compiler',type=Path,required=True)
p.add_argument('--mingw-bin',type=Path)
args=p.parse_args()
env=os.environ.copy()
if args.mingw_bin:
    env['PATH']=str(args.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
    env['HBC_GCC']=str(args.mingw_bin.resolve()/'gcc.exe')
flags=['--target=windows'] if os.name=='nt' else ['--target=linux','--external-as']

def run(name,body,expected=b'',error=None,source=None):
    exe=d/(name+('.exe' if os.name=='nt' else ''))
    if source is None:
        source=d/(name+'.prg')
        source.write_text('FUNCTION Main()\n'+body+'\n dbCloseAll()\nRETURN NIL\n',encoding='ascii')
    subprocess.run([args.compiler.resolve(),source,exe,*flags],cwd=d,env=env,check=True,timeout=180)
    r=subprocess.run([exe],cwd=d,env=env,capture_output=True,timeout=60)
    if error:
        if r.returncode==0 or error not in r.stdout+r.stderr:
            raise RuntimeError((name,r.returncode,r.stdout,r.stderr,error))
    elif r.returncode or r.stdout.split()!=expected.split():
        raise RuntimeError((name,r.returncode,r.stdout,r.stderr,expected))

def binary(original,kind,width,dec,value):
    b=bytearray(original[:-5])
    b[64+11]=ord(kind)
    b[64+16:64+18]=bytes([width,dec])
    struct.pack_into('<H',b,10,6+width)
    return b+value+b'\x1a'

with tempfile.TemporaryDirectory(prefix='hr66-') as temp:
    d=Path(temp)
    table=d/'v.dbf'
    edit=' dbUseArea(.T.,"HRVFP","v.dbf","TEST",.F.,.F.)\n'
    read=' dbUseArea(.T.,"DBFCDX","v.dbf","TEST",.F.,.T.)\n'
    original=fixture(0x30)
    table.write_bytes(original)
    run('edit',edit+' FieldPut(1,"BETA")\n FieldPut(2,-17)\n dbCommit()')
    changed=original[:-10]+b'BETA '+struct.pack('<i',-17)+b'\x1a'
    assert table.read_bytes()==changed
    run('reopen',read+' ? FieldGet(1),FieldGet(2)',b'BETA -17')
    for idx,op in enumerate(['dbAppend()','dbDelete()','dbPack()']):
        run('block'+str(idx),edit+' '+op,error=b'hbc:')
        assert table.read_bytes()==changed
    (d/'v.CdX').write_bytes(b'guard')
    run('indexed',edit,error=b'sibling index')
    assert table.read_bytes()==changed and (d/'v.CdX').read_bytes()==b'guard'
    (d/'v.CdX').unlink()
    for j,(kind,old,expr,new) in enumerate([
            ('D',b'20241231','SToD("20240229")',b'20240229'),
            ('L',b'F','.T.',b'T'),('N',b'   10','-17',b'  -17')]):
        b=binary(original,kind,len(old),0,old)
        table.write_bytes(b)
        run('fixed'+str(j),edit+f' FieldPut(2,{expr})')
        assert table.read_bytes()==b[:-len(old)-1]+new+b'\x1a'
    for mark in (1,2,4):
        b=bytearray(original); b[28]=mark
        table.write_bytes(b)
        run('rejectflag'+str(mark),edit,error=b'HRVFP requires')
        assert table.read_bytes()==b
    for version in (0x31,0x32):
        b=bytearray(fixture(version));b[82]=12;b[87]=1
        struct.pack_into('<I',b,83,43)
        table.write_bytes(b)
        run('reject'+str(version),edit,error=b'HRVFP requires')
        run('auto'+str(version),read+' ? FieldGet(2)',b'42')
        assert table.read_bytes()==b
    print('V0066 guarded edits and VFP integer checks PASS')
    for i,raw in enumerate((-123456,0,123456)):
        b=binary(original,'Y',8,4,struct.pack('<q',raw))
        table.write_bytes(b)
        run('money'+str(i),read+' ? FieldGet(2)',[b'-12.3456',b'0.0000',b'12.3456'][i])
        run('rejectmoney'+str(i),edit+' FieldPut(2,1)',error=b'field is read-only')
        assert table.read_bytes()==b
    print('V0067 VFP currency read PASS')
    for ext in ('dbt','fpt'):
        for cp,ldid in [(437,1),(850,2),(1252,3)]:
            base=ext+str(cp)
            dbf=d/(base+'.dbf')
            memo=d/(base+'.'+ext)
            width=4 if ext=='fpt' else 10
            opt=',"DBFCDX"' if width==4 else ''
            op=f' dbUseArea(.T.,"DBFNTX","{dbf.name}","TEST",.F.,.F.)\n'
            run(base+'make',f' dbCreate("{base}",{{{{"NOTE","M",{width},0}}}}{opt})\n'+op+' dbAppend()')
            data=bytearray(dbf.read_bytes());data[29]=ldid;dbf.write_bytes(data)
            app=850 if cp==1252 else 1252
            val='ñ'.encode('cp'+str(app))
            disk='ñ'.encode('cp'+str(cp))
            run(base+'write',op+f' ? HRDbCodepage({app})\n FieldPut(1,Replicate(Chr({val[0]}),700))\n ? Len(FieldGet(1))',str(app).encode()+b' 700')
            assert disk*700 in memo.read_bytes()
            before=(dbf.read_bytes(),memo.read_bytes())
            run(base+'read',op+f' ? HRDbCodepage({app})\n ? FieldGet(1)==Replicate(Chr({val[0]}),700)\n ? HRDbCodepage(0)\n ? FieldGet(1)==Replicate(Chr({disk[0]}),700)',str(app).encode()+b' .T. 0 .T.')
            bad=128 if app==1252 else 179
            run(base+'bad',op+f' HRDbCodepage({app})\n FieldPut(1,Chr({bad}))',error=b'memo codepage write failed')
            assert before==(dbf.read_bytes(),memo.read_bytes())
            run(base+'clear',op+f' HRDbCodepage({app})\n FieldPut(1,"")\n ? Len(FieldGet(1))',b'0')
            assert memo.read_bytes()==before[1]
            if cp==1252:
                # Euro cannot be represented in CP850. Binary fields bypass conversion.
                run(base+'euro',op+' FieldPut(1,Chr(128))')
                pair=(dbf.read_bytes(),memo.read_bytes())
                run(base+'strict',op+' HRDbCodepage(850)\n ? FieldGet(1)',error=b'memo codepage read failed')
                assert pair==(dbf.read_bytes(),memo.read_bytes())
                data=bytearray(pair[0]);data[50]=4;dbf.write_bytes(data)
                run(base+'binary',op+' HRDbCodepage(850)\n ? FieldGet(1)==Chr(128)\n FieldPut(1,Chr(179))\n HRDbCodepage(0)\n ? FieldGet(1)==Chr(179)',b'.T. .T.')
            print('V0068',ext,cp,'PASS')
    run('dynamic','',b'2 CLAVE C PRECIO 2 2 CLAVE NUEVO 15',source=here/'dynamic_structure.prg')
    print('dbCreate + AAdd PASS')
