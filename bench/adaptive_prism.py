"""Certified boundary predicates for represented binary64 geometry.
Fast vectorized interval certificates; exact integer homogeneous clipping fallback.
Not a complete solid occupancy or mesh validity checker.
"""
from math import gcd, isfinite
import numpy as np


def _integerize(values):
    ratios=[float(x).as_integer_ratio() for x in values]
    den=max(d for _,d in ratios)
    return [n*(den//d) for n,d in ratios]


def _validate_polygon(p):
    if len(p)<3 or any(len(v)!=2 for v in p) or len(set(p))!=len(p):
        raise ValueError('need distinct cyclic convex polygon vertices')
    # Exact dyadic scaling preserves all orientation signs and avoids
    # repeated rational normalization during convexity validation.
    coords=_integerize([x for v in p for x in v])
    q=list(zip(coords[::2],coords[1::2]))
    area=sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(q,q[1:]+q[:1]))
    if not area: raise ValueError('zero polygon area')
    if area<0: p=p[::-1]; q=q[::-1]
    for a,b in zip(q,q[1:]+q[:1]):
        if any((b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])<0 for c in q):
            raise ValueError('expected convex cyclic polygon')
    return p


def _reduce(p):
    g=gcd(gcd(abs(p[0]),abs(p[1])),abs(p[2]))
    if p[2]<0: g=-g
    return tuple(x//g for x in p)


def _clip_integer(planes):
    poly=[(0,0,1),(1,0,1),(0,1,1)]
    for a,b,c in planes:
        out=[]
        for p,q in zip(poly,poly[1:]+poly[:1]):
            g=a*p[0]+b*p[1]+c*p[2]; h=a*q[0]+b*q[1]+c*q[2]
            if g>=0: out.append(p)
            if (g<0<h) or (h<0<g):
                out.append(_reduce(tuple(g*y-h*x for x,y in zip(p,q))))
        poly=list(dict.fromkeys(out))
        if not poly: return False
    return True


def _down(x): return np.nextafter(x,-np.inf)
def _up(x): return np.nextafter(x,np.inf)
def _sub(a,b): return _down(a[0]-b[1]),_up(a[1]-b[0])
def _mul(a,b):
    v=np.stack(np.broadcast_arrays(a[0]*b[0],a[0]*b[1],a[1]*b[0],a[1]*b[1]))
    return _down(v.min(axis=0)),_up(v.max(axis=0))
def _point(x): return (x,x)


class Prism:
    def __init__(self, polygon, z0, z1):
        p=[tuple(map(float,v)) for v in polygon]
        z0,z1=float(z0),float(z1)
        if not all(isfinite(x) for v in p for x in v) or not isfinite(z0) or not isfinite(z1) or z0>=z1:
            raise ValueError('nonfinite or invalid prism')
        self.p=_validate_polygon(p); self.z0=z0; self.z1=z1
        self.lo=np.array([min(x for x,y in p),min(y for x,y in p),z0]); self.hi=np.array([max(x for x,y in p),max(y for x,y in p),z1])

    def exact(self,triangle):
        t=np.asarray(triangle,dtype=float)
        if t.shape!=(3,3) or not np.isfinite(t).all(): raise ValueError('invalid triangle')
        # Scale all dyadic coordinates by a common positive power of two.
        # The integer half-plane signs are identical to rational signs.
        xs=_integerize([*t.ravel(),*(x for v in self.p for x in v),self.z0,self.z1])
        t=[xs[3*i:3*i+3] for i in range(3)]; p=[xs[i:i+2] for i in range(9,len(xs)-2,2)]; z0,z1=xs[-2:]
        vals=[[v[2]-z0 for v in t],[z1-v[2] for v in t]]
        for a,b in zip(p,p[1:]+p[:1]):
            dx,dy=b[0]-a[0],b[1]-a[1]
            vals.append([dx*(v[1]-a[1])-dy*(v[0]-a[0]) for v in t])
        return _clip_integer([(v[1]-v[0],v[2]-v[0],v[0]) for v in vals])

    def batch(self, triangles, *, return_stats=False):
        t=np.asarray(triangles,dtype=float)
        if t.ndim!=3 or t.shape[1:]!=(3,3) or not np.isfinite(t).all(): raise ValueError('invalid triangle batch')
        result=np.zeros(len(t),dtype=bool)
        # Exact comparisons of represented values; no arithmetic on AABBs.
        outside=((t.max(axis=1)<self.lo)|(t.min(axis=1)>self.hi)).any(axis=1)
        ids=np.flatnonzero(~outside); s=t[ids]
        reject=np.zeros(len(s),dtype=bool)
        inside=(s[:,:,2]>=self.z0)&(s[:,:,2]<=self.z1)
        with np.errstate(over='ignore',under='ignore',invalid='ignore'):
            for a,b in zip(self.p,self.p[1:]+self.p[:1]):
                dx=_sub(_point(b[0]),_point(a[0])); dy=_sub(_point(b[1]),_point(a[1]))
                x=_sub(_point(s[:,:,0]),_point(a[0])); y=_sub(_point(s[:,:,1]),_point(a[1]))
                l,h=_sub(_mul(dx,y),_mul(dy,x))
                # Nonfinite interval arithmetic is explicitly inconclusive.
                valid=np.isfinite(l)&np.isfinite(h)
                inside &= valid & (l>=0)
                reject |= (valid & (h<0)).all(axis=1)
        accept=inside.any(axis=1)&~reject
        result[ids[accept]]=True
        unknown=ids[~(accept|reject)]
        for i in unknown: result[i]=self.exact(t[i])
        stats={'aabb_reject':int(outside.sum()),'interval_reject':int(reject.sum()),'interval_accept':int(accept.sum()),'exact_fallback':len(unknown),'n':len(t)}
        return (result,stats) if return_stats else result
