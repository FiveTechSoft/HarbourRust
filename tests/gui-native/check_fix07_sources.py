"""Fix07 static regression checks. Not evidence of hbc/Windows execution."""
from pathlib import Path
import hashlib
import json
import re

r = Path(__file__).resolve().parents[2]
d = r / 'proyectos/VMYSL_HarbourRust'
forms = [d / n for n in ('menu.prg', 'conexion.prg', 'visor.prg')]
s = '\n'.join(p.read_text() for p in forms)
library = '\n'.join((r / 'gui' / n).read_text() for n in ('adoconnection.prg','adoclasses.prg'))
def digest(v):
    return hashlib.sha256(json.dumps(v,ensure_ascii=True,separators=(',',':')).encode()).hexdigest()
geometry = re.findall(r'^\s*@\s*(\d+)\s*,\s*(\d+).*?\bSIZE\s*(\d+)\s*,\s*(\d+)',s,re.M)
assert len(geometry)==71
assert digest(geometry)=='28dd3d6ad66209f159118a1fd48e25fbbedf7f5c0fb46853f328cc2d28ba799a'
sql = sorted(re.findall(r'"(?:SHOW |SELECT | ORDER BY | WHERE | LIMIT | OFFSET | FROM | AS |DRIVER=|DSN=|HKCU\\)[^"\n]*"',s+'\n'+library))
# Same SQL and connection strings; the three identical registry literals
# are now one instance property configured in conexion.prg.
assert len(sql)==19
assert digest(sql)=='2a45dc3ffe7d89b5e1a490457715559cb4c7079cb1acf0b660f06e48edf28948'
login=(d/'login.prg').read_bytes()
assert login.startswith(b'#include "hbbuilder.ch"\n\n')
assert hashlib.sha256(login.split(b'\n\n',1)[1]).hexdigest()=='dd7e983e502034675001c2e53e926be0feb9a19b9ad0c1aec24c06646de9f5ca'
main=(d/'vmysl.prg').read_text()
assert 'nAccess := LoginDemo()' in main and 'IF nAccess == 1' in main
entries=[line.strip() for line in (d/'vmysl.hbp').read_text().splitlines() if line.strip()]
assert entries==['vmysl','menu','conexion','visor','[modules]','login','../../gui/classes','../../gui/adoconnection','../../gui/adoclasses']
for unit in entries:
    if unit=='[modules]':
        continue
    p=d/(unit+'.prg')
    assert p.is_file()
    assert not re.search(r'#include\s+"[^"]+\.prg"',p.read_text())
assert 'CLASS TVmyslVisor FROM TADOViewer' in forms[2].read_text()
assert 'CLASS TVmyslConexion FROM TADOProfiles' in forms[1].read_text()
assert 'CLASS TVmyslMenu FROM TForm' in forms[0].read_text()
assert 'DEFINE MENUBAR ::oMainMenu OF Self' in s
# Fix07a: parent inference may choose TControl (shared hCpp), not TForm.
# Menu creation must remain inside the reusable component, not in VMYSL.
classes = (r / 'gui/classes.prg').read_text()
menu_ctor = re.search(r'^METHOD New\( oParent \) CLASS TMainMenu\n(.*?)^RETURN Self', classes, re.M | re.S)
assert menu_ctor and '::hCpp := oParent:hCpp' in menu_ctor[1]
assert 'UI_MenuBarCreate( ::hCpp )' in menu_ctor[1]
assert ':CreateMenu(' not in menu_ctor[1]
assert 'METHOD CreateMenu() INLINE UI_MenuBarCreate( ::hCpp )' in classes
assert 'HR_THEME_MODERN' in forms[0].read_text() and 'HR_THEME_KMANAGER' in forms[2].read_text()
assert 'ON CHANGE ::BaseChanged()' in s and 'ON CHANGE ::TableChanged()' in s
assert 'WatchSelection' not in s+library and 'DEFINE TIMER' not in forms[2].read_text()
# Fix07b: native notifications schedule a one-shot timer in the library.
# No SQL calls while typing, no timer permanently polling the Browse.
def viewer_method(name):
    return re.search(r'^METHOD '+name+r'\(\) CLASS TADOViewer\n(.*?)^RETURN [^\n]+',library,re.M|re.S)[1]
for name in ('BaseChanged','TableChanged'):
    assert '::QueueSelection()' in viewer_method(name)
    assert '::SafeOpen' not in viewer_method(name)
queue=viewer_method('QueueSelection')
assert '::oSelectionTimer:RestartTimer()' in queue and '::nPendingSelection := 1' in queue
assert '::SafeOpen' not in queue and 'ComCall' not in queue
assert 'DEFINE TIMER ::oSelectionTimer INTERVAL 600 OF Self ACTION ::FlushSelection()' in library
assert '::oSelectionTimer:StopTimer()' in viewer_method('CancelSelection')
flush=viewer_method('FlushSelection')
assert flush.index('::CancelSelection()') < flush.index('::SafeOpenBase()') < flush.index('::SafeOpenTable()')
assert 'ib != Int(::nBaseSel)' in flush and 'it != Int(::nTableSel)' in flush
for name in ('SafeOpenBase','SafeOpenTable','CloseConnectedViewer'):
    assert '::CancelSelection()' in viewer_method(name)

assert not re.search(r'\b(?:ComReleaseAll|UI_\w+|hCpp|TVmyslSession)\b', main+s,re.I)
assert 'ComReleaseAll' not in library
assert 'LOCAL oCtx := Self' not in s and 'LOCAL oDlg := Self' not in s
assert 'ReleaseDashboard' not in s and 'ReleaseViewer' not in s and 'ReleaseProfile' not in s
assert 'RETURN ::RunConnectedViewer()' in s
# Fix08a: one Field reference per column, release on both paths.
load=viewer_method('LoadPage')
assert 'LOCAL aFields := Array(128)' in load
assert load.count('ComGet(fs,"Item",j)')==1
assert 'aFields[j+1] := Int(fld)' in load
assert 'v := ComGet(nField,"Value")' in load
assert load.count('FOR k := 1 TO nHeld')==2
assert load.count('::oData:BeginUpdate()')==1
assert load.count('::oData:EndUpdate()')==2
assert 'METHOD BeginUpdate() INLINE HrGuiBrowseUpdate( ::hCpp, .T. )' in classes
assert 'METHOD EndUpdate() INLINE HrGuiBrowseUpdate( ::hCpp, .F. )' in classes
assert 'METHOD CloseRecordset(rs) CLASS TADOViewer' in library
assert library.count('ComCall(rs,"Close")') == 1
assert library.count('ComRelease(rs)') == 1
assert 'METHOD Close() CLASS TADOConnection' in library
assert '::pHandle := 0\n   IF nHandle != 0' in library
assert 'oDb:Detach()' in library and '::oConnection:Adopt(Int(oDb))' in library
assert len(forms[2].read_text().splitlines()) < 50
assert len(forms[1].read_text().splitlines()) < 110
print('OK: 71 control bounds, unchanged SQL/DSN strings, same registry path, byte-identical login body.')
print('OK: separate modules, inherited controls, named themes, ADO lifecycle and native selection; no global COM release.')
