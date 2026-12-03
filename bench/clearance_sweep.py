"""Output-sensitive inclusive AABB broad phase for two triangle sets.

Inputs are finite, ordered, already-inflated bounds. This is an exact
candidate-set algorithm for those floating-point bounds, not a certificate
of the subsequent triangle narrow phase.
"""
import numpy as np


def sweep_candidate_pairs(alo, ahi, blo, bhi, stats=None, *, sparse_only=False):
    """Yield each overlapping (a,b) pair once; order is unspecified.

    Choose the axis with the fewest *actual* interval overlaps, then sweep
    starts/ends with starts before ends at ties (closed intervals).
    """
    arrays = tuple(np.asarray(x) for x in (alo, ahi, blo, bhi))
    alo, ahi, blo, bhi = arrays
    if (any(x.ndim != 2 or x.shape[1] != 3 or not np.isfinite(x).all()
            for x in arrays) or alo.shape != ahi.shape or blo.shape != bhi.shape
            or np.any(alo > ahi) or np.any(blo > bhi)):
        raise ValueError('expected finite ordered AABB bounds of shape (n,3)')
    if (not len(alo) or not len(blo) or
            np.any(ahi.max(axis=0) < blo.min(axis=0)) or
            np.any(bhi.max(axis=0) < alo.min(axis=0))):
        if stats is not None:
            stats.update(axis=None, interval_candidates=0, root_rejected=True)
        return
    counts = []
    for axis in range(3):
        # Number of B starts <= A end minus B ends < A start.
        upper = np.searchsorted(np.sort(blo[:, axis]), ahi[:, axis], side='right')
        lower = np.searchsorted(np.sort(bhi[:, axis]), alo[:, axis], side='left')
        counts.append(int((upper - lower).sum()))
    axis = min(range(3), key=counts.__getitem__)
    if stats is not None:
        stats.update(axis=axis, interval_candidates=counts[axis], root_rejected=False)
    if counts[axis] == 0:
        return
    # Empirical conservative dispatch: avoid Python active-set overhead
    # for non-sparse inputs. Both backends return the same candidate set.
    if sparse_only and counts[axis] > 4 * (len(alo) + len(blo)):
        from clearance_axis import candidate_pairs
        if stats is not None:
            stats['strategy'] = 'prefix'
        yield from candidate_pairs(alo, ahi, blo, bhi, stats)
        return
    if stats is not None:
        stats['strategy'] = 'sweep'
    # Index into a single array: A starts, B starts, A ends, B ends.
    # Stable sorting ensures all starts precede all ends at equal coordinates.
    n, m = len(alo), len(blo)
    total = n + m
    coords = np.concatenate((alo[:, axis], blo[:, axis], ahi[:, axis], bhi[:, axis]))
    active = (set(), set())
    lows, highs = (alo, blo), (ahi, bhi)
    u, v = (axis + 1) % 3, (axis + 2) % 3
    for event in np.argsort(coords, kind='stable'):
        event = int(event)
        ending = event >= total
        i = event - total if ending else event
        side = int(i >= n)
        if side:
            i -= n
        if ending:
            active[side].remove(i)
            continue
        other = 1 - side
        if active[other]:
            ids = np.fromiter(active[other], dtype=np.intp, count=len(active[other]))
            lo, hi = lows[side][i], highs[side][i]
            ol, oh = lows[other], highs[other]
            mask = ((oh[ids, u] >= lo[u]) & (ol[ids, u] <= hi[u]) &
                    (oh[ids, v] >= lo[v]) & (ol[ids, v] <= hi[v]))
            for j in ids[mask]:
                yield (int(j), i) if side else (i, int(j))
        active[side].add(i)


def adaptive_candidate_pairs(alo, ahi, blo, bhi, stats=None):
    """Use sweep only for sparse projections; preserve the old dense backend."""
    yield from sweep_candidate_pairs(alo, ahi, blo, bhi, stats, sparse_only=True)
