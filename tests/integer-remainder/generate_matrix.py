import random
r=random.Random(271828)
M=2**63-1
V=[-(M+1),-M,-(2**53+1),-2**53,-(2**53-1),-1000000001,-1000000000,-999999999,-3,-2,-1,0,1,2,3,999999999,1000000000,1000000001,2**53-1,2**53,2**53+1,M]
pairs={(a,b) for a in V for b in V if b and (a,b)!=(-(M+1),-1)}
for residue in (-1000000001, -1000000000, -999999999, -999999998, 999999998, 999999999, 1000000000, 1000000001):
 divisor=1000000007
 a=divisor*(2**30) + abs(residue)
 pairs.update((a if residue>0 else -a,b) for b in (divisor,-divisor))
pairs.update((r.randint(-M,M),r.choice((1,-1))*r.randint(1,1000000000)) for _ in range(2100))
pairs.update((r.randint(-M,M),r.randint(-M,M)) for _ in range(500))
pairs=sorted(pairs)
with open('grid.prg','w') as f:
 f.write('PROC Main()\n');
 for a,b in pairs:
  f.write(f'   TestOne({a if a>-(M+1) else "-9223372036854775807 - 1"}, {b if b>-(M+1) else "-9223372036854775807 - 1"})\n')
 f.write('RETURN\nSTATIC PROC TestOne(a,b)\n   ? a % b\nRETURN\n')
with open('pairs.tsv','w') as f:
 for a,b in pairs:
  v=abs(a)%abs(b)*(-1 if a<0 else 1)
  f.write(f'{a}\t{b}\t{v}\n')
