# Closed-prism contact audit — 2026-12-08

AI assistance was used to implement, test and document this candidate; human contributor review and upstream review remain necessary.

## Reproducer and contract

Run `python -m unittest discover -s bench -p 'test_clearance_exact.py'`.
The regression uses a valid closed tetrahedron whose supporting face lies on
x+y+z=0. Its first three vertices have positive barycentric weights 5/11,
5/11, 1/11 at the origin. The fourth vertex is strictly on the negative side.
The closed unit prism in the positive octant intersects it exactly at the
origin. The previous floating-point Z clipping can discard that contact
through roundoff. The test covers all 24 face orders and three cyclic vertex
orders, plus strict separation, penetration and redundant ring vertices.

The candidate uses outward-rounded interval filtering and exact dyadic
integer clipping of the barycentric simplex. Polygon validation uses a common
positive dyadic scale instead of repeated Fraction normalization. The
existing approximate winding and component-intersection checks are unchanged;
this is not a complete mesh-validity or physical-safety certificate.

## Local evidence

At baseline fd43d3eedbfd8962065e4ad353eb78cf596495ad (clearance.py blob
898f0b491ab97db94cb32725ec40310bc8ae78dd), the closed tetrahedron rendered by
OpenSCAD 2021.01 returned clear, while the candidate returned blocked.
A seeded synthetic panel (3612) of 256 single-component tetrahedra each in
contact, gap and penetration regimes gave respectively 91, 0, 0 baseline
errors versus 0, 0, 0 candidate errors. This is a constructed stress panel,
not a population error rate or a complete task-score comparison.
The original 17 clearance tests plus 3 new contact tests passed locally.
The broader local research suite passed 34/34, including separate exact
oracle and winding-prototype tests not part of this PR.

The actual upstream microfluidic SCAD reference (blob
077df77610d57b4314d2c95541c7fe2d4e886017) rendered to a 1248-face closed mesh.
Both algorithms passed all five original clearance footprints in the
reference orientation. Seven-repeat median time for these five calls:
28.35 ms old, 56.39 ms candidate (1.99x cost); the initial Fraction-based
candidate took about 415 ms in a separate three-repeat measurement.
Python 3.13.5, NumPy 2.3.5, trimesh 4.11.1, Shapely 2.1.2. These are local
timings, not full scorer performance or a universal speedup claim.

No complete upstream CI result, physical print result, external acceptance,
or paper authorship is claimed for these new commits.
