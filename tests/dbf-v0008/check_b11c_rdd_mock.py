"""Test actual bridge calls, not Harbour itself."""
from pathlib import Path
import subprocess, tempfile
ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'runtime/hrharbour_rdd.c').read_text()
bridge='\n'.join(line for line in src.splitlines() if line.startswith(('HR_SYSV void hrdbf_app_pack(', 'HR_SYSV void hrdbf_app_zap(', 'HR_SYSV void hrdbf_app_reindex(')))
mock=r'''
#include <assert.h>
#include <string.h>
#define HR_SYSV __attribute__((sysv_abi))
static int n;
static void hr_do0(const char *name){
 const char*expected[]={"__DBPACK","__DBZAP","ORDLISTREBUILD"};
 assert(n<3&&!strcmp(name,expected[n++]));
}
'''
main='int main(void){hrdbf_app_pack();hrdbf_app_zap();hrdbf_app_reindex();assert(n==3);return 0;}'
with tempfile.TemporaryDirectory() as t:
    d=Path(t);(d/'mock.c').write_text(mock+bridge+'\n'+main)
    subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-Werror',str(d/'mock.c'),'-o',str(d/'mock')],check=True)
    subprocess.run([str(d/'mock')],check=True)
print('PASS B11C mocked VM bridge calls __DBPACK, __DBZAP, ORDLISTREBUILD')
