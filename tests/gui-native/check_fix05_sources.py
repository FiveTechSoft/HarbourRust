"""Static migration checks; not a substitute for compiling/running VMYSL."""
from pathlib import Path
import re
import json
import hashlib

d = Path(__file__).resolve().parents[2] / "proyectos/VMYSL_HarbourRust"
# Fix06 supersedes the monolithic session architecture; preserve the old check
# for Fix05a and redirect only when the migrated source is installed.
if (d / "visor.prg").is_file():
    import runpy
    runpy.run_path(str(Path(__file__).with_name("check_fix06_sources.py")), run_name="__main__")
    raise SystemExit(0)

new = (d / "menu.prg").read_text() + "\n" + (d / "conexion.prg").read_text()

def digest(value):
    return hashlib.sha256(json.dumps(value, ensure_ascii=True, separators=(",", ":")).encode()).hexdigest()

def geometry(s):
    return re.findall(r'^\s*@\s*(\d+)\s*,\s*(\d+).*?\bSIZE\s*(\d+)\s*,\s*(\d+)', s, re.M)

assert len(geometry(new)) == 71 and digest(geometry(new)) == "28dd3d6ad66209f159118a1fd48e25fbbedf7f5c0fb46853f328cc2d28ba799a"
print("Same control bounds:", len(geometry(new)))

def sql(s):
    return sorted(re.findall(r'"(?:SHOW |SELECT | ORDER BY | WHERE | LIMIT | OFFSET | FROM | AS |DRIVER=|DSN=|HKCU\\)[^"\n]*"', s))

mig = (d / "conexion.prg").read_text()
assert len(sql(mig)) == 21 and digest(sql(mig)) == "5a971f0edcf71cbf52d07c2bb34dcb1857585386cda32817885fb73eb19bda98"
print("SQL/DSN/registry fragments preserved:", len(sql(mig)))

decl = (d / "session.prg").read_text()
declared = re.findall(r'^\s+METHOD (\w+)\(', decl.split("ENDCLASS", 1)[0], re.M)
implemented = re.findall(r'^METHOD (\w+)\(', decl + new, re.M)
assert len(declared) == len(set(declared)) and sorted(declared) == sorted(implemented)
orig_methods = set(['ApplySize', 'BuildDsnConnection', 'CloseConnectedViewer', 'CloseProfiles', 'FirstPage', 'LastPage', 'LoadPage', 'NextPage', 'OpenAdoViewer', 'OpenBase', 'OpenConnectionFor', 'OpenTable', 'PopulateDatabases', 'PrevPage', 'ProfileBlank', 'ProfileConnect', 'ProfileDelete', 'ProfileDriverSelect', 'ProfileDsnSelect', 'ProfileReadCatalog', 'ProfileRecord', 'ProfileRefresh', 'ProfileRefreshOdbc', 'ProfileReload', 'ProfileSave', 'ProfileSelect', 'ProfileValidate', 'ProfileWriteCatalog', 'ResetViewerSession', 'SafeFirstPage', 'SafeLastPage', 'SafeLoadPage', 'SafeNextPage', 'SafeOpenBase', 'SafeOpenTable', 'SafePrevPage', 'ShowConnectedViewer', 'WatchSelection'])
assert orig_methods <= set(implemented)
print("All existing connection/viewer algorithms converted:",
      len(orig_methods), "methods,", len(implemented), "total")

def code(s):
    return re.sub(r'"[^"\n]*"|//[^\n]*', '', s)

for f in ["vmysl.prg", "session.prg", "menu.prg", "conexion.prg"]:
    s = code((d / f).read_text())
    assert not re.search(r'\bSTATIC\b', s, re.I)
    assert not re.search(r'\b(ControlGet|ControlSet|ControlFocus|EndDialog|CloseWindow|ComboClear|ComboAddItem|ComboGetItem|ComboSetIndex|BrowseClear|BrowseGetSelected|BrowseSelect|BrowseSetHeader|BrowseColCount|BrowseGetCell|BrowseSetCell|BrowseSetColProp|UI_\w+|hCpp)\b', s, re.I)
print("No module-static state or raw GUI APIs in the application.")

original_globals = set(['nBaseSel', 'nBases', 'nBusy', 'nCatalogSeen', 'nConnected', 'nConnection', 'nCountValid', 'nDashLastTotal', 'nDashLastValid', 'nDashQueries', 'nDashState', 'nDashTotal', 'nDashboard', 'nData', 'nInManager', 'nInViewer', 'nLastPage', 'nPage', 'nPendingBase', 'nPendingTable', 'nProfileBusy', 'nProfileCombo', 'nProfileDriver', 'nProfileDriverCombo', 'nProfileDsn', 'nProfileDsnCombo', 'nProfileForm', 'nProfileHost', 'nProfileName', 'nProfilePass', 'nProfilePort', 'nProfileSelected', 'nProfileStatus', 'nProfileUser', 'nQueries', 'nShownPage', 'nSize', 'nSizeEdit', 'nStatus', 'nTableSel', 'nTables', 'nTotal', 'nViewerDatabase', 'nViewerForm'])
fields = set(re.findall(r'^\s+DATA (\w+)', decl, re.M))
src = code(new)
for x in original_globals:
    if x in fields:
        assert not re.search(r'(?<!::)\b' + x + r'\b', src), x
    else:
        assert not re.search(r'\b' + x + r'\b', src), x
print("All original module-global references accounted for:", len(original_globals))
