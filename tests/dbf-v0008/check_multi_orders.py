"""Standalone native Linux regression: multiple CDX tags and bags."""
from pathlib import Path
import tempfile
import subprocess
import shutil
here=Path(__file__).resolve().parent
root=here.parents[1]
with tempfile.TemporaryDirectory() as tmp:
    d=Path(tmp)
    shutil.copyfile(root/'tests/gui-native/products_v3.dbf',d/'products.dbf')
    exe=d/'test'
    subprocess.run(['gcc','-no-pie',str(here/'multi_orders.c'),str(root/'generated/hrdbf_linux.s'),'-o',str(exe)],check=True)
    subprocess.run([str(exe)],cwd=d,check=True)
    print('PASS multiple tags/bags, numeric and named selection, append, inactive key update and reopen')
