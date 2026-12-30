import sys,random,math,io,base64,json,warnings;warnings.filterwarnings('ignore');sys.path.insert(0,'/tmp/g')
from lib import *;from PIL import Image,ImageDraw;from collections import Counter
from shapely.geometry import Point,Polygon,LineString,box
from shapely.ops import unary_union
from concurrent.futures import ProcessPoolExecutor
XT={}
for t in('building','segment'):
  for r in json.load(open(f'/tmp/g/out/{t}_x.json')):r['t']=t;XT.setdefault(r['course'],[]).append(r)
O=dict(sawgrass=(30.198,-81.3945),pebble=(36.5655,-121.943),standrews=(56.3435,-2.806),cypress=(36.580,-121.975),troon=(55.532,-4.645),oakmont=(40.526,-79.827),scottsdale=(33.640,-111.910),whistling=(43.851,-87.735),kiawah=(32.612,-80.02),carnoustie=(56.498,-2.718),portrush=(55.202,-6.632),nberwick=(56.058,-2.738),riviera=(34.049,-118.50),harbour=(32.135,-80.81),rmelbourne=(-37.97,145.03),turnberry=(55.32,-4.84),gnational=(48.7535,2.0755))
# key, hole, course lines, nickname lines, par, yards, points tee..green
H=[('sawgrass',17,'TPC|SAWGRASS','ISLAND|GREEN',3,141,[(450,-528),(380,-408)]),
('pebble',7,'PEBBLE|BEACH','',3,106,[(244,-403),(257,-503)]),
('standrews',17,'ST ANDREWS|OLD COURSE','ROAD HOLE',4,495,[(-497,336),(-318,150),(-182,-39)]),
('cypress',16,'CYPRESS|POINT','',3,233,[(5,84),(-203,-4)]),
('troon',8,'ROYAL|TROON','POSTAGE|STAMP',3,123,[(676,-1068),(628,-956)]),
('oakmont',3,'OAKMONT','CHURCH|PEWS',4,462,[(985,280),(925,520),(880,705)]),
('carnoustie',18,'CARNOUSTIE','HOME',4,499,[(-428,-268),(-190,-205),(18,-116)]),
('scottsdale',16,'TPC|SCOTTSDALE','THE|COLISEUM',3,163,[(-486,-331),(-324,-306)]),
('portrush',16,'ROYAL|PORTRUSH','CALAMITY|CORNER',3,236,[(588,450),(444,266)]),
('harbour',18,'HARBOUR|TOWN','',4,478,[(-506,-205),(-396,56),(-366,250)]),
('kiawah',17,'KIAWAH|OCEAN','',3,223,[(-1018,-150),(-828,-38)]),
('whistling',17,'WHISTLING|STRAITS','PINCHED|NERVE',3,223,[(411,385),(484,185)]),
('nberwick',15,'NORTH|BERWICK','REDAN',3,189,[(-410,420),(-235,370)]),
('riviera',10,'RIVIERA','',4,315,[(-125,-45),(-30,-240),(-48,-330)]),
('turnberry',9,'TURNBERRY|AILSA','',3,248,[(-450,459),(-273,621)]),
('rmelbourne',6,'ROYAL|MELBOURNE','',4,428,[(372,-368),(150,-430),(0,-290)]),
('gnational',18,'LE GOLF|NATIONAL','',4,471,[(-76,-502),(-18,-235),(22,-36)]),
('pebble',18,'PEBBLE|BEACH','',5,543,[(-221,20),(-370,205),(-545,268),(-650,252)])]
PAL=dict(rough='#0a3512',rough2='#052009',cut='#0f471d',out='#04180a',wood='#04240c',scrub='#27461a',rock='#6e5f4b',rock2='#574a3a',beach='#d9c08a',water='#1c6fe0',deep='#1a63cc',fairway='#2f9e44',tee='#d8ffd0',green='#a5f070',bunker='#ffe8ad',build='#9a5a48',road='#7d7d7d',crowd='#8a8fa0',chasm='#1b2a10',chasm2='#060c04',dfair='#17592b',dgreen='#23692f',dsand='#5f5a3c',shed='#9a5a48',pole='#ffffff',flag='#e8222a')
NAMES=['out','rough','cut','wood','scrub','rock','beach','water','road','fairway','tee','green','bunker','build','crowd','chasm','chasm2','dfair','dgreen','dsand']
W=dict(bunker=2.2,tee=1.6,green=1.5,build=1.2,road=1.5)
def snap(F,cls,p,lim):
  P=Point(p);c=[(g.distance(P),g.centroid) for r,g in F if r['cls']==cls]
  d,q=min(c,key=lambda z:z[0]);return (q.x,q.y,d) if d<lim else (*p,d)
def layers(h):
  c=h[0];la,lo=O[c];F=feats(c,la,lo,1800);q=proj(la,lo);L=[]
  oc=unary_union([g for r,g in F if r['t']=='water' and g.area>0 and r['sub'] in('ocean','physical') and r['cls'] in('ocean','sea','bay','strait')] or [Polygon()])
  if not oc.is_empty:L.append(('rock',oc.buffer(90).difference(oc)))
  M={'golf_course':'rough','rough':'cut','wood':'wood','forest':'wood','scrub':'scrub','sand':'beach','beach':'beach','shingle':'rock','bare_rock':'rock'}
  for k in('golf_course','rough','wood','forest','scrub','sand','beach','shingle','bare_rock'):
    L+=[(M[k],g) for r,g in F if r['cls']==k and g.area>0]
  for r in XT.get(c,[]):
    if r['t']=='segment' and r['sub']=='road' and r['cls'] in('residential','service','unclassified','tertiary','secondary','primary'):
      g=transform(q,shapely.wkt.loads(r['wkt']));L.append(('road',g.buffer(3.5)))
  for r,g in F:
    if r['t']=='water' and r['cls'] not in('swimming_pool','fairway','cape') or r['cls'] in('water_hazard','lateral_water_hazard'):
      if g.area>0:L.append(('water',g))
      elif g.geom_type.endswith('LineString') and r['cls'] in('stream','river','canal','drain','ditch'):L.append(('burn',g))
  path=LineString(h[6]);pin=Point(h[6][-1]);t0=Point(h[6][0])
  def mine(k,r,g):
    if k=='fairway':return g.intersects(path) or g.distance(pin)<30
    if k=='tee':return g.distance(t0)<(60 if h[4]>3 else 45) and g.distance(pin)>70
    if k=='green':return g.distance(pin)<15
    return g.distance(path)<45 or g.distance(pin)<50
  dim=dict(fairway='dfair',green='dgreen',bunker='dsand')
  for mm in(False,True):
    for k in('fairway','tee','green','bunker'):
      for r,g in F:
        if r['cls']==k and g.area>0 and mine(k,r,g)==mm:
          if mm and h[0]=='standrews' and k=='bunker' and g.distance(pin)<20:g=g.buffer(2)
          if mm or k in dim:L.append((k if mm else dim[k],g))
  for r in XT.get(c,[]):
    if r['t']=='building':
      g=transform(q,shapely.wkt.loads(r['wkt']))
      if g.area>60:L.append(('build',g))
  return F,L
def rot(tee,pin):
  dx,dy=pin[0]-tee[0],pin[1]-tee[1];n=math.hypot(dx,dy);return dx/n,dy/n
def raster(h,L,F,tee,pin,s,w,hh,tx,ty,seed,ss=8):
  ux,uy=rot(tee,pin)
  def X(x,y,z=None):
    a,b=x-tee[0],y-tee[1];return ((tx+(a*uy-b*ux)/s)*ss,(ty-(a*ux+b*uy)/s)*ss)
  im=Image.new('L',(w*ss,hh*ss),0);d=ImageDraw.Draw(im)
  small=s>9 and h['par']>3
  def fill(g,v):
    for p in getattr(g,'geoms',[g]):
      if p.geom_type!='Polygon':continue
      if p.interiors:
        m=Image.new('1',im.size,0);e=ImageDraw.Draw(m);e.polygon([X(*u[:2]) for u in p.exterior.coords],fill=1)
        for i in p.interiors:e.polygon([X(*u[:2]) for u in i.coords],fill=0)
        im.paste(v,mask=m)
      else:d.polygon([X(*u[:2]) for u in p.exterior.coords],fill=v)
  extra=h.get('extra',[])
  for k,g in L+extra:
    if small and k in('road','dgreen','dsand','dfair','tee')+(() if h['key']=='standrews' else ('build',)):continue
    if k=='burn':
      for p in getattr(g,'geoms',[g]):fill(p.buffer(max(2.2,s*.5)),NAMES.index('water'))
    else:fill(g,NAMES.index(k))
  R=random.Random(seed);px=im.load();G=[]
  for y in range(hh):
    row=[]
    for x in range(w):
      c=Counter(px[x*ss+i,y*ss+j] for i in range(ss) for j in range(ss))
      row.append(NAMES[max(c,key=lambda v:c[v]*W.get(NAMES[v],1))])
    G.append(row)
  if h['key']=='oakmont':   # Church Pews: grass ridges across the bunker
    cp=[g for r,g in F if r['name']=='Church Pews'][0];ce=Polygon(cp.exterior)
    for y in range(hh):
      for x in range(w):
        a=(x+.5-tx)*s;b=(ty-y-.5)*s
        P=Point(tee[0]+a*uy+b*ux,tee[1]-a*ux+b*uy)
        if ce.contains(P):G[y][x]='fairway' if y%2==0 and s<9 and ce.buffer(-s*.6).contains(P) else 'bunker'
  out=Image.new('RGB',(w,hh));o=out.load()
  for y in range(hh):
    for x in range(w):
      n=G[y][x]
      if n in('rough','out') and R.random()<.16:n='rough2'
      if n=='rock' and R.random()<.35:n='rock2'
      col=PAL[n]
      if n=='crowd':col=R.choice(['#c9ccd6','#8a8fa0','#e0564f','#f2c14e','#5a6072','#5fa8e8'])
      o[x,y]=tuple(int(col[i:i+2],16) for i in(1,3,5))
  a=X(*pin[:2]);p=(int(a[0]/ss),int(a[1]/ss))
  def dot(x,y,c):
    if 0<=x<w and 0<=y<hh:o[x,y]=tuple(int(PAL[c][i:i+2],16) for i in(1,3,5))
  if s<4:
    for i in range(5):dot(p[0],p[1]-i,'pole')
    for i in(3,4):
      for j in(1,2):dot(p[0]+j,p[1]-i,'flag')
    p=(p[0],p[1])
  for i in range(0 if s<4 else 3):dot(p[0],p[1]-i,'pole')
  s>=4 and dot(p[0]+1,p[1]-2,'flag');dot(p[0]+1,p[1]-1,'flag') if 4<=s<5 else None
  tw=[(x,y) for y in range(hh) for x in range(w) if G[y][x]=='water'];R.shuffle(tw)
  return out,p,lambda q:tuple(v/ss for v in X(*q)),tw,G
def build(i):
  t=H[i];h=dict(key=t[0],pts=t[6],par=t[4]);F,L=layers(t)
  tee=snap(F,'tee',t[6][0],12)[:2];g=snap(F,'green',t[6][-1],25);pin=g[:2]
  if t[0]=='standrews':pin=(-196,-32)
  if t[0] in('standrews','harbour','carnoustie'):tee=t[6][0]
  pts=[tee]+t[6][1:-1]+[pin];ln=sum(math.dist(a,b) for a,b in zip(pts,pts[1:]))
  ux,uy=rot(tee,pin);D_=math.dist(tee,pin)
  if t[0]=='scottsdale':
    hull=LineString([tee,pin]).buffer(25);h['extra']=[('crowd',hull.buffer(16).difference(hull))]
  if t[0]=='portrush':
    r=(uy,-ux);P=lambda a,b:(tee[0]+ux*a+r[0]*b,tee[1]+uy*a+r[1]*b)
    rr=random.Random(4);e=[(a,b+rr.uniform(-5,5)) for a,b in((30,30),(60,16),(90,20),(120,9),(150,13),(180,15),(205,20),(225,30),(245,46))]
    h['extra']=[('chasm',Polygon([P(*q) for q in e]+[P(262,95),P(20,95)])),('chasm2',Polygon([P(a,b+14) for a,b in e[1:]]+[P(240,95),P(45,95)]))]
  res={}
  s0=D_/21
  if t[4]==3:
    gr=min((g for r,g in F if r['cls']=='green'),key=lambda g:g.distance(Point(pin)))
    size=max(gr.minimum_rotated_rectangle.length/4,1)   # yards across, averaged
    views=[('hole',min(3.6,max(2.4,size/10)),None,None,None),('map',max(s0,4.6),24,32,None)]
  else:views=[('hole',{'oakmont':3.75}.get(t[0],6.5),None,None,None),('map',None,24,32,None)]
  loc=[((a-tee[0])*uy-(b-tee[1])*ux,(a-tee[0])*ux+(b-tee[1])*uy) for a,b in pts]
  for n,s,w,hh,_ in views:
    xs=[a for a,b in loc];
    if n=='map' and s is None:s=max(D_/23,(max(xs)-min(xs))/15)
    if w is None:
      lo,hi=min(xs)/s-13,max(xs)/s+13;w=max(24,math.ceil(hi-lo));hh=math.ceil(D_/s)+(22 if t[4]==3 else 12);tx=-lo;ty=hh-4
    else:
      tx=12-(max(xs)+min(xs))/2/s;ty=28-max(0,(21-D_/s)/2) if n=='hole' else 28
    im,p,f,tw,G=raster(h,L,F,tee,pin,s,w,hh,tx,ty,i)
    res[n]=dict(im=im,pin=p,path=[f(q) for q in pts],tw=tw,s=s)
  return i,res,round(ln),round(snap(F,'tee',t[6][0],1e9)[2])
if __name__=='__main__':
  import pickle
  with ProcessPoolExecutor(4) as e:R=list(e.map(build,range(len(H))))
  pickle.dump([(i,r,l) for i,r,l,_ in R],open('/tmp/g/out/holes.pkl','wb'))
  from PIL import ImageFont
  sh=Image.new('RGB',(1960,1500),'#222');d=ImageDraw.Draw(sh);x=y=10;mh=0
  for i,r,l,td in R:
    for n,v in r.items():
      im=v['im'].resize((v['im'].width*6,v['im'].height*6),0)
      if x+im.width>1950:x=10;y+=mh+26;mh=0
      sh.paste(im,(x,y+14));d.text((x,y),f'{H[i][0][:9]}{H[i][1]} {l}/{H[i][5]} {n[0]}',fill='white');x+=max(im.width,110)+10;mh=max(mh,im.height)
  sh.crop((0,0,1960,min(1500,y+mh+20))).save('/tmp/g/out/sheet.png')
  for i,r,l,td in R:print(H[i][0],H[i][1],'measured',l,'card',H[i][5],'teeoff',td,{n:(v['im'].size,round(v['s'],1)) for n,v in r.items()})
