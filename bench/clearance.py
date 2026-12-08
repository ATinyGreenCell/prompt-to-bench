"""Continuous prism-clearance test for closed, consistently oriented meshes.
Floating-point geometric check, not an interval-arithmetic certificate.
"""
import numpy as np
from shapely.geometry import Polygon
from clearance_sweep import adaptive_candidate_pairs as candidate_pairs
from adaptive_prism import Prism


def clip(poly, z, above):
    out=[]
    for a,b in zip(poly,np.roll(poly,-1,axis=0)):
        ai=(a[2]>=z) if above else (a[2]<=z)
        bi=(b[2]>=z) if above else (b[2]<=z)
        if ai: out.append(a)
        if ai!=bi: out.append(a+(b-a)*((z-a[2])/(b[2]-a[2])))
    return np.asarray(out).reshape(-1,3)



def _triangles_overlap(a, b, tol):
    """Conservative SAT overlap test for two closed 3-D triangles.

    Includes in-plane edge normals so coplanar triangles are handled too.
    Contact within tol is treated as overlap (fail closed).
    """
    ea = np.roll(a, -1, axis=0) - a
    eb = np.roll(b, -1, axis=0) - b
    na = np.cross(ea[0], ea[1])
    nb = np.cross(eb[0], eb[1])
    axes = [na, nb]
    axes.extend(np.cross(x, y) for x in ea for y in eb)
    axes.extend(np.cross(na, x) for x in ea)
    axes.extend(np.cross(nb, y) for y in eb)
    for axis in axes:
        norm = np.linalg.norm(axis)
        if norm <= 1e-14:
            continue
        axis = axis / norm
        pa, pb = a @ axis, b @ axis
        if pa.max() < pb.min() - tol or pb.max() < pa.min() - tol:
            return False
    return True


def _components_intersect(mesh):
    """Detect intersections between disconnected closed surface components.

    A global signed-winding sum can cancel for two overlapping components
    with opposite orientation, falsely certifying an occupied prism as empty.
    Components are broad-phased by triangle AABBs and narrow-phased by SAT.
    Nested, nonintersecting shells remain valid (their signed winding encodes
    cavities). Self-intersection within one connected component remains an
    explicit precondition/limitation of this floating-point checker.
    """
    parts = mesh.split(only_watertight=False)
    if len(parts) < 2:
        return False
    tol = max(1.0, float(mesh.scale)) * 1e-9
    bounds = []
    triangles = []
    for part in parts:
        tri = np.asarray(part.triangles, dtype=float)
        triangles.append(tri)
        bounds.append((tri.min(axis=1) - tol, tri.max(axis=1) + tol))
    # The union of inflated triangle bounds is the component's conservative
    # AABB. A component pair can contain an overlapping triangle pair only
    # if these enclosing AABBs overlap. Self-join and retain i < j.
    clo = np.asarray([lo.min(axis=0) for lo, _ in bounds])
    chi = np.asarray([hi.max(axis=0) for _, hi in bounds])
    for i, j in candidate_pairs(clo, chi, clo, chi):
        if i >= j:
            continue
        ta, (alo, ahi) = triangles[i], bounds[i]
        tb, (blo, bhi) = triangles[j], bounds[j]
        for k, q in candidate_pairs(alo, ahi, blo, bhi):
            if _triangles_overlap(ta[k], tb[q], tol):
                return True
    return False

def clearance(mesh, footprint, z0, z1):
    """Return (clear, reason) for a closed convex XY polygon extruded over z.

    Reject any mesh-boundary intersection with the prism, then determine the
    occupancy of one interior point by signed solid-angle winding. With a
    valid embedded closed oriented surface this suffices by connectedness.
    Mesh self-intersection is not independently checked. Polygon approximation
    and dimensional tolerance must be chosen by the task author in advance.
    """
    if (not np.isfinite([z0,z1]).all() or z1<=z0 or
        not isinstance(footprint,Polygon) or not footprint.is_valid or footprint.is_empty or
        not footprint.equals(footprint.convex_hull) or footprint.area<=0):
        raise ValueError('need a nonempty convex prism')
    if not mesh.is_watertight or not mesh.is_winding_consistent:
        return False,'invalid closed oriented mesh'
    tri=np.asarray(mesh.triangles,float)
    if not len(tri) or not np.isfinite(tri).all():return False,'invalid triangles'
    if _components_intersect(mesh):
        return False,'intersecting disconnected surface components'
    # Exact closed-boundary predicate for represented binary64 coordinates.
    ring = [tuple(v[:2]) for v in footprint.exterior.coords]
    ring = [v for i, v in enumerate(ring[:-1]) if i == 0 or v != ring[i-1]]
    if len(ring) > 1 and ring[-1] == ring[0]:
        ring.pop()
    if Prism(ring,z0,z1).batch(tri).any():
        return False,'surface intersects clearance prism'
    point=np.array([footprint.centroid.x,footprint.centroid.y,(z0+z1)/2])
    a,b,c=np.moveaxis(tri-point,1,0)
    na,nb,nc=(np.linalg.norm(v,axis=1) for v in (a,b,c))
    numerator=np.einsum('ij,ij->i',a,np.cross(b,c))
    denominator=na*nb*nc+np.einsum('ij,ij->i',a,b)*nc+np.einsum('ij,ij->i',b,c)*na+np.einsum('ij,ij->i',c,a)*nb
    winding=float(np.sum(2*np.arctan2(numerator,denominator))/(4*np.pi))
    if not np.isfinite(winding) or abs(winding)>1e-6:
        return False,'interior occupied or winding ambiguous'
    return True,'clearance prism empty'
