"""Focused accumulated DBF gate; PASS means only the tests actually run."""
import argparse, concurrent.futures, hashlib, json, os, pathlib, platform, subprocess, sys, time

P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--compiler',type=pathlib.Path,required=True)
    p.add_argument('--report',type=pathlib.Path,required=True)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    p.add_argument('--jobs',type=int,default=2)
    p.add_argument('--hbmk2',type=pathlib.Path)
    p.add_argument('--harbour',type=pathlib.Path)
    a=p.parse_args(); hbc=a.compiler.resolve(); report=a.report.resolve()
    if not hbc.is_file():p.error('compiler not found')
    if a.jobs<1 or a.jobs>4:p.error('jobs must be 1..4')
    host=platform.system()
    if host not in ('Windows','Linux'):p.error('only Windows/Linux profiles supported')
    if host=='Windows' and (not a.mingw_bin or not (a.mingw_bin/'gcc.exe').is_file()):p.error('Windows requires --mingw-bin')
    report.mkdir(parents=True,exist_ok=False)
    env=os.environ.copy()
    mingw=['--mingw-bin',str(a.mingw_bin.resolve())] if a.mingw_bin else []
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
        env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    tasks=[]
    def add(name,script,kind,args=(),compiler=True):
        cmd=[sys.executable,'-u',str(P/(script+'.py'))]
        if compiler:cmd+=['--compiler',str(hbc)]+mingw
        tasks.append((name,kind,cmd+list(args)))
    for s in ('b16b1_orders','b16b2_positions','b16b3_scopes','b16b4_ordcreate','b16b6_skipunique','b16b5_b16b6','b16c_drivers','b16c_relations','b16d_export','b12c_prg'):
        add(s,'check_'+s,'native PRG')
    add('v0052_custom','check_v0052_custom','native PRG')
    add('v0052b_orders','check_v0052b_orders','native PRG')
    add('v0053_import','check_v0053_import','native PRG')
    add('v0053_win_abi','check_v0053_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0054a_rddinfo','check_v0054a_rddinfo','native PRG and class')
    add('v0054a_win_abi','check_v0054a_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0054b_metadata','check_v0054b_metadata','native PRG and class')
    add('v0054b_win_abi','check_v0054b_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0054c_neterr','check_v0054c_neterr','native PRG and class')
    add('v0054c_win_abi','check_v0054c_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0055a_csv','check_v0055a_csv','native PRG and class')
    add('v0055a_win_abi','check_v0055a_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0055b_csv','check_v0055b_csv','native PRG and class')
    add('v0055b_win_abi','check_v0055b_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0056a_sdf','check_v0056a_sdf','native PRG and class')
    add('v0056a_win_abi','check_v0056a_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0056b_sdf','check_v0056b_sdf','native PRG and class')
    add('v0056b_win_abi','check_v0056b_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0057_transfer','check_v0057_transfer','native PRG transfer clauses')
    add('v0057_win_abi','check_v0057_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('v0058_transfer','check_v0058_transfer','native PRG physical memo/index transfer')
    add('v0059_sort_total','check_v0059_sort_total','native PRG and class SORT/TOTAL')
    add('v0059_win_abi','check_v0059_win_abi','generated Win64 ABI verification' if host=='Windows' else 'static Win64 mapping and ms_abi mock',['--asm'] if host=='Windows' else ['--mock'],compiler=False)
    add('b16e_perf','check_b16e_perf','native PRG benchmark',['--report',str(report/'perf.json')])
    add('rdd_symbols','check_rdd_symbols','static registration',compiler=False)
    if host=='Linux':
        for s in ('b16c_drivers_rdd_mock','b16c_relations_rdd_mock','b16c_win_thunk_mock','b16b3_rdd_mock','b12a_rdd_mock','b10b','b11c','b12c'):
            add(s,'check_'+s,'Linux mock or C ABI',compiler=False)
    add('b15f_matrix','check_b15f_matrix','native DBF matrix, GUI mock on Linux',['--profile',host.lower(),'--report',str(report/'b15f')])
    if a.hbmk2:add('harbour_oracle','check_b16b1_orders','real Harbour readonly oracle',['--hbmk2',str(a.hbmk2.resolve())])
    if a.harbour:
        if host!='Windows':p.error('--harbour requires Windows')
        add('harbour_bridges','check_b16b1_orders','real Harbour static/DLL readonly',['--harbour',str(a.harbour.resolve())])
    state=dict(host=host,architecture=platform.machine(),compiler_sha256=hashlib.sha256(hbc.read_bytes()).hexdigest(),complete=False,results=[],limitations=['Only selected API cases; not comprehensive Harbour/RDD certification','No real Windows from Linux; GUI & Win64 mocks on Linux','No macOS/Android certification','Performance timings are not a speed gate'])
    for name,flag in [('harbour_oracle',a.hbmk2),('harbour_bridges',a.harbour)]:
        if not flag:state['results'].append(dict(test=name,status='SKIP',reason='real tools not supplied'))
    def save():
        f=report/'audit.tmp';f.write_text(json.dumps(state,indent=2),encoding='utf-8');f.replace(report/'audit.json')
    def run(task):
        name,kind,cmd=task;start=time.perf_counter(); log=report/(name+'.log');rc=None;status='FAIL'
        with log.open('wb') as f:
            try:
                r=subprocess.run(cmd,cwd=ROOT,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=900)
                rc=r.returncode
                if rc==0:
                    if name=='b15f_matrix':
                        m=json.loads((report/'b15f/matrix.json').read_text()); expected=13 if host=='Linux' else 11
                        assert m['complete'] and m['passed']==expected and m['failed']==0
                    status='PASS'
            except Exception as e:f.write(str(e).encode())
        return dict(test=name,status=status,evidence=kind,command=cmd,code=rc,seconds=round(time.perf_counter()-start,3),log=log.name)
    save()
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.jobs) as pool:
        futures=[pool.submit(run,t) for t in tasks]
        for future in concurrent.futures.as_completed(futures):
            row=future.result();state['results'].append(row);save();print(row['status'],row['test'],flush=True)
    state.update(complete=True,passed=sum(r['status']=='PASS' for r in state['results']),failed=sum(r['status']=='FAIL' for r in state['results']),skipped=sum(r['status']=='SKIP' for r in state['results']))
    save();print(f"PASS {state['passed']} FAIL {state['failed']} SKIP {state['skipped']}",flush=True)
    return int(state['failed']!=0)
if __name__=='__main__':sys.exit(main())
