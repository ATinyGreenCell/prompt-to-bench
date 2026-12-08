"""CPU benchmark of component-level broad phase, including mesh splitting."""
import json,time,platform
import numpy as np
import trimesh
import shapely
from test_clearance_components import compound, reference_components_intersect
import clearance


rows=[]
for n in [20,100,300,600]:
    mesh=compound([[3*i,0,0] for i in range(n)])
    row={'components':n,'triangles':len(mesh.faces),'case':'disjoint boxes','old_component_pairs':n*(n-1)//2,'new_component_pairs':0}
    for name,fn in [('old',reference_components_intersect),('new',clearance._components_intersect)]:
        durations=[]
        for _ in range(3):
            t=time.perf_counter(); hit=fn(mesh); durations.append(time.perf_counter()-t)
            assert not hit
        row[name+'_seconds']=durations;row[name+'_median']=float(np.median(durations))
    row['speedup']=row['old_median']/row['new_median'];rows.append(row)
# Include dense nested disjoint shell and early collision controls; no universal speed claim.
for label,mesh,expected in [('nested',trimesh.util.concatenate([trimesh.creation.box(extents=[i,i,i]) for i in range(1,21)]),False),('early_collision',compound([[0,0,0],[.5,0,0]]+[[3*i,0,0] for i in range(1,99)]),True)]:
    row={'case':label,'triangles':len(mesh.faces)}
    for name,fn in [('old',reference_components_intersect),('new',clearance._components_intersect)]:
        durations=[]
        for _ in range(3):
            t=time.perf_counter(); hit=fn(mesh);durations.append(time.perf_counter()-t);assert hit==expected
        row[name+'_seconds']=durations;row[name+'_median']=float(np.median(durations))
    row['speedup']=row['old_median']/row['new_median'];rows.append(row)
print(json.dumps({'python':platform.python_version(),'numpy':np.__version__,'trimesh':trimesh.__version__,'shapely':shapely.__version__,'rows':rows},indent=2))
