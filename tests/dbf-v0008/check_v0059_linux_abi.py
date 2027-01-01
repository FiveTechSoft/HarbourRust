"""Generated Linux ASM direct C ABI and exact-byte verification (not compiler test)."""
import pathlib,struct,subprocess,tempfile
from check_v0059_sort_total import ROWS,FIELDS,row,active_rows,records,fixture
ROOT=pathlib.Path(__file__).resolve().parents[2]
C=r"""
#include <stdint.h>
#include <stddef.h>
#include <assert.h>
#include <string.h>
extern void hrdbf_app_open(const char*,size_t,uint64_t,uint64_t,uint64_t);
extern void hrdbf_app_close_all(void);
extern void hrdbf_app_goto(int64_t);
extern uint64_t hrdbf_app_recno(void);
extern int64_t hrdbf_app_setdel(int64_t);
extern uint64_t hrdbf_app_sort_to(const char*,size_t,const char*,size_t,unsigned);
extern uint64_t hrdbf_app_total_to(const char*,size_t,const char*,size_t,unsigned);
#define sort(p,s) hrdbf_app_sort_to(p,strlen(p),s,strlen(s),0)
#define total(p,s) hrdbf_app_total_to(p,strlen(p),s,strlen(s),0)
int main(void){
 hrdbf_app_open("source.dbf",10,1,0,0);
 hrdbf_app_setdel(1);hrdbf_app_goto(4);
 assert(sort("sorted.dbf","KEY/A, NUM/D")==1);
 assert(sort("folded.dbf","KEY/C, NUM/A")==1);
 assert(total("natural.dbf","KEY|NUM,QTY")==1);
 assert(hrdbf_app_recno()==4);
 assert(sort("sorted.dbf","KEY")==0);
 assert(sort("bad.dbf","BAD")==0);
 assert(total("bad.dbf","KEY|DAY")==0);
 hrdbf_app_close_all();
 hrdbf_app_open("overflow.dbf",12,1,0,0);
 assert(total("overflow-total.dbf","KEY|NUM")==0);
 hrdbf_app_close_all();
 return 0;
}
"""
def main():
    raw=bytearray(fixture(FIELDS,ROWS));_,h,w=struct.unpack_from('<IHH',raw,4);raw[h+6*w]=ord('*')
    with tempfile.TemporaryDirectory(prefix='hr59-c-abi-') as tmp:
        d=pathlib.Path(tmp);(d/'source.dbf').write_bytes(raw)
        (d/'overflow.dbf').write_bytes(fixture(FIELDS,[row('A','99999.99'),row('A','1.00')]))
        (d/'probe.c').write_text(C)
        subprocess.run(['as',str(ROOT/'generated/hrdbf_linux.s'),'-o',str(d/'runtime.o')],check=True)
        subprocess.run(['gcc','-no-pie',str(d/'probe.c'),str(d/'runtime.o'),'-o',str(d/'probe')],check=True)
        subprocess.run([str(d/'probe')],cwd=d,check=True)
        for name,expect in [('sorted.dbf',[ROWS[j] for j in [1,5,2,3,0,4]]),('folded.dbf',[ROWS[j] for j in [2,1,5,4,0,3]]),('natural.dbf',[ROWS[0],row('A','1.50',qty=7),ROWS[3],ROWS[4],ROWS[5]])]:
            got=records((d/name).read_bytes());assert got==active_rows(expect),(name,got,active_rows(expect))
        assert (d/'source.dbf').read_bytes()==raw
        assert not (d/'overflow-total.dbf').exists() and not (d/'bad.dbf').exists()
    print('PASS V0059 generated Linux ASM direct C ABI byte verification')
if __name__=='__main__':main()
