"""Independent Fraction oracle for triangle / closed convex-prism intersection."""
from fractions import Fraction as F
import random
import unittest

import numpy as np

from adaptive_prism import Prism


def _q(x):
    # Exact value of the represented binary64 input, not its decimal spelling.
    return F.from_float(float(x))


def fraction_reference(triangle, prism):
    """Exact feasibility oracle using rational clipping in barycentric space."""
    t = [[_q(x) for x in row] for row in np.asarray(triangle, dtype=float)]
    p = [[_q(x) for x in row] for row in prism.p]
    z0, z1 = _q(prism.z0), _q(prism.z1)

    constraints = [
        [v[2] - z0 for v in t],
        [z1 - v[2] for v in t],
    ]
    for a, b in zip(p, p[1:] + p[:1]):
        dx, dy = b[0] - a[0], b[1] - a[1]
        constraints.append([
            dx * (v[1] - a[1]) - dy * (v[0] - a[0]) for v in t
        ])

    polygon = [(F(0), F(0)), (F(1), F(0)), (F(0), F(1))]
    for values in constraints:
        f0, f1, f2 = values
        du, dv = f1 - f0, f2 - f0

        def evaluate(point):
            return f0 + du * point[0] + dv * point[1]

        clipped = []
        for start, end in zip(polygon, polygon[1:] + polygon[:1]):
            gs, ge = evaluate(start), evaluate(end)
            if gs >= 0:
                clipped.append(start)
            if (gs < 0 < ge) or (ge < 0 < gs):
                alpha = gs / (gs - ge)
                clipped.append((
                    start[0] + alpha * (end[0] - start[0]),
                    start[1] + alpha * (end[1] - start[1]),
                ))
        polygon = list(dict.fromkeys(clipped))
        if not polygon:
            return False
    return True


POLYGONS = (
    [(0, 0), (4, 0), (4, 4), (0, 4)],
    [(0, -3), (3, 0), (0, 3), (-3, 0)],
    [(0, 0), (4, 0), (5, 2), (2, 5), (-1, 3)],
    [(-3, 0), (-2, -2), (1, -3), (4, -1), (3, 2), (0, 4)],
    [(0, 0), (5, 0), (4, 3), (1, 4)],
)


class FractionOracleTests(unittest.TestCase):
    def test_exact_and_interval_batch_match_independent_fraction_oracle(self):
        rng = random.Random(20261208)
        for polygon_index, vertices in enumerate(POLYGONS):
            for batch_index in range(8):
                z0 = rng.randrange(-8, 9) / 8
                z1 = z0 + rng.randrange(1, 17) / 8
                prism = Prism(vertices, z0, z1)
                triangles = []
                expected = []
                for _ in range(64):
                    # Binary fractions are exactly representable as binary64;
                    # random permutations exercise all barycentric vertex orders.
                    tri = np.array([
                        [rng.randrange(-40, 41) / 8 for _ in range(3)]
                        for _ in range(3)
                    ], dtype=float)
                    tri = tri[rng.sample(range(3), 3)]
                    triangles.append(tri)
                    expected.append(fraction_reference(tri, prism))
                    self.assertEqual(prism.exact(tri), expected[-1],
                        msg=f"exact mismatch polygon={polygon_index} batch={batch_index}")
                got = prism.batch(np.asarray(triangles))
                np.testing.assert_array_equal(got, np.asarray(expected, dtype=bool),
                    err_msg=f"interval-filter mismatch polygon={polygon_index} batch={batch_index}")


if __name__ == "__main__":
    unittest.main()
