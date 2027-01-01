"""Native V0052 conditional/custom CDX on synthetic data only."""
import argparse, itertools, os, pathlib, subprocess, tempfile
from check_b16b3_scopes import data, lines
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
 p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
 env=os.environ.copy()
 if a.mingw_bin:
  env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','');env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
 flags=['--target='+('windows' if os.name=='nt' else 'linux')]
 if os.name!='nt':flags+=['--external-as']
 with tempfile.TemporaryDirectory(prefix='hr-v0052-') as tmp:
  d=pathlib.Path(tmp);cases=itertools.count(1)
  for name in ('table','ntx','class','other'):(d/(name+'.dbf')).write_bytes(data())
  def run(src,expected=None,opts=(),reject=False,fail=False):
   stem='probe_%03d'%next(cases);prg=d/(stem+'.prg');prg.write_text('FUNCTION Main()\n'+src+'\nRETURN NIL\n')
   exe=d/(stem+('.exe' if os.name=='nt' else ''))
   r=subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags,*opts],cwd=d,env=env,capture_output=True,text=True,timeout=180)
   if reject:assert r.returncode!=0,(src,r.stdout,r.stderr);return
   assert r.returncode==0,(src,r.stdout,r.stderr)
   r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
   if fail:assert r.returncode!=0,(src,r.stdout,r.stderr);return
   assert r.returncode==0,(src,r.stdout,r.stderr)
   print(r.stdout,end='')
   if expected is not None:assert lines(r.stdout)==expected,(lines(r.stdout),expected)
  run('''   dbUseArea(.T.,"DBFCDX","table.dbf","T",.F.,.F.)
   ? "COND",OrdCondSet("NUM >= 20",NIL,.T.,NIL,NIL,NIL,NIL,NIL,NIL,NIL,.T.)
   OrdCreate("","FILTERED","KEY")
   ? "FOR",OrdKeyCount(),OrdDescend(),OrdKeyVal()
   OrdCreate("","NORMAL","KEY")
   ? "NORMAL",OrdKeyCount(),OrdDescend()
   ? "CUSTOM",OrdCondSet(NIL,NIL,.T.,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,.T.)
   OrdCreate("","MANUAL","KEY")
   ? "EMPTY",OrdKeyCount(),Eof()
   dbGoto(3)
   ? "ADD",OrdKeyAdd(),OrdKeyAdd(),OrdKeyCount()
   dbGoto(5)
   ? "ADD2",OrdKeyAdd("MANUAL"),OrdKeyCount()
   dbGoto(2)
   ? "ADD3",OrdKeyAdd(2),OrdKeyCount()
   dbGoTop()
   ? "TOP",OrdKeyVal(),RecNo()
   dbSkip(1)
   ? "NEXT",OrdKeyVal(),RecNo()
   ? "DEL",OrdKeyDel(),OrdKeyDel(),OrdKeyCount()
   dbGoTop()
   ? "AFTER",OrdKeyVal(),RecNo()
   dbSetOrder(3)
   ? "NOTCUSTOM",OrdKeyAdd(),OrdKeyDel(),OrdKeyCount()
   dbCloseAll()''',['COND .T.','FOR 3 .T. D','NORMAL 6 .F.','CUSTOM .T.','EMPTY 0 .T.','ADD .T. .F. 1','ADD2 .T. 2','ADD3 .T. 3','TOP A 2','NEXT B 3','DEL .T. .F. 2','AFTER A 2','NOTCUSTOM .F. .F. 6'])
  before={x.name:x.read_bytes() for x in d.glob('*') if x.suffix in ('.dbf','.cdx','.ntx')}
  run('''   dbUseArea(.T.,"DBFCDX","table.dbf","T",.F.,.T.)
   OrdSetFocus("MANUAL")
   dbGoTop()
   ? "REOPEN",OrdKeyCount(),RecNo(),OrdKeyVal()
   dbSkip(1)
   ? "LAST",RecNo(),OrdKeyVal(),OrdKeyAdd(),OrdKeyDel()
   dbCloseAll()''',['REOPEN 2 2 A','LAST 5 B .F. .F.'])
  for op in ('dbAppend()','FieldPut(1,"Z")','dbDelete()','dbRecall()','dbPack()','dbZap()','dbReindex()'):
   run('   dbUseArea(.T.,"DBFCDX","table.dbf","T",.F.,.F.)\n   dbGoto(2)\n   '+op,fail=True)
  assert before=={x.name:x.read_bytes() for x in d.glob('*') if x.suffix in ('.dbf','.cdx','.ntx')}
  run('''   dbUseArea(.T.,"DBFNTX","ntx.dbf","N",.F.,.F.)
   ? "CUSTOM-NTX",OrdCondSet(NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,.T.)
   ? "COND-NTX",OrdCondSet("NUM >= 20")
   OrdCreate("cond.ntx","","KEY")
   ? "NTX",OrdKeyCount(),OrdKeyAdd()
   dbCloseAll()''',['CUSTOM-NTX .F.','COND-NTX .T.','NTX 3 .F.'])
  for call in ('OrdCondSet("",{|| .T.})','OrdCondSet(NIL,NIL,.F.)','OrdKeyAdd(NIL,"B")','OrdKeyDel(NIL,NIL,"X")','OrdKeyAdd(.T.)'):
   run('   '+call,reject=True)
  run('''   LOCAL o := TDBFTable():New()
   LOCAL nOld := 0
   o:cFileName := "class.dbf"
   o:cRDD := "DBFCDX"
   o:cAlias := "CL"
   o:lReadOnly := .F.
   ? "CLASS",o:Open()
   dbUseArea(.T.,"DBFNTX","other.dbf","O",.F.,.T.)
   nOld := Select()
   ? "COND",o:SetOrderConditions("",.F.,.T.)
   o:CreateTag("","M","KEY")
   o:GoTo(2)
   ? "ADD",o:AddOrderKey(),o:KeyCount(),Select()==nOld
   ? "DEL",o:DeleteOrderKey(),o:KeyCount(),Select()==nOld
   o:Close()
   dbCloseAll()''',['CLASS .T.','COND .T.','ADD .T. 1 .T.','DEL .T. 0 .T.'],opts=['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY','-DHR_DBF_CUSTOM_ORDERS','--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')])
 print('PASS V0052 custom CDX, conditional NTX/CDX, persistent membership, class and write guards')
if __name__=='__main__':main()
