import json,math,shapely.wkt
from shapely.ops import transform
D={}
for t in('land_use','land','water','infrastructure'):
  for s in('','_gn'):
    for r in json.load(open(f'/tmp/g/out/{t}{s}.json')):
      r['t']=t;D.setdefault(r['course'],[]).append(r)
def proj(la,lo):
  kx=111320*math.cos(math.radians(la))*1.0936;ky=111200*1.0936
  return lambda x,y,z=None:((x-lo)*kx,(y-la)*ky)
def feats(c,la,lo,rad):
  from shapely.geometry import box
  q=proj(la,lo);b=box(-rad,-rad,rad,rad);o=[]
  for r in D[c]:
    g=transform(q,shapely.wkt.loads(r['wkt']))
    if g.intersects(b):
      if not g.is_valid:g=g.buffer(0)
      o.append((r,g))
  return o
COL=dict(golf_course='#174d22',rough='#0f3d1c',fairway='#2f9e44',green='#a5f070',tee='#d8ffd0',bunker='#ffe8ad',sand='#d9c08a',beach='#d9c08a',water_hazard='#1c6fe0',lateral_water_hazard='#1c6fe0',scrub='#33511f',wood='#0a2b12')
ORD=['golf_course','rough','wood','scrub','sand','beach','W','fairway','tee','green','bunker','cliff']
