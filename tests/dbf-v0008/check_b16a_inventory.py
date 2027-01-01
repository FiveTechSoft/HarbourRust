"""B16A: compile-only DBF/RDD API inventory; no DBF is created or opened.
This is a curated sample of Harbour forms, not an exhaustive compatibility gate.
Rejected probes are findings, not harness failures. No new backend code.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import time

# (family, name, statement). Each independent PRG has the same declarations.
GROUPS = {
 'areas': [
 ('dbUseArea full','dbUseArea(.T., "DBFNTX", "audit.dbf", "AUDIT", .F., .F.)'),
 ('dbUseArea default args','dbUseArea(.T., NIL, "audit.dbf")'),
 ('dbUseArea variable driver','dbUseArea(.T., cDriver, "audit.dbf", "AUDIT", .F., .F.)'),
 ('USE','USE "audit.dbf" NEW ALIAS AUDIT EXCLUSIVE'),
 ('USE VIA','USE "audit.dbf" VIA "DBFCDX" NEW'),
 ('USE default','USE "audit.dbf"'),
 ('SELECT alias','SELECT AUDIT'), ('Select(alias)','? Select("AUDIT")'),
 ('Alias','? Alias()'), ('Used','? Used()'), ('Dbf','? Dbf()'),
 ('dbSelectArea','dbSelectArea(1)'), ('dbCloseArea','dbCloseArea()'), ('dbCloseAll','dbCloseAll()'),
 ('CLOSE DATABASES','CLOSE DATABASES'), ('RddName','? RddName()'), ('RddList','? Len(RddList())'),
 ('RddSetDefault','? RddSetDefault("DBFCDX")'), ('dbSetDriver','? dbSetDriver("DBFCDX")'),
 ('NetErr','? NetErr()'), ('NetErr setter','NetErr(.F.)'), ('dbInfo','? dbInfo(7)'),
 ('dbInfo setter','? dbInfo(36,.T.)'), ('RddInfo','? RddInfo(1)'),
 ('dbDriver','? dbDriver()'), ('alias expression','? AUDIT->(RecNo())'),
 ],
 'structure_types': [
 ('dbCreate basic','dbCreate("audit.dbf", aStruct)'),
 ('dbCreate DBFCDX','dbCreate("audit.dbf", aStruct, "DBFCDX")'),
 ('dbCreate DBFNTX','dbCreate("audit.dbf", aStruct, "DBFNTX")'),
 ('dbCreate open alias','dbCreate("audit.dbf", aStruct, "DBFCDX", .T., "AUDIT")'),
 ('dbCreate dynamic field name','aDyn := {{cField,"C",10,0}}\n   dbCreate("audit.dbf", aDyn)'),
 ('dbStruct','? Len(dbStruct())'), ('FCount','? FCount()'), ('FieldPos','? FieldPos("NAME")'),
 ('FieldName','? FieldName(1)'), ('FieldType','? FieldType(1)'), ('FieldLen','? FieldLen(1)'),
 ('FieldDec','? FieldDec(1)'), ('dbFieldInfo','? dbFieldInfo(1,1)'),
 ('dbRecordInfo','? dbRecordInfo(1,1)'), ('RecSize','? RecSize()'), ('Header','? Header()'),
 ('LUpdate','? LUpdate()'), ('dbFileGet','dbFileGet(1,"out.bin")'), ('dbFilePut','dbFilePut(1,"in.bin")'),
 ('COPY STRUCTURE','COPY STRUCTURE TO "out.dbf"'), ('COPY STRUCTURE EXTENDED','COPY STRUCTURE EXTENDED TO "out.dbf"'),
 ('CREATE FROM','CREATE "out.dbf" FROM "audit.dbf"'),
 ],
 'navigation_write': [
 ('dbGoTop','dbGoTop()'), ('dbGoBottom','dbGoBottom()'), ('dbGoto','dbGoto(1)'), ('dbSkip','dbSkip(-1)'),
 ('RecNo','? RecNo()'), ('RecCount','? RecCount()'), ('LastRec','? LastRec()'), ('Bof','? Bof()'), ('Eof','? Eof()'),
 ('FieldGet','? FieldGet(1)'), ('FieldPut','FieldPut(1,"A")'), ('FIELD assign','FIELD->NAME := "A"'),
 ('dbAppend','dbAppend()'), ('dbAppend flag','dbAppend(.F.)'), ('dbDelete','dbDelete()'), ('dbRecall','dbRecall()'),
 ('Deleted','? Deleted()'), ('dbCommit','dbCommit()'), ('dbCommitAll','dbCommitAll()'), ('dbRefresh','dbRefresh()'),
 ('APPEND BLANK','APPEND BLANK'), ('REPLACE','REPLACE NAME WITH "A"'), ('DELETE','DELETE'), ('RECALL','RECALL'),
 ('PACK','PACK'), ('ZAP','ZAP'), ('REINDEX','REINDEX'), ('dbReindex','dbReindex()'),
 ('DELETE ALL','DELETE ALL'), ('REPLACE ALL','REPLACE ALL NAME WITH "A"'),
 ],
 'orders': [
 ('dbCreateIndex','dbCreateIndex("audit.ntx","NAME")'), ('ordCreate 3','ordCreate("audit.cdx","NAME","NAME")'),
 ('ordCreate block','ordCreate("audit.cdx","NAME","NAME",{|| NAME})'),
 ('INDEX ON NTX','INDEX ON NAME TO "audit.ntx"'), ('INDEX ON TAG','INDEX ON NAME TAG NAME'),
 ('INDEX ON composite','INDEX ON UPPER(NAME)+LEFT(NAME,2) TO "audit.ntx"'),
 ('INDEX ON general expression','INDEX ON STR(ID,10)+NAME TO "audit.ntx"'),
 ('INDEX ON FOR UNIQUE DESC','INDEX ON NAME TO "audit.ntx" FOR ID > 0 UNIQUE DESCENDING'),
 ('ordCondSet','ordCondSet("ID>0",{|| ID>0})'), ('ordDestroy','ordDestroy("NAME")'),
 ('DELETE TAG','DELETE TAG NAME'), ('ordFor','? ordFor()'), ('ordKey','? ordKey()'), ('IndexKey','? IndexKey()'),
 ('IndexOrd','? IndexOrd()'), ('ordKeyVal','? ordKeyVal()'), ('ordKeyAdd','? ordKeyAdd()'), ('ordKeyDel','? ordKeyDel()'),
 ('ordSkipUnique','ordSkipUnique(1)'), ('ordDescend','? ordDescend()'), ('ordDescend setter','? ordDescend(NIL,NIL,.T.)'),
 ('ordIsUnique','? ordIsUnique()'), ('ordListAdd','ordListAdd("audit.ntx")'), ('ordListClear','ordListClear()'),
 ('ordListRebuild','ordListRebuild()'), ('dbSetIndex','dbSetIndex("audit.ntx")'), ('dbClearIndex','dbClearIndex()'),
 ('dbSetOrder','dbSetOrder(1)'), ('ordSetFocus','ordSetFocus("NAME")'), ('ordName','? ordName()'),
 ('ordNumber','? ordNumber("NAME")'), ('ordBagName','? ordBagName()'), ('ordBagExt','? ordBagExt()'), ('ordCount','? ordCount()'),
 ('ordKeyCount','? ordKeyCount()'), ('ordKeyCount raw','? ordKeyCount(NIL,NIL,.T.)'), ('ordKeyNo','? ordKeyNo()'),
 ('ordKeyGoto','? ordKeyGoto(1)'), ('ordScope','? ordScope(0,"A")'), ('ordScope both','? ordScope(2,"A")'),
 ('dbOrderInfo query','? dbOrderInfo(1)'), ('dbOrderInfo setter','? dbOrderInfo(1,NIL,NIL,.T.)'),
 ('dbSeek','? dbSeek("A")'), ('dbSeek soft last','? dbSeek("A",.T.,.T.)'), ('Found','? Found()'),
 ('SET ORDER TAG','SET ORDER TO TAG NAME'), ('SET INDEX ADDITIVE','SET INDEX TO "audit.ntx" ADDITIVE'),
 ('SET SCOPE','SET SCOPE TO "A","B"'), ('SET DESCENDING','SET DESCENDING ON'),
 ],
 'filter_relation_transfer': [
 ('dbSetFilter text HR','dbSetFilter("ID > 0")'), ('dbSetFilter literal','dbSetFilter({|| ID > 0},"ID > 0")'),
 ('dbSetFilter capture','dbSetFilter({|| ID > nValue},"ID > nValue")'), ('dbFilter','? dbFilter()'),
 ('dbClearFilter','dbClearFilter()'), ('SET FILTER','SET FILTER TO ID > 0'), ('SET DELETED','dbUseArea(.T.,"DBFNTX","audit.dbf","AUDIT",.F.,.F.)\n   SET DELETED ON'),
 ('dbEval literal','dbEval({|| Visit()})'), ('dbEval capture','dbEval({|| VisitValue(cField)})'),
 ('dbEval scoped','dbEval({|| Visit()},{|| ID > 0},NIL,2,NIL,.F.)'),
 ('dbSetRelation HR','dbSetRelation("CHILD","ID")'), ('dbSetRelation Harbour','dbSetRelation("CHILD",{|| ID},"ID")'),
 ('dbSetRelation scoped','dbSetRelation("CHILD",{|| ID},"ID",.T.)'), ('dbClearRelation','dbClearRelation()'),
 ('dbRelation','? dbRelation(1)'), ('dbRSelect','? dbRSelect(1)'),
 ('SET RELATION','SET RELATION TO ID INTO CHILD'), ('SET RELATION ADDITIVE','SET RELATION TO ID INTO CHILD ADDITIVE'),
 ('SET RELATION SCOPED','SET RELATION TO ID INTO CHILD SCOPED'), ('LOCATE','LOCATE FOR ID > 0'), ('CONTINUE after LOCATE','LOCATE FOR ID > 0\n   CONTINUE'), ('CONTINUE without local LOCATE','CONTINUE'),
 ('COUNT','COUNT FOR ID > 0 TO nValue'), ('SUM','SUM ID TO nValue'),
 ('COPY TO DBF','COPY TO "out.dbf"'), ('APPEND FROM DBF','APPEND FROM "in.dbf"'),
 ('COPY TO DELIMITED','COPY TO "out.csv" DELIMITED'), ('APPEND FROM DELIMITED','APPEND FROM "in.csv" DELIMITED'),
 ('SORT TO','SORT TO "out.dbf" ON NAME'), ('TOTAL TO','TOTAL TO "out.dbf" ON NAME'),
 ],
 'locks': [
 ('RLock','? RLock()'), ('FLock','? FLock()'), ('dbRLock','? dbRLock(1)'), ('dbRLock current','? dbRLock()'), ('dbRLockList','? Len(dbRLockList())'),
 ('dbRUnlock','dbRUnlock(1)'), ('dbRUnlock all','dbRUnlock()'), ('dbUnlock','dbUnlock()'), ('dbUnlockAll','dbUnlockAll()'),
 ('UNLOCK','UNLOCK'), ('UNLOCK ALL','UNLOCK ALL'),
 ]
}
HEADER = '''FUNCTION Main()
   LOCAL aStruct := {{"NAME","C",10,0},{"ID","N",6,0}}
   LOCAL aDyn := {}, cDriver := "DBFNTX", cField := "NAME", nValue := 1
'''

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--compiler', type=Path, required=True)
    p.add_argument('--report', type=Path, required=True, help='New directory')
    p.add_argument('--targets', nargs='+', choices=['linux','windows'], default=['linux','windows'])
    a = p.parse_args(); compiler = a.compiler.resolve(); report = a.report.resolve()
    if not compiler.is_file(): p.error('Compiler not found')
    report.mkdir(parents=True, exist_ok=False)
    rows = []
    with tempfile.TemporaryDirectory(prefix='hr-b16a-') as tmp:
        work = Path(tmp); src = work/'probe.prg'; out = work/'probe.s'
        for family, cases in GROUPS.items():
            for name, body in cases:
                src.write_text(HEADER+'   '+body+'\nRETURN NIL\n\nFUNCTION Visit()\nRETURN NIL\n\nFUNCTION VisitValue(x)\nRETURN NIL\n',encoding='utf-8')
                for target in a.targets:
                    out.unlink(missing_ok=True); start=time.monotonic()
                    res=subprocess.run([str(compiler),str(src),str(out),'--target='+target], cwd=work, capture_output=True, text=True, errors='replace', timeout=60)
                    ok=res.returncode==0 and out.is_file() and out.stat().st_size>0
                    if res.returncode==0 and not ok: raise RuntimeError('Missing assembly: '+name)
                    msg=(res.stderr+'\n'+res.stdout).strip().replace(str(work),'<temp>')
                    rows.append(dict(family=family,probe=name,statement=body,target=target,accepted=ok,exit_code=res.returncode,diagnostic=msg,elapsed_seconds=round(time.monotonic()-start,3)))
    totals={t:{'accepted':sum(r['accepted'] for r in rows if r['target']==t),'rejected':sum(not r['accepted'] for r in rows if r['target']==t)} for t in a.targets}
    result={'scope':'compile-to-assembly only, no fixture executed; rejection is a finding, not test failure','compiler_sha256':hashlib.sha256(compiler.read_bytes()).hexdigest(),'totals':totals,'rows':rows}
    (report/'inventory.json').write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    print(json.dumps(totals,indent=2)); print('B16A inventory completed; semantic conformance not inferred.')

if __name__=='__main__': main()
