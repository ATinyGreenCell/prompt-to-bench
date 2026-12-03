"""Differential checks through the actual clearance narrow phase."""
import unittest
import numpy as np
import trimesh
from shapely.geometry import box
from clearance import clearance
from unittest.mock import patch
from clearance_axis import candidate_pairs as old_pairs


def old_clearance(*args):
    with patch("clearance.candidate_pairs", old_pairs):
        return clearance(*args)


class MeshTests(unittest.TestCase):
    def test_analytic_shells(self):
        # Exact axis-aligned solid/cavity configurations, independently labelled.
        for x in (0, 0.5, 1, 1.5, 2, 3, 4, 5):
            for invert in (False, True):
                a = trimesh.creation.box(extents=[4, 4, 4])
                b = trimesh.creation.box(extents=[2, 2, 2])
                b.apply_translation([x, 0, 0])
                if invert:
                    b.invert()
                mesh = trimesh.util.concatenate([a, b])
                # Far-away prism: crossing/touching disconnected shells invalid.
                expected = not (1 <= x <= 3)
                args = (mesh, box(10, 10, 11, 11), -0.2, 0.2)
                self.assertEqual(clearance(*args)[0], expected)
                self.assertEqual(clearance(*args), old_clearance(*args))
        outer = trimesh.creation.box(extents=[4, 4, 4])
        inner = trimesh.creation.box(extents=[1, 1, 1]); inner.invert()
        args = (trimesh.util.concatenate([outer, inner]), box(-.2,-.2,.2,.2), -.2,.2)
        self.assertTrue(clearance(*args)[0])
        self.assertEqual(clearance(*args), old_clearance(*args))

    def test_random_mesh_differential(self):
        rng = np.random.default_rng(20261203)
        for _ in range(120):
            parts = []
            for j in range(3):
                m = trimesh.creation.box(extents=rng.uniform(.1, 2, 3))
                m.apply_transform(trimesh.transformations.rotation_matrix(rng.uniform(-3,3), [0,0,1]))
                m.apply_translation(rng.uniform(-3,3,3))
                if j == 1:
                    m.invert()
                parts.append(m)
            mesh = trimesh.util.concatenate(parts)
            args = (mesh, box(-.5,-.5,.5,.5), -.5,.5)
            self.assertEqual(clearance(*args), old_clearance(*args))


if __name__ == '__main__':
    unittest.main(verbosity=2)
