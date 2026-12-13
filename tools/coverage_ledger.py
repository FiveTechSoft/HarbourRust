#!/usr/bin/env python3
"""Join separate evidence gates without promoting compile acceptance to execution."""
import argparse,json,pathlib,collections
p=argparse.ArgumentParser();p.add_argument('--output',required=True);a=p.parse_args();root=pathlib.Path(__file__).resolve().parents[1]/'corpus';inv=json.loads((root/'harbour-694428e1-inventory.json').read_text());rows={r['path']:{'path':r['path'],'sha256':r['sha256'],'kind':r['kind'],'profile':r['profile'],'compile':{},'execution':{},'review':{'entrypoint':'not-reconciled','dependencies':'not-reconciled'}}for r in inv['files']}
def check(row):
 r=rows[row['file']];assert r['sha256']==row['sha256'],row['file'];return r
frozen=json.loads((root/'frozen175-f5daec7-compile.json').read_text());wide=json.loads((root/'tests268-9e9ff8b-compile.json').read_text())
for x in wide['rows']:
 r=check(x)
 for key,profile in [('current','linux-default'),('llvm','linux-llvm'),('current_windows','windows-default'),('llvm_windows','windows-llvm')]:r['compile'][profile]={'accepted':x[key]['compiled'],'compiler':wide['compiler'],'evidence':'tests268-9e9ff8b-compile.json'}
for filename in ['console14-89f3ead-execution.json','default5-cda9176-execution.json']:
 d=json.loads((root/filename).read_text())
 for x in d['rows']:
  r=check(x);assert x['exact'];r['review']={'entrypoint':'reviewed-linux-console','dependencies':'reviewed-console-only','limits':'other targets not reviewed; no automatic bulk execution'}
  for backend in x['outputs']:
   profile='linux-'+backend
   assert profile not in r['execution'], (x['file'],profile)
   r['execution'][profile]={'exact_with_reference':True,'compiler':d['compiler'],'evidence':filename,'exit':x['outputs'][backend]['exit'],'stdout_bytes':x['outputs'][backend]['stdout_bytes']}
# Explicit opt-in evidence; do not discover or rerun originals during reconciliation.
filename='longstr2-f22af4a-execution.json'
d=json.loads((root/filename).read_text())
allow=json.loads((root/'reviewed-longstr2-linux-x86_64.json').read_text())
assert d['reference']==allow['reference']==inv['reference']
assert d['compiler']=='f22af4aaba7a62a2a4338a2d349fbdc695e72d11'
x,=d['rows']
expected,=allow['files']
assert x['file']==expected['file']=='tests/longstr2.prg'
r=check(x)
assert x['sha256']==expected['sha256']
assert x['target']=='linux' and x['arch']=='x86_64' and x['source']=='unchanged'
assert x['exact'] is True and x['reference_compile_exit']==0
assert set(x['outputs'])=={'harbour','default','llvm'}
for backend, output in x['outputs'].items():
 profile='linux-'+backend
 assert profile not in r['execution'], (x['file'],profile)
 assert output['exit']==expected['expected_exit']==0
 channels={}
 for channel in ('stdout','stderr'):
  for field in ('bytes','sha256'):
   key=f'{channel}_{field}'
   assert output[key]==expected[f'reference_{key}'], (backend,key)
   channels[key]=output[key]
 r['execution'][profile]={'exact_with_reference':True,'compiler':d['compiler'],
                          'evidence':filename,'exit':output['exit'],'arch':x['arch'],**channels}
r['review']={'entrypoint':'reviewed-linux-console','dependencies':'reviewed-console-only',
             'limits':'Linux x86-64 only; opt-in single case; no automatic bulk execution'}
# Add only the missing LLVM profile; the other two runs validate this evidence.
filename='mem-b3932819-execution.json'
d=json.loads((root/filename).read_text())
allow=json.loads((root/'reviewed-default-only-originals.json').read_text())
assert d['reference']==allow['reference']==inv['reference']
assert d['compiler']=='b39328192363dc01d7453285fd9e99d03ebec047'
x,=d['rows']
assert x['file']=='tests/mem.prg'
expected,=(item for item in allow['files'] if item['file']==x['file'])
r=check(x)
assert x['sha256']==expected['sha256']
assert x['target']=='linux' and x['arch']=='x86_64' and x['source']=='unchanged'
assert x['exact'] is True and x['reference_compile_exit']==0
assert set(x['outputs'])=={'harbour','default','llvm','llvm-no-trace'}
assert x['outputs']['llvm-no-trace']==x['outputs']['llvm']
assert set(r['execution'])=={'linux-harbour','linux-default'}, (x['file'],r['execution'].keys())
for output in x['outputs'].values():
 assert output['exit']==expected['expected_exit']==0
 assert output['stdout_bytes']==expected['reference_stdout_bytes']
 assert output['stdout_sha256']==expected['reference_stdout_sha256']
 assert output['stderr_bytes']==0
 assert output['stderr_sha256']=='e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
r['execution']['linux-llvm']={'exact_with_reference':True,'compiler':d['compiler'],
                             'evidence':filename,'arch':x['arch'],**x['outputs']['llvm']}
# Add only the missing LLVM profile; the other two runs validate this evidence.
filename='calling-9f969e4-execution.json'
d=json.loads((root/filename).read_text())
allow=json.loads((root/'reviewed-default-only-originals.json').read_text())
assert d['reference']==allow['reference']==inv['reference']
assert d['compiler']=='9f969e496e4db3bf8bf7afa42b514763a5e1892c'
x,=d['rows']
assert x['file']=='tests/calling.prg'
expected,=(item for item in allow['files'] if item['file']==x['file'])
r=check(x)
assert x['sha256']==expected['sha256']
assert x['target']=='linux' and x['arch']=='x86_64' and x['source']=='unchanged'
assert x['exact'] is True and x['reference_compile_exit']==0
assert set(x['outputs'])=={'harbour','default','llvm'}
assert set(r['execution'])=={'linux-harbour','linux-default'}, (x['file'],r['execution'].keys())
for output in x['outputs'].values():
 assert output['exit']==expected['expected_exit']==0
 assert output['stdout_bytes']==expected['reference_stdout_bytes']
 assert output['stdout_sha256']==expected['reference_stdout_sha256']
 assert output['stderr_bytes']==0
 assert output['stderr_sha256']=='e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
r['execution']['linux-llvm']={'exact_with_reference':True,'compiler':d['compiler'],
                             'evidence':filename,'arch':x['arch'],**x['outputs']['llvm']}
# First execution record for t1; the untraced LLVM run validates the traced profile.
filename='t1-1879d471-execution.json'
d=json.loads((root/filename).read_text())
allow=json.loads((root/'reviewed-t1-linux-x86_64.json').read_text())
assert d['reference']==allow['reference']==inv['reference']
assert d['compiler']=='1879d471c5e732fb2b73d686218909c96306e6ea'
x,=d['rows']
expected,=allow['files']
assert x['file']==expected['file']=='tests/t1.prg'
r=check(x)
assert x['sha256']==expected['sha256']
assert x['target']=='linux' and x['arch']=='x86_64' and x['source']=='unchanged'
assert x['exact'] is True and x['reference_compile_exit']==0
assert set(x['outputs'])=={'harbour','default','llvm','llvm-no-trace'}
assert x['outputs']['llvm-no-trace']==x['outputs']['llvm']
assert set(r['execution'])==set(), (x['file'],r['execution'].keys())
for output in x['outputs'].values():
 assert output['exit']==expected['expected_exit']==0
 for channel in ('stdout','stderr'):
  for field in ('bytes','sha256'):
   key=f'{channel}_{field}'
   assert output[key]==expected[f'reference_{key}'], key
for backend in ('harbour','default','llvm'):
 profile='linux-'+backend
 r['execution'][profile]={'exact_with_reference':True,'compiler':d['compiler'],
                          'evidence':filename,'arch':x['arch'],**x['outputs'][backend]}
r['review']={'entrypoint':'reviewed-linux-console','dependencies':'reviewed-console-only',
             'limits':'Linux x86-64 only; opt-in single case; no automatic bulk execution'}
manual=json.loads((root/'manual-entrypoint-dependencies-20261029.json').read_text())
assert len(manual['files']) == len({r['file'] for r in manual['files']}), 'duplicate manual review source'
for x in manual['files']:
 r=check(x);r['manual_review']={'evidence':'manual-entrypoint-dependencies-20261029.json','entrypoint':x['entrypoint'],'build_unit':x['build_unit'],'families':x['families'],'next_gate':x['next_gate'],'execution_permission':x['execution_permission']}
 # Retain reviewed-console execution provenance on the five overlaps.
 if not r['execution']:r['review']={'entrypoint':'manually-reviewed-profile-specific','dependencies':'requirements-and-harness-risks-reviewed','limits':'metadata review only; no execution readiness or permission inferred'}
result={'reference':inv['reference'],'meaning':'Reconciled evidence, not a language coverage percentage. No new programs executed. Missing gates remain unknown. Linux platform-empty dynwin acceptance is not DLL support.','counts':{'inventory_files':len(rows),'original_test_sources_compile_audited':len(wide['rows']),'manual_entrypoint_dependency_reviews':len(manual['files']),'manually_reviewed_or_executed_sources':sum(bool(r.get('manual_review'))or bool(r['execution'])for r in rows.values()),'frozen175_default_accepted':sum(x['current']['compiled']for x in frozen['rows']),'frozen175_llvm_accepted':sum(x['llvm']['compiled']for x in frozen['rows']),'execution_exact_by_profile':dict(collections.Counter(k for r in rows.values()for k in r['execution']))},'files':list(rows.values())};pathlib.Path(a.output).write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result['counts'],sort_keys=True))
