"""Check migration invariants against the user's working Fix05a.
Static checks do not certify compilation or Windows GUI execution."""
from pathlib import Path
import hashlib
import json
import re

r = Path(__file__).resolve().parents[2]
d = r / "proyectos/VMYSL_HarbourRust"
if (d / "vmysl.hbp").exists():
    # Fix07 deliberately changes method placement and include strategy.
    # Check the same geometry/SQL/login contracts using the new inventory.
    import runpy
    runpy.run_path(str(Path(__file__).with_name("check_fix07_sources.py")), run_name="__main__")
    raise SystemExit(0)
def digest(value):
    return hashlib.sha256(json.dumps(value, ensure_ascii=True, separators=(",", ":")).encode()).hexdigest()

def geometry(s):
    return re.findall(r'^\s*@\s*(\d+)\s*,\s*(\d+).*?\bSIZE\s*(\d+)\s*,\s*(\d+)', s, re.M)

def sql(s):
    return sorted(re.findall(r'"(?:SHOW |SELECT | ORDER BY | WHERE | LIMIT | OFFSET | FROM | AS |DRIVER=|DSN=|HKCU\\)[^"\n]*"', s))

def methods(s):
    return {m[1]:m[2].strip() for m in re.finditer(r'^METHOD (\w+)\([^\n]*\) CLASS \w+\n(.*?)(?=^METHOD |\Z)',s,re.M|re.S)}

forms = [d / name for name in ("menu.prg", "conexion.prg", "visor.prg")]
s = "\n".join(p.read_text() for p in forms)
assert len(geometry(s)) == 71
assert digest(geometry(s)) == "28dd3d6ad66209f159118a1fd48e25fbbedf7f5c0fb46853f328cc2d28ba799a"
assert len(sql(s)) == 21
assert digest(sql(s)) == "5a971f0edcf71cbf52d07c2bb34dcb1857585386cda32817885fb73eb19bda98"

untouched = {'BuildDsnConnection': '8f3e3117a9d2d011c0b704b86b5b9cc8a217159833fe4f391679a0fd01ac9787', 'OpenConnectionFor': 'b7b58496859edc63010e1f34c4f152ba8446f92f1fda451b4c76ebb17273c79d', 'PopulateDatabases': '088967a3c74a519f9eb260572977d1d77b620c500d63d3559d63413bb530b94e', 'OpenBase': '38498d32db2b8b37e14c1d173d7d14463910c79e05d730861ea172e9f2eb598b', 'LoadPage': '86b917c28d5e9d7690bd633fcb0fd8efa9bedab2daab55571080bc143e721cdc', 'OpenTable': 'ed1242c0b056680af5748029e484ad7013b4b91e9450a58c513b375ad5b94b25', 'WatchSelection': 'cdfa6651e6063d5ce7e1fd79a5cf05d68c898c51aab4e9d37b4df98d8d6bf744', 'FirstPage': '59f81be85afbc15c640fa468a0698ed0905c9e80f6835c833881be93d9c6bcc8', 'LastPage': '6cd9bf2092690a849c2f6cbc64095a744c634fe36b3e7b270a8c78f37c44299f', 'NextPage': 'f22967761f40db7f646b97b23689ddb91f8a5f24886a4d7481c382e2cdb129eb', 'PrevPage': 'a413bf3d0881df84bf0007110f55c7b2434621bd4a1bfead7471e38497d4bb83', 'ResetViewerSession': 'fdd09ee5e63750009c0c9141f094bb4e4d1d9036822e9d235bce7b3cd1518106', 'ProfileReadCatalog': 'f2750dc55023c8c9d4b154bc106e7eafa4428b3359468dd369e160b467c8b84f', 'ProfileWriteCatalog': '8584a7e4faf1a585a4e0e6a74ff6101effae502d2ae0dd244c2f088908521dbc', 'ProfileRefreshOdbc': '38a8ca2a3852b6a65374b2d6e120f943da05262ce9b162c47f7faec23fe80113', 'ProfileReload': '05e14e4334d98a52d6c6907c862c335e6ef8bbeef36c1f792639498d34a5cfd1', 'ProfileDriverSelect': '78c82f095037b149ce2a5a4816ae89557b66169e73fb11c81d1f260b87bb707b', 'ProfileDsnSelect': '54174470bba0421a327c462c53346b63147a14e696bafbed7762a6b0b7246cb3', 'ProfileBlank': '4f6a57bb53aa224f1bea0b4ea9c40d194e16032208cbcce9a411cfbb796c5814', 'ProfileSelect': 'f0c39eb517f9e0b13d3c1ea15af79f572ad74910abe8446c15cd5274798950c1', 'ProfileRefresh': '8235c207ecbd37b81e466990b2e1df9666d26fc879e70c62e04888f0c24a0f8b', 'ProfileValidate': 'e03622d7005a1d941b636d9954a5ac2e76d2e8386711d8113702ff9427e12d6c', 'ProfileRecord': 'd839dda78feb3675104568d4ba007dd1af53518797fe1e9118ac56158288efdf', 'ProfileSave': 'a2c994bab7722db98c950c09726783c08ba313533683e8b2ae67a26987931192', 'ProfileDelete': 'a6ffa08d0ee752e19e09127617ef8852537d7707bb6d4c4deeec462f6242b0bd', 'SafeOpenBase': 'c50ec6703d1d19ea472e6ba8219fd05b7e143e2332aea3ca3515f4e099cf0bf9', 'SafeOpenTable': 'd9dd12772e61ce3d22d46e0a400f854a18214c1365d51c049b6a348b3a4a3539', 'SafeLoadPage': '8e926ea15e2285edf385d09cb2dfc90a1b9722855f85c55e909d50358cde67a7', 'SafeFirstPage': 'e7664cddbdb5a13639ed4150a3ede1a34bf101762729e051f23a7280e2b5ac9d', 'SafeLastPage': '0702f2227d7b30267df882231022be77a416a1cb6a04981275cafe1a88e5d186', 'SafeNextPage': 'ffce3d52ff519db206dbf6199211a18c02c28b01d951237f5abdb13f550aef89', 'SafePrevPage': 'd55eca5d61267b6bd1149e545607f3d301e8353d19fb3ffec1e67bb42509e742', 'ApplySize': '3ffebc18be6572c3fa6465c7169ab42e68408c4bb139a5805ae71d82d06ca9ac'}
current = methods("\n".join(p.read_text() for p in forms[1:]))
for name, expected in untouched.items():
    assert hashlib.sha256(current[name].encode()).hexdigest() == expected, name
for name in ("OpenProfiles", "CloseProfiles", "ShowConnectedViewer", "CloseConnectedViewer", "ProfileConnect"):
    assert name in current, name

for p, cls in zip(forms, ("TVmyslMenu", "TVmyslConexion", "TVmyslVisor")):
    t = p.read_text()
    assert f"CLASS {cls} FROM TForm" in t
    members = set(re.findall(r'^\s+DATA (\w+)',t,re.M))
    decl = set(re.findall(r'^\s+METHOD (\w+)\(',t,re.M))
    impl = set(re.findall(r'^METHOD (\w+)\(',t,re.M))
    assert decl == impl
    assert set(re.findall(r'::(\w+)',t)) <= members | decl | {"Close", "End"}
    code = re.sub(r'"[^"\n]*"|//[^\n]*', '', t)
    assert not re.search(r'\b(?:STATIC|hCpp|UI_\w+|TVmyslSession)\b', code, re.I)
assert "DATA nConnection" not in forms[0].read_text() + forms[1].read_text()
assert "DATA nConnection" in forms[2].read_text()
assert "DATA oProfilePass" not in forms[0].read_text() + forms[2].read_text()
assert "DATA oProfilePass" in forms[1].read_text()
main = (d/"vmysl.prg").read_text()
assert main.index("nAccess := LoginDemo()") < main.index("DEFINE WINDOW oMenu CLASS")
assert "session.prg" not in main and "session_controls.prg" not in main
assert hashlib.sha256((d/"login.prg").read_bytes()).hexdigest() == "dd7e983e502034675001c2e53e926be0feb9a19b9ad0c1aec24c06646de9f5ca"
print("OK: 71 control bounds, 21 SQL/DSN/registry strings, 33 unchanged methods and 5 migrated lifecycle methods.")
print("OK: 3 derived forms, no session controller, ownership of connection and password fields, login byte identical.")

up = r / "vendor/harbourbuilder/source/core/classes.prg"
canonical = r / "gui/classes.prg"
def names(p):
    return set(re.findall(r'^CLASS (\w+)',p.read_text(encoding="utf-8-sig"),re.M|re.I))
assert len(names(up)) == 83
print("Upstream classes:", len(names(up)), "canonical classes:", len(names(canonical)), "shared names:", len(names(up)&names(canonical)))
