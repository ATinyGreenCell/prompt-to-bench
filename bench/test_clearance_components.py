"""Differential tests for hierarchical component broad phase."""
import unittest
from unittest.mock import patch
import numpy as np
import trimesh
from shapely.geometry import box
import clearance
from clearance import _triangles_overlap
from clearance_sweep import adaptive_candidate_pairs


def compound(centers, extents=(1,1,1)):
    parts=[]
    for c in centers:
        m=trimesh.creation.box(extents=extents)
        m.apply_translation(c)
        parts.append(m)
    return trimesh.util.concatenate(parts)


def reference_components_intersect(mesh):
    """Previous exhaustive component-pair loop, with the same narrow phase."""
    parts = mesh.split(only_watertight=False)
    tol = max(1.0, float(mesh.scale)) * 1e-9
    triangles = [np.asarray(p.triangles, dtype=float) for p in parts]
    bounds = [(t.min(axis=1)-tol, t.max(axis=1)+tol) for t in triangles]
    for i in range(len(parts)):
        for j in range(i+1,len(parts)):
            for k,q in adaptive_candidate_pairs(*bounds[i],*bounds[j]):
                if _triangles_overlap(triangles[i][k],triangles[j][q],tol):
                    return True
    return False


class ComponentTests(unittest.TestCase):
    def test_random_differential(self):
        rng=np.random.default_rng(20261203)
        for i in range(150):
            n=int(rng.integers(2,12))
            centers=rng.uniform(-5,5,(n,3))
            mesh=compound(centers)
            with self.subTest(i=i):
                self.assertEqual(clearance._components_intersect(mesh),reference_components_intersect(mesh))

    def test_touch_and_gap(self):
        for gap in (-.1,0.,.1):
            for axis in range(3):
                c=np.zeros(3);c[axis]=1+gap
                mesh=compound([[0,0,0],c])
                self.assertEqual(clearance._components_intersect(mesh),gap<=0)

    def test_nested_cavity(self):
        a=trimesh.creation.box(extents=(4,4,4))
        b=trimesh.creation.box(extents=(1,1,1));b.invert()
        mesh=trimesh.util.concatenate([a,b])
        self.assertTrue(clearance.clearance(mesh,box(-.2,-.2,.2,.2),-.2,.2)[0])

    def test_disjoint_many_components(self):
        mesh=compound([[3*i,0,0] for i in range(100)])
        self.assertFalse(clearance._components_intersect(mesh))
        self.assertFalse(reference_components_intersect(mesh))

    def test_nonfinite_rejected_before_component_check(self):
        # The test isolates the validation-order contract without relying on
        # how any specific trimesh release caches invalid mesh topology.
        class BadMesh:
            is_watertight=True
            is_winding_consistent=True
            triangles=np.full((1,3,3),np.nan)
        with patch('clearance._components_intersect',side_effect=AssertionError('must not split invalid mesh')):
            self.assertEqual(clearance.clearance(BadMesh(),box(0,0,1,1),0,1),(False,'invalid triangles'))

if __name__=='__main__': unittest.main()
