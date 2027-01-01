"""Audit literal Harbour VM calls against the static link/registration table."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
source = (ROOT / "runtime/hrharbour_rdd.c").read_text(encoding="utf-8")
# Ignore comments: the audit applies to the code, not documentation.
source = re.sub(r"/\*.*?\*/|//[^\n]*", "", source, flags=re.S)
table = source.split("static HB_SYMB hr_hb_symbols[] = {", 1)[1].split("};", 1)[0]
calls = set(re.findall(r'\bhr_(?:doC|do0|bool0|num0)\(\s*"([A-Z0-9_]+)"', source))
registered = set(re.findall(r"\bHR_SYM\(\s*([A-Z0-9_]+)\s*\)", table))
registered.update(re.findall(r'\{\s*"([A-Z0-9_]+)"\s*,', table))
declared = set(re.findall(r"\bHB_FUNC_EXTERN\(\s*([A-Z0-9_]+)\s*\)", source))
assert {"DBSTRUCT","DBINFO","DBFILTER","RDDNAME","RDDLIST"} <= calls, "DB metadata audit missing"
assert {"ORDBAGNAME","ORDBAGEXT","ORDCOUNT","ORDKEY","DBORDERINFO"} <= calls, "order metadata audit missing"
assert {"ORDSCOPE","ORDKEYCOUNT","ORDKEYNO","ORDKEYGOTO","ORDNAME","ORDNUMBER"} <= calls, "advanced order audit missing"
assert {"__DBPACK","__DBZAP","ORDLISTREBUILD"} <= calls, "maintenance audit missing"
assert {"DBRLOCK","DBRUNLOCK","DBRLOCKLIST"} <= calls, "record lock audit missing"
assert "DBCOMMITALL" in calls, "dbCommitAll regression audit missing"
assert "DBSETORDER" in calls, "dbSetOrder regression audit missing"
assert not calls - registered, f"Missing registration: {sorted(calls - registered)}"
assert not calls - declared, f"Missing declaration: {sorted(calls - declared)}"
print(f"PASS {len(calls)}/{len(calls)} literal Harbour RDD calls declared and registered")
