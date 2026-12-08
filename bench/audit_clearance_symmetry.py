"""Deterministic symmetry test of pinned clearance and scorer transform."""
import itertools, json, argparse
from fractions import Fraction as R
from pathlib import Path
import numpy as np
import trimesh
from shapely.geometry import Polygon
from clearance import clearance
import math
from checks import to_model as candidate

def baseline(pts, angle, mirror, dc):
    q = np.atleast_2d(np.asarray(pts, float))[:, :2] - np.asarray(dc, float)
    a = -math.radians(angle)
    c, s = math.cos(a), math.sin(a)
    p = np.stack([c * q[:, 0] - s * q[:, 1], s * q[:, 0] + c * q[:, 1]], axis=1)
    if mirror:
        p[:, 0] = -p[:, 0]
    return p

v=np.array([[-.8125,-1.,1.8125],[1.375,-.5,-.875],[-2.8125,7.5,-4.6875],[-1.,-1.,-1.]])
f=np.array([[1,2,0],[3,1,0],[2,3,0],[3,2,1]])
rect=np.array([[0.,0.],[1.,0.],[1.,1.],[0.,1.]])
matrices=[np.array([[1,0],[0,1]]),np.array([[0,-1],[1,0]]),np.array([[-1,0],[0,-1]]),np.array([[0,1],[-1,0]])]
def exact(pts, angle, mirror):
    a=pts@matrices[angle//90]
    return a*np.array([-1,1]) if mirror else a
assert np.all(v[:3].sum(axis=1)==0) and v[3].sum()<0
assert np.all(v[0]*5+v[1]*5+v[2]==0)
delta=1/64
w=[R(36125,80256),R(12203,26752),R(7313,80256),R(1,384)]
assert sum(w)==1 and min(w)>0
assert all(sum(w[j]*(R(float(v[j,i]))+(R(1,64) if i==2 else 0)) for j in range(4))==R(1,384) for i in range(3))
rows=[]
for dx,dy in itertools.product(range(-4,5),repeat=2):
    for angle,mirror in itertools.product((0,90,180,270),(False,True)):
        q=rect+[dx,dy]
        po=Polygon(baseline(q,angle,mirror,[0,0]))
        pn=Polygon(candidate(q,angle,mirror,[0,0]))
        assert np.array_equal(candidate(q,angle,mirror,[0,0]),exact(q,angle,mirror))
        for kind,z,expected in [('contact',0,False),('gap',-delta,True),('penetration',delta,False)]:
            vv=v.copy(); vv[:,:2]=exact(v[:,:2]+[dx,dy],angle,mirror);vv[:,2]+=z
            mesh=trimesh.Trimesh(vertices=vv,faces=f[:,::-1] if mirror else f,process=False)
            assert mesh.is_volume
            b=clearance(mesh,po,0,1)[0]; a=clearance(mesh,pn,0,1)[0]
            assert a==expected,(dx,dy,angle,mirror,kind,a)
            rows.append(dict(dx=dx,dy=dy,angle=angle,mirror=mirror,kind=kind,expected_clear=expected,old_clear=b,new_clear=a))
summary={}
for r in rows:
    k=f"{r['kind']}/{r['angle']}";d=summary.setdefault(k,{'n':0,'old_errors':0,'new_errors':0});d['n']+=1;d['old_errors']+=r['old_clear']!=r['expected_clear'];d['new_errors']+=r['new_clear']!=r['expected_clear']
parser=argparse.ArgumentParser(); parser.add_argument('--out',type=Path,default=Path('results.json')); args=parser.parse_args()
args.out.write_text(json.dumps({'summary':summary,'rows':rows},indent=2)+'\n')
print(json.dumps(summary,indent=2));print('total',len(rows),'old errors',sum(x['old_errors'] for x in summary.values()),'new errors',sum(x['new_errors'] for x in summary.values()))
