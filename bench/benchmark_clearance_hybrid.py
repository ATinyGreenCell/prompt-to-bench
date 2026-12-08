"""Compare all three backends; report slower workloads as well."""
import json
import time
import numpy as np
import trimesh
from clearance_axis import candidate_pairs
from clearance_sweep import sweep_candidate_pairs, adaptive_candidate_pairs

rng = np.random.default_rng(20261203)
x = np.arange(12000, dtype=float) * 4
a = np.column_stack((x, x, x))
ra, rb = rng.uniform(0,20,(1000,3)), rng.uniform(0,20,(1000,3))
ta = trimesh.creation.icosphere(subdivisions=3).triangles
tb = ta + np.array([.2,0,0])
rows = []
for label, a, c, b, d in [
    ('sparse_12000', a,a+1,a+.5,a+1.5),
    ('dense_300',np.zeros((300,3)),np.ones((300,3)),np.zeros((300,3)),np.ones((300,3))),
    ('random_1000',ra,ra+3,rb,rb+3),
    ('icosphere_triangles',ta.min(1),ta.max(1),tb.min(1),tb.max(1))]:
    row = {'case':label}; sets = []
    for key, fn in [('prefix',candidate_pairs),('sweep',sweep_candidate_pairs),('hybrid',adaptive_candidate_pairs)]:
        stats={}; times=[]
        for _ in range(3):
            t=time.perf_counter(); out=list(fn(a,c,b,d,stats)); times.append(time.perf_counter()-t)
        sets.append(set(out))
        row[key]={'median_seconds':float(np.median(times)),**stats,'output_pairs':len(out)}
    assert sets[0]==sets[1]==sets[2]
    row['hybrid_speedup']=row['prefix']['median_seconds']/row['hybrid']['median_seconds']
    rows.append(row)
print(json.dumps(rows,indent=2))
