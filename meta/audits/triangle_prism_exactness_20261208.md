# Exact triangle–convex-prism boundary predicate

**Purpose.** Decide whether a represented triangle intersects a closed convex
vertical prism (P=Q\times[z_0,z_1]), where (Q\subset\mathbb R^2) is a
finite convex polygon. The predicate is used to reject CAD meshes whose
boundary touches or crosses a required clearance region.

## Exact feasibility reduction

Let the triangle vertices be (v_0,v_1,v_2\in\mathbb R^3). Every point of
the triangle has barycentric coordinates

\[
x(\lambda)=\lambda_0v_0+\lambda_1v_1+\lambda_2v_2,\quad
\lambda_i\ge0,\quad\sum_i\lambda_i=1.
\]

For a counter-clockwise polygon edge (a_j\to b_j), the prism's horizontal
half-plane constraint is

\[
h_j(x)=(b_{jx}-a_{jx})(x_y-a_{jy})
       -(b_{jy}-a_{jy})(x_x-a_{jx})\ge0.
\]

The vertical constraints are (x_z-z_0\ge0) and (z_1-x_z\ge0).
Every constraint is affine in ((\lambda_1,\lambda_2)). Thus the
intersection (T\cap P) is nonempty exactly when the barycentric simplex

\[
\Delta_2=\{(u,v):u\ge0,\ v\ge0,\ u+v\le1\}
\]

intersected with all induced affine half-planes is nonempty.

**Theorem 1 — exact closed-set decision.** For finite binary64 triangle,
polygon, and height inputs, `Prism.exact` returns true if and only if the
represented triangle and represented closed prism intersect.

**Proof sketch.** Every finite binary64 number is a dyadic rational. The
implementation converts all coordinates to integer homogeneous
representations using one common positive power-of-two scale, so the signs
of all affine constraints are preserved exactly. It initializes the
barycentric simplex and clips it successively by each induced closed
half-plane. Each clipping step retains vertices on the boundary
((h\ge0)) and inserts exact rational edge intersections when endpoint
signs differ. Homogeneous integer cross-products represent those
intersections without floating division; gcd reduction changes scale only.
By induction, after each step the retained polygon is exactly the
intersection of the simplex with all processed half-planes. The final
polygon is nonempty exactly when the complete feasibility system is
nonempty. The representation also retains point and segment intersections,
so closed contact is included.

## Sound interval filter

`Prism.batch` avoids exact clipping for cases that can be decided safely:

1. A strict AABB separation rejects a triangle.
2. Outward-rounded interval evaluation encloses each vertex's value for
   every prism half-plane. If all three upper bounds are strictly negative
   for one half-plane, the entire triangle is outside that half-plane,
   because the constraint is affine over the triangle; rejection is sound.
3. If one vertex has a nonnegative lower bound for every half-plane and
   satisfies both closed height bounds, that vertex is inside the prism;
   acceptance is sound.
4. Every inconclusive case falls back to Theorem 1's exact predicate.

The filter therefore changes runtime, not the decision: it cannot convert
an inconclusive case into a guessed result.

## Complexity and limits

Let n be the triangle count and m the footprint edge count. The vectorized
filter uses O(nm) arithmetic over the batch. A single exact fallback can
retain at most m+3 vertices; each of the m+2 clipping passes can scan that
polygon, giving a conservative O(m^2) worst-case bound per ambiguous triangle
and O(k m^2) for k fallbacks. Integer operand sizes depend on binary64
exponents and polygon complexity. Batch memory is O(n), plus O(m) working
storage per exact fallback.

The exactness claim is deliberately narrow: it applies to the represented
binary64 coordinates supplied to the triangle–prism predicate. It does not
remove rounding introduced earlier by non-quarter-turn coordinate
transforms, mesh generation, or CAD tessellation. The surrounding mesh
clearance routine still uses floating-point triangle SAT and signed-winding
tests; self-intersection within one connected component is not independently
certified. It is therefore not a complete exact solid-geometry or physical
safety certificate. Physical printing and fit validation are separate.

## Independent regression

`bench/test_clearance_fraction_oracle.py` compares both the exact integer
predicate and the interval-filtered batch path against a separate
`fractions.Fraction` implementation. It covers five convex footprints,
2,560 deterministic triangle cases, arbitrary vertex orderings, closed
contacts, and random intersections / separations. The Fraction oracle
evaluates the represented binary64 values exactly and does not call the
integer clipping implementation.
