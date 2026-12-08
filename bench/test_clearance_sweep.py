"""Independent candidate-set validation and a reproducible sparse benchmark."""
import itertools
import json
import time
import unittest
import numpy as np
from clearance_axis import candidate_pairs
from clearance_sweep import sweep_candidate_pairs, adaptive_candidate_pairs


def brute(a, c, b, d):
    return set(map(tuple, np.argwhere(((c[:, None] >= b) & (d >= a[:, None])).all(axis=2))))


class SweepTests(unittest.TestCase):
    def compare(self, a, c, b, d):
        expected = brute(a, c, b, d)
        stats = {}
        got = list(sweep_candidate_pairs(a, c, b, d, stats))
        self.assertEqual(set(got), expected)
        self.assertEqual(len(got), len(expected))
        self.assertEqual(set(candidate_pairs(a, c, b, d)), expected)
        adaptive = list(adaptive_candidate_pairs(a, c, b, d))
        self.assertEqual(set(adaptive), expected)
        self.assertEqual(len(adaptive), len(expected))
        if stats['axis'] is not None:
            j = stats['axis']
            counts = [int(((c[:, None, k] >= b[:, k]) & (d[:, k] >= a[:, None, k])).sum()) for k in range(3)]
            self.assertEqual(stats['interval_candidates'], counts[j])
            self.assertEqual(counts[j], min(counts))

    def test_random_differential(self):
        rng = np.random.default_rng(20261203)
        for i in range(1200):
            n, m = rng.integers(1, 45, 2)
            # Integer coordinates deliberately produce many endpoint ties.
            a, b = rng.integers(-12, 13, (n, 3)), rng.integers(-12, 13, (m, 3))
            c, d = a + rng.integers(0, 9, a.shape), b + rng.integers(0, 9, b.shape)
            with self.subTest(i=i):
                self.compare(a, c, b, d)

    def test_exhaustive_closed_intervals(self):
        intervals = [(l, h) for l in range(4) for h in range(l, 4)]
        for (l, h), (p, q) in itertools.product(intervals, repeat=2):
            a, c, b, d = [np.array([[v, 0, 0]]) for v in (l, h, p, q)]
            self.compare(a, c, b, d)

    def test_empty_invalid_and_disjoint(self):
        a = np.zeros((0, 3)); b = np.zeros((1, 3))
        self.assertEqual(list(sweep_candidate_pairs(a, a, b, b)), [])
        self.assertEqual(list(sweep_candidate_pairs(b, b, a, a)), [])
        self.compare(b, b, b + 1, b + 1)
        for bad in (np.full((1, 3), np.nan), np.full((1, 3), np.inf), b - 1):
            with self.assertRaises(ValueError):
                list(sweep_candidate_pairs(b, bad, b, b))

    def test_dispatch(self):
        a = np.zeros((100, 3)); c = a + 1; stats = {}
        self.assertEqual(len(list(adaptive_candidate_pairs(a, c, a, c, stats))), 10000)
        self.assertEqual(stats['strategy'], 'prefix')
        x = np.arange(100.) * 4
        a = np.column_stack((x, x, x)); c = a + 1; stats = {}
        self.assertEqual(len(list(adaptive_candidate_pairs(a, c, a, c, stats))), 100)
        self.assertEqual(stats['strategy'], 'sweep')

    def test_axis_permutation_and_swap(self):
        rng = np.random.default_rng(18)
        a, b = rng.normal(size=(23, 3)), rng.normal(size=(17, 3))
        c, d = a + 1, b + 1
        expected = brute(a, c, b, d)
        for axes in itertools.permutations(range(3)):
            self.assertEqual(set(sweep_candidate_pairs(a[:, axes], c[:, axes], b[:, axes], d[:, axes])), expected)
        self.assertEqual({(j, i) for i, j in sweep_candidate_pairs(b, d, a, c)}, expected)


def benchmark():
    rows = []
    for n in (1000, 4000, 12000):
        x = np.arange(n, dtype=float) * 4
        a = np.column_stack((x, x, x)); c = a + 1
        b = a + 0.5; d = b + 1
        row = {'boxes_per_set': n}
        for name, fn in [('prefix', candidate_pairs), ('sweep', sweep_candidate_pairs)]:
            times = []; stats = {}
            for _ in range(3):
                t = time.perf_counter(); got = list(fn(a, c, b, d, stats)); times.append(time.perf_counter() - t)
                assert len(got) == n and set(got) == {(i, i) for i in range(n)}
            row[name] = {'median_seconds': float(np.median(times)), **stats}
        row['speedup'] = row['prefix']['median_seconds'] / row['sweep']['median_seconds']
        rows.append(row)
    return rows


if __name__ == '__main__':
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(SweepTests)
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    if not result.wasSuccessful():
        raise SystemExit(1)
    print(json.dumps({'test_methods': result.testsRun, 'random_cases': 1200,
                      'closed_interval_cases': 100, 'benchmark': benchmark()}, indent=2))
