"""B16B4 OrdCreate native, synthetic fixtures only; Windows/Linux."""
import argparse, os, pathlib, subprocess, tempfile
from check_b16b3_scopes import data, lines
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def main():
 p=argparse.ArgumentParser()
 p.add_argument('--compiler',type=pathlib.Path,required=True)
 p.add_argument('--mingw-bin',type=pathlib.Path)
 a=p.parse_args()
 env=os.environ.copy()
 if a.mingw_bin:
  env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
  env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
 flags=['--target='+('windows' if os.name=='nt' else 'linux')]
 if os.name!='nt': flags+=['--external-as']
 with tempfile.TemporaryDirectory(prefix='hr-b16b4-') as tmp:
  d=pathlib.Path(tmp)
  for name in ('ntx','cdx','other','class'): (d/(name+'.dbf')).write_bytes(data())
  def run(src,expected=None,opts=(),failure=False,compile_failure=False):
   prg=d/'probe.prg';prg.write_text('FUNCTION Main()\n'+src+'\nRETURN NIL\n')
   exe=d/('probe.exe' if os.name=='nt' else 'probe')
   r=subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags,*opts],cwd=d,env=env,capture_output=True,text=True,timeout=180)
   if compile_failure:
    assert r.returncode!=0,(src,r.stdout,r.stderr);return
   assert r.returncode==0,(src,r.stdout,r.stderr)
   r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
   if failure: assert r.returncode!=0,(src,r.stdout,r.stderr);return
   assert r.returncode==0,(src,r.stdout,r.stderr)
   print(r.stdout,end='')
   if expected is not None: assert lines(r.stdout)==expected,(src,lines(r.stdout),expected)
  run('''   LOCAL cBag := "alpha.ntx"
   LOCAL cKey := "KEY"
   dbUseArea(.T., "DBFNTX", "ntx.dbf", "W", .F., .F.)
   OrdCreate(cBag, "", cKey)
   ? "NTX", OrdName(), OrdKey(), RecNo(), OrdKeyCount()
   OrdCreate("amount", "amount", "NUM")
   ? "NUM", OrdName(), RecNo()
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "cdx.dbf", "W", .F., .F.)
   OrdCreate("", "beta", "KEY")
   OrdScope(2,"B")
   OrdCreate("cdx.cdx", "alpha", "NUM")
   ? "CDX", OrdName(), OrdCount(), RecNo()
   dbSetOrder(2)
   ? "SCOPE", OrdScope(0), OrdKeyCount()
   OrdCreate("extra.cdx", "ZETA", "KEY")
   OrdCreate("extra.cdx", "A", "DAY")
   ? "EXTRA", OrdName(), OrdCount(), RecNo()
   dbCloseAll()''',['NTX ALPHA KEY 2 6','NUM AMOUNT 3','CDX ALPHA 2 3','SCOPE B 3','EXTRA A 4 2'])
  original={f.name:f.read_bytes() for f in d.iterdir() if f.suffix.lower() in ('.dbf','.ntx','.cdx')}
  run('''   dbUseArea(.T., "DBFNTX", "ntx.dbf", "W", .F., .T.)
   OrdListAdd("amount.ntx")
   ? "REOPEN-NTX", OrdName(), RecNo()
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "cdx.dbf", "W", .F., .T.)
   OrdListAdd("extra.cdx")
   ? "REOPEN-CDX", OrdCount()
   dbSetOrder(4)
   dbGoTop()
   ? "TAG", OrdName(), RecNo()
   dbCloseAll()''',['REOPEN-NTX AMOUNT 3','REOPEN-CDX 4','TAG ZETA 2'])
  for name,src in [('NTX existing','OrdCreate("alpha.ntx","","NUM")'),('NTX bad tag','OrdCreate("no.ntx","OTHER","KEY")'),('NTX bad expression','OrdCreate("no.ntx","","NOTTHERE")')]:
   run('   dbUseArea(.T., "DBFNTX", "ntx.dbf", "W", .F., .F.)\n   '+src,failure=True)
  for src in ['OrdCreate("", "ALPHA", "KEY")','OrdCreate("", "?", "KEY")','OrdCreate("other.cdx", "X", "NOFIELD")','OrdCreate("extra.cdx", "X", "KEY")']:
   run('   dbUseArea(.T., "DBFCDX", "cdx.dbf", "W", .F., .F.)\n   '+src,failure=True)
  run('   dbUseArea(.T., "DBFCDX", "cdx.dbf", "W", .F., .T.)\n   OrdCreate("readonly.cdx","X","KEY")',failure=True)
  assert original=={f.name:f.read_bytes() for f in d.iterdir() if f.suffix.lower() in ('.dbf','.ntx','.cdx')},'invalid or readonly call changed files'
  for call in ['OrdCreate("x","Y")','OrdCreate("x",2,"KEY")','OrdCreate("x","Y","KEY",.F.)']:
   run('   '+call,compile_failure=True)
  run('''   LOCAL oTable := TDBFTable():New()
   LOCAL nOld := 0
   LOCAL x := NIL
   oTable:cFileName := "class.dbf"
   oTable:cAlias := "TBL"
   oTable:cRDD := "DBFCDX"
   oTable:lReadOnly := .F.
   ? "TABLE", oTable:Open()
   dbUseArea(.T., "DBFNTX", "other.dbf", "OTHER", .F., .T.)
   nOld := Select()
   x := oTable:CreateTag("", "PKEY", "KEY")
   ? "CLASS", ValType(x), oTable:OrderName(), Select()==nOld
   oTable:Close()
   dbCloseAll()''',['TABLE .T.','CLASS U PKEY .T.'],opts=['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY','--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')])
 print('PASS B16B4 native ordinal creation, independent/structural bag, scope, reopen and readonly/rejection preservation')
if __name__=='__main__':main()
