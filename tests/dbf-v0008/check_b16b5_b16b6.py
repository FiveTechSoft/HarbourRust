"""Native synthetic tag removal and order option regressions."""
import argparse, os, pathlib, subprocess, tempfile
from check_b16b3_scopes import data, lines
ROOT=pathlib.Path(__file__).resolve().parents[2]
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
 # Keep the internal assembler requirement: no --external-as fallback.
 with tempfile.TemporaryDirectory(prefix='hr-b16b5b6-') as tmp:
  d=pathlib.Path(tmp)
  (d/'table.dbf').write_bytes(data())
  (d/'other.dbf').write_bytes(data())
  def run(src,expected=None,extra=(),reject=False):
   prg=d/'probe.prg';prg.write_text('FUNCTION Main()\n'+src+'\nRETURN NIL\n')
   exe=d/('probe.exe' if os.name=='nt' else 'probe')
   r=subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags,*extra],cwd=d,env=env,capture_output=True,text=True,timeout=180)
   if reject:
    assert r.returncode!=0,(src,r.stdout,r.stderr);return
   assert r.returncode==0,(src,r.stdout,r.stderr)
   r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
   assert r.returncode==0,(src,r.stdout,r.stderr)
   print(r.stdout,end='')
   if expected is not None: assert lines(r.stdout)==expected,(src,lines(r.stdout),expected)
  run('''   dbUseArea(.T.,"DBFCDX","table.dbf","T",.F.,.F.)
   OrdCreate("","A","NUM")
   OrdCreate("","B","KEY")
   OrdCreate("","C","DAY")
   OrdCreate("extra.cdx","B","KEY")
   OrdCreate("extra.cdx","D","NUM")
   dbCloseAll()''')
  before={f.name:f.read_bytes() for f in d.glob('*.dbf')}
  initial={f.name:f.read_bytes() for f in d.glob('*.cdx')}
  run('''   dbUseArea(.T.,"DBFCDX","table.dbf","T",.F.,.F.)
   OrdListAdd("extra.cdx")
   ? "REJECT",OrdDestroy("B"),OrdDestroy("NONE"),OrdDestroy("A","missing.cdx")
   dbCloseAll()''',['REJECT .F. .F. .F.'])
  assert initial=={f.name:f.read_bytes() for f in d.glob('*.cdx')}
  run('''   dbUseArea(.T.,"DBFCDX","table.dbf","T",.F.,.F.)
   OrdListAdd("extra.cdx")
   dbSetOrder(2)
   OrdScope(2,"B")
   dbGoTop()
   ? "AMBIG",OrdDestroy("B"),OrdCount()
   ? "DEL",OrdDestroy("A","table.cdx"),OrdCount(),OrdName(),RecNo()
   ? "SCOPE",OrdScope(0),OrdKeyCount(),OrdKeyCount(NIL,NIL,.T.)
   ? "ACTIVE",OrdDestroy("B","table.cdx"),OrdCount(),OrdName(),RecNo()
   ? "LAST",OrdDestroy("C","table.cdx"),OrdCount()
   DELETE TAG B IN "extra"
   ? "OTHER",OrdCount()
   ? "ABSENT",OrdDestroy("missing","extra")
   dbCloseAll()''',['AMBIG .F. 5','DEL .T. 4 B 3','SCOPE B 3 6','ACTIVE .T. 3 3','LAST .F. 3','OTHER 2','ABSENT .F.'])
  assert before=={f.name:f.read_bytes() for f in d.glob('*.dbf')}
  after={f.name:f.read_bytes() for f in d.glob('*.cdx')}
  assert all(after[k]!=initial[k] for k in after)
  run('''   LOCAL lRaw := .T.
   dbUseArea(.T.,"DBFCDX","table.dbf","T",.F.,.T.)
   OrdListAdd("extra.cdx")
   dbSetOrder(1)
   dbGoTop()
   ? "REOPEN",OrdCount(),OrdName(),RecNo()
   ? "READONLY",OrdDestroy("C","table.cdx")
   ? "DESC",OrdDescend(NIL,NIL,.T.),OrdDescend(),RecNo()
   dbGoTop()
   ? "TOP",RecNo(),OrdKeyCount("C",NIL,lRaw)
   dbSetOrder(2)
   dbSetOrder(1)
   ? "BACK",OrdDescend(),RecNo()
   ? "ASC",OrdDescend(NIL,NIL,.F.)
   dbGoTop()
   ? "FIRST",RecNo()
   dbCloseAll()''',['REOPEN 2 C 2','READONLY .F.','DESC .T. .T. 2','TOP 6 6','BACK .T. 6','ASC .F.','FIRST 2'])
  assert after=={f.name:f.read_bytes() for f in d.glob('*.cdx')}
  run('''   dbUseArea(.T.,"DBFCDX","other.dbf","O",.F.,.F.)
   OrdCreate("","K","KEY")
   OrdCreate("","N","NUM")
   dbCloseAll()
   dbUseArea(.T.,"DBFCDX","other.dbf","O",.F.,.T.)
   dbSetOrder(1)
   OrdScope(2,"B")
   ? "SCOPED",OrdDescend(NIL,NIL,.T.),OrdKeyCount(NIL,NIL,.F.),OrdKeyCount(NIL,NIL,.T.)
   OrdScope(2,NIL)
   ? "CHANGE",OrdDescend(NIL,NIL,.T.)
   dbSetOrder(2)
   ? "INACTIVE",OrdDescend("K"),OrdDescend()
   dbSetOrder(1)
   dbGoTop()
   ? "TOP",RecNo()
   dbCloseAll()''',['SCOPED .F. 3 6','CHANGE .T.','INACTIVE .T. .F.','TOP 6'])
  for call in ('OrdDestroy(1)','OrdDestroy("X","Y","Z")','OrdDescend(NIL,NIL,1)','OrdKeyCount(NIL,"bag",.T.)'):
   run('   '+call,reject=True)
  run('''   LOCAL o := TDBFTable():New()
   LOCAL nOld := 0
   o:cFileName := "table.dbf"
   o:cAlias := "ABC"
   o:cRDD := "DBFCDX"
   o:lReadOnly := .T.
   ? "OPEN",o:Open()
   o:SetOrder(1)
   dbUseArea(.T.,"DBFNTX","other.dbf","OTHER",.F.,.T.)
   nOld := Select()
   ? "CLASS",o:SetOrderDescend(.T.),o:KeyCountRaw(),Select()==nOld
   ? "CLASS-REJECT",o:DestroyTag("C",""),Select()==nOld
   o:Close()
   dbCloseAll()''',['OPEN .T.','CLASS .T. 6 .T.','CLASS-REJECT .F. .T.'],extra=['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY','-DHR_DBF_ORDER_MANAGEMENT','--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')])
 print('PASS B16B5/B16B6 native CDX removal, raw count, direction and area preservation')
if __name__=='__main__':main()
