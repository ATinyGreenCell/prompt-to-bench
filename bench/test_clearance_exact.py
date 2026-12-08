"""Regression for closed-prism contact lost by rounded Z clipping."""
import itertools
import unittest
import numpy as np
import trimesh
from shapely.geometry import box, Polygon
from clearance import clearance


VERTICES = np.array([
    [-.8125, -1., 1.8125], [1.375, -.5, -.875],
    [-2.8125, 7.5, -4.6875], [-1., -1., -1.],
])
FACES = np.array([[1, 2, 0], [3, 1, 0], [2, 3, 0], [3, 2, 1]])


class ExactContactTests(unittest.TestCase):
    def test_closed_mesh_contact_and_cyclic_face_order(self):
        # The supporting face contains the origin in its relative interior.
        # The tetrahedron is in x+y+z<=0; the prism is in x,y,z>=0.
        self.assertTrue(np.all(VERTICES[:3].sum(axis=1) == 0))
        self.assertTrue(np.all(VERTICES[0]*5 + VERTICES[1]*5 + VERTICES[2] == 0))
        for face_order in itertools.permutations(range(4)):
            for cyclic in range(3):
                mesh = trimesh.Trimesh(vertices=VERTICES,
                    faces=np.roll(FACES[list(face_order)], cyclic, axis=1), process=False)
                self.assertTrue(mesh.is_volume)
                self.assertEqual(clearance(mesh, box(0,0,1,1), 0,1),
                    (False, 'surface intersects clearance prism'))

    def test_strict_gap_and_penetration(self):
        for delta, expected in [(-1/64, True), (1/64, False)]:
            mesh = trimesh.Trimesh(vertices=VERTICES + [0,0,delta],
                                   faces=FACES, process=False)
            self.assertEqual(clearance(mesh, box(0,0,1,1), 0,1)[0], expected)

    def test_duplicate_ring_vertex_and_collinear_edge(self):
        mesh = trimesh.Trimesh(vertices=VERTICES, faces=FACES, process=False)
        p = Polygon([(0,0),(0,0),(.5,0),(1,0),(1,1),(0,1)])
        self.assertTrue(p.is_valid)
        self.assertFalse(clearance(mesh,p,0,1)[0])


if __name__ == '__main__':
    unittest.main()
