# Quarter-turn frame invariance audit (2026-12-08)

AI assistance was used for implementation and validation; human contributor review remains necessary.

The existing scorer at 84fecbe477fa129bdeb4352b9655c3203bfa3b8d (checks.py blob d221503160fe79c6b9e8ebd8a7ba6df942e89eee) transforms footprints using sine/cosine even at exact multiples of 90 degrees. The corrected exact boundary predicate in this PR can faithfully classify the *wrong transformed coordinates*: tiny rotational errors can turn a closed contact into apparent clearance. Use exact signed coordinate permutations for quarter turns; leave the non-quarter-turn path unchanged. This preserves already represented centred coordinates, not arbitrary translations or ideal unrounded CAD inputs.

## Reproduce

From repository root:
```sh
python -m unittest discover -s bench -p 'test_clearance_symmetry.py' -v
python bench/audit_clearance_symmetry.py --out /tmp/symmetry-results.json
```

Local isolated testing used the exact baseline transform function copied from checks.py and the candidate transform function, with the pinned actual clearance.py (blob cf7b3e460d5c3ecd9da5fd0580ad7f866fb7aab1) and adaptive_prism.py (blob acdb43fe0f6c3ab5c6fc0303656f16d05efa38e0). It did not import the complete upstream checks.py module locally. Python 3.13.5, NumPy 2.3.5, Shapely 2.1.2, trimesh 4.11.1. Three new test methods passed in the isolated module; full repository CI must independently verify integration.

The fixed tetrahedron from the earlier contact audit has an exact positive barycentric combination (5/11,5/11,1/11) at the origin on the supporting face x+y+z=0. Moving the tetrahedron down by 1/64 strictly separates it from the closed positive unit prism. Moving it up by 1/64 puts the point (1/384,1/384,1/384) strictly inside both bodies, with positive tetrahedral barycentric weights (36125/80256,12203/26752,7313/80256,1/384). The script independently checks these rational identities. It generates signed-permutation transformed meshes and translated footprints over 81 integer offsets and all eight bed symmetries, with contact/gap/penetration controls.

| Case | n | Baseline errors | Candidate errors |
|---|---:|---:|---:|
| Contact | 648 | 206 | 0 |
| Gap | 648 | 0 | 0 |
| Penetration | 648 | 0 | 0 |

All 206 baseline errors were false clears, with 72/68/66 for 90/180/270 degrees and zero at 0. These are correlated constructed metamorphic cases, not independent CAD designs, real-world error rates or full benchmark-score changes. No historical task scores, mesh validity guarantees, physical print claims, accepted paper results or authorship are established by this audit. Exact signs/permutations are established numerical techniques, not a claim to a new fundamental group-theoretic algorithm.
