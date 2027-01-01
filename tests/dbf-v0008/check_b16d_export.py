"""Native DBF B16D: verify exclusive creation, bytes, and cursor preservation."""
import argparse, os, pathlib, struct, subprocess, tempfile
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def data():
    raw=bytearray(fixture([('KEY','C',2,0),('NUM','N',8,2),('DAY','D',8,0),('ACTIVE','L',1,0)],
        [(b'c ',b'   30.25',b'20260103',b'T'),(b'A ',b'   10.50',b'20260101',b'F')]))
    _,header,width=struct.unpack_from('<IHH',raw,4)
    raw[header+width]=ord('*')
    return bytes(raw)
def run(cmd,d):
    r=subprocess.run(cmd,cwd=d,capture_output=True,text=True,timeout=180)
    assert r.returncode==0 and not r.stderr,(cmd,r.returncode,r.stdout,r.stderr)
    return r.stdout
def norm(s): return [' '.join(t.split()) for t in s.splitlines() if t.strip()]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args();compiler=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','')
        os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    target='windows' if os.name=='nt' else 'linux'
    flags=['--target='+target]+(['--external-as'] if target=='linux' else [])
    original=data()
    count,header,width=struct.unpack_from('<IHH',original,4)
    expect_schema=bytearray(original[:header])+b'\x1a'
    expect_schema[4:8]=b'\0'*4;expect_schema[28]=0
    expect_snap=bytearray(original[:header+count*width])+b'\x1a'
    expect_snap[28]=0
    with tempfile.TemporaryDirectory(prefix='hr-b16d-export-') as tmp:
        d=pathlib.Path(tmp);(d/'work.dbf').write_bytes(original);(d/'other.dbf').write_bytes(original)
        memo=bytearray(fixture([('NOTE','M',10,0)],[(b' '*10,)]));memo[0]=0x83
        (d/'memo.dbf').write_bytes(memo);dbt=bytes([1,0,0,0,0,2])+bytes(506);(d/'memo.dbt').write_bytes(dbt)
        exe=d/('test.exe' if os.name=='nt' else 'test')
        run([compiler,str(P/'b16d_export.prg'),str(exe),*flags],d)
        result=run([str(exe)],d);print(result)
        assert norm(result)==['NONE .F. .F.','EXPORT .T. .T. 2 2','PROTECT .F. .F. .F. .F.','READ 2 .T. A','SHARED .F. .F.','MEMO .T. .T.'],result
        assert (d/'schema.dbf').read_bytes()==expect_schema
        assert (d/'snapshot.dbf').read_bytes()==expect_snap
        assert not any((d/x).exists() for x in ('noarea.dbf','wrong.txt','shared.dbf','missing'))
        opts=['-DHR_DBF_ONLY','-DHR_DBF_TRANSFER','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
        run([compiler,str(P/'b16d_export_class.prg'),str(exe),*flags,*opts],d)
        result=run([str(exe)],d);print(result)
        assert norm(result)==['OPEN .T. .T.','CLASS .T. .T. 2 2','PROTECT .F. 2'],result
        assert (d/'class_schema.dbf').read_bytes()==expect_schema
        assert (d/'class_snapshot.dbf').read_bytes()==expect_snap
        assert (d/'work.dbf').read_bytes()==original and (d/'other.dbf').read_bytes()==original
        assert (d/'memo.dbf').read_bytes()==memo and (d/'memo.dbt').read_bytes()==dbt
        assert (d/'memo_snapshot.dbf').read_bytes()==memo and (d/'memo_snapshot.dbt').read_bytes()==dbt
        memo_schema=bytearray(memo[:struct.unpack_from('<H',memo,8)[0]])+b'\x1a';memo_schema[4:8]=bytes(4)
        assert (d/'memo_schema.dbf').read_bytes()==memo_schema and (d/'memo_schema.dbt').read_bytes()==dbt
        for call in ('HrDbCopyStructure()', 'HrDbCopyStructure(42)', 'HrDbExportSnapshot("a.dbf",.T.)'):
            bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n   '+call+'\nRETURN NIL\n')
            r=subprocess.run([compiler,str(bad),str(d/'bad.s'),*flags],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
    print('PASS B16D native plain DBF structure/snapshot and class export, bytes and area/cursor preservation')
if __name__=='__main__':main()
