"""Regression for exact quarter-turn frame transformations in clearance checks."""
import itertools
import unittest
import math
import numpy as np
import trimesh
from shapely.geometry import Polygon
from checks import to_model
from clearance import clearance

V = np.array([[-.8125, -1., 1.8125], [1.375, -.5, -.875],
              [-2.8125, 7.5, -4.6875], [-1., -1., -1.]])
F = np.array([[1, 2, 0], [3, 1, 0], [2, 3, 0], [3, 2, 1]])
Q = np.array([[0., 0.], [1., 0.], [1., 1.], [0., 1.]])
M = np.array([[[1, 0], [0, 1]], [[0, -1], [1, 0]],
              [[-1, 0], [0, -1]], [[0, 1], [-1, 0]]])


def exact(q, a, mirror):
    return (q @ M[int(a // 90) % 4]) * ([-1, 1] if mirror else [1, 1])


class QuarterTurnTests(unittest.TestCase):
    def test_signed_permutations(self):
        q = np.array([[1., 2.], [-3., 7.], [1/64, -1/32]])
        dc = np.array([.5, -.25])
        for a, m in itertools.product(range(-360, 721, 90), (False, True)):
            np.testing.assert_array_equal(to_model(q, a, m, dc), exact(q-dc, a, m))

    def test_non_quarter_turn_unchanged(self):
        q = Q + [2, 1]
        for a, m in itertools.product((15, 45, 89.999, 135, 225), (False, True)):
            c, s = math.cos(-math.radians(a)), math.sin(-math.radians(a))
            want = np.stack([c*q[:, 0]-s*q[:, 1], s*q[:, 0]+c*q[:, 1]], axis=1)
            if m:
                want[:, 0] *= -1
            np.testing.assert_array_equal(to_model(q, a, m, [0, 0]), want)

    def test_closed_contact_gap_penetration(self):
        for (dx, dy), a, m, (z, clear) in itertools.product(
            [(2, 1), (-1, -2), (1, 0)], (0, 90, 180, 270), (False, True),
            [(0, False), (-1/64, True), (1/64, False)],
        ):
            with self.subTest(offset=(dx,dy), angle=a, mirror=m, z=z):
                v = V.copy()
                v[:, :2] = exact(v[:, :2]+[dx,dy], a, m)
                v[:, 2] += z
                mesh = trimesh.Trimesh(vertices=v, faces=F[:, ::-1] if m else F, process=False)
                self.assertTrue(mesh.is_volume)
                p = Polygon(to_model(Q+[dx,dy], a, m, [0,0]))
                self.assertEqual(clearance(mesh, p, 0, 1)[0], clear)


if __name__ == '__main__':
    unittest.main()
